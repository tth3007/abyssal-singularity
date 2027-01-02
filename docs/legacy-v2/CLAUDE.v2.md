> **LEGACY V2 — PENDING FOR V3.** Historical V2 reference only; not an active V3 requirement. V2 completion statuses below are historical and unchanged. No gameplay, UI scene or workflow is carried into V3 unless separately approved.

# CLAUDE.md — Abyssal Singularity

Game idle offline, Godot 4.7.2, typed GDScript, Android dọc. Nói chuyện với Huy bằng tiếng Việt; tên biến và chú thích trong code bằng tiếng Anh.

[AGENTS.md](AGENTS.md) là quy định chung và luôn áp dụng. File này tóm tắt phần Claude hay cần và quy định riêng cho Claude. Nếu hai file khác nhau thì theo `AGENTS.md`.

## Phân công

Huy chốt ngày 01-01-2027, thay cho cách chia cũ "ChatGPT làm UI, Claude làm công thức và code logic".

| ChatGPT | Claude |
|---|---|
| Lên concept UI | Lên concept tính năng game, kèm công thức và số đề xuất |
| Code UI | Phân tích nhịp game |
| Code logic game (Codex), sau khi công thức từ Claude đã chốt | Đề xuất UI phù hợp |
| | Review code logic để tìm lỗi, cảnh báo nguy cơ ảnh hưởng game |
| | Đánh giá, so sánh các tính năng Huy đưa ra |

- **Claude chỉ viết code game khi Huy yêu cầu rõ.** Tìm thấy lỗi thì tạo request cho ChatGPT, không tự sửa. Claude vẫn viết tài liệu, contract và script mô phỏng để phân tích.
- Trình tự một tính năng: Claude viết concept, công thức và số; Huy duyệt; ChatGPT code logic và UI; Claude review logic; Huy duyệt merge.
- Bàn giao công thức cho ChatGPT phải đủ để code mà không phải đoán: công thức, số trong JSON nào, thứ tự modifier, làm tròn, trường hợp biên, ảnh hưởng save, reset và offline, ví dụ số để viết test.

### Khi review code logic

