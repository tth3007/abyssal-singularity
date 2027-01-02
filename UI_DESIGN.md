# UI Design — Core V3
**Visual baseline APPROVED; bố cục màn Linh Ấn đã chốt vòng 2 (14:05) theo [contract §1.8](CORE_V3_CONTRACT.md#18-ui); layout các phần khác PENDING.** Giữ artwork, icon, khung viền, nút, font, line, sizing, padding và chất dark cosmic fantasy V2. Không giữ scene/UI script cũ. Dùng `assets/`, `art/` và `resources/themes/dark_fantasy.tres` làm bộ kit. Ảnh concept V2 là tham chiếu hình thức, không xác định tên tab hay chức năng mới.
- Mobile portrait (tham chiếu Godot 320×568 và Figma 360×800); kiểm tra 720×1600, 720×1280 VI; EN PENDING theo Huy 13:59.
- Khung/viền nine-slice, line phân cách, icon không có khung phụ thừa, padding dương, cỡ chữ vừa khung, hit target ổn định.
- Header/footer cố định nếu nội dung cuộn; kéo dọc từ ngoài danh sách trong body cũng cuộn; bảo toàn tap và không mua khi kéo.
- UI nội dung, layout chính xác, số liệu/currency và popup mới cần duyệt khi biết tính năng. Không copy label/function V2.
Tài liệu kích cỡ và concept gốc: docs/legacy-v2/UI_DESIGN.v2.md, docs/legacy-v2/UI_IMPLEMENTATION_SPEC.v2.md.

Concept chính thức của Linh Ấn: [art/v3/concepts/linh-an](art/v3/concepts/linh-an/README.md). 19 icon runtime: [assets/v3/linh_an](assets/v3/linh_an/README.md). Không dùng phác thảo Claude cũ thay concept đã duyệt.
