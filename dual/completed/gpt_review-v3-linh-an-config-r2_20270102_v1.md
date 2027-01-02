# Review R2/G2 — Config 9 Linh Ấn và CI (C5a)

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Đã review, Đạt (Claude, 02-01-2027); Huy duyệt merge 14:53, release3 `a16573a`
- Nhánh đích: `release3`
- PR: [#101](https://github.com/tth3007/abyssal-singularity/pull/101), head `72215b73be5dae0740401cdc2c1259823cf0c2ef`, base `c6e8b6392a1cd8d7c02da75d53b5513f2dcbb6b3`.
- CI [53267695703](https://github.com/tth3007/abyssal-singularity/actions/runs/53267695703) success tại exact head. Local Godot 4.8 isolated import/start/runner PASS 232/232; độc lập đối chiếu 9×7 field §1.2, invalid config startup exit 1, giả lập scope gate chặn root lạ/extension data sai/duplicate JSON, chấp nhận feature .gd mới. Manifest 277 mục/asset tree giữ nguyên. Dot trực tiếp, không Codex.
- Request gốc [claude_v3-linh-an_20270102_v1.md](../requests/claude_v3-linh-an_20270102_v1.md), [V3-CI-R2 trong decision.md](../decision.md), [C4 đã đạt](../completed/gpt_review-v3-bootstrap-r1_20270102_v1.md).

## Việc kiểm duyệt
| Mã | Phạm vi | Nội dung |
|---|---|---|
| C5a-1 | `data/linh_an/sigils.json` | Đúng §1.2 chín ID, thứ tự, tên VI đầy đủ và ngắn theo quyết định, chu kỳ, R/U/S/C, initial kim và 10 Tinh Hoa. Không đổi số, EN pending. |
| C5a-2 | `scripts/config/linh_an_config_loader.gd`, `linh_an_config.gd`, `sigil_definition.gd`, `scripts/bootstrap/main.gd` | Validation schema lúc load, reject thiếu/thừa/sai loại/ID trùng/order/canonical integer BigDecimal, first free, positive rates/costs; fail closed, no partial state, no game/save writes. R3 nhận config qua composition root. |
| C5a-3 | `tests/linh_an_config_tests.gd`, `tests/run.gd` | 9 rows exact, các negative tests, số lớn >2^53 không float authority, asset mapping, invalid startup. Chạy Godot 4.7.2 nếu có, kiểm CI đúng SHA. |
| C5a-4 | `.github/workflows/v3-asset-baseline.yml` | V3-CI-R2 đã được Huy chốt. Giữ manifest + tree pinned; nhận .gd/.tscn/sidecar .uid trong scripts/scenes/tests, JSON trong data, reject root lạ/export/autoload, strict JSON, fail warning/error; chạy import/start/test, không APK, không CI V1/V2. |
| C5a-5 | Docs và scope | AGENTS/ARCHITECTURE/DATA_DESIGN/CORE_V3_CONTRACT/CODE_QUALITY phản ánh R1/R2, không đổi gameplay hoặc công thức, save, UI, clock, asset. 17 files, no R3–R7. |

## Điều kiện xong
Review từng mục tại exact head; ghi đạt/lỗi và lý do. PR đổi CI nên dù đạt vẫn chờ Huy duyệt merge exact head; không tự merge. C5 review logic R3 (giá MAX cache, transaction, đối chiếu số) và R4 clock/offline còn sau. Request gốc vẫn còn R3–R4/R6/R7; giữ mở, chuyển riêng review này vào completed khi xong.

## Trả lời
Claude review ngày 02-01-2027 tại `72215b73be5dae0740401cdc2c1259823cf0c2ef`, nhánh đích `release3`. **Kết luận: Đạt, không có lỗi chặn.** PR đổi CI và `data/` nên chờ Huy duyệt merge đúng SHA này.

| Mã | Kết quả | Ghi chú |
|---|---|---|
| C5a-1 Bảng số | Đạt | Script riêng của Claude đọc thẳng bảng §1.2 rồi so với JSON: 9 dòng, 0 sai lệch. Tên Thạch đầy đủ đúng V3-LA-TEN, khởi đầu Kim Ấn và 10 Tinh Hoa |
| C5a-2 Loader | Đạt | Sai là trả lỗi, không trả config một phần. Chạy thật với chu kỳ Mộc = 0: game thoát mã 1, không in `Core V3 ready` |
| C5a-3 Test | Đạt | Chạy lại local Godot 4.7.2: 232/232. CI 53267695703 xanh đúng head |
| C5a-4 CI | Đạt | Đúng phạm vi V3-CI-R2. Claude chạy riêng bước kiểm đường dẫn: nhận script và scene mới trong thư mục hợp lệ; chặn `addons/`, `.so`, `.gd` trong `data/`, `override.cfg`, `export_presets.cfg`, workflow lạ, JSON trùng khóa, NaN, thừa dấu phẩy |
| C5a-5 Phạm vi, tài liệu | Đạt | 17 file, không lẫn R3–R7; các câu cũ nêu ở C4 đã sửa; manifest khớp cả sau import |

**Lưu ý cho việc sau, không sửa trong PR này:**
1. **R3, main:** khi config lỗi, `_ready()` dừng trước khi tạo `clock`. Nếu R3 thêm `_process()` vào main thì không được xử lý khi chưa khởi tạo xong.
2. **R3, config dùng chung:** `LinhAnConfig` và `SigilDefinition` vẫn sửa được lúc chạy. Domain chỉ đọc, trạng thái người chơi để ở object riêng.
3. **R6, CI:** gate vẫn khóa cứng cây `assets/`, `resources/` và cấm `localization/`. 19 PNG trong `assets/v3/linh_an/` chưa có file `.import` trong Git. Nếu R6 cần commit các file này, sửa theme hoặc thêm `localization/` thì phải đổi CI và xin Huy duyệt. ChatGPT nên liệt kê đủ trước khi code R6 để xin một lần.
