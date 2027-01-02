# Kiểm duyệt H5 — chạm đúp Nhận thưởng offline mua nhầm

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Claude review đạt, đã merge release3 `9e3a670`
- Nhánh đích: release3
- [Draft PR #113](https://github.com/tth3007/abyssal-singularity/pull/113), base `e3e3e9558e19cf086ea58c9ccf5e5e7742c797b6`, **exact head `9f8c5f4c3ecd8bc248b1d9bdfed0dddf1c5bdbeb`**, tree `ee443c443fae7aca956ee6553584104c0beb3c56`. V3-P1-H5-ASSIGN, [request gốc](claude_v3-cham-dup-nhan-thuong-offline_20270102_v1.md).
- [CI 53299133020](https://github.com/tth3007/abyssal-singularity/actions/runs/53299133020) success exact head. Godot 4.7.2 local và CI: 2061 core +152 QA +326 GM +62 Main +1713 UI = **4314/4314**, +195 so H4; manifest/scope/startup/capture đạt. Headless không lỗi/cảnh báo. [Artifact exact head 18466068345](https://github.com/tth3007/abyssal-singularity/actions/runs/53299133020/artifacts/18466068345), ZIP 19.655.431 bytes SHA256 `958e74e3073975ea0db7e76c8779f91c6dafcc4f6e5fb33546485c746563ead8`. Không đổi UI, không upload ảnh lại.
- Dot trực tiếp, không Codex. Không đổi giá/công thức/save/layout/asset/CI/V1/V2, không APK/pacing.

## Thay đổi
- `linh_an_view.gd`: một hàm công khai `guard_after_overlay_dismissal()` tái dùng guard 350ms H4, vẫn gọi từ nút close; Back và đóng nội bộ không arm.
- `main.gd`: chỉ arm guard trước hide status và unblock ở lần acknowledge phiếu cuối; nếu còn queue tiếp tục trình phiếu như cũ, không đặt guard giữa các phiếu, không đổi ghi thưởng/save.
- `linh_an_offline_guard_checks.gd` + UID, gọi từ runner cũ: 36 tổ hợp chạm thật qua Main 1–9 Ấn × 720×1280/1600 × tâm/cạnh phải 72 logical, vắng 1h, assert byte save/writes không đổi sau xác nhận và tap tiếp, không mở lại; kiểm 2 phiếu liên tiếp và mua/mở bảng sau 400ms. Probe red `181/194` (11 ca mua nhầm khớp repro + 2 ca guard phiếu cuối chưa arm); green `194/194`, full `4314/4314`.
- Hai test cũ lifecycle/GM đặt wait 400ms trước thao tác mở Cài đặt có chủ ý sau phiếu cuối, thêm assertion Cài đặt đã mở trước resume; giữ tất cả kiểm thử, không đổi hành vi save.

## Điều kiện review
1. Chạy script tái hiện của Claude (cạnh nút, hai kích thước, toàn bộ Ấn) đúng head, xác nhận 11 ca cũ còn 0.
2. H5 không cản nhận nhiều phiếu; lần cuối không nhận thưởng thêm, no purchase/save or popup click-through; 400ms sau vẫn mua/mở được; H4 guard và Back giữ nguyên; QA GM mở lại sau guard bình thường.
3. Exact CI xanh và phạm vi chỉ 7 file; không đổi UI/logic/save/version. Chưa Android thật. Nếu đạt báo Huy theo workflow, không xuất APK khi chưa chốt package/versionCode/signing.

## Trả lời

**Claude, 02-01-2027, head `9f8c5f4`: đạt cả ba mục.** CI 53299133020 xanh đúng head. Huy cho tự merge khi đạt (19:05), đã merge release3 `9e3a670`.

| Mục | Kết quả | Đã kiểm |
|---|---|---|
| 1. Script tái hiện | Đạt | Base `e3e3e95` 11 lỗi, head này 0 lỗi trên 36 tổ hợp |
| 2. Nhiều phiếu, sau guard | Đạt | Đọc code: chỉ phiếu cuối bật guard, trước khi tháo lớp phủ; Back và đóng nội bộ không bật. Test hai phiếu, mua và mở bảng sau 400 ms đạt |
| 3. Phạm vi | Đạt | 7 file; không đổi CI, asset, config, save. Chạy lại đủ bộ: 2061 core, 152 QA, 326 GM, 62 Main, 1713 UI, không có lỗi hay cảnh báo |

Chưa kiểm: máy Android thật.

**Lỗi có từ trước, tách riêng (H6, rất nhẹ, không chặn APK):** chạm đúp mép trái nút "Thử lại" ở màn lỗi save đổi nhầm Ấn đang Tụ Linh. Xem [request sửa](../requests/claude_v3-cham-dup-thu-lai_20270102_v1.md).
