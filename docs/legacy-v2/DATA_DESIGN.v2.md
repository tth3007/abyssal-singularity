> **LEGACY V2 — PENDING FOR V3.** Historical V2 reference only; not an active V3 requirement. V2 completion statuses below are historical and unchanged. No gameplay, UI scene or workflow is carried into V3 unless separately approved.

# Abyssal Singularity — Data Design

> **Core V2 (target, chưa áp dụng runtime vc13):** Xem [CORE_V2_CONTRACT.md](CORE_V2_CONTRACT.md). Khi AS-CORE2-A/B triển khai, contract mới có ưu tiên đối với các công thức, mốc economy, offline và save đã thay đổi; nội dung cũ dưới đây là baseline Core V1/vc13. Core V2 dùng save mới tách biệt real/QA, không migrate hoặc ghi vào save V1. Core V2 có tham số data mới và schema/namespace save riêng; không chạy migration V1; AS-015A chỉ nhận schema 7 Core V2 hợp lệ và mặc định cấp Ám Điện bằng 0 khi ghi schema 8. Các chi tiết format numeric/ID/validator hiện hành giữ nguyên.


Godot 4.x | Contract triển khai; thông số gameplay theo GDD, chưa playtest.

## 1. Quyết định định dạng
| Dữ liệu | Định dạng / nguồn chuẩn |
|---|---|
| Rune, upgrade, economy, ascension, rebirth, resonance, mastery, milestone, achievement | JSON |
| Talent, Tịnh Hóa, Dị Điểm Đồ/Hợp Nhất, Phân Thân, Dị Vực, Trang Bị/rương, Cổ Vật (MVP2) | JSON |
| Game settings mặc định, simulation tick, offline cap | JSON |
| Theme, StyleBox, Rune visual, material, particle, audio | Typed Resource `.tres` |
| Scene và reusable UI component | `.tscn` |
| Shader | `.gdshader` |
| Player state, settings cá nhân, save backup | JSON trong `user://` |
| Logic, công thức, typed model, validation | `.gd` |

JSON là nguồn chuẩn cho giá trị gameplay lúc chạy; GDD định nghĩa ý nghĩa và giá trị thiết kế được duyệt. TRES là nguồn chuẩn cho presentation; không lặp gameplay stats trong TRES. Không hardcode các tham số cân bằng trong code; công thức và invariant vẫn nằm trong domain code. Nếu GDD và config lệch nhau, báo lỗi thiết kế, không tự cân bằng.

## 2. Cấu trúc
```text
 data/
   config/{game_config,economy,offline}.json
   runes/runes.json
   upgrades/upgrades.json
   progression/{ascension,rebirth,milestones}.json
   resonance/resonance.json  # stable existing pair IDs; MVP1 contract retained
   thuc_tinh/{thuc_tinh,formations,refinement}.json  # MVP2 pair unlocks, templates, ranks
   mastery/mastery.json
   talents/  challenges/  generators/  relics/  achievements/  # khi có scope
 resources/
   themes/dark_fantasy.tres
   runes/blood_visual.tres
   materials/  particles/  audio/
 scripts/
   core/  shared/
   infrastructure/{config,persistence,resources,logging}/
   features/{rune,economy,upgrade,ascension,rebirth,resonance,mastery,offline,settings}/
 tools/{balancing,simulation,validation}/
 tests/{unit,integration,fixtures}/
```
Tất cả path trong repo là `res://`; save là `user://save.json`. Không tạo file rỗng cho tính năng ngoài MVP chỉ để đủ cây thư mục.

