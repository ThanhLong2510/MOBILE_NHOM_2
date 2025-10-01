# Assets Directory - Hướng dẫn sử dụng

## Cấu trúc thư mục

```
assets/
├── audio/
│   ├── part1/          # Audio cho Part 1 (Photo Description)
│   ├── part3/          # Audio cho Part 3 (Short Conversations)  
│   └── part4/          # Audio cho Part 4 (Short Talks)
├── images/
│   └── part1/          # Hình ảnh cho Part 1
└── data/               # Dữ liệu JSON (nếu có)
```

## Quy tắc đặt tên file

### Audio files:
- **Part 1**: `p1_q001.mp3`, `p1_q002.mp3`, ...
- **Part 3**: `p3_q001.mp3`, `p3_q002.mp3`, ...
- **Part 4**: `p4_q001.mp3`, `p4_q002.mp3`, ...

### Image files:
- **Part 1**: `p1_q001.jpg`, `p1_q002.jpg`, ...

## Cách thêm file

1. **Audio files**: Đặt file .mp3 vào thư mục tương ứng
2. **Image files**: Đặt file .jpg/.png vào `assets/images/part1/`
3. **Chạy lệnh**: `flutter pub get` để cập nhật assets

## Lưu ý

- File audio sẽ được phát khi bấm nút "Play" trong bài thi
- File ảnh sẽ hiển thị tự động cho Part 1
- Nếu không có file, hệ thống sẽ hiển thị placeholder với hướng dẫn

## Để phát audio thực tế

Cần thêm package `audioplayers` vào `pubspec.yaml`:

```yaml
dependencies:
  audioplayers: ^5.0.0
```

Sau đó cập nhật method `_playAudio()` trong `test_screen.dart`.
