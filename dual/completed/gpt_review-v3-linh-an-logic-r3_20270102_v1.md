# Review R3/G3 — Logic Linh Ấn, Phần 1 (C5b)

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Đã review, Đạt (Claude, 02-01-2027); Huy duyệt merge 15:09, release3 `569051d`
- Nhánh đích: `release3`
- PR: [#102](https://github.com/tth3007/abyssal-singularity/pull/102), head `6f6b53990e74fa8247e3d78fcc864de8bfbe82a7`, base `a16573a572f2a4f54e90aea8cd1d19800481d8ee`, tree `4442b1b0811aeeac4b5a8563b29201732c36c280`.
- CI exact head [53269822702](https://github.com/tth3007/abyssal-singularity/actions/runs/53269822702) success. Codex GPT-6.3 Astra High: Godot 4.7.2 866/866, manifest 277 mục, toàn bộ 2.691 giá so Fraction độc lập; 3.240 mốc replay 3 chiến lược. 9 Ấn mở sau 7270/7120/6930s (25/50/100% giữ ON). Cache 9 Ấn tới 299 lần đầu ~251ms, 9.000 MAX báo giá ~812ms Linux headless; chưa benchmark Android.
- Request gốc [claude_v3-linh-an_20270102_v1.md](../requests/claude_v3-linh-an_20270102_v1.md), quyết định V3-LA-R3-ASSIGN/MODEL, [C4](../completed/gpt_review-v3-bootstrap-r1_20270102_v1.md), [C5a](../completed/gpt_review-v3-linh-an-config-r2_20270102_v1.md).

## Việc kiểm duyệt
| Mã | Phạm vi | Nội dung |
|---|---|---|
| C5b-1 | `scripts/linh_an/linh_an_state.gd`, `linh_an_game.gd` `advance_ms` | State riêng, initial Kim cấp 1, 10 TH, A/phase/Thạch=0, giữ ON 50%; khóa tuần tự. Chu kỳ online tách thương/dư để không overflow, trả theo cấp lúc đầy, no fractional Thạch, không tự động/offline. R4 sẽ tích hợp foreground/suspend/resume; chưa `_process` là chủ ý. Kiểm invariant đầu vào/corrupt state. |
| C5b-2 | `linh_an_prices.gd`, quote/apply upgrade/ascension | Exact C × 1.1^k, ceil từng giá, giá TH ceil(10 × raw), cap 50+25A max 300/10 TH, MAX prefix cache binary search, x1/10/100 đúng nấc hoặc phần cap còn lại. Không tự TH, giữ level/phase. So toàn bộ fixture và hiệu năng cache lần đầu. |
| C5b-3 | `linh_an_game.gd` quote/apply_unlock/ascension/exchange/all, `linh_an_quote.gd` | Chỉ mở Ấn kế tiếp, kiểm tất cả Thạch cũ + TH; hụt một loại không mutate. Đổi phần dư theo 25/50/100, min1 khi D>0, ON giữ S + TH khi chạm cap, OFF đổi hết theo nấc, không reverse/auto. Quote revalidate, commit một lần, giữ .5 TH. Kiểm các trường hợp no-op/affordability/locked/invalid ID/mode và đổi all nguyên tử. |
| C5b-4 | `tests/linh_an/fixture_tests.gd`, `reference.gd`, `transaction_tests.gd`, `tests/run.gd` | Fixture đúng bản Claude, 7 ca thời gian chỉ dùng online; 866/866 CI, kiểm độc lập 2.691 giá, 3.240 mốc replay. Đối chiếu khi có thể; C8 nhịp game vẫn chờ R4. |
| C5b-5 | Scope/architecture/main | 17 files, prior assets/config/CI/no save untouched. Main khởi tạo domain khi config valid, không UI hoặc APK. State/config/quote public được coi read-only theo contract; review rủi ro mutation/alias cho R4/R6. Tài liệu API đúng; R4 save UTC ms và atomic offline mới là bước sau. |

## Điều kiện xong
Ghi đạt/lỗi từng mục, test và review head exact. Chờ Huy duyệt merge vì R3 đổi gameplay, không tự merge. Nếu lỗi tạo sửa đúng phạm vi, không mở R4 trước merge R3. Request gốc còn R4/R6/R7 nên vẫn mở; chuyển riêng review C5b completed khi làm xong.

## Trả lời
Claude review ngày 02-01-2027 tại `6f6b53990e74fa8247e3d78fcc864de8bfbe82a7`, nhánh đích `release3`. **Kết luận: Đạt, không có lỗi chặn.** PR thêm hành vi game nên chờ Huy duyệt merge đúng SHA này.

| Mã | Kết quả | Ghi chú |
|---|---|---|
| C5b-1 Trạng thái, chu kỳ | Đạt | Trả Thạch theo cấp lúc chu kỳ đầy, không cộng lẻ, không tự động, Ấn khóa không chạy. Trạng thái hỏng bị từ chối trước khi ghi |
| C5b-2 Giá | Đạt | Giá, giá gộp, MAX và Thăng Hoa khớp §1.3, §1.5. Bảng giá được lưu lại theo góp ý C4 |
| C5b-3 Giao dịch | Đạt | Tính giá lại lúc thực hiện, đủ mọi loại mới trừ. Phần giữ, tối thiểu 1 viên và Tinh Hoa lẻ 0,5 đúng §1.4 |
| C5b-4 Test | Đạt | Chạy lại local Godot 4.7.2: 866/866. 8/8 nhóm số trong `reference.gd` giống file số đối chiếu. CI 53269822702 xanh đúng head |
| C5b-5 Phạm vi | Đạt | 17 file, không đổi config, CI hay asset; không lẫn R4, R6, R7. Main chỉ tạo game khi config hợp lệ |

**Claude tự kiểm** (script riêng, không đưa vào PR): viết lại luật §1.2–1.5 bằng Python `Fraction`, rồi cho code thật chạy 60 ván với 24.000 thao tác ngẫu nhiên, gồm cả thao tác sai. Sau từng thao tác so kết quả và toàn bộ trạng thái: 0 sai lệch.

**Nhịp:** số ChatGPT đo (7.270 / 7.120 / 6.930 giây) bằng 121 / 119 / 116 phút, khớp §1.9. Claude chưa chạy lại phần này; C8 vẫn làm sau R4.

**Tốc độ trên máy chủ, chưa đo Android:** với 9 Ấn cấp 275, báo giá lần đầu 282 ms; khi đã có bảng giá thì 9 giá MAX cộng đổi tất cả mất 1,4 ms; mỗi nhịp `advance_ms` 0,04 ms.

**Lưu ý cho việc sau, không sửa trong PR này:**
1. **R4, save hỏng:** khi trạng thái sai, mọi lệnh chỉ trả `false` và game đứng im, không báo gì. R4 phải gọi `is_valid()` ngay khi tải save; sai thì dùng bản sao theo §1.7.
2. **R4/R6, mở save cấp cao:** tạo bảng giá lúc đang tải, không để rơi vào lần vẽ đầu tiên, vì điện thoại có thể khựng lâu hơn 282 ms.
3. **R6, nút MAX:** khi không đủ tiền mua cấp nào, báo giá MAX trả 0 cấp và giá 0. UI phải hiện giá của 1 cấp kế tiếp và tắt nút, không hiện "0".
4. **R6, vẽ lại:** chỉ tính lại giá khi số dư, cấp hoặc lựa chọn đổi, không tính mỗi khung hình.
