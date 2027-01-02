# Review R1/G1 — V3 Linh Ấn bootstrap (C4)

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Đang làm (Claude review, không có nhánh code)
- Nhánh đích: `release3`
- PR: [#100](https://github.com/tth3007/abyssal-singularity/pull/100)
- Head đã chạy CI: `d8dfe548b37537ab13e38252cbbf8b43d7a8bc0d`, base `b6bf6f6958480d2fe26733056341f4f3ad9dbf0a` (R5 đã merge).
- Exact-head [CI 53265677117](https://github.com/tth3007/abyssal-singularity/actions/runs/53265677117) success. Local Codex Godot 4.7.2: 68/68 tests, manifest 277 mục đúng, 3000 so sánh Python Decimal pass (test bản sao, không có suite Python committed), runner exit 1 khi cố ý tạo lỗi. Không benchmark Android.
- Request gốc: [claude_v3-linh-an_20270102_v1.md](claude_v3-linh-an_20270102_v1.md); [roadmap C4/G1](../roadmap_chap1.md); quyết định V3-LA-R1.

## Cần kiểm duyệt

1. **C4a — Kiến trúc:** `project.godot`, `scenes/main.tscn`, `scripts/bootstrap/main.gd`, `ARCHITECTURE.md`. Main Node và composition root tối thiểu; module/DI, không autoload hay R2–R7, chưa gameplay/UI/save.
2. **C4b — Kiểu số:** `scripts/numbers/big_decimal.gd` parse/serialize/compare/add/subtract/multiply/divide_floor/divide_ceil, kiểm canonical nonnegative decimal, null khi invalid/underflow/div0, chính xác 0,5 và >2^53/int64. Đối chiếu 90×11/10=99, 298 lần ×1,1, cộng từng giá đã ceil độc lập, tương thích bảng số R2–R3. Review edge cases (0, scale lớn, leading/trailing zeros, rounding, operand unchanged) và hiệu năng khi mua MAX. Chưa benchmark Android; không yêu cầu triển khai R3.
3. **C4c — Đồng hồ + test:** `scripts/time/time_source.gd`, `system_time_source.gd`, `session_clock.gd`, `tests/run.gd`. Monotonic ms/UTC độc lập, DI fake, test runner trả status sống/chết đúng, import/start/runner.
4. **C4d — CI:** `.github/workflows/v3-asset-baseline.yml`. Exact head release3-only, Godot pinned/checksum, fail khi warning/error, asset manifest/trees pinned. Không bypass, không APK, bảo vệ V1/V2. Kiểm tra allowlist hiện chỉ cho R1 (chặn data/scripts feature), xem có cần thay cách validation để các R2/R3 sau thêm code/config đúng contract mà không sửa CI lặp lại hay không; những thay đổi gate quan trọng cần Huy chốt, không tự nới.
5. **C4e — Scope:** 17 files; không đổi asset, config game, core formula, UI runtime, save, APK hay nhánh cũ. EN pending.

## Điều kiện xong
Ghi rõ từng mục đạt/lỗi, đối chiếu đúng head và CI, đề xuất sửa cụ thể nếu có. Nếu đạt vẫn cần Huy duyệt merge exact SHA vì PR đổi CI. Không merge PR #100 tự động, không bắt đầu R2. Request lớn còn R2–R4/R6/R7, không chuyển request gốc vào completed trước khi xong hết. Review request riêng chuyển completed theo WORKFLOW.

## Trả lời
Chưa có.
