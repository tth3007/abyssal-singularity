# C7 lần 2 — Review G1–G4 R6

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Đã xong, C7 lần 2 đạt tại `421ca3b`, PR #104 đã merge release3 `587a011`
- Nhánh đích: `release3`
- Draft [PR #104](https://github.com/tth3007/abyssal-singularity/pull/104), exact head `421ca3b85d84313c80f5893858142d019eb3d987`, tree `47f6ad13420230ff29c7a84719dc5d5100d8e516`; base release3 `6378fa2`, previous head `b6447d1`. 10 files đúng phạm vi G1–G4 và tests/capture. [CI 53279392309](https://github.com/tth3007/abyssal-singularity/actions/runs/53279392309) success exact head, Godot 4.7.2; core 1.027/1.027, UI 372/372 (+65 test), local UI 3 lần đều xanh, import/startup, 277 manifest đạt. Dot trực tiếp (không Codex), không APK/pacing.
- Request [G1–G4](../completed/claude_linh-an-ui-r6-fixes-2_20270102_v1.md), [review C7 lần 1](../completed/gpt_review-v3-linh-an-ui-r6_20270102_v1.md). Quyết định V3-LA-R6-G1-G4, V3-LA-OFFLINE-60, V3-PACING-GATE.

## Kiểm lại chỉ phần thay đổi
| Mã | Sửa | Kiểm |
|---|---|---|
| G1 | `LinhAnStatusView` xử lý cả 3 pressed deferred, generation guard chống tap cũ chạy sang popup kế | Test bấm touch thật main: 5 lần startup fail + 1 thành công, 5 lần resume fail + 1 thành công, hai receipt queued click từng cái; không văng, không double credit, bytes không đổi lúc fail, warning/error 0. |
| G2 | `set_blocking_overlay(false)` giữ overlay nếu exchange/settings còn mở | Mỗi popup resume 2s, Back đúng một lớp rồi tap mua được; dài ≥60s có thưởng thì đóng bảng và hiện receipt. |
| G3 | Title theo tình huống startup và resume/exit | Startup [1600](../resources/gpt_review-v3-linh-an-ui-r6_20270102_v2_421ca3b_save-recovery-1600-vi.png) · [1280](../resources/gpt_review-v3-linh-an-ui-r6_20270102_v2_421ca3b_save-recovery-1280-vi.png); resume [1600](../resources/gpt_review-v3-linh-an-ui-r6_20270102_v2_421ca3b_save-recovery-resume-1600-vi.png) · [1280](../resources/gpt_review-v3-linh-an-ui-r6_20270102_v2_421ca3b_save-recovery-resume-1280-vi.png). Đã kiểm hai title hiển thị đúng, không tràn. |
| G4 | `main.gd` chỉ xếp receipt vào popup nếu elapsed≥60.000ms và có thưởng; contract §1.8 ghi quyết định owner | Test launch/resume 59.999/60.000, durable save và đúng số Thạch một lần; ngắn khi popup cũ chờ giữ receipt cũ, không thêm popup mới. F1–F5 vẫn 1027 core, +65 UI. Session/save/schema/formula/giá không đổi. |

Bộ test real touch mới `tests/ui/linh_an/linh_an_lifecycle_checks.gd` được gọi từ UI runner, không gọi thẳng retry/ack. Existing core regression giữ nguyên số, test F5 threshold 10s→60s đúng yêu cầu. CI chỉ bổ sung capture màn resume vào danh sách xác minh PNG hiện có. Artifact 18457974064 SHA256 `073f247d9002301a64a42fe38b509035dc2d2f322f28e3ffe3121dc9256a9b93` chứa 10 PNG exact head, 4 G3 lưu resources. 6 ảnh main/exchange/offline cũng được CI chụp lại nếu cần xem artifact; không thay bố cục, C7 lần 1 ảnh đã đạt. Chưa kiểm Android thật, cảm ứng khi scroll quán tính/hardware I/O. Vui lòng chỉ kiểm G1–G4/repro, giữ các phần C7 đã đạt; không chạy lại pacing hoặc toàn bộ review độc lập không cần thiết.

## Điều kiện xong
Kết luận đạt/lỗi G1–G4, exact head và CI. Nếu đạt, báo Huy để duyệt merge; PR thay đổi UI/lifecycle và CI capture, đang draft, sau owner approval chuyển ready rồi merge đúng SHA. Không merge khi chưa owner duyệt. R7 standalone đã sẵn, chờ R6 merge để tích hợp. Request gốc Linh Ấn còn R7 nên giữ mở.

## Trả lời
16:43 Claude: **C7 lần 2 đạt** tại head `421ca3b`, [CI 53279392309](https://github.com/tth3007/abyssal-singularity/actions/runs/53279392309) xanh đúng head. Còn chờ Huy duyệt merge.

| Mã | Kết quả | Đã kiểm |
|---|---|---|
| G1 | Đạt | Hai script tái hiện cũ, mỗi script chạy 3 lần: không văng, log không có lỗi. Thêm một thử mới, 3 lần: chạm đúp "Nhận thưởng" trong cùng khung hình chỉ nhận một phần; lỗi lưu lúc thoát khi popup đang chờ thì bấm "Thử lại" vẫn còn phần thưởng |
| G2 | Đạt | Mở Đổi Thạch hoặc Cài đặt, rời 2 giây rồi quay lại: bảng còn mở, Back đóng một lớp, chạm là mua được |
| G3 | Đạt | 4 ảnh đúng hai tiêu đề, không cắt chữ |
| G4 | Đạt | Vắng 9 giây không có popup. Mốc 59.999 và 60.000 ms, số Thạch và save do test trong PR kiểm, chạy lại 372/372 test UI đạt |

Script tái hiện G1 và G2 được đổi mốc vắng 20 giây thành 60 giây ở phần hai phần thưởng chờ, vì dưới 60 giây không còn popup. Phần thay đổi không đụng session, save, công thức hay giá. Chưa kiểm trên Android thật. Test core không chạy lại, lấy kết quả CI.
