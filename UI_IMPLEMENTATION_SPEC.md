# UI Implementation — Core V3
Giữ visual spec V2 như Huy chốt: font Noto Serif, viền tím-bạc, artwork gốc, line ngang/dọc, các góc khung không bị kéo dãn, padding chuẩn, nút và icon cân đối. Theme gốc là visual resource độc lập. Tất cả runtime scene/script cũ đã được bỏ.
- Dùng asset theo đúng aspect; không tô nền hoặc viền thừa lên icon. Cỡ frame/line/padding tham chiếu chính xác tài liệu V2 trong archive, không tự đoán kích thước khác.
- Bố cục nội dung mới PENDING. Khi có UI mới, xác định kích thước cụ thể, thứ tự thông tin, trạng thái khoá/disabled/selected, scroll và số liệu trước khi build.
- Test bằng Godot ảnh VI/EN 720×1600/1280, không text overflow, không cắt icon/góc; dùng hình concept thật trong art, không dùng ảnh/save người chơi.
