> **LEGACY V2 — PENDING FOR V3.** Historical V2 reference only; not an active V3 requirement. V2 completion statuses below are historical and unchanged. No gameplay, UI scene or workflow is carried into V3 unless separately approved.

# Model routing cho Claude Code

Tài liệu bổ sung cho [MODEL_ROUTING.md](MODEL_ROUTING.md), dùng khi task chạy trên Claude Code. Phân loại task, điểm số, quy tắc leo thang, quy tắc QA và quy trình Git vẫn theo `MODEL_ROUTING.md`, `AGENTS.md` và `GIT_WORKFLOW.md`. File này chỉ đổi tên model và effort. Nhánh Core V2 nhắm `release2`.

Trạng thái: owner đã duyệt ngày 01-01-2027, áp dụng cho các task về sau. Chưa có số liệu chi phí thực tế. Ghi usage chỉ khi runtime cho xem, không bịa số.

## 0. Phân công giữa ChatGPT và Claude
Owner quyết định ngày 01-01-2027. Model và effort bên dưới chỉ áp dụng cho phần Claude làm; phần ChatGPT theo `MODEL_ROUTING.md`.

| Phần việc | Người làm |
|---|---|
| Concept UI; code UI: scene, component, theme, animation, asset, ảnh so sánh | ChatGPT |
| Code logic game (Codex), sau khi công thức từ Claude đã được owner duyệt | ChatGPT |
| Concept tính năng, công thức, phân tích nhịp game, mô phỏng, đề xuất UI | Claude |
| Review code logic, cảnh báo nguy cơ, đánh giá và so sánh tính năng của owner | Claude |

- Trình tự: Claude viết concept và công thức, owner duyệt, ChatGPT code, Claude review logic, owner duyệt merge.
- Claude chỉ viết code game khi owner yêu cầu rõ. ChatGPT không đổi công thức hay số cân bằng đã duyệt.
- Việc khác, như CI, tài liệu hay QA, theo người owner giao.

## 1. Tương ứng model
| Tuyến trong MODEL_ROUTING.md | Model Claude | ID | Ghi chú |
|---|---|---|---|
| Luna / Terra (routine, data, visual review) | Haiku 5.5 | `claude-haiku-5-5` | Docs, JSON, nhãn, review ảnh chụp |
| Sol (UI_BUILD, FEATURE, BALANCE script) | Sonnet 5.6 | `claude-sonnet-5-6` | Mặc định cho phần lớn task |
| Astra (CRITICAL) | Opus 5.6 | `claude-opus-5-6` | BigNumber, reset, save, RNG, giao dịch nguyên tử |
| Vượt Astra | Fable 5.2 | `claude-fable-5-2` | Chỉ khi Opus đã thử hai lần có bằng chứng mà vẫn không giải quyết được, và owner duyệt |

Chỉ dùng ID trong bảng, không tự đặt ID khác. Phiên hiện tại không tự đổi model. Nếu runtime không cho đổi model hoặc effort thì chỉ báo khuyến nghị và xin owner chọn, không khẳng định đã chuyển.

## 2. Effort
| Effort | Dùng cho |
|---|---|
| low | Markdown, JSON, nhãn, review ảnh đơn giản |
| medium | UI_BUILD và FEATURE có contract rõ |
| high | CRITICAL, hoặc khi điểm phân loại ≥ 4 |
| xhigh / max | Chỉ khi owner yêu cầu hoặc duyệt, kèm bằng chứng cần thiết |

Báo một dòng trước khi làm: `task ID | class | score | model/effort khuyến nghị | model thực tế nếu biết`.

## 3. Task còn lại
Theo mục 0, phần code của các task này do ChatGPT làm theo `MODEL_ROUTING.md`. Model Claude trong bảng dùng cho concept, công thức và review của task đó, hoặc khi owner giao code cho Claude.