## 3. JSON schema v1
Mỗi file có `schema_version: 1`, payload có tên rõ ràng. ID ổn định, lowercase snake_case, duy nhất trong loại; không dùng tên hiển thị làm khóa. Reference theo ID; không tái sử dụng ID đã xóa. Ví dụ `data/runes/runes.json` (một phần):
```json
{
  "schema_version": 1,
  "runes": [
    {
      "id": "blood",
      "name": "Blood Rune",
      "unlock_cost": "0",
      "base_upgrade_cost": "10",
      "base_period": 10,
      "base_power": "1",
      "visual_id": "blood_visual"
    }
  ]
}
```
`base_period` tính bằng giây, là tên canonical (không thêm alias `base_cycle_seconds`). 10 Rune theo bảng GDD. Các tham số chung như cost_growth=1.095, speed_per_level=0.02, base_power_gain="0.0036", base_multiplier=4, ascension_gain_factor="15", ascension_cost_factor="10", max_level=100, ascension_level_bonus=25 lưu một lần trong economy/ascension config; không lặp mỗi Rune. Base power và initial state phải khớp GDD. Save tiếp tục giữ phase dưới dạng phần chu kỳ và giữ Power, Essence đã tích lũy. Cấu hình V15 chỉ áp dụng cho tốc độ, gain và thu nhập từ các tick kế tiếp, kể cả catch-up.

| File | Payload và validation chính |
|---|---|
| game_config | tick_seconds=0.25, autosave_seconds=30; finite, >0 |
| offline | cap_seconds=28800; integer >=0; automation=false ở MVP |
| economy | growth >1 (bulk formula hiện tại), speed/gain >=0, base multiplier/exponent theo GDD |
| ascension | level cap nguyên dương, bonus level nguyên không âm, cost/gain factor dương |
| rebirth | threshold="1e12", reward_exponent=0.15; threshold dương, exponent dương |
| upgrades | id, base_cost, cost_growth, effect_type, effect_per_level, max_level (nullable nếu không cap); whitelist effect |
| resonance | max_links=2, pairs [{id,rune_ids,effect_type,value}]; hai ID khác nhau, cặp duy nhất, effect whitelist; preserve existing IDs |
| thuc_tinh | stable resonance/rune references; current-cycle gates TS1/2/3/4/6/7; max two active links; exact ten-position Linh Trận templates; Tinh Luyện ranks 0–5 and configured next-rank prices/effects |
| mastery/milestones | id, threshold, reward/effect nếu đã được GDD duyệt; thứ tự tăng, không trùng ID |

Các schema trên là contract logic; AS-003 triển khai validator và fixture cụ thể, không tự thêm gameplay effect. Unknown field: báo lỗi trong config dev/CI để bắt typo; version không hỗ trợ: reject rõ ràng. Kiểm tra type, required field, finite, range, duplicate ID, cross-reference, enum, giá không âm, period dương, integer trong phạm vi an toàn. Không eval công thức/script từ JSON.

## 4. BigNumber serialization
Config dùng chuỗi decimal/scientific như `"1e300"`, `"0.1"`; không parse qua float toàn bộ số lớn. Save giữ contract ARCHITECTURE: `{ "m": "1.25", "e": "300" }`, mantissa/exponent đều string; zero canonical `{ "m": "0", "e": "0" }`. Parse exponent trực tiếp sang int64 với kiểm tra overflow, normalize mantissa; reject NaN, Inf, số âm, exponent ngoài phạm vi. Mantissa float có khoảng 15 chữ số chính xác, không cam kết arbitrary precision. Roundtrip test zero, 1e308+, exponent boundary, malformed input. Các số nhỏ như phase, period dùng JSON number hữu hạn; level/count integer phải kiểm tra phạm vi và tính nguyên, count lớn dùng BigNumber.

## 5. TRES schema
```gdscript
class_name RuneVisual
extends Resource

@export var rune_id: String
@export var icon: Texture2D
@export var primary_color: Color
@export var glow_color: Color
@export var material: Material
@export var glow_intensity: float = 1.0
```
`visual_id` ánh xạ tới `res://resources/runes/<visual_id>.tres`; kiểm tra ID/path an toàn, resource type và rune_id khớp. Theme tokens theo UI_DESIGN. ResourceLoader load/cache một lần; không sửa shared Resource khi thay đổi hiệu ứng runtime, duplicate khi cần instance riêng. Missing asset có thể dùng placeholder được ghi log; missing gameplay config phải fail rõ. Không load resource tùy ý từ save.

