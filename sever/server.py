import socket
import time
import cv2
import numpy as np
import torch
import io
from PIL import Image
from ultralytics import YOLO  # <-- Import YOLO
from modal import ModalEncoder # Import model của bạn

# --- Cấu hình ---
HOST = '0.0.0.0'
PORT = 65432
MODEL_PATH = 'modal_encoder.pth'
YOLO_MODEL_PATH = 'yolov8n-face-lindevs.pt' # <-- Đường dẫn đến model YOLO của bạn
CLASS_NAMES = ['angry', 'disgust', 'fear', 'happy', 'sad', 'surprise', 'neutral']
DEVICE = torch.device('cuda' if torch.cuda.is_available() else 'cpu')
ACCUMULATION_TIME_SECONDS = 10

# --- Tải mô hình (Chỉ tải một lần khi khởi động) ---
try:
    # Tải mô hình YOLO
    yolo_model = YOLO(YOLO_MODEL_PATH)
    print("✅ Mô hình YOLO đã được tải thành công.")

    # Tải mô hình cảm xúc
    emotion_model = ModalEncoder(num_class=len(CLASS_NAMES)).to(DEVICE)
    emotion_model.load_state_dict(torch.load(MODEL_PATH, map_location=DEVICE))
    emotion_model.eval()
    print("✅ Mô hình cảm xúc đã được tải thành công.")
except Exception as e:
    print(f"❌ Lỗi khi tải mô hình: {e}")
    exit()

# --- Hàm xử lý một khung hình ---
def process_frame(frame_bytes):
    """
    Nhận vào bytes của một ảnh, dùng YOLO tìm mặt, sau đó dự đoán cảm xúc.
    Trả về tên cảm xúc, 'no_face' nếu không tìm thấy mặt, hoặc 'error' nếu có lỗi.
    """
    try:
        # 1. Giải mã bytes thành ảnh OpenCV
        image = Image.open(io.BytesIO(frame_bytes))
        frame = cv2.cvtColor(np.array(image), cv2.COLOR_RGB2BGR)

        # 2. Dùng YOLO để phát hiện khuôn mặt
        # verbose=False để không in ra log
        results = yolo_model(frame, verbose=False)
        
        # 3. Lấy khuôn mặt đầu tiên được phát hiện
        if len(results[0].boxes) == 0:
            print("😶 Không phát hiện được khuôn mặt.")
            return "no_face"

        # Lấy tọa độ bounding box của khuôn mặt đầu tiên
        box = results[0].boxes[0]
        x1, y1, x2, y2 = map(int, box.xyxy[0])
        
        # 4. Cắt vùng ảnh chứa khuôn mặt
        face_crop = frame[y1:y2, x1:x2]

        if face_crop.size == 0:
            return "no_face"

        # 5. Tiền xử lý ảnh khuôn mặt cho mô hình cảm xúc
        gray_face = cv2.cvtColor(face_crop, cv2.COLOR_BGR2GRAY)
        resized_face = cv2.resize(gray_face, (48, 48))
        normalized_face = resized_face / 255.0  # Giá trị trong [0, 1]

        # --- THÊM BƯỚC CHUẨN HÓA THỨ 2 ---
        # (tensor - 0.5) / 0.5 sẽ chuyển khoảng [0, 1] thành [-1, 1]
        final_normalized_face = (normalized_face - 0.5) / 0.5
        tensor_face = torch.tensor(final_normalized_face).unsqueeze(0).unsqueeze(0).float().to(DEVICE)
        # 6. Dự đoán cảm xúc
        with torch.no_grad():
            output = emotion_model(tensor_face)
            _, predicted_idx = torch.max(output, 1)
            predicted_emotion = CLASS_NAMES[predicted_idx.item()]
        
        return predicted_emotion

    except Exception as e:
        print(f"❌ Lỗi khi xử lý ảnh: {e}")
        return "error"

# --- Hàm chính của máy chủ (Không đổi) ---
def main():
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
        s.bind((HOST, PORT))
        print(f"🚀 Server đang lắng nghe trên {HOST}:{PORT}")
        print(f"⏱️  Sẽ gửi kết quả sau mỗi {ACCUMULATION_TIME_SECONDS} giây.")

        current_client_addr = None
        window_start_time = None
        latest_frame_bytes = None

        while True:
            try:
                data, addr = s.recvfrom(65535)

                if current_client_addr != addr:
                    print(f"\n📡 Nhận kết nối mới từ: {addr}")
                    current_client_addr = addr
                    window_start_time = time.time()
                
                latest_frame_bytes = data
                if window_start_time is None:
                    window_start_time = time.time()

                if time.time() - window_start_time >= ACCUMULATION_TIME_SECONDS:
                    print(f"⏳ Đã hết {ACCUMULATION_TIME_SECONDS} giây. Đang xử lý...")
                    
                    predicted_emotion = process_frame(latest_frame_bytes)
                    
                    # Gửi kết quả về lại cho client
                    s.sendto(predicted_emotion.encode('utf-8'), current_client_addr)
                    print(f"📤 Đã gửi kết quả '{predicted_emotion}' đến {current_client_addr}")

                    # Reset lại bộ đếm thời gian
                    window_start_time = time.time()

            except socket.error as e:
                print(f"❌ Lỗi socket: {e}")
            except Exception as e:
                print(f"❌ Một lỗi không xác định đã xảy ra: {e}")

if __name__ == '__main__':
    main()