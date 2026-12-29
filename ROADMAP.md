# Abyssal Singularity — Roadmap

Draft v0.1. Solo developer + AI. Thời gian là ước lượng, không phải deadline. Ưu tiên vertical slice trước nội dung dài hạn.

| Phase | Dự kiến | Deliverables | Exit gate |
|---|---|---|---|
| 0 | 1–2 ngày | Godot project, docs, test runner | Project mở và chạy scene trống |
| 1 | Tuần 1–2 | BigNumber, config, state, fixed tick, 1 Rune, save/offline | Tests số lớn, save roundtrip, online/offline parity |
| 2 | Tuần 3–4 | 10 Rune, bulk buy, Ascension, Rebirth, Soul Hall, UI | Chơi từ start đến Rebirth, reset đúng matrix |
| 3 | Tuần 5–6 | Resonance, mastery tracking, polish, Android MVP | Playtest, không blocker, save recovery, Android smoke test |
| 4 | Tuần 7–9 | Talent, Singularity, Tinh Hạch | GDD bổ sung công thức và reset, test progression |
| 5 | Tuần 10–11 | Phân Thân (3 kỹ năng) | Không infinite reset, điều kiện hợp lệ, mua atomic |
| 6 | Tuần 12–15 | Eclipse, boss, relic, challenge | Challenge snapshot/restore, reward không trùng |
| 7 | Tuần 16+ | Balance, QA, release preparation | Regression pass, Android release checklist |
| Future | TBD | Genesis, cosmetic, localization, monetization | Thiết kế và playtest riêng |