| Task | Class | Mặc định | Leo thang |
|---|---|---|---|
| Docs, ROADMAP, đối chiếu PR | ROUTINE | Haiku 5.5 low | Sonnet nếu kiểm tra chéo contract phức tạp |
| AS-016 Phân Thân (logic) | FEATURE / HYBRID | Sonnet 5.6 medium | Opus 5.6 high thiết kế trước phần thứ tự tự động, ví, reset guard chưa chốt; rồi Sonnet triển khai |
| AS-016 UI | UI_BUILD | Sonnet 5.6 medium | Opus chỉ khi có vấn đề render hoặc hiệu năng chưa rõ nguyên nhân |
| AS-017 Thiên Thực, combat, Vàng/Mật Ấn/Cổ Phù | CRITICAL | Opus 5.6 high | Sổ cái kill, RNG, first-clear, migration |
| AS-017A Rương, kho, Trang Bị | CRITICAL | Opus 5.6 high (logic); Sonnet 5.6 medium (UI) | RNG lưu bền, kho nguyên tử |
| AS-017B Phân rã, Linh Năng | FEATURE | Sonnet 5.6 medium | Opus high nếu có rollback ví |
| AS-018 Cổ Vật thường, siêu cấp | FEATURE | Sonnet 5.6 medium | Opus khi đụng modifier order |
| AS-018A Cổ Vật hiếm, triệu hồi | CRITICAL | Sonnet 5.6 medium nếu tái dùng hạ tầng RNG/giao dịch của AS-017/017A; nếu không thì Opus 5.6 high | Mảnh theo ID, bảo hiểm 10 lượt, nguyên tử |
| AS-019 Hiến Tế | FEATURE / CRITICAL | Sonnet 5.6 medium | Opus high có chủ đích nếu liên quan cap, ví, reset |
| AS-020 UI tầng cao | UI_BUILD | Sonnet 5.6 medium | Tách 2–3 PR chỉ khi quá lớn và owner duyệt |
| AS-021 QA, cân bằng Huyết Vực | BALANCE | Sonnet 5.6 medium (script) | Opus high cho phân tích kinh tế khó; yêu cầu playtest đo thật |
| AS-022 / AS-023 Hàn Vực, Hư Không Giới | DATA / FEATURE | Haiku 5.5 low cho dữ liệu | Sonnet khi cần logic |
| AS-024 QA tích hợp, Android | QA / BALANCE | Sonnet 5.6 medium | Opus high cho regression nghiêm trọng |
| AS-011 / UI-003 QA thiết bị thật | QA | Theo thiết bị của owner | Không ghi đạt nếu không có bằng chứng thiết bị |
| Review ảnh chụp UI | VISUAL_REVIEW | Haiku 5.5 low–medium | Sonnet cho bố cục phức tạp |

## 4. Sửa logic đã merge
Mặc định ChatGPT sửa, Claude review. Bảng này dùng để chọn model khi Claude review, hoặc khi owner giao sửa cho Claude.

| Loại sửa | Model/effort |
|---|---|
| Lỗi cục bộ, không đụng save, ví, reset, BigNumber | Sonnet 5.6 medium |
| Đụng save, migration, ví, reset, RNG, BigNumber, online/offline parity, kiến trúc | Opus 5.6 high (CRITICAL ghi đè điểm số) |
| Thay công thức hoặc tham số đã duyệt (ví dụ TS1 thêm Thăng Hoa, ứng viên H=300) | Cần owner duyệt contract trước; sau đó Opus 5.6 high nếu đụng economy, Sonnet nếu chỉ là dữ liệu |
| Sửa CI đỏ | Model theo class của diff; sau 2 lần thử có mục tiêu vẫn lỗi thì dừng và đề xuất tuyến cao hơn |

Không tự sửa công thức hay số liệu cân bằng. Mọi thay đổi đó cần owner duyệt.

## 5. Quy trình UI
Áp dụng khi owner giao UI cho Claude. Mặc định UI do ChatGPT làm theo mục 0.

1. Owner đưa ý tưởng. Claude không có công cụ sinh ảnh, chỉ dựng wireframe HTML/SVG và xuất PNG để duyệt bố cục.
2. Concept art owner đã duyệt vẫn là chuẩn thị giác. Asset nghệ thuật mới là task riêng do owner cung cấp hoặc duyệt.
3. Sau khi duyệt mockup, ghi đặc tả vào Markdown (Haiku low), rồi làm UI trong Godot (Sonnet medium). Dùng component, theme và asset sẵn có.
4. Một lượt review ảnh chụp cho các màn đã đổi, rồi PR nhắm `release2`. Ma trận viewport và thiết bị đầy đủ chỉ ở cổng cuối MVP.

## 6. Quy tắc chung
- Khi nhận task, kể cả lệnh "duyệt task team", phân loại từng việc rồi chọn model rẻ nhất phù hợp trước khi làm. Cách chia việc cho worker ở [CLAUDE.md](CLAUDE.md#chọn-model-khi-nhận-task).
- Một task mỗi phiên. Tối đa một coordinator và hai worker độc lập. Không chạy song song chỉ để phân loại.
- Sau hai lần thử có mục tiêu thất bại thì dừng, tóm tắt bằng chứng, đề xuất tuyến cao hơn. Rủi ro hỏng dữ liệu hoặc invariant thì leo sớm hơn.
- Không dùng effort xhigh, max hay Fable mặc định. Cần owner duyệt.
- Giữ gate: CI bắt buộc đạt và owner duyệt đúng commit trước khi merge, trừ PR không quan trọng theo [dual/WORKFLOW.md §4](dual/WORKFLOW.md#4-pr-nào-được-tự-merge).
- Ví dụ log: `AS-016 | FEATURE | 4 | Sonnet 5.6 / medium | actual unknown | attempts 1 | usage unavailable | tests pending`.
