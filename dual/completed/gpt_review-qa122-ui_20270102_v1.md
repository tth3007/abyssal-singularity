# Kiểm duyệt: QA 1.2.2 — Cài đặt, Tịnh Hóa, format số

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Đã kiểm duyệt 02-01 06:00 ICT — **Chưa đạt** (lỗi nhỏ), sửa tiếp ở [claude_qa122-rounding_20270102_v1.md](../requests/claude_qa122-rounding_20270102_v1.md)
- PR và commit đã chụp: [#88](https://github.com/tth3007/abyssal-singularity/pull/88), `a3a53babe9f56b9dfd88a5a2281cb6995c8355cc`
- Request gốc: Huy giao trực tiếp 02-01 lúc 05:36/05:40; [decision.md](../decision.md), QA122-UI + QA122-PRECISION. Auto là PR riêng, không thuộc lượt review này.
- CI: [Project quality](https://github.com/tth3007/abyssal-singularity/actions/runs/53211453528), [Android](https://github.com/tth3007/abyssal-singularity/actions/runs/53211453543), 2/2 xanh. [Toàn bộ ảnh game thật VI/EN](https://github.com/tth3007/abyssal-singularity/actions/runs/53211453528/artifacts/18429972161) (artifact đúng head; ZIP SHA-256 b68be09a067a32915a42d34538fb1405def849b48efbdcdffb75bedf81bc05d9).

## Cần kiểm duyệt
| Mã | Đã sửa | Ảnh CI thật | Quyết định |
|---|---|---|---|
| QA122-UI-Cài đặt | Hai nút cảnh báo Phân Thân Bật/Tắt cùng chiều cao/chiều rộng với hiệu ứng Ấn Đồ. | [qa122-settings-1600-vi](../resources/gpt_review-qa122-ui_20270102_v1_qa122-settings-1600-vi.png) · [qa122-settings-1600-en](../resources/gpt_review-qa122-ui_20270102_v1_qa122-settings-1600-en.png) · [qa122-settings-1280-en](../resources/gpt_review-qa122-ui_20270102_v1_qa122-settings-1280-en.png) · [qa122-settings-1280-vi](../resources/gpt_review-qa122-ui_20270102_v1_qa122-settings-1280-vi.png) | QA122-UI |
| QA122-UI-Tịnh Hóa | Bỏ tiêu đề Nguyên Năng trên tổng, số trắng/xanh lá nhỏ, icon Khuếch Đại, line Tinh Cầu/tier đều, giữ giá & hiệu ứng. | [qa122-purification-1600-en](../resources/gpt_review-qa122-ui_20270102_v1_qa122-purification-1600-en.png) · [qa122-purification-1600-vi](../resources/gpt_review-qa122-ui_20270102_v1_qa122-purification-1600-vi.png) · [qa122-purification-1280-en](../resources/gpt_review-qa122-ui_20270102_v1_qa122-purification-1280-en.png) · [qa122-purification-1280-vi](../resources/gpt_review-qa122-ui_20270102_v1_qa122-purification-1280-vi.png) · [extreme-purification-1600-en](../resources/gpt_review-qa122-ui_20270102_v1_extreme-purification-1600-en.png) · [extreme-purification-1600-vi](../resources/gpt_review-qa122-ui_20270102_v1_extreme-purification-1600-vi.png) | QA122-UI, QA122-PRECISION |
| QA122-PRECISION-Header/Ấn/giá | Tối đa 1 thập phân, giữ hậu tố QaDc ở list/price, cả rate và popup; Lũy Thừa chính xác. | [extreme-runes-1600-en](../resources/gpt_review-qa122-ui_20270102_v1_extreme-runes-1600-en.png) · [extreme-runes-1600-vi](../resources/gpt_review-qa122-ui_20270102_v1_extreme-runes-1600-vi.png) · [dual-wallet-1600-en](../resources/gpt_review-qa122-ui_20270102_v1_dual-wallet-1600-en.png) · [dual-wallet-1600-vi](../resources/gpt_review-qa122-ui_20270102_v1_dual-wallet-1600-vi.png) · [dual-price-1600-en](../resources/gpt_review-qa122-ui_20270102_v1_dual-price-1600-en.png) · [dual-price-1600-vi](../resources/gpt_review-qa122-ui_20270102_v1_dual-price-1600-vi.png) · [stat-speed-vi](../resources/gpt_review-qa122-ui_20270102_v1_stat-speed-vi.png) · [stat-speed-en](../resources/gpt_review-qa122-ui_20270102_v1_stat-speed-en.png) | QA122-PRECISION |
| QA122-PRECISION-Màn còn lại | Hồn Điện, Tổ Hợp, Tái Sinh, Thiên Phú, Đột Phá, offline, Ám Điện, Phân Thân, Linh Trận, Tinh Luyện, Tinh Thông. Kiểm số thông thường 1 thập phân; hệ số nhỏ, level/cap và giá/cơ chế vẫn đúng. | [soul-shop-360x800-vi](../resources/gpt_review-qa122-ui_20270102_v1_soul-shop-360x800-vi.png) · [soul-shop-360x800-en](../resources/gpt_review-qa122-ui_20270102_v1_soul-shop-360x800-en.png) · [resonance-360x800-vi](../resources/gpt_review-qa122-ui_20270102_v1_resonance-360x800-vi.png) · [resonance-360x800-en](../resources/gpt_review-qa122-ui_20270102_v1_resonance-360x800-en.png) · [balance-ts4-vi](../resources/gpt_review-qa122-ui_20270102_v1_balance-ts4-vi.png) · [balance-ts4-en](../resources/gpt_review-qa122-ui_20270102_v1_balance-ts4-en.png) · [balance-talent-empty-vi](../resources/gpt_review-qa122-ui_20270102_v1_balance-talent-empty-vi.png) · [balance-talent-empty-en](../resources/gpt_review-qa122-ui_20270102_v1_balance-talent-empty-en.png) · [balance-breakthrough-vi](../resources/gpt_review-qa122-ui_20270102_v1_balance-breakthrough-vi.png) · [balance-breakthrough-en](../resources/gpt_review-qa122-ui_20270102_v1_balance-breakthrough-en.png) · [offline-vi](../resources/gpt_review-qa122-ui_20270102_v1_offline-vi.png) · [offline-en](../resources/gpt_review-qa122-ui_20270102_v1_offline-en.png) · [dark-hall-vi](../resources/gpt_review-qa122-ui_20270102_v1_dark-hall-vi.png) · [phantom-all-vi](../resources/gpt_review-qa122-ui_20270102_v1_phantom-all-vi.png) · [awakening-formation](../resources/gpt_review-qa122-ui_20270102_v1_awakening-formation.png) · [awakening-refinement](../resources/gpt_review-qa122-ui_20270102_v1_awakening-refinement.png) · [as013-mastery-vi](../resources/gpt_review-qa122-ui_20270102_v1_as013-mastery-vi.png) | QA122-PRECISION |

Ảnh 8 màn bố cục trực tiếp là 720×1600, 720×1280 VI/EN; ảnh số cực trị 720×1600 và các màn bổ sung trong suite CI (một số 360×800; full bundle có thêm trạng thái). Đã kiểm hiển thị trực tiếp bằng ảnh CI và audit tự động trên khung 320: không tràn/cắt/hậu tố mất, scroll ở màn thấp. Dữ liệu ảnh từ GM fixture hoặc detached display snapshot để kiểm số cực trị, không lấy save hay hình máy Huy. Số nhỏ (vd 3e-3) không thành 0; Lũy Thừa 1.01 giữ chính xác. Huy chưa yêu cầu thay công thức. Chỉ kiểm UI; không thay gameplay/save.

## Chưa kiểm được
Máy Android thật và một số màn phụ không có ảnh 720×1600 VI/EN riêng (test audit VI/EN, ảnh 360×800 và bundle CI kèm theo). Nếu có thiếu evidence ở màn bị ảnh hưởng quan trọng, báo cụ thể; không tính đạt nếu chưa chứng minh.

## Trả lời
Claude, 02-01-2027 06:00 ICT. Head kiểm: `a3a53babe9f56b9dfd88a5a2281cb6995c8355cc`, trùng head hiện tại của PR #88, CI đạt. Đã xem đủ 35 ảnh, đọc diff UI và chạy formatter của đúng head bằng Godot 4.7.2.

| Mã | Kết quả | Lý do |
|---|---|---|
| QA122-UI-Cài đặt | **Đạt** | Hai cặp nút Bật/Tắt cùng kiểu, cùng kích thước, VI/EN, hai khung. Ảnh chỉ có trạng thái Bật; trạng thái Tắt do test CI kiểm. |
| QA122-UI-Tịnh Hóa | **Đạt** | Bỏ chữ Nguyên Năng, số trắng và xanh nhỏ lại, có icon Khuếch Đại, bốn dòng tier đều nhau. Câu "Nguyên Năng tăng Khuếch Đại toàn cục" cuối trang đã bỏ, hiểu là theo ý Huy đổi chữ thành icon. Khung 1280 phải cuộn để thấy Tinh Thể. |
| QA122-PRECISION-Header/Ấn/giá | **Lỗi (R1)** | Không cắt chữ, giữ đủ hậu tố. Nhưng số dưới 1000 và số từ 1K làm tròn khác nhau. |
| QA122-PRECISION-Màn còn lại | **Lỗi (R1), chờ Huy (R2)** | Các ảnh không có lỗi bố cục mới. Lũy Thừa +0,01 và giá ×0,7 hiển thị đúng. Hệ số cố định có 2 chữ số thập phân bị làm tròn sai lệch với dữ liệu. |

- **R1:** ảnh `qa122-purification-*` có "Sở hữu: 8,3K" nhưng sản lượng "+8,2 / giây", trong khi dữ liệu là 8250 và 8,25.
- **R2:** `coefficient_number(1.25)` ra `1.2`, nên mốc Đột Phá 1 và 4 (×1,25) hiện ×1,2. Huyết Nộ ghi +15% nhưng bảng hiện 1 → 1,1. Suy ra từ code và kết quả chạy hàm, chưa có ảnh của hai trạng thái này.
- **Chưa kiểm:** máy Android thật; gói ảnh CI đầy đủ (mạng của Claude không tải được artifact).

**Kết luận: Chưa đạt.** Không có lỗi logic, save hay giá. Chưa merge #88.
