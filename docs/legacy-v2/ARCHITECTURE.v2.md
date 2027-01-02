> **LEGACY V2 — PENDING FOR V3.** Historical V2 reference only; not an active V3 requirement. V2 completion statuses below are historical and unchanged. No gameplay, UI scene or workflow is carried into V3 unless separately approved.

# Abyssal Singularity — Technical Architecture

> **Core V2 (target, chưa áp dụng runtime vc13):** Xem [CORE_V2_CONTRACT.md](CORE_V2_CONTRACT.md). Khi AS-CORE2-A/B triển khai, contract mới có ưu tiên đối với các công thức, mốc economy, offline và save đã thay đổi; nội dung cũ dưới đây là baseline Core V1/vc13. Core V2 dùng save mới tách biệt real/QA, không migrate hoặc ghi vào save V1. Core V2 derived stat từ level/rank; online fixed-tick nhưng offline snapshot O(số Ấn+tầng generator). Save V2 namespace riêng, atomic claim/checksum/backup và QA isolation giữ nguyên; không import legacy.


Architecture contract; gameplay draft v0.1 unchanged. Godot 4.x / GDScript typed, Android-first, offline single-player. GDD.md là nguồn gameplay; ideal.md là vision. Không cần backend ở MVP.

## 1. Hybrid Feature-based architecture (MODULAR_ARCHITECTURE.md)
Canonical layout and dependency rules: MODULAR_ARCHITECTURE.md.
```text
scenes/{main,shared}/
scripts/
  core/                    # bootstrap, manager facade, runtime, clock, state, events
  shared/{math,contracts,utils}/
  infrastructure/{config,persistence,resources,logging}/
  features/{rune,economy,upgrade,ascension,rebirth,resonance,mastery,offline,settings}/
data/{config,runes,upgrades,progression,resonance,mastery}/
resources/{themes,runes,materials,particles,audio}/
assets/
tools/{balancing,simulation,validation,quality}/
tests/{unit,integration,fixtures}/
.github/workflows/
```
UI → GameManager command API → feature handlers/domain systems → GameState fragments. GameManager is the sole mutation coordinator, not the implementation of all features; delegated handlers execute synchronously within its boundary. GameBootstrap wires explicit dependencies once; GameRuntime/Clock coordinate explicit fixed-step order. UI receives isolated snapshots/signals and never mutates state. ConfigService provides immutable typed definitions; SaveService handles persistence I/O/codec, not business rules. Domain independent of scene tree, UI and filesystem. Minimal Autoload GameManager. New features co-locate their models, calculations, commands and UI; create sublayers only when necessary. No formula or file I/O in main.gd. Use CODE_QUALITY.md for extraction thresholds and CI gates.

## 2. BigNumber
Dạng mantissa float + exponent int64 cơ số 10, chuẩn hóa 1<=mantissa<10, zero canonical (0,0). MVP chỉ số không âm, độ chính xác khoảng 15 chữ số, không hỗ trợ số âm hay vô hạn. API add, sub (reject nếu âm), mul, div (reject zero), pow (real exponent trong phạm vi hỗ trợ), log10, compare, floor_approx, format, serialize. Tính pow qua log10; không convert số lớn về float. Cộng/trừ số chênh lệch exponent lớn có thể mất phần nhỏ, ghi rõ tolerance. Kiểm tra overflow exponent int64 và reject; layered exponent là việc tương lai. JSON dùng string mantissa/exponent, không lưu số lớn dưới dạng JSON number. Floor với số quá lớn là xấp xỉ, không hứa integer chính xác. Unit test zero, carry, normalization, 1e308+, precision, invalid input.

## 3. State và config
```json
{"schema_version":1,"saved_at_unix":0,"simulation_remainder":0.0,"essence":{"m":"0","e":"0"},"soul_shards":{"m":"0","e":"0"},"runes":{"blood":{"unlocked":true,"level":1,"ascension":0,"power":{"m":"1","e":"0"},"phase":0.0,"mastery":{"m":"0","e":"0"}}},"soul_upgrades":{},"resonance_links":[],"lifetime":{"rebirth_count":0},"settings":{"buy_mode":"x1","reduced_motion":false}}
```
Ví dụ schema rút gọn; loader tạo Rune còn thiếu từ config theo migration. Config rune: id, name, unlock_cost, base_period, base_upgrade_cost, base_power, visual_id; màu và asset nằm trong TRES; các số lớn dùng chuỗi scientific. Validate ID duy nhất, giá không âm, period dương, reference tồn tại, version hợp lệ. Không silently fallback nếu config lỗi; báo lỗi rõ. Derived stats không lưu, tính lại sau load/reset.

