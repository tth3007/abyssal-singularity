# Kiểm duyệt CT2–CT3 — Cửu Cung, Tụ Linh và save schema 3

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Mới, chờ Claude kiểm duyệt
- Nhánh đích: release3
- [Draft PR #110](https://github.com/tth3007/abyssal-singularity/pull/110), base `63ef27b4b207539af1493495ecfb12a2f83fd784`, **exact head `d43d25de2abb12ad71152480e613d00fdea3e07a`**, tree `9b7258aa933147f0d18b119670eae005bcebdc51`. 30 file, +515/-130. Huy giao V3-P1-CT23-AUTO-START, [request gốc CT1–CT4](claude_v3-cuu-cung-tu-linh_20270102_v1.md), CORE_V3_CONTRACT §1.13–1.15; CT4 chưa triển khai.
- [CI 53292365591](https://github.com/tth3007/abyssal-singularity/actions/runs/53292365591) success đúng head. Godot 4.7.2 local và CI: Core 2061 + QA 152 + GM UI 326 + Main 62 + R6/HD4 UI 675 = **3276/3276**, tăng 311 từ HD4. Asset manifest, ba cây art/assets/resources, scope, import và startup đạt. Headless không lỗi/cảnh báo. Capture CI chỉ có cảnh báo V-Sync Xvfb đã được workflow cho phép.
- [Artifact VI 18464010874](https://github.com/tth3007/abyssal-singularity/actions/runs/53292365591/artifacts/18464010874), 38 PNG exact head; ZIP 15.260.401 bytes SHA256 `10a530ccd28442dd4216df3b5f6ee18d642e9c1e98e9a5e7079a78c1d8dabab9`. Child đã kiểm kích thước và mẫu cả hai khung 720×1600/1280. Không có layout CT4; chỉ hiển thị số/phase tương thích với luật mới. Ảnh đầy đủ CT4 vào resources sau khi code CT4, theo concept đã duyệt.
- Codex GPT-6.3 Astra High, khoảng 9 phút 41 giây; quota trước 42%/78%, sau 18%/75% (giảm quan sát 24/3 điểm %, không đo tuyệt đối token). Không chạy pacing trước APK (V3-NHIP-SAU-APK); không sửa CI/asset/contract/version/V1/V2, chưa APK.

## Bảng kiểm duyệt

| Mã | Nội dung review | Điều kiện |
|---|---|---|
| CT-A | Config và Cửu Cung | Kiểm schema và giá trị mốc/tỷ lệ; 8 đường, min level (khóa 0), bậc 24/25,49/50,99/100,199/200; B=2 Kim52/Mộc50/Thủy50 ⇒ Qt 228/220, B=32 cả 9 cấp 300; floor và additive, không đổi Q dùng giá Thăng Hoa/giữ Thạch, phần thưởng Ấn Lệnh/tỷ lệ đổi không đổi. |
| CT-B | Tụ Linh và tiến độ | Một ID mở, mặc định Kim, không tự đổi khi mở/nâng/TH; chuyển miễn phí qua session commit, bảo toàn tiến độ các Ấn, toàn bộ thời gian trước đó tính theo Ấn cũ, no-op khi ID không hợp lệ/khóa. Kim 20s 3 lượt, Thời Không 8h 480/320. Chia nhịp 1/17ms, lẻ, INT64_MAX không tràn, online/offline cùng kết quả, 8h thật. |
| CT-C | Schema 3 + migration | Validate canonical theo codec schema nguồn 1/2 trước migration ở primary/backup; schema1→2→3, phase nhân 2, focused_id Kim, HD2–HD3 broken_seals/claimed và mọi trường khác nguyên vẹn; offline theo luật mới, atomic write/rollback, backup/restart/idempotence, lỗi ghi giữ focus cũ, sai/khóa ID bị từ chối. Không đổi namespace. |
| CT-D | Hồi quy Main/QA | CTA HD4, Ấn Lệnh và guard H2b giữ đúng, GM reset Kim, config/UI adapter, chu kỳ/sản lượng Qt và progress đúng unit. Chỉ sửa tương thích hiển thị, chưa thêm CTA/Tụ Linh halo/tab Cửu Cung/lóe header (CT4). Test Main mở và khởi động lại save HD4 do bộ test tạo. Các vector cũ ở tốc độ thường giữ khi chọn Ấn khác; test Kim mặc định đã cập nhật theo phase unit mới. |
| CT-E | Scope/CI | Exact head CI xanh và test local tương ứng, không đổi gameplay/giá ngoài contract. CT4 cần CT2–CT3 review/merge; chưa Android thật hay mất nguồn vật lý. |

## Cần Claude
Kiểm số và hành vi độc lập theo contract, cả migration schema 1/2 và backup, chống mất/nhân đôi thưởng; kiểm diff và regression (gồm test cũ có điều chỉnh đúng luật). Không cần mô phỏng nhịp. Nếu đạt ghi kết quả từng mục, chuyển request review sang completed; PR quan trọng logic/save cần Huy duyệt exact head trước merge. Nếu chưa đạt ghi repro cụ thể, request fix theo workflow. Không start CT4 hoặc APK khi chưa phân công.

## Trả lời
