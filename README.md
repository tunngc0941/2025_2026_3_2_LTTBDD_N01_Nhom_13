# 🎮 Ai Là Triệu Phú — Flutter Mobile Game

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-lightgrey?style=for-the-badge)
![License](https://img.shields.io/badge/License-Academic-green?style=for-the-badge)

**Đồ án môn Lập Trình Thiết Bị Di Động**  
Trường Đại học Phenikaa · Học kỳ 3 · Năm học 2025–2026  
Lớp: N01 · Nhóm: 13

</div>

---

## 📖 Giới thiệu

**Ai Là Triệu Phú** là ứng dụng game câu hỏi trắc nghiệm được xây dựng bằng Flutter, lấy cảm hứng từ chương trình truyền hình nổi tiếng cùng tên. Người chơi trả lời 15 câu hỏi tăng dần độ khó để giành giải thưởng lên đến **15 tỷ đồng** (ảo).

### ✨ Tính năng nổi bật

| Tính năng | Mô tả |
|---|---|
| 🎯 **15 câu hỏi** | Được chọn ngẫu nhiên theo độ khó (Dễ → Trung bình → Khó → Ác mộng) |
| 🔊 **Âm thanh** | Nhạc nền thay đổi theo từng giai đoạn, hiệu ứng đúng/sai/milestone |
| 🆘 **3 trợ giúp** | 50:50, Gọi bạn, Hỏi ý kiến khán giả |
| 💰 **Mốc an toàn** | Câu 5 và câu 10 là điểm an toàn, đảm bảo tiền thưởng |
| 🏆 **Bảng xếp hạng** | Top 10 kết quả được lưu vĩnh viễn trên thiết bị |
| 🌐 **Đa ngôn ngữ** | Hỗ trợ Tiếng Việt 🇻🇳 và Tiếng Anh 🇬🇧 |
| 🚪 **Bỏ cuộc** | Cho phép rút lui và giữ lại số tiền đảm bảo |

---

## 🏗️ Kiến trúc & Công nghệ

### Tech Stack

```
Flutter SDK ^3.12   ·   Dart SDK ^3.12
Provider 6.1        ·   AudioPlayers 6.8
SharedPreferences 2.5
```

### Cấu trúc thư mục

```
ai_la_trieu_phu/
├── assets/
│   ├── audio/              # Nhạc nền & hiệu ứng âm thanh
│   ├── images/             # Logo, cờ quốc gia, icon trợ giúp
│   └── questions/          # Ngân hàng câu hỏi (JSON)
│       ├── question_vi.json
│       └── question_en.json
└── lib/
    ├── main.dart           # Điểm khởi động, đăng ký Provider
    ├── providers/
    │   ├── game_provider.dart      # State management gameplay
    │   └── language_provider.dart  # State quản lý ngôn ngữ
    ├── data/
    │   ├── models/
    │   │   └── question.dart       # Model câu hỏi
    │   └── services/
    │       ├── question_service.dart    # Load & xáo trộn câu hỏi
    │       ├── audio_service.dart       # Quản lý âm thanh (singleton)
    │       └── leaderboard_service.dart # Lưu/đọc bảng xếp hạng
    └── screens/
        ├── home_screen.dart        # Màn hình chính
        ├── game_screen.dart        # Màn hình gameplay
        ├── result_screen.dart      # Màn hình kết quả
        ├── leaderboard_screen.dart # Bảng xếp hạng
        └── settings_screen.dart    # Cài đặt
```

### Kiến trúc ứng dụng

Dự án sử dụng mô hình **MVVM-lite** với `Provider` làm lớp trung gian:

```
View (Screens) ──watch──▶ Provider (State) ──▶ Service (Data/Audio)
     │                         │
     └──────read/call───────────┘
```

---

## 🚀 Hướng dẫn cài đặt & chạy

### Yêu cầu hệ thống

- [Flutter SDK](https://docs.flutter.dev/get-started/install) ≥ 3.12
- Android Studio / VS Code với Flutter extension
- Android Emulator hoặc thiết bị thật (Android ≥ 6.0 / iOS ≥ 12.0)
- **Windows:** Bật [Developer Mode](ms-settings:developers) (bắt buộc cho symlink)

### Các bước cài đặt

```bash
# 1. Clone repository
git clone https://github.com/tunngc0941/2025_2026_3_2_LTTBDD_N01_Nhom_13.git
cd 2025_2026_3_2_LTTBDD_N01_Nhom_13/ai_la_trieu_phu

# 2. Cài đặt dependencies
flutter pub get

# 3. Kiểm tra môi trường
flutter doctor

# 4. Chạy ứng dụng
flutter run
```

---

## 🎮 Cách chơi

1. **Mở ứng dụng** → Màn hình chính hiển thị với logo và nhạc chào mừng.
2. **Chọn ngôn ngữ** bằng cách nhấn vào cờ quốc kỳ (góc trên phải).
3. **Nhấn "Bắt đầu chơi"** để vào màn hình gameplay.
4. **Chọn đáp án** (A/B/C/D) — đáp án đúng hiển thị màu xanh, sai màu đỏ.
5. **Sử dụng trợ giúp** khi cần (mỗi loại chỉ dùng 1 lần):
   - 🔢 **50:50**: Loại bỏ 2 đáp án sai.
   - 📞 **Gọi bạn**: Bạn bè gợi ý đáp án.
   - 👥 **Hỏi khán giả**: Biểu đồ tỷ lệ % khán giả bình chọn.
6. Trả lời đúng cả 15 câu để giành **15 tỷ đồng**!

---

## 📦 Dependencies

| Package | Phiên bản | Mục đích |
|---|---|---|
| `provider` | ^6.1.5 | State management |
| `audioplayers` | ^6.8.1 | Phát âm thanh và nhạc nền |
| `shared_preferences` | ^2.5.5 | Lưu bảng xếp hạng cục bộ |
| `cupertino_icons` | ^1.0.8 | Bộ icon iOS-style |

---

## 👥 Thành viên nhóm

| STT | Họ và tên | MSSV | Vai trò |
|:---:|---|:---:|---|
| 1 | Đào Bá Tuấn Ngọc | 24100498 | Nhóm trưởng · Phát triển game logic & UI |
| 2 | Đỗ Công Tiến | 24100438 | Phát triển màn hình & state management |
| 3 | Đào Sơn Tùng | 24100496 | Thiết kế assets & xây dựng ngân hàng câu hỏi |

---

## 📚 Thông tin đồ án

| Mục | Thông tin |
|---|---|
| **Môn học** | Lập Trình Thiết Bị Di Động (LTTBDD) |
| **Lớp** | N01 · Nhóm 13 |
| **Trường** | Đại học Phenikaa |
| **Học kỳ** | 3 · Năm học 2025–2026 |
| **Ngôn ngữ lập trình** | Dart |
| **Framework** | Flutter |
| **Nền tảng hỗ trợ** | Android, iOS |

---

## 🔗 Liên kết

- 📁 **Repository:** [github.com/tunngc0941/2025_2026_3_2_LTTBDD_N01_Nhom_13](https://github.com/tunngc0941/2025_2026_3_2_LTTBDD_N01_Nhom_13)
- 📖 **Flutter Docs:** [docs.flutter.dev](https://docs.flutter.dev)

---

<div align="center">

Made with ❤️ by **Nhóm 13** · Đại học Phenikaa · 2026

</div>