## 4. Simulation
Fixed step 250ms, accumulator từ monotonic clock khi online. Production tính theo GDD; batch cycles, không loop mỗi vòng. Phase và cycles dùng float chỉ trong phạm vi an toàn; nếu speed vượt precision của float, dùng BigNumber cho cycle count và quy ước phase=0 khi phần lẻ không còn biểu diễn được. Giới hạn speed hợp lệ trong MVP và test boundary. UI render độc lập, refresh số 4–10Hz, animation orbit dùng phase nội suy, giảm motion khi cần. Không phụ thuộc FPS để sinh tài nguyên.
Offline: elapsed=max(0,min(now-saved_at,28800)); dùng cùng simulation tick, giữ remainder; tối đa 115200 ticks, chạy chunk có progress UI, khóa command trong lúc catch-up. Chỉ commit state và timestamp mới khi hoàn tất; nếu app bị kill giữa chừng, load lại snapshot cũ. Benchmark trên Android trước khi tối ưu bằng công thức gần đúng; mọi approximation phải có test sai số. MVP không automation offline.

## 5. Commands và reset
API dự kiến: buy_rune(id), buy_levels(id, mode), ascend(id), preview_rebirth(), rebirth(), buy_soul_upgrade(id), set_resonance(pairs), get_snapshot(). Trả Result có ok/error_code/message; validate trước mutation, transaction logic đồng bộ, không await giữa mutation. ResetPolicy áp dụng matrix GDD, không dùng reset toàn bộ object tùy tiện. Signals state_changed, milestone_reached, reset_completed, save_failed; batch state_changed để tránh spam.

## 6. Persistence
user://save.json + save.tmp + save.bak. Serialize snapshot, ghi tmp, flush/close, validate đọc lại, giữ backup hợp lệ trước khi replace; kiểm tra lỗi rename và phục hồi backup nếu main hỏng. Không tuyên bố atomic tuyệt đối trên mọi filesystem. Autosave 30s, sau reset, khi app pause; load/migrate trước offline. Timestamp UTC Unix; clock rollback không sinh reward âm; offline cap giảm tác động clock chỉnh tay, không phải anti-cheat. Không ghi đè save version mới hơn app. Local save không chứa thông tin cá nhân.

## 7. Testing và quality
Headless test runner (GDScript SceneTree hoặc GUT nếu được duyệt). Unit: BigNumber, cost/bulk, production, resonance, reset, migration. Integration: deterministic state với fake clock, offline vs online cùng tick, save corruption recovery, app pause/resume. UI smoke test Android portrait, safe area, touch targets, font scaling. Benchmark 10 Rune + offline 8h, theo dõi FPS và memory; mục tiêu 60 FPS thiết bị trung bình, chưa đo thực tế. Từ MVP2 kiểm tra hẹp mỗi AS theo AGENTS.md; chạy benchmark và QA tích hợp ở AS-024; AS-012 chỉ kiểm contract và ranh giới an toàn/khả thi tối thiểu. Không thêm dependency nếu không có lý do rõ ràng.

## 8. Data contract (DATA_DESIGN.md)
Follow `DATA_DESIGN.md`: JSON gameplay/config/save; typed TRES presentation; TSCN scenes. ConfigService validates and caches typed definitions before simulation; visual repository separate from domain. Preserve existing BigNumber save format m/e and scientific string config. Include JSON and dynamically loaded resources in export; verify exported build. No per-tick file parsing.

## 9. Runtime and quality (MODULAR_ARCHITECTURE.md, CODE_QUALITY.md)
Use the explicit start-of-tick income → cycle/power/mastery → derived stats/events order in MODULAR_ARCHITECTURE.md, identical online/offline. Events are post-commit notifications, not transaction orchestration. Do not change save schema merely because state is composed. Architecture and CI gates in CODE_QUALITY.md are required before merge, alongside owner approval per GIT_WORKFLOW.md.