## 6. Loader, cache và runtime
ConfigService đọc JSON qua FileAccess, parse có kiểm tra lỗi, validate toàn bộ và cross-reference trước khi publish typed definitions. Repository cung cấp lookup theo ID, cache snapshot read-only theo contract (không trả mutable reference cho UI). Visual repository độc lập với domain; domain không load TRES hoặc filesystem. GameManager nhận typed config đã validate, sở hữu GameState; UI đọc snapshot và visual ID. Không parse/load file trong tick; không hot reload production. Dev reload chỉ tại điểm an toàn và validate trước khi thay cache; không thay đổi balance giữa simulation.

Android export: cấu hình include filter cho `data/**/*.json` hoặc pattern tương đương đã kiểm chứng; kiểm tra toàn bộ config thực sự có trong PCK/APK bằng smoke test bản export. TRES/asset phải được export cùng dependencies, kể cả resource load động. Không giả định chạy editor là đủ.

## 7. Save và migration
Giữ schema save hiện tại trong ARCHITECTURE: schema_version, saved_at_unix, simulation_remainder, essence, soul_shards, runes theo ID, soul_upgrades, resonance_links, lifetime, settings; MVP2 Thức Tỉnh adds pair permission IDs, active pair IDs, selected Linh Trận position mapping, and per-Rune Tinh Luyện rank. Không lưu derived stats hoặc bản sao config/TRES. Có thể bổ sung content_version để nhận diện balance revision qua migration được duyệt; không tự đổi schema. Version game, config schema và save schema độc lập.

