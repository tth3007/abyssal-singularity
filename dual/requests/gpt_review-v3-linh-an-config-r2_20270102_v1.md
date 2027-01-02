# Review R2/G2 — Config 9 Linh Ấn và CI (C5a)

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Chờ kiểm duyệt
- Nhánh đích: `release3`
- PR: [#101](https://github.com/tth3007/abyssal-singularity/pull/101), head `72215b73be5dae0740401cdc2c1259823cf0c2ef`, base `c6e8b6392a1cd8d7c02da75d53b5513f2dcbb6b3`.
- CI [53267695703](https://github.com/tth3007/abyssal-singularity/actions/runs/53267695703) success tại exact head. Local Godot 4.8 isolated import/start/runner PASS 232/232; độc lập đối chiếu 9×7 field §1.2, invalid config startup exit 1, giả lập scope gate chặn root lạ/extension data sai/duplicate JSON, chấp nhận feature .gd mới. Manifest 277 mục/asset tree giữ nguyên. Dot trực tiếp, không Codex.
- Request gốc [claude_v3-linh-an_20270102_v1.md](claude_v3-linh-an_20270102_v1.md), [V3-CI-R2 trong decision.md](../decision.md), [C4 đã đạt](../completed/gpt_review-v3-bootstrap-r1_20270102_v1.md).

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
Chưa có.
