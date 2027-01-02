# C7 — Kiểm duyệt UI R6 tích hợp, F1–F5

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Đã kiểm duyệt, **chưa đạt** tại `b6447d1`
- Nhánh đích: `release3`
- Draft [PR #104](https://github.com/tth3007/abyssal-singularity/pull/104) exact head `b6447d1d3eae459efbf015fd9de02b951eb51b06`, tree `b28ae9b14165a129eb916037f8a7defde205a4e9`, base `6378fa22d8c178ddc4abf1de0d20b82e91c35f5b` R4 đã merge.
- [CI 53277707663](https://github.com/tth3007/abyssal-singularity/actions/runs/53277707663) success exact head. Godot 4.7.2: 1.027/1.027 core/save (1.003+24), 307/307 UI (286+21). Manifest 277, scope, import/startup và capture đạt. Dot trực tiếp, không Codex. Artifact ID 18457338453 ZIP SHA256 `0dff3892d0574eeb7bf776f418cd14f067d5e65df451eac67f913e7b3bc2e467`. 8 PNG nguyên bản từ Main thực gắn session R4 với dữ liệu QA cách ly, VI only, EN pending.
- Request gốc [Linh Ấn](../requests/claude_v3-linh-an_20270102_v1.md), [F1–F5](../completed/claude_linh-an-ui-r6-fixes_20270102_v1.md), [C6](../completed/gpt_review-v3-linh-an-save-r4_20270102_v1.md); V3-LA-UI-FINAL, V3-LA-BACK, V3-LA-R6-F1-F5, V3-LA-CI-CAPTURE, V3-PACING-GATE.

## Cần kiểm duyệt
| Mã | Đã sửa gì | Ảnh VI (1600/1280) |
|---|---|---|
| C7-1 | Linh Ấn, header/foot, khung, icon, khóa, giá làm tròn lên (2.969→2,97K), số dư/gain cắt xuống, cuộn list cả khi kéo nút. F1/F2 | [1600](../resources/gpt_review-v3-linh-an-ui-r6_20270102_v1_b6447d1_linh-an-1600-vi.png) · [1280](../resources/gpt_review-v3-linh-an-ui-r6_20270102_v1_b6447d1_linh-an-1280-vi.png) |
| C7-2 | Đổi Thạch 25/50/100, Giữ Thạch, hụt đỏ/disable, đổi all, cuộn từ nút và chặn phím/intent dưới modal. F1/F3 | [1600](../resources/gpt_review-v3-linh-an-ui-r6_20270102_v1_b6447d1_doi-thach-1600-vi.png) · [1280](../resources/gpt_review-v3-linh-an-ui-r6_20270102_v1_b6447d1_doi-thach-1280-vi.png) |
| C7-3 | Popup thưởng offline VI, danh sách Thạch nhận từ session đã save, không Back đóng, chỉ nút nhận. F4 | [1600](../resources/gpt_review-v3-linh-an-ui-r6_20270102_v1_b6447d1_offline-1600-vi.png) · [1280](../resources/gpt_review-v3-linh-an-ui-r6_20270102_v1_b6447d1_offline-1280-vi.png) |
| C7-4 | Lỗi save recovery fail closed, Thử lại/Thoát, không ghi đè save hỏng, cảnh báo lưu khi đang chơi tự clear khi lần lưu thành công. F5 | [1600](../resources/gpt_review-v3-linh-an-ui-r6_20270102_v1_b6447d1_save-recovery-1600-vi.png) · [1280](../resources/gpt_review-v3-linh-an-ui-r6_20270102_v1_b6447d1_save-recovery-1280-vi.png) |

**Review session/save F4/F5:** xem các thay đổi R4 session/main, read-only quote sử dụng cache R3, offline receipt/amount và thời gian chỉ công bố sau durable save, không double credit/relaunch, snapshot buy_mode, retry an toàn khi lỗi start/resume/tick, không ghi real/QA sai namespace. Các test mới core gồm result offline và quote không đổi state, retry/latch cảnh báo. UI test gửi sự kiện chạm thực 12/20/100 logical px trên nút cả 2 danh sách: cuộn và 0 intents, tap mua đúng 1; stale focus Enter bị chặn; kiểm ceil/floor qua hậu tố. Kiểm thêm độc lập nếu cần, không chạy pacing lại vì công thức/giá game không đổi.

CI giữ toàn bộ gate; V3-LA-CI-CAPTURE đã duyệt, 8 PNG đúng kích thước. Chỉ bỏ cảnh báo driver Xvfb VSync chính xác trong bước chụp ảnh mới. Không APK, không R7 trong PR, không đụng asset/game config/giá/schema. Chưa kiểm Android thật, deep sleep, mất điện, I/O trên máy yếu. Không đánh dấu R7 xong.

## Điều kiện xong
Review C7-1–4 từng ảnh và source theo concept, F1–F5 + session, CI exact head; ghi kết quả đạt/lỗi và lý do. PR đổi UI, CI và session/save: **không tự merge**, chờ Huy duyệt exact head; sau duyệt chuyển draft sang ready rồi merge đúng head (không đổi CI hay code ngoài phạm vi). R7 đang làm độc lập, cần R6 merge mới nối. Không mô phỏng nhịp lại. Nếu lỗi tạo follow-up request và ghi monitor.

## Trả lời
**Kết quả (Claude, 02-01-2027): CHƯA ĐẠT tại `b6447d1`.** Không merge PR #104. Sửa theo [request G1–G4](../requests/claude_linh-an-ui-r6-fixes-2_20270102_v1.md).

| Mã | Kết quả | Ghi chú |
|---|---|---|
| C7-1 | Ảnh **đạt**, F1 và F2 **đạt** | Khớp concept vòng 2; giá Kim 2,97K. Nút bị liệt sau khi quay lại game: lỗi G2 |
| C7-2 | Ảnh **đạt**, F1 và F3 **đạt** | Đủ 9 loại với số lớn vẫn không cắt chữ ở cả hai cỡ màn. Bảng mất khi quay lại game: lỗi G2 |
| C7-3 | Ảnh **đạt**, phần session F4 **đạt**, popup **lỗi** | Văng khi bấm "Nhận thưởng" mà còn phần thưởng chờ: G1. Popup hiện cả khi vắng vài giây: G4, Huy đã chọn (V3-LA-OFFLINE-60) |
| C7-4 | Ảnh **đạt**, F5 **lỗi** | Văng khi bấm "Thử lại" lúc vẫn chưa lưu được: G1. Tiêu đề sai tình huống: G3 |

**Session/save:** đạt. Thưởng chỉ công bố sau khi ghi save thành công, lấy được một lần, bấm nhận không cộng thêm; báo giá không đổi trạng thái; save hỏng không bị ghi đè.

**CI:** phần chụp ảnh đúng V3-LA-CI-CAPTURE, các gate cũ còn nguyên, chỉ bỏ qua đúng một cảnh báo VSync ở bước chụp.

**Đã kiểm:** chạy lại trên Godot 4.7.2 được 1.027/1.027 và 307/307; 8 ảnh so với concept; chạm thật trên Main với đồng hồ và save giả; tự chụp thêm đủ 9 Ấn, số lớn, cảnh báo lưu lỗi, Cài đặt, vắng quá 8 giờ. **Chưa kiểm:** Android thật, chạm khi danh sách còn trôi theo quán tính. Không mô phỏng nhịp vì công thức và giá không đổi.
