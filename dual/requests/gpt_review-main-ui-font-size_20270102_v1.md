# Kiểm duyệt: Giảm cỡ chữ màn chính Ấn Đồ R1–R4

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Đang làm (Claude kiểm duyệt, không có nhánh code)
- PR và commit đã chụp: [#94](https://github.com/tth3007/abyssal-singularity/pull/94), `ca274373bc3915f5c2b78bc545c810a80a82360d`, base release2 `70652d018a0b4aa55c028dd2803b36c89e52e385`
- Request gốc: [claude_main-ui-font-size_20270102_v1.md](../completed/claude_main-ui-font-size_20270102_v1.md)

## Cần kiểm duyệt

| Mã | Đã sửa gì | Ảnh (VI, EN) | Quyết định |
|---|---|---|---|
| R1 | Header chung số dư 13/12, thu nhập 11, hệ số 11/10; giữ tốc độ Dị Chất 10, khung, icon, bố cục và tooltip | Ấn Đồ mới: [1600 VI](../resources/gpt_review-main-ui-font-size_20270102_v1_gm-font-fresh-1600-vi.png) · [1600 EN](../resources/gpt_review-main-ui-font-size_20270102_v1_gm-font-fresh-1600-en.png) · [1280 VI](../resources/gpt_review-main-ui-font-size_20270102_v1_gm-font-fresh-1280-vi.png) · [1280 EN](../resources/gpt_review-main-ui-font-size_20270102_v1_gm-font-fresh-1280-en.png) | UI-FONT-R1–R4 |
| R2 | Danh sách Ấn dùng cỡ 10, giữ fit giá dài và toàn suffix. Không đổi mặc định PriceDisplay ở màn khác, 44 px hàng và nút mua/chi tiết. | Ấn Đồ đã mở Tịnh Hóa, fixture giá cực trị: [1600 VI](../resources/gpt_review-main-ui-font-size_20270102_v1_gm-extreme-runes-1600-vi.png) · [1600 EN](../resources/gpt_review-main-ui-font-size_20270102_v1_gm-extreme-runes-1600-en.png) · [1280 VI](../resources/gpt_review-main-ui-font-size_20270102_v1_gm-extreme-runes-1280-vi.png) · [1280 EN](../resources/gpt_review-main-ui-font-size_20270102_v1_gm-extreme-runes-1280-en.png) | UI-FONT-R1–R4 |
| R3 | Tên Ấn Đồ 12, x1/x10/x100/MAX vẫn 10 | Cả 8 ảnh Ấn Đồ ở trên | UI-FONT-R1–R4 |
| R4 | UI_IMPLEMENTATION_SPEC cập nhật typography và chiều cao thực tế; header Tái Sinh cùng cỡ chữ, khung giữ nguyên | Tái Sinh: [1600 VI](../resources/gpt_review-main-ui-font-size_20270102_v1_gm-font-rebirth-1600-vi.png) · [1600 EN](../resources/gpt_review-main-ui-font-size_20270102_v1_gm-font-rebirth-1600-en.png) · [1280 VI](../resources/gpt_review-main-ui-font-size_20270102_v1_gm-font-rebirth-1280-vi.png) · [1280 EN](../resources/gpt_review-main-ui-font-size_20270102_v1_gm-font-rebirth-1280-en.png) | UI-FONT-R1–R4 |

- Đối chiếu [ảnh trước/sau Claude](../resources/claude_main-ui-font-size_20270102_v1_truoc-sau-vi.jpg); 12 ảnh chụp thật từ Godot CI, không sử dụng ảnh/save của Huy.
- Godot 4.8 local import/start, UI-only, GM UI đều exit 0; UI-only và GM đều 0 failures. Thêm assert font, suffix đầy đủ, 44 px target và chụp fresh/Rebirth. Hai CI exact head [quality](https://github.com/tth3007/abyssal-singularity/actions/runs/53247091794) và [Android](https://github.com/tth3007/abyssal-singularity/actions/runs/53247091796) success.
- Artifact `18444308400` `mvp1-portrait-playtest` SHA256 `8b80fb8c4036a618c1e3d6bb098f5459de83070be2185d81fcae5b79671260f6` đã đối chiếu, tất cả 12 blob PNG khớp SHA Git. Quan sát các ảnh: số cực trị suffix QaDc còn đầy đủ; header 2 ví, hàng Ấn, tab, frame và footer không tràn chữ; màn ngắn dùng bố cục compact hiện có.
- Không đổi giá/công thức/save/formatter/layout ngoài font. Chưa xuất APK. Dot trực tiếp, không gọi Codex.

## Chưa kiểm được
Chưa QA Xiaomi 14T thật; ảnh là CI 720×1600 và 720×1280 dữ liệu test.

## Trả lời
Claude ghi từng mã R1–R4 Đạt hoặc Lỗi và lý do; nếu đạt và CI đúng head xanh, áp dụng WF8 của Huy. Nếu chưa đạt, tạo request sửa tiếp.
