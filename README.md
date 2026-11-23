# Animal Hospital — Baby Games (iOS / Swift)

Dự án mô phỏng **Bệnh Viện Động Vật — Trò Chơi Trẻ Em Mầm Non (2–5 tuổi)** xây dựng bằng **Swift & SwiftUI** cho iOS / iPadOS, tối ưu hóa cho trải nghiệm cảm ứng trực quan, vận động tinh (fine motor skills) và chơi hoàn toàn **ngoại tuyến (offline)**.

Tham chiếu từ ứng dụng: [Trò Chơi Bệnh Viện Động Vật](https://apps.apple.com/us/app/tr%C3%B2-ch%C6%A1i-b%E1%BB%87nh-vi%E1%BB%87n-%C4%91%E1%BB%99ng-v%E1%BA%ADt-2/id1670385689?l=vi)

---

## 🏗️ Cấu Trúc Dự Án (Project Architecture)

```
AnimalHospital/
├── AnimalHospitalApp.swift                  # Entry point ứng dụng SwiftUI
├── ContentView.swift                        # Bộ điều phối màn hình (Navigation State Machine)
│
├── Models/
│   ├── Animal.swift                         # Dữ liệu loài thú: Hổ, Khỉ, Hà mã, Cừu, Sư tử
│   ├── TreatmentTool.swift                  # Danh mục dụng cụ y tế (Kéo, Nhíp, Xịt, Kem, Băng)
│   └── WoundItem.swift                      # Phân loại vết thương & công việc dọn chuồng
│
├── ViewModels/
│   ├── HospitalViewModel.swift              # Quản lý danh sách bệnh nhân & tiến trình sao thưởng
│   ├── TreatmentEngine.swift                # Bộ máy xử lý chạm, kéo thả dụng cụ y tế & diệt khuẩn
│   └── PaddockCleanEngine.swift             # Bộ máy xử lý vệ sinh chuồng trại & cho thú cưng ăn
│
├── Views/
│   ├── MainMenuView.swift                   # Màn hình sảnh bệnh viện chọn thú cưng
│   ├── TreatmentRoomView.swift              # Phòng khám bác sĩ thú y (Veterinarian Simulator)
│   ├── PaddockCareView.swift                # Chuồng trại chăm sóc & làm sạch (Care & Clean)
│   ├── NatureReleaseView.swift              # Hoạt cảnh thả động vật khỏe mạnh về thiên nhiên
│   │
│   └── Components/
│       ├── AnimalCharacterView.swift        # Hiển thị nhân vật thú cưng với biểu cảm & vết thương
│       ├── DraggableToolItem.swift          # Nút dụng cụ to bản tối ưu cho thao tác kéo thả
│       ├── GermLaserOverlay.swift           # Minigame kính lúp diệt vi khuẩn cho bé
│       ├── ConfettiCelebrationView.swift    # Hiệu ứng sao vàng & pháo hoa chúc mừng
│       └── AudioToggleButton.swift          # Nút bật/tắt âm thanh nhanh
│
└── Services/
    ├── AudioManager.swift                   # Phát âm thanh động vật, dụng cụ, ăn nhai, cổ vũ
    └── HapticFeedbackManager.swift          # Rung phản hồi xúc giác (Haptic Touch) khi thao tác
```

---

## 🌟 Chi Tiết 4 Tính Năng Cốt Lõi

### 1. Nhập vai bác sĩ thú y (Veterinarian Simulator)
- **Động vật đa dạng:** Hổ (`Tiger`), Khỉ (`Monkey`), Hà mã (`Hippo`), Cừu (`Sheep`), Sư tử (`Lion`).
- **Quy trình chữa bệnh mô phỏng từng bước:**
  - ✂️ **Kéo cắt (Scissors):** Giải cứu động vật bị mắc bẫy dây leo rừng.
  - 🥢 **Nhíp gắp (Tweezers):** Gắp các gai nhọn, dằm cây găm trên cơ thể.
  - 🧴 **Xịt sát khuẩn (Antiseptic Spray) & 🔍 Kính lúp diệt khuẩn (Germ Magnifier):** Mở giao diện phóng to để bé chạm tay tiêu diệt các vi khuẩn vi trùng ngộ nghĩnh.
  - 🩹 **Kem thuốc mỡ (Ointment):** Bôi thoa xoa dịu vết rách sưng đỏ.
  - ❤️🩹 **Băng cá nhân (Bandage):** Dán bảo vệ vết thương đã lành.

### 2. Tương tác và làm sạch chuồng trại (Care & Clean)
- **Cho ăn theo khẩu vị yêu thích:**
  - Bé Hổ & Sư Tử: Thịt tươi / Đùi thịt nướng 🥩 🍖
  - Bé Khỉ: Chuối vàng ngọt 🍌
  - Bé Hà Mã: Dưa hấu mọng nước 🍉
  - Bé Cừu: Cỏ xanh mát 🌿
  - Có hiệu ứng nhai nhồm nhoàm cùng âm thanh vui nhộn ("Munch munch") và tim bay biểu thị sự hạnh phúc.
- **Dọn dẹp chuồng trại:**
  - 🚿 **Vòi xịt nước (Water hose):** Xịt sạch các vũng bùn bẩn trên sân cỏ.
  - 🧽 **Bọt biển (Sponge):** Chà sạch các vết ố vàng trên hàng rào.
  - 🧹 **Chổi quét (Broom):** Quét gom lá rụng và rác thải vào thùng.
- **Trở về tự nhiên (Return to Nature):** Sau khi hoàn thành, thú cưng nhảy múa vui vẻ trở về khu rừng/savanna tự nhiên và tặng thưởng 3 sao cho bé.

### 3. Phát triển kỹ năng vận động tinh (Fine Motor Skills)
- Kích thước các nút và dụng cụ đạt chuẩn > 70pt, vừa vặn ngón tay của trẻ nhỏ 2–3 tuổi.
- Tương tác **Chạm - Kéo - Thả (Tap & Drag)** với lực hút nam châm (snap-to-target) nhẹ nhàng khi lại gần vết thương.
- Gợi ý thông minh (Visual pulse hint): Khi trẻ dừng lại vài giây, dụng cụ cần thiết tiếp theo sẽ phát sáng nhẹ nhàng hướng dẫn bé.
- Phản hồi đa giác quan: Kết hợp hình ảnh chuyển động, âm thanh hiệu ứng (SFX) và rung nhẹ (Haptic feedback).

### 4. Giao diện thân thiện và chơi ngoại tuyến (100% Offline)
- Hoạt động mượt mà không cần kết nối mạng Internet hay 4G/WiFi.
- Không yêu cầu tạo tài khoản hay đăng nhập.
- Thiết kế màu sắc tươi sáng, gam pastel dịu mắt bảo vệ thị lực trẻ nhỏ.
- Biểu tượng trực quan hóa (iconic design), trẻ chưa biết đọc chữ vẫn có thể tự hiểu và chơi một cách tự nhiên.

---

## 🚀 Hướng Dẫn Chạy Dự Án Trong Xcode

1. Mở thư mục dự án trong Xcode:
   ```bash
   open Package.swift
   # hoặc tạo một Xcode Project iOS App mới và kéo thư mục AnimalHospital vào.
   ```
2. Chọn máy ảo chạy mô phỏng: **iPad (10th generation)** hoặc bất kỳ máy **iPhone 13 / 14 / 15 / 16** nào.
3. Nhấn **Run (Cmd + R)** để khởi động và trải nghiệm.

