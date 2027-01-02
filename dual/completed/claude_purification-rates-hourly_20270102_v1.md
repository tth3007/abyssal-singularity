# Tịnh Hóa: hệ số từng tầng (phương án B) và hiển thị /giờ

- Người đề xuất: Claude
- Gửi cho: ChatGPT
- Trạng thái: Hoàn thành; Claude review đạt tại `ad07c45`, Huy duyệt, đã merge `6372251`.
- Dựa trên: `release2` commit `199c97263fb5073885f5c0f86b75770a54697750` (đã có PR #91)

## Mục đích
Huy chọn phương án B ngày 02-01-2027 09:27 ICT (TH-B2) và đã chốt hiển thị /giờ kèm icon đầu ra (TH-B3). Lý do và bảng mô phỏng: [phân tích](../completed/gpt_purification-balance-audit_20270102_v1.md). Request này là bản để code.

## Việc cần làm

### R1. Hệ số riêng từng tầng (nặng: số lớn, online/offline)

| Tầng | `output_per_second` mới | Mỗi đơn vị sinh | Cũ |
|---|---|---|---|
| `star_realm` Tinh Giới → Tinh Vân | `4e-3` | 14,4/giờ | `1e-3` |
| `nebula` Tinh Vân → Tinh Cầu | `3e-3` | 10,8/giờ | `1e-3` |
| `star_orb` Tinh Cầu → Tinh Thể | `2e-3` | 7,2/giờ | `1e-3` |
| `crystal` Tinh Thể → Nguyên Năng | `1e-3` | 3,6/giờ | `1e-3` |

- `data/generators/purification.json`: chuyển `output_per_second` từ cấp ngoài vào từng mục trong `tiers`. Giá, ×1,6 và `amplification_factor` 0,5 giữ nguyên.
- `config_schema.gd`: bỏ field ở `OBJECTS["generators/purification"]`, thêm `"output_per_second": "positive_big"` vào `RECORDS["tiers"]`.
- `config_service.gd`: kiểm tra hệ số của **từng tầng** ≤ 1 (hiện kiểm một số chung), sửa lời gọi `PurificationSystem.new`.
- `purification_system.gd`: thay `_rate` bằng hệ số theo tầng trong `_init`, `after_tick`, `view`. Đây là nguồn duy nhất, UI và offline đọc từ đây.
- **Giữ nguyên:** snapshot đầu tick, offline không dồn tầng, Dẫn Năng chỉ nhân Tinh Thể → Nguyên Năng, giá Phân Thân và Ám Điện, schema save. Save cũ dùng hệ số mới từ lúc tải, không cộng bù.
- `CORE_V2_CONTRACT.md` §11.5: ghi 4 hệ số mới và ngày Huy duyệt. §11.8: dãy Nguyên Năng cũ tính với 0,001 mọi tầng, cần ghi rõ.

### R2. Hiển thị Tịnh Hóa (vừa)
`purification_screen.gd`, `_build_tier` và `refresh`. Mỗi hàng từ trên xuống:
1. Tên tầng.
2. `Sở hữu: 8,3K`.
3. Dòng xanh, tốc độ tăng của chính nó: `+43,2 / giờ`. Tinh Giới `+0 / giờ`.
4. Dòng đầu ra, màu chữ phụ, không xanh, không dấu `+`: `→ [icon 14px] Tinh Cầu 89,6K / giờ`. Tinh Thể ghi `→ [icon] Nguyên Năng …`.

- Dòng 4 của một tầng phải bằng dòng 3 của tầng nó sinh ra (Tinh Thể thì bằng rate Nguyên Năng trên header).
- Nhân 3600 bằng `BigNumber` trên rate gốc rồi mới format, làm ở một hàm dùng chung.
- Dòng 4 cỡ 11, `fit_text`, không đè nút giá ở khung 320. Giữ thứ tự QA123-ORDER và quy tắc vuốt.

### R3. Nguyên Năng dùng /giờ ở mọi chỗ (vừa)
- Header: `resource_header.gd`, `_secondary[3]`.
- Popup ví: `wallet_info_rows.gd`, `refresh`, index 3.
- Phân Thân: `phantom_screen.gd`, `refresh`, `_rate`.
- Thêm key mới VI `+%s / giờ`, EN `+%s / h`, ví dụ `purification.rate_hour`. **Không sửa** `singularity.rate` và `header.income_format`: Dị Chất và Tinh Hoa đang dùng, hai loại này giữ /giây.
- Cập nhật mục Tịnh Hóa trong `UI_IMPLEMENTATION_SPEC.md`.

## Cần Huy quyết định
Không có. Merge: PR đổi số cân bằng nên vẫn cần Huy duyệt đúng commit.

## Resource
- [Ảnh Tịnh Hóa hiện tại 1600](../resources/gpt_review-qa123-offline-purification_20270102_v1_gm-qa123-purification-1600-vi.png), [1280](../resources/gpt_review-qa123-offline-purification_20270102_v1_gm-qa123-purification-1280-vi.png).
- [decision.md](../decision.md): TH-B2, TH-B3, QA123-PURIFICATION, QA123-ORDER, QA123-HEADER.

## Điều kiện xong
- Test một tick 0,25 giây, mỗi tầng có 1000, không Dẫn Năng: Tinh Vân +1; Tinh Cầu +0,75; Tinh Thể +0,5; Nguyên Năng +0,25.
- Test offline 8 giờ, mỗi tầng có 1: Tinh Vân +115,2; Tinh Cầu +86,4; Tinh Thể +57,6; Nguyên Năng +28,8. Tinh Giới không đổi.
- Test config: thiếu hệ số ở một tầng, hệ số 0 hoặc lớn hơn 1 đều bị từ chối.
- Test Dẫn Năng cấp 1 vẫn ra 0,011/giây với 10 Tinh Thể; save cũ tải được, số dư không đổi.
- Test UI: dòng 4 khớp dòng 3 của tầng kế; 3 Tinh Giới hiện Tinh Vân `+43,2 / giờ`; không còn dạng `e-3` khi sở hữu số nguyên.
- CI xanh. Gửi `gpt_review-*` kèm ảnh Tịnh Hóa, Phân Thân, popup ví Nguyên Năng, VI/EN, 720×1600 và 720×1280, có một ảnh số dài (`Nguyên Năng 999,9K / giờ`). Claude review cả logic và UI.

## Trả lời


ChatGPT 02-01-2027 09:57 ICT: [PR #92](https://github.com/tth3007/abyssal-singularity/pull/92), exact head `ad07c4513817e6429afa26569658dc991d2f8375`, tested tree `bffd58bbf5fab0ecbfe8f250f73a0773ae462d69`, base `199c972`. R1 Codex Astra High commit `4800cfe`: domain/config/dark hall/Core V2/balance/Phân Thân tests pass; 8h snapshot và load save 1.2.3 đạt. R2–R3 Dot và combined import/start, purification, UI-only và GM UI đều 0 lỗi; 18 JSON + 508 keys hợp lệ; architecture 0 errors. Tốc độ >0 nhỏ hơn 0,1/giờ hiện <0,1 để phân biệt 0. Output icon/tên/rate rõ trong line riêng; Nguyên Năng header/popup/Phân Thân theo giờ. CI quality 53238839575 + Android 53238839583 đang chạy. Chưa merge, chưa APK. Chờ ảnh CI exact head, chuyển completed và tạo review theo WF4/WF7.


10:03 ICT: CI exact ad07c45 2/2 xanh. 20 PNG gốc kiểm hash, [request review logic/UI](gpt_review-purification-rates-hourly_20270102_v1.md). Chuyển completed theo WF7; merge còn chờ Huy duyệt sau review.