AS-014A dùng save MVP2 v5. Trong `singularity`, `count` là mốc vĩnh viễn của Dị Điểm Đồ. Chỉ lệnh Đột Phá 9→10 giữ build và cộng quà Thiên Thực cùng thưởng cuối. Hai ví `dark_matter` và `secret_seals` lưu chuỗi số nguyên không âm, tối đa 2^53−1. `matter_remainder` thuộc [0,1), tích lũy ở độ chính xác 15 chữ số thập phân sau khi tách phần nguyên. Migration v4 chỉ nhận count 0–9, thêm phần dư và Mật Ấn bằng 0. Tải v5 không cấp lại quà kể cả khi ví đã trống. Chỉ 9 lần đầu đặt lại TS vòng. Xem [hợp đồng reset](MVP2_AS012_CONTRACT.md#4-reset-tịnh-hóa-và-phân-thân) và [cấu hình mốc](data/progression/breakthrough.json).

Load → validate envelope → migrate tuần tự vN→vN+1 → validate state/references → tính derived stats → offline simulation → commit snapshot. Migration deterministic, có fixture từng version, không cộng reward; thêm Rune mới theo initial state, rename ID bằng mapping rõ, không silently xóa dữ liệu. Nếu ID đã xóa hoặc balance thay đổi làm state vượt cap, cần policy được duyệt. Save mới hơn app: không ghi đè. Save hỏng: thử backup hợp lệ, báo lỗi nếu không phục hồi được. Ghi tmp/flush/close/readback/backup/replace theo ARCHITECTURE; không tuyên bố atomic tuyệt đối. Không lưu secret hoặc thông tin cá nhân.

## 8. Balancing pipeline
AS-012 chốt công thức và cấu hình ban đầu có thể triển khai, kiểm tra hẹp schema, ranh giới và tính khả thi; không yêu cầu broad balance sweep hoặc tối ưu nhịp chơi. Pipeline đo và tuning toàn diện bên dưới áp dụng tại AS-021 (Huyết Vực) và AS-024 (MVP2 tích hợp); giữ nguyên CI và các kiểm thử invariant bị tác động ở mỗi AS.
1. Sửa JSON trên task branch từ latest release; giữ GDD đồng bộ khi đổi contract đã duyệt.
2. Validate schema/reference và chạy unit/integration tests.
3. Python simulator đọc cùng JSON, dùng số lớn tương thích và tick/order theo GDD; đối chiếu golden fixtures với Godot để tránh lệch công thức.
4. Đo time-to-upgrade, Ascension, Rebirth, growth, build dominance; so sánh baseline/candidate với cùng điều kiện. Báo thông số, sai số và kết quả thực tế; không tự nhận đã cân bằng.
5. PR về release, gửi review và chờ owner approval theo GIT_WORKFLOW.

## 9. Acceptance và model routing
AS-003: valid config load, malformed/duplicate/reference/version rejected, cache lookup, typed model, visual mapping fixture, JSON export smoke test (AS-011 xác nhận Android). AS-006: roundtrip, migration, corruption recovery, future-version rejection, offline reward không trùng. AS-009: TRES theme và visual, không đổi gameplay khi chỉnh màu. AS-011: parity simulator, export config/resources, device QA. Không đánh dấu done nếu chưa kiểm thử.

Routine JSON/TRES tuning: cheapest suitable model (Luna/Terra nếu khả dụng), low; loader/validator/Resource class: Sol low/medium; migration/BigNumber/invariants: Astra hoặc model mạnh phù hợp, high khi cần. Theo MODEL_ROUTING, không giả định runtime tự chuyển model; không gọi API trả phí khi chưa được duyệt.

## 10. Feature data ownership (MODULAR_ARCHITECTURE.md)
Each feature owns typed config/state types and domain validation; shared ConfigService reads/validates JSON and resolves references at startup; visual repository under infrastructure/resources owns TRES lookup. Feature-specific repos are typed views over validated data, not independent file loaders. GameManager coordinates state mutation and snapshot aggregate; SaveService owns codec/migration/I/O with explicit feature field mappings. Preserve the JSON paths, IDs, schema and m/e specified in DATA_DESIGN.md and ARCHITECTURE.md; modularization alone does not require migration. No duplicate config or mutable resource state. See MODULAR_ARCHITECTURE.md.

## MVP2 V4 — pending contract AS-012

[MVP2_RESOURCE_PROPOSAL.md](MVP2_RESOURCE_PROPOSAL.md) records candidate formulas, rates and prices. The owner-approved design and AS-012 contract take precedence; do not copy provisional values into runtime JSON before approval. Verify bounded BigNumber-safe DPS, drop probability normalization, integer rounding/remainders and persisted RNG/charge/grant/pity; combat online-only is an AS-012 proposal, not a granted offline policy.
New config per feature: prestige reset matrix and milestone modifiers; cycle-vs-lifetime counters; Hợp Nhất passive rate from Essence non-consuming; four generator tier stable IDs, energy and Echo priority; combat five-stage maps, enemy-tier/difficulty drop configs; Mật Ấn/Cổ Phù RNG (Cổ Phù elite/guard/boss only), chest level/rarity distribution, gear slots/inventory/equipment stats, dismantle Linh Năng/upgrade threshold, Cổ Vật rare pool/first-clear/sacrifice cap, summon Cổ Phù cost, duplicate per-ID fragment amount, per-level fragment cost and pity threshold. Prices, probabilities, modifiers from validated JSON; presentation TRES/approved sprite assets only. Keep 8 wallets numeric type validated; per-rare-artifact fragments are nonnegative integer progression keyed by stable artifact ID, not global wallet; integer/currency rounding contract AS-012. Persist one-time unlock gift, RNG state/roll ledger, claim IDs/atomic updates, gear instance IDs and equipped refs, chest level and XP, common/rare/supreme ownership, Cổ Phù balance, per-rare-artifact fragment balances/level, persisted pity progress and result IDs, permanent sacrifice cap/counter, first-clear ledger, stage/farm status. Save migration default-safe and backups, no loot reroll on load, no duplicate reward. Stable existing IDs unaffected by display labels. Thức Tỉnh retains the five existing resonance pair IDs and adds validated references/templates/rank config without adding currency. Legacy active resonance_links are grandfathered as permissions by deterministic migration; malformed IDs need an explicit safe AS-012 policy, never silent loss. Đột Phá 1–9 revokes purchased pair permissions and all ranks, retains only safe preferences, and re-locks current-cycle gates. Offline behavior for combat/currency/automation must be separately approved; don't infer from MVP1 simulation. Derived DPS and passive Dị Chất use BigNumber-safe log/order. Keep full checks at AS-021/024; targeted invariants every affected AS.


## Thức Tỉnh cycle gate and template data addendum
Use the exact post-MVP1 TS1–TS10 threshold and ascension requirements from `MVP2_THUC_TINH_DESIGN.md`; those do not change MVP1. Persist current-cycle counts and stable form/template IDs. Linh Trận uses the three exact fixed row-major mappings, owned-form permissions, selected form and ten-position Rune mapping; one exact active form, no rotation/reflection equivalence or stacked bonuses. Costs/milestones are Tụ Linh TS3/free, Luân Chuyển TS5/3 Hồn Thạch, Ngưng Hồn TS8/6 Hồn Thạch. Keep all transactions deterministic/atomic and validate templates and references. Tinh Luyện ranks and purchased pair/form permissions follow the feature document. Optional Thử Thách Siêu Việt is MVP3 only. AS-012A must specify migration/reset/offline invariants before implementation; do not run broad simulation before AS-021/024.

### Rare Cổ Vật transaction and UI data (owner-approved MVP2 update)
Validate unlocked pool membership, unique stable relic IDs, nonnegative integer Cổ Phù/fragment costs and grant count, level/cap limits and configured pity threshold. Save RNG and pity together with charge/grant; a duplicate grants fragments of the same ID, never a duplicate owned instance. A guaranteed new item must come only from the unlocked unowned pool. Quote and validate fragment-based upgrade atomically; preserve remaining fragments through Hiến Tế and save/load. No reroll, double grant or negative balances. Data/fixtures are AS-012/017/018A/019; no runtime schema change in this documentation update.


### AS-015A — Ám Điện

Data progression/dark_hall.json: shop gate và bốn ID với gate, step và ba giá nguyên tăng dần. Save schema 8 chứa dark_hall dictionary chỉ có rank dương hợp lệ. Giữ các state Core V2 trước đó, backup/rollback tiêu chuẩn; không ghi vào V1. Xem CORE_V2_CONTRACT.md §9.

### AS-016 — Phân Thân

`data/progression/phantoms.json`: năm ID ổn định, gate Đột Phá, chi phí Nguyên Năng, cooldown 4 tick. Save schema 9 Core V2 thêm dictionary `phantoms` gồm ownership, enabled, cooldown, ngưỡng Tái Sinh, ưu tiên Hồn Điện/Thiên Phú, cảnh báo và reset đang chờ. Schema 7/8 Core V2 hợp lệ được đọc với state Phân Thân mặc định, giữ nguyên Ám Điện v8; không migration từ V1. Validate ID và gate, enabled subset, cooldown và ngưỡng; save/recovery dùng giao dịch hiện hành. Xem CORE_V2_CONTRACT.md §10.

### Cân bằng 1.0 (Huy duyệt 01-01-2027)

Field mới: `cycle_rebirth.gates[].reward`, `cycle_rebirth.second_factor/third_factor`, `breakthrough.threshold_growth/matter_base/matter_per_stage`, `talents.points_per_breakthrough`, `ascension.base_max_rank/rank_interval/rank_limit`. Form `ngung_hon` dùng effect `exponent`. Giá trị và công thức ở CORE_V2_CONTRACT.md §11, thay cho các số cũ trong tài liệu này.
