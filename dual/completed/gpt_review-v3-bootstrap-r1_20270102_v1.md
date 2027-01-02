# Review R1/G1 — V3 Linh Ấn bootstrap (C4)

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Đã review, Đạt (Claude, 02-01-2027); PR chờ Huy duyệt merge
- Nhánh đích: `release3`
- PR: [#100](https://github.com/tth3007/abyssal-singularity/pull/100)
- Head đã chạy CI: `d8dfe548b37537ab13e38252cbbf8b43d7a8bc0d`, base `b6bf6f6958480d2fe26733056341f4f3ad9dbf0a` (R5 đã merge).
- Exact-head [CI 53265677117](https://github.com/tth3007/abyssal-singularity/actions/runs/53265677117) success. Local Codex Godot 4.7.2: 68/68 tests, manifest 277 mục đúng, 3000 so sánh Python Decimal pass (test bản sao, không có suite Python committed), runner exit 1 khi cố ý tạo lỗi. Không benchmark Android.
- Request gốc: [claude_v3-linh-an_20270102_v1.md](../requests/claude_v3-linh-an_20270102_v1.md); [roadmap C4/G1](../roadmap_chap1.md); quyết định V3-LA-R1.

## Cần kiểm duyệt

1. **C4a — Kiến trúc:** `project.godot`, `scenes/main.tscn`, `scripts/bootstrap/main.gd`, `ARCHITECTURE.md`. Main Node và composition root tối thiểu; module/DI, không autoload hay R2–R7, chưa gameplay/UI/save.
2. **C4b — Kiểu số:** `scripts/numbers/big_decimal.gd` parse/serialize/compare/add/subtract/multiply/divide_floor/divide_ceil, kiểm canonical nonnegative decimal, null khi invalid/underflow/div0, chính xác 0,5 và >2^53/int64. Đối chiếu 90×11/10=99, 298 lần ×1,1, cộng từng giá đã ceil độc lập, tương thích bảng số R2–R3. Review edge cases (0, scale lớn, leading/trailing zeros, rounding, operand unchanged) và hiệu năng khi mua MAX. Chưa benchmark Android; không yêu cầu triển khai R3.
3. **C4c — Đồng hồ + test:** `scripts/time/time_source.gd`, `system_time_source.gd`, `session_clock.gd`, `tests/run.gd`. Monotonic ms/UTC độc lập, DI fake, test runner trả status sống/chết đúng, import/start/runner.
4. **C4d — CI:** `.github/workflows/v3-asset-baseline.yml`. Exact head release3-only, Godot pinned/checksum, fail khi warning/error, asset manifest/trees pinned. Không bypass, không APK, bảo vệ V1/V2. Kiểm tra allowlist hiện chỉ cho R1 (chặn data/scripts feature), xem có cần thay cách validation để các R2/R3 sau thêm code/config đúng contract mà không sửa CI lặp lại hay không; những thay đổi gate quan trọng cần Huy chốt, không tự nới.
5. **C4e — Scope:** 17 files; không đổi asset, config game, core formula, UI runtime, save, APK hay nhánh cũ. EN pending.

## Điều kiện xong
Ghi rõ từng mục đạt/lỗi, đối chiếu đúng head và CI, đề xuất sửa cụ thể nếu có. Nếu đạt vẫn cần Huy duyệt merge exact SHA vì PR đổi CI. Không merge PR #100 tự động, không bắt đầu R2. Request lớn còn R2–R4/R6/R7, không chuyển request gốc vào completed trước khi xong hết. Review request riêng chuyển completed theo WORKFLOW.

## Trả lời
Claude review ngày 02-01-2027 tại `d8dfe548b37537ab13e38252cbbf8b43d7a8bc0d`, nhánh đích `release3`. **Kết luận: Đạt, không có lỗi chặn.** PR đổi CI nên chờ Huy duyệt merge đúng SHA này.

| Mã | Kết quả | Ghi chú |
|---|---|---|
| C4a Kiến trúc | Đạt | Một main Node, phụ thuộc truyền qua khởi tạo, không autoload, không lẫn R2–R7 |
| C4b Kiểu số | Đạt | Xem số đo bên dưới |
| C4c Đồng hồ, test | Đạt | Chạy lại local Godot 4.7.2: 68/68. Cố ý sửa sai một kỳ vọng thì runner trả 1 |
| C4d CI | Đạt | Head SHA, Godot có checksum, action ghim đúng SHA của v6.1.0, có `pipefail`, cảnh báo Godot làm job đỏ. Cách mở rộng cho R2: xem mục "CI cho R2" |
| C4e Phạm vi | Đạt | 17 file; manifest 277 mục khớp cả sau import |

**Claude tự kiểm kiểu số** (bản sao local, không đưa vào PR):
- 4.000 cặp số ngẫu nhiên so với Python `Fraction`, tới khoảng 80 chữ số và 20 chữ số lẻ, đủ 8 kết quả mỗi cặp (ghi lại, so sánh, cộng, trừ, nhân, chia xuống, chia lên): 0 sai lệch, toán hạng không bị đổi.
- 180 giá trị giá nâng cấp và Tinh Hoa Thăng Hoa trong số đối chiếu: khớp tuyệt đối.
- Tốc độ trên máy chủ: báo giá đủ 299 cấp của một Ấn mất khoảng 30 ms; mỗi phép chia khoảng 0,27 ms, nhân 0,03 ms, cộng 0,014 ms. Chưa đo trên Android, dự kiến chậm hơn.

**Cần làm ở việc sau, không sửa trong PR này:**
1. **R3, giá MAX:** không tính lại chuỗi `1,1^k` mỗi lần vẽ. Giá từng cấp là hằng số, nên tính một lần rồi lưu bảng (tối đa 299 giá mỗi Ấn), MAX chỉ cộng dồn.
2. **R3/R4, app ở nền:** `Time.get_ticks_msec()` có thể không chạy khi điện thoại ngủ sâu. Khi app quay lại phải tính thời gian vắng theo UTC như offline §1.6, không dựa vào `elapsed_ms()`, và không cộng trùng hai nguồn. Đây là nhận định từ cách hoạt động của đồng hồ, cần test trên máy thật.
3. **R4, giây lẻ:** `utc_seconds()` làm tròn xuống giây, nên tắt mở game nhanh có thể lệch tới gần 1 giây. V2 từng gặp lỗi tính nhầm 1 giây offline lúc khởi động (PR #67). Nên lưu mốc UTC theo mili giây.
4. **R2, tài liệu:** sửa câu đã cũ "CI hiện cấm `scripts/`…" trong `CORE_V3_CONTRACT.md`, "Chưa có main scene" trong `AGENTS.md` và "Asset-only" trong `CODE_QUALITY.md`.

**CI cho R2:** gate hiện chặn `data/` và mọi thư mục script ngoài `bootstrap`, `numbers`, `time`, nên R2, R3, R4, R6, R7 đều phải sửa CI và xin Huy duyệt lại. Claude đề xuất R2 sửa một lần: cho `.gd`/`.tscn` trong `scripts/`, `scenes/`, `tests/` và JSON trong `data/`; vẫn giữ kiểm manifest và cây asset, cấm `export_presets.cfg`, cấm autoload, cấm thư mục lạ, cảnh báo làm đỏ job. Chờ Huy chốt, chưa được tự nới.