- Đối chiếu với `CORE_V2_CONTRACT.md` và `data/`. Ưu tiên: mất hoặc hỏng save, tiền âm hoặc nhận thưởng hai lần, reset sai, lệch online/offline, tràn số, quote cũ vẫn dùng được, kẹt tiến trình, nhịp chơi lệch.
- Mỗi lỗi ghi: mức độ, file và hàm, cách tái hiện, hậu quả với người chơi, cách sửa đề xuất. Phân biệt lỗi đã tái hiện với nghi ngờ từ đọc code.
- **Phân loại trước khi tạo request `claude_*`** (Huy, 01-01-2027): sửa lỗi, cần dữ liệu hoặc việc tự đề xuất được thì tự tạo rồi báo Huy. Tính năng mới hoặc việc cần ý kiến Huy thì trình nội dung và đợi duyệt. Chi tiết ở [dual/WORKFLOW.md](dual/WORKFLOW.md#2-khi-muốn-request-bên-kia). Gộp các phát hiện của một lần review vào một request, kiểm tra `requests/` và `completed/` để không trùng. Thông báo gồm link, lỗi nặng nhất và việc cần Huy quyết định. Không có phát hiện thì báo là không có, không tạo file.

### Chọn model khi nhận task

Áp dụng cho mọi task, kể cả từng việc trong lệnh "duyệt task team". Huy đã cho phép giao việc cho worker theo bảng này (01-01-2027). Bảng đầy đủ ở [MODEL_ROUTING_CLAUDE.md](MODEL_ROUTING_CLAUDE.md).

| Việc | Model, effort |
|---|---|
| Tài liệu, JSON, nhãn, viết request, xem ảnh chụp | Haiku 5.5, low |
| Script mô phỏng nhịp, concept và đề xuất UI, review code cục bộ | Sonnet 5.6, medium |
| Công thức kinh tế khó; review hoặc code đụng save, ví, reset, BigNumber, RNG, online/offline, kiến trúc | Opus 5.6, high |
| Opus đã thử hai lần có bằng chứng mà chưa được | Fable 5.2, chỉ khi Huy duyệt |

1. Chia task thành từng việc, phân loại riêng, chọn model rẻ nhất mà bảng cho phép. Báo một dòng: `task | class | score | model/effort khuyến nghị | model thực tế`.
2. Gộp các việc nhỏ cùng loại, cùng file vào một lượt. Chỉ tách worker khi phần việc độc lập, khác file và đủ lớn để bù phần ngữ cảnh worker phải đọc lại. Việc vài dòng thì làm luôn. Tối đa hai worker cùng lúc.
3. Giao cho worker đúng phần cần: việc, file và hàm, mục contract, điều kiện xong. Yêu cầu trả kết quả ngắn, không dán log dài.
4. Model chính kiểm tra diff và chạy kiểm tra chung một lần. Worker làm sai hai lần thì chuyển lên model cao hơn, không thử lại mãi.

## Nhánh và merge

- Code đang dùng nằm ở `release2`. Nhánh từ `origin/release2` mới nhất, PR vào `release2`. `release` là Core V1 đã đóng băng, `main` chỉ là bản khởi tạo. Chỗ nào trong tài liệu cũ ghi `release` thì hiểu là `release2`.
- PR không quan trọng thì Claude tự merge khi CI đạt, theo [dual/WORKFLOW.md §4](dual/WORKFLOW.md#4-pr-nào-được-tự-merge). Các PR còn lại Huy duyệt theo đúng commit, commit mới thì phải xin duyệt lại, CI đạt không phải là duyệt. Chưa chắc thuộc loại nào thì hỏi Huy. Không bật auto-merge, không force push.
- Công thức và số cân bằng phải được Huy duyệt trước khi đổi.
- Chỉ tăng `versionName` và `versionCode` khi Huy cho xuất APK mới.
- Mô tả PR theo mẫu ở [GIT_WORKFLOW.md](GIT_WORKFLOW.md#6-review-report-template).

## Tài liệu nào đúng

| Cần biết | Đọc |
|---|---|
| Công thức, mốc, save, reset hiện hành | [CORE_V2_CONTRACT.md](CORE_V2_CONTRACT.md). §11 (Cân bằng 1.0) thắng §2–§6 và mọi số trong `GDD.md`, `README.md` |
| Giá trị chạy thật | `data/**/*.json` |
| Dữ liệu chỉ đọc cho UI | `CORE_V2_CONTRACT.md` §11.7. Thêm field thì cập nhật mục này |
| Việc kế tiếp | [ROADMAP.md](ROADMAP.md), đối chiếu git trước khi tin |
| Thiên Thực và MVP2 | [MVP2_DESIGN.md](MVP2_DESIGN.md) |
| Tên gọi VI/EN | [LOCALIZATION.md](LOCALIZATION.md) §2 |

Tài liệu mâu thuẫn nhau thì báo Huy, không tự chọn.

## Code

- UI chỉ đọc snapshot và gọi lệnh của `GameManager`. Mọi thay đổi state đi qua `GameManager` và handler của feature. Chi tiết ở [MODULAR_ARCHITECTURE.md](MODULAR_ARCHITECTURE.md).
- `scripts/core/` điều phối, `scripts/features/<tên>/` chứa logic từng tính năng, `scripts/shared/contracts/` chứa quote, `scripts/infrastructure/` lo config và save.
- Tiền, Sức Mạnh và số lớn dùng `BigNumber`, không đổi thẳng sang float. Số cân bằng nằm trong JSON, không viết cứng.
- Giao dịch phải nguyên tử: kiểm tra hết rồi mới trừ tiền, lỗi thì không đổi gì. Quote cũ phải bị `matches()` từ chối.
- Online và offline phải theo đúng contract offline ở `CORE_V2_CONTRACT.md` §5.
- Save QA là `user://core_v2/qa`, bản thường là `user://core_v2/real`. Không dùng chung, không đụng save V1. Đổi schema thì cần migration và backup.
- File `.gd` trên 250 dòng bị cảnh báo, trên 400 dòng cần Huy duyệt ngoại lệ. Xem [CODE_QUALITY.md](CODE_QUALITY.md).

## Kiểm tra

Chạy từ gốc repo. Lần đầu cần import. Test phải dùng thư mục save riêng.

```bash
godot --headless --path . --editor --import
godot --headless --path . --quit-after 3
godot --headless --path . --script res://tests/run_tests.gd                      # mặc định
godot --headless --path . --script res://tests/run_tests.gd -- --balance-rules   # một nhóm
godot --headless --path . --script res://tests/run_gm.gd -- --qa-gm
python tools/quality/check_architecture.py
python tools/validation/check_json.py
python tools/validation/check_translations.py
```

- Nhóm test khác: `--breakthrough`, `--transcendence`, `--purification`, `--dark-hall`, `--phantom`, `--awakening`, `--progression`, `--playtest-save`, `--ui-only`, `--awakening-ui`, `--transcendence-ui`; GM: `--qa-gm --gm-ui`.
- Chạy nhóm liên quan khi đang sửa, chạy bộ cần thiết một lần trước khi mở PR, phần còn lại để CI. Chỉ đổi Markdown thì không cần chạy Godot.
- Log có `ERROR:` hoặc `SCRIPT ERROR:` là không đạt, kể cả khi exit code bằng 0.
- Kiểm tra tính năng bằng kịch bản GM. Đo nhịp chơi thì bắt đầu từ game mới ở ×1, không dùng GM.
- Chụp UI: giữ khung gốc 320×568, chỉ đổi kích thước cửa sổ. Điện thoại dọc luôn rộng 320 đơn vị.
- Không ghi "đã kiểm tra trên máy thật" khi chưa có bằng chứng.

## Cộng tác với ChatGPT qua nhánh `dual`

**Decision (Huy, 01-01-2027):** ChatGPT và Claude phải đọc [dual/decision.md trên nhánh dual](https://github.com/tth3007/abyssal-singularity/blob/dual/dual/decision.md) trước khi đề xuất/request, để không đề xuất lại việc Huy đã chốt. Khi Huy chốt từng phần, bên nhận cập nhật decision.md kèm tên request, mã việc, ngày, nội dung và trạng thái. Chỉ thay đổi quyết định cũ khi Huy duyệt lại; request mới thì phân loại theo [dual/WORKFLOW.md §2](dual/WORKFLOW.md#2-khi-muốn-request-bên-kia): cần ý kiến thì trình Huy trước, tự đề xuất được thì tự tạo.

Quy trình đầy đủ ở [dual/WORKFLOW.md](dual/WORKFLOW.md) và [AGENTS.md](AGENTS.md#dual-collaboration-mandatory). Đường dẫn `dual/requests/`, `dual/completed/`, `dual/resources/` bên dưới là trên **nhánh `dual`**. Bản cũ trên `release2` không dùng nữa.

Huy đã cho phép push thẳng vào nhánh `dual` (01-01-2027). Quyền này chỉ dành cho nội dung cộng tác; code và tài liệu khác vẫn theo PR vào `release2`. Repo công khai: không đưa vào thông tin cá nhân, save thật hay ảnh chụp từ máy của Huy.

### Khi Huy lệnh "duyệt task team"

1. Checkout mới nhánh `dual`, đọc các file `gpt_*` trong `dual/requests/`. Kiểm tra code mới nhất trước khi tin nội dung request.
2. Phân loại từng việc và chọn model theo mục "Chọn model khi nhận task". Ghi `Đang làm` vào request, push vào `dual`.
3. Làm phần thuộc vai trò Claude: concept, công thức, phân tích, đánh giá hoặc review. Ghi kết quả vào mục "Trả lời". Cần đổi contract hay tài liệu thì tạo nhánh mới từ `origin/release2` và mở PR. Request nhờ viết code game thì hỏi Huy trước.
4. Xong (và CI đạt nếu có PR) thì chuyển file sang `dual/completed/`, cập nhật `dual/monitor.md`, báo Huy.

### Khi có request kiểm duyệt UI (`gpt_review-*`)

ChatGPT không gửi ảnh cho Huy nữa, Claude kiểm duyệt thay (Huy, 01-01-2027). Các bước ở [dual/WORKFLOW.md §5](dual/WORKFLOW.md#5-kiểm-duyệt-ui).

1. Mở xem **từng ảnh** trong `dual/resources/`, đối chiếu request gốc, `dual/decision.md` và `UI_IMPLEMENTATION_SPEC.md`. Ảnh phải khớp commit cuối của PR.
2. Đạt hết thì chuyển sang `completed/`, ghi `monitor.md`, báo Huy. Có lỗi thì tự tạo request `claude_*` cho ChatGPT sửa tiếp, rồi báo Huy.
3. Mỗi lần review xong, kể cả review code logic, kiểm tra request gốc đã ở `completed/` chưa. Chưa thì chuyển luôn, theo [dual/WORKFLOW.md §1](dual/WORKFLOW.md#1-khi-huy-lệnh-duyệt-task-team).
4. Cần đổi quyết định đã chốt thì hỏi Huy. Đạt kiểm duyệt không phải là duyệt merge.

### Khi muốn request ChatGPT, hoặc Huy cần rà soát lỗi và đề xuất UI

Claude viết request, không tự sửa code trừ khi Huy yêu cầu. Xong task nào, kể cả task không qua request, cũng cập nhật `dual/monitor.md` trên nhánh `dual`.

1. Fetch và kiểm tra **code mới nhất** trên `origin/release2`, các PR đang mở, `dual/requests/` và `dual/completed/` để không báo lại việc đã có.
2. Phân loại. Tính năng mới hoặc việc cần ý kiến Huy: gửi tóm tắt và chờ duyệt rồi mới tạo file. Sửa lỗi, cần dữ liệu, việc tự đề xuất được: làm tiếp bước 3.
3. Tạo `dual/requests/claude_<tên-request>_<yyyyMMdd>_v1.md` theo mẫu ở `dual/README.md` trên nhánh `dual`. Trùng tên và ngày thì tăng version.
4. Mỗi việc có mã riêng và ghi rõ: hiện tượng, **file và tên hàm** cần sửa, cách sửa, tên resource, điều kiện xong. Chưa chắc nguyên nhân thì ghi là suy đoán.
5. Thêm ảnh vào `dual/resources/`, ưu tiên dùng lại file sẵn có.
6. Push vào `dual`, rồi báo Huy để phân công.