## Backlog theo thứ tự phụ thuộc
- [x] AS-001 Bootstrap Godot project, portrait layout, modular skeleton, test runner and quality checker/CI foundation.
- [x] AS-002 BigNumber API + unit tests.
- [x] AS-003 Config loader + schema validation + typed JSON models + TRES visual mapping (DATA_DESIGN.md).
- [x] AS-004 Composed GameState, thin GameManager, GameRuntime fixed tick, Blood Rune.
- [x] AS-005 Upgrade cost, unlock, bulk buy, 10 Rune.
- [x] AS-006 Save/load, version, backup, migration.
- [x] AS-007 Offline simulation, lifecycle, fake clock tests.
- [x] AS-008 Ascension, Rebirth, Soul Hall, reset tests.
- [x] AS-009 Main UI, Rune orbit, buy modes, reset preview (implementation merged in PR #15).
- [x] AS-009 Android playtest hotfix (merged in #16): visible, dismissible dialogs with old-save/offline recovery, compact header, selectable orbit and single detail, and icon-only footer.
- [x] AS-010 Resonance, mastery, tooltip, reduced motion (implementation verified in PR #17).
- [ ] AS-011 Android export, device QA, balance playtest. Hotfix UX V2 đã được duyệt phạm vi sau lượt chơi thử Xiaomi 14T. Cần kiểm tra APK mới trên thiết bị sau khi duyệt và merge PR, gồm Rune không cuộn và vùng an toàn cho cả hai chế độ điều hướng Android. PR #18 đã bổ sung export CI; PR #19 đã merge cấu hình cân bằng A. Xem [kết quả đo và checklist QA](MVP1_QA.md). Kiểm thử trên Android thật vẫn chờ.


## MVP2 — backlog chốt thứ tự ưu tiên (chưa triển khai)

Chỉ bắt đầu AS-012 sau khi MVP1 hoàn tất AS-011 + UI-003 (QA Android thật, balance được Huy duyệt). Art tham khảo đã chuẩn bị trong [art/mvp2](art/mvp2/README.md) nhưng chưa phải tính năng gameplay. Mỗi dòng = một task/nhánh/PR theo GIT_WORKFLOW; các phụ thuộc là gate **đã duyệt và merge**, không chạy song song nếu chồng contract hoặc file. AS-012 duyệt công thức và giá trị cấu hình khởi điểm, kiểm an toàn/khả thi tối thiểu; mô phỏng/tuning nhịp tiến triển và cân bằng chi tiết tại AS-021/024. Không hardcode từ ảnh mockup.

**QA theo giai đoạn (MVP2 trở đi):** mỗi AS thực hiện task, Godot import/start và kiểm đường chạy vừa sửa không lỗi, test hẹp các invariant critical khi đụng save/reset/tiền/reward/tick, rồi tạo PR chờ Huy duyệt. CI bắt buộc giữ nguyên. Không lặp full checklist/Android QA/mọi viewport sau từng AS. AS-012 không sweep nhiều build hoặc tối ưu giá/cấp/DPS/thời gian farm; AS-021 kiểm và cân bằng vertical slice Huyết Ngục với các gate liên quan; AS-024 cân bằng nhịp tiến triển toàn MVP2 và chạy toàn bộ checklist tích hợp một lần (và retest blocker), bao gồm MVP1 regression và Android thật. Không coi gate chưa test là pass.

| ID | Ưu tiên / task | Phụ thuộc | Acceptance gate trước PR | Model |
|---|---|---|---|---|
| AS-012 | P0 · Design contract MVP2 + kiểm an toàn tối thiểu | AS-011, UI-003 và balance MVP1 | Chốt GDD + reset matrix, damage/HP/element, Thiên Phú, [Tinh Thông](MVP2_MASTERY_PLAN.md), Dị Điểm/Tinh Hạch/Phân Thân, kill/Gold, Di Vật, offline, save version/migration; duyệt mốc 50/100–10–5–1, công thức/curve và giá trị khởi điểm cho 3 vùng, mốc Tinh Thông 100/1e4/1e6 và tỷ lệ khởi điểm, modifier order/parity, tiêu chí QA. Chỉ fixture/rà soát nhỏ để bảo đảm ranh giới BigNumber, không mốc bất khả thi, phần thưởng trùng hay vòng reset vô hạn. Không broad simulation/tuning đa build; không code mechanics chưa duyệt. | Sol Medium cho contract/fixture hẹp; Astra High nếu invariant critical cần review |
| AS-013 | P0 · Siêu Việt + Thiên Phú + Tinh Thông | AS-012 | Gate 10 Tái Sinh; talent points/build/respec và thưởng Tinh Thông (UI chỉ hiện sau Siêu Việt, mốc cao nhất/bonus riêng mỗi Ấn; tỷ lệ phải duyệt AS-012) theo contract, hiệu ứng đúng, không reset ngoài thiết kế; lưu/khôi phục, test unlock và UI tối thiểu. | Sol Medium; Astra nếu ảnh hưởng reset/save |
| AS-014 | P0 · Dị Điểm + Vật Chất Tối | AS-013 | Gate vào màn sau 10 Tái Sinh/Siêu Việt, reset khi đủ 1e300 Tinh Hoa; reward/reset atomic, số lớn, không thưởng trùng, keep/reset matrix đúng; migration/backups và online/offline parity; footer Dị Điểm trước Cài đặt, khóa trước gate, header riêng theo UI_DESIGN.md và UI xác nhận. | Astra High |
| AS-015 | P0 · Tinh Hạch IV→III→II→I | AS-014 | Chuỗi sản xuất theo tick đúng thứ tự, Năng Lượng và Khuếch Đại từ số dư khả dụng, cost chuẩn config, save/load và parity, không đếm đôi; subpage Tinh Hạch trong Dị Điểm, header Vật Chất Tối/Năng Lượng và sản lượng thực theo UI_DESIGN.md. | Sol Medium; Astra High nếu numerical/parity |
| AS-016 | P0 · Phân Thân (Echo) | AS-015 | Mở sau 3 lần Dị Điểm; ba kỹ năng mua Năng Lượng vĩnh viễn Tụ Ấn theo buy mode, Thăng Hoa ở cap, Tái Sinh theo ngưỡng thưởng Hồn Thạch; bật/tắt, reset mặc định tắt, không tự Dị Điểm. Quote Energy/Khuếch Đại trước/sau, charge atomic, sở hữu/persistence, cảnh báo + preference, deterministic order/cooldown và tối đa 1 reset/tick, không vòng reset vô hạn. Không rule builder; UI chuẩn 3 cột. | Sol Medium; Astra High nếu invariant currency/reset/save cần review |
| AS-017 | P1 · Thiên Thực & Thám Hiểm + Vàng | AS-016 | Gate Thiên Thực; vertical slice Huyết Ngục: thường 50 lần, tinh anh 10, tiểu thủ lĩnh 5, thủ lĩnh 1; battle/HP/DPS theo contract, win ledger theo cảnh, Vàng atomic chỉ kill hợp lệ; thua → farm hợp lệ, retry thủ công; first-clear vùng/Di Vật đúng một lần; save/load, parity nếu cho phép offline. | Astra High cho state/reward/save invariant; Sol Medium cho UI-adapter |
| AS-018 | P1 · Cửa hàng + cấp Di Vật | AS-017 | 5 Di Vật thường đầu (Huyết Ngục), mua bằng Vàng, sở hữu/cấp/cap/chi phí/effect, thiếu tiền và chưa unlock; không duplicate, giao dịch atomic, migration/default an toàn. | Sol Medium; Astra High nếu phát sinh currency/save invariant |
| AS-019 | P1 · Hiến Tế Di Vật + % vĩnh viễn | AS-018 | Chỉ ở cap, xác nhận, reset cấp về 1 và cộng bonus đúng một lần, giữ ownership/tiến trình, không đếm đôi modifier, save/reset/rollback/BigNumber boundary. | Astra High |
| AS-020 | P1 · UI Vực Thẳm vertical slice | AS-019 | Giữ footer cố định 5 icon tại UI_DESIGN.md (không thêm icon), Thám Hiểm (map/tier/progress/DPS/Vàng), đội hình Ấn, Thủ Lĩnh, shop/nâng cấp/hiến tế, Tinh Hạch; badge 4 tier + cleared/battling, art đã duyệt; EN/VI tooltip/reduced motion, portrait 320/360/412, responsive/touch/safe-area. | Sol Medium; Terra Low kiểm screenshot |
| AS-021 | P1 · Balance + QA Huyết Ngục | AS-020 | Đo thời gian 50–10–5–1, Gold/phút, DPS, tỷ lệ thắng/thua, giá mua/cap/hiến tế, progression với MVP1 và reset; parity & Android thật; duyệt tuning trước code; một vùng hoàn chỉnh chơi được. | Sol Medium; Astra High nếu phân tích economy khó |
| AS-022 | P2 · Hàn Vực | AS-021 | Hạ Huyết Vương mở vùng II, Băng Đế, 5 Di Vật thường tiếp theo + Băng Phách lần đầu; cấu hình validated, reuse gameplay; thường có thể 100 thắng theo balance; asset/QA. | Luna/Terra Low cho data/art mapping; Sol Medium cho logic mới |
| AS-023 | P2 · Vực Hư Không | AS-022 | Hạ Băng Đế mở vùng III, Hư Không Chi Chủ, 5 Di Vật thường cuối + Hư Vô Chi Nhãn lần đầu; 3 vùng/15 Di Vật thường, không lặp thưởng; balance và QA. | Luna/Terra Low cho data/art mapping; Sol Medium nếu logic mới |
| AS-024 | P2 · MVP2 end-to-end QA + Android | AS-023 | Regression MVP1 + MVP2, save cũ/migration/backup, reset/offline/determinism, 3 vùng và 15 Di Vật, export JSON/TRES, Android thật + đo/tune toàn bộ progression, DPS/Gold/giá/chờ farm và các build kết hợp (duyệt tuning trước đổi config), APK chờ Huy duyệt publish riêng. | Sol Medium; Astra High khi critical defect |

**Sau MVP2 (backlog riêng, chưa gán task code):** Thử Thách, Chiều Không Gian, Khai Nguyên, thêm vùng/content. Không triển khai khi chưa duyệt thiết kế.

**Chốt model:** dùng MODEL_ROUTING.md và model catalog thực tế; task routine dùng model rẻ hơn, không tách nhiều worker chỉ để phân loại. Việc tạo art dùng Image Generation, không mở Codex cho phần vẽ art.

## Definition of Done
Mỗi task có acceptance criteria, code chạy được, test phù hợp, không regression đã biết, tài liệu cập nhật nếu thay đổi contract. Commit nhỏ theo task. Không đánh dấu done nếu chưa chạy test; ghi rõ test chưa chạy và lý do. MVP gate: chơi được toàn loop, offline không mất tiến trình, không crash khi reset, số lớn hiển thị đúng, UI dùng được trên Android. Chưa cần asset cuối cùng hoặc monetization.

## Risks
BigNumber precision → test boundary trước gameplay. Growth runaway → kiểm feasibility/ranh giới tại AS-012, simulator và playtest nhịp thật tại AS-021/024. Offline lag → benchmark/chunk. Scope creep → khóa MVP. AI context drift → AGENTS.md + docs + task ID. Roadmap có thể điều chỉnh sau mỗi phase.

## UI subtask gates (part of AS-001/009/010/011, not extra phases)
- [x] UI-001 (AS-001): Theme tokens, responsive shell, placeholder wireframe; verify reference viewports.
- [x] UI-002 (AS-009): Rune orbit/list, bulk buy, resource header, Soul Hall, reset and offline dialogs; verify domain integration.
- [ ] UI-003 (AS-010/011): Resonance, mastery, accessibility, reduced motion, screenshot/device QA; footer Ấn/Cộng Hưởng/Hồn Điện/Cài đặt cố định, Cộng Hưởng/Hồn Điện khóa đến Tái Sinh đầu tiên. Hồn Điện/Cộng Hưởng đã merge PR #26. Chuẩn hóa popup Thăng Hoa/Tái Sinh/chi tiết Hồn Điện bằng bảng so sánh 3 cột (UI_DESIGN.md) trong task polish riêng, trước QA MVP1.
- [ ] UI-004 (optional, after UI-002): approved original decorative assets; no blocker for MVP.

Use MODEL_ROUTING.md for model/effort selection and UI_DESIGN.md for acceptance. All tasks remain unverified until implementation/tests are performed.

## GitHub delivery gates (all tasks)
- [ ] One-time bootstrap: verify repository access, agree initial baseline scope, push main and create release from the same commit.
- For subsequent tasks, follow GIT_WORKFLOW.md: latest origin/release → correctly named task branch → implementation/tests → push → PR to release → owner approval → merge.
- A task passing acceptance tests is implemented, not delivered until approved and merged. Report PR status separately. Never mark a task merged before remote verification.

## Data subtask gates (DATA_DESIGN.md; within existing tasks)
- [x] DATA-001 (AS-003): JSON schemas, stable IDs, typed loader/cache, invalid config tests.
- [x] DATA-002 (AS-006): BigNumber save roundtrip, versioned migration, backup and recovery fixtures.
- [x] DATA-003 (AS-009): TRES theme/visual resources; gameplay remains independent.
- [x] DATA-004 (AS-011): CI verified JSON/TRES from the Android export and Python/Godot parity. Balance measurements are in [MVP1_QA.md](MVP1_QA.md).
No new phase; use existing task IDs and GitHub review gate.

## Modular/quality gates (MODULAR_ARCHITECTURE.md, CODE_QUALITY.md; within existing tasks)
- [x] MOD-001 (AS-001): canonical feature layout, thin main/bootstrap, naming/LOC/dependency checker fixtures and CI foundation.
- [x] MOD-002 (AS-004): feature handlers + explicit injection, snapshot isolation, deterministic tick order and post-commit events.
- [ ] MOD-003 (AS-005–010): feature ownership, tests, reset/save contracts preserved; no God Object/cycles.
- [x] MOD-004 (AS-011): CI/architecture checks, Android export verification and MVP1 regressions passed.
No additional phase; no task marked complete by this document. Every PR includes check output, warnings/exceptions and owner approval per GIT_WORKFLOW.
