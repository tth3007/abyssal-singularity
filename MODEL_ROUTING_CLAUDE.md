# Model routing cho Claude Code

Tài liệu bổ sung cho [MODEL_ROUTING.md](MODEL_ROUTING.md), dùng khi task chạy trên Claude Code. Quy trình Git theo `AGENTS.md` và `GIT_WORKFLOW.md`, nhánh đích là `release3`. Cách chấm điểm phân loại chi tiết xem [MODEL_ROUTING.v2.md](docs/legacy-v2/MODEL_ROUTING.v2.md); chỉ dùng cách phân loại, không dùng nội dung gameplay V2.

Trạng thái: owner đã duyệt ngày 01-01-2027 làm quy tắc lâu dài, tiếp tục áp dụng cho Core V3. Chưa có số liệu chi phí thực tế. Ghi usage chỉ khi runtime cho xem, không bịa số.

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
| Tuyến trong MODEL_ROUTING.v2.md | Model Claude | ID | Ghi chú |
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

## 3. Task Core V3
Theo mục 0, phần code do ChatGPT làm. Model Claude dưới đây dùng cho concept, công thức và review, hoặc khi owner giao code cho Claude. Chưa có task gameplay V3 nào được chốt; khi [ROADMAP.md](ROADMAP.md) có task cụ thể thì phân loại theo bảng này.

| Loại việc | Mặc định |
|---|---|
| Tài liệu, JSON, nhãn, đối chiếu PR, review ảnh đơn giản | Haiku 5.5 low |
| Tính năng đã chốt contract, script cân bằng, review code cục bộ, bố cục phức tạp | Sonnet 5.6 medium |
| Save, ví, reset, số lớn, ngẫu nhiên, online/offline, kiến trúc, công thức kinh tế | Opus 5.6 high |
| Opus đã thử hai lần thất bại và owner duyệt | Fable 5.2 |

Bảng theo từng task V2 (AS-016 đến AS-024) nằm ở [bản V2](docs/legacy-v2/MODEL_ROUTING_CLAUDE.v2.md), chỉ dùng cho việc V2.

## 4. Sửa logic đã merge
Mặc định ChatGPT sửa, Claude review. Bảng này dùng để chọn model khi Claude review, hoặc khi owner giao sửa cho Claude.

| Loại sửa | Model/effort |
|---|---|
| Lỗi cục bộ, không đụng save, ví, reset, BigNumber | Sonnet 5.6 medium |
| Đụng save, migration, ví, reset, RNG, BigNumber, online/offline parity, kiến trúc | Opus 5.6 high (CRITICAL ghi đè điểm số) |
| Thay công thức hoặc tham số đã duyệt | Cần owner duyệt contract trước; sau đó Opus 5.6 high nếu đụng economy, Sonnet nếu chỉ là dữ liệu |
| Sửa CI đỏ | Model theo class của diff; sau 2 lần thử có mục tiêu vẫn lỗi thì dừng và đề xuất tuyến cao hơn |

Không tự sửa công thức hay số liệu cân bằng. Mọi thay đổi đó cần owner duyệt.

## 5. Quy trình UI
Áp dụng khi owner giao UI cho Claude. Mặc định UI do ChatGPT làm theo mục 0.

1. Owner đưa ý tưởng. Claude không có công cụ sinh ảnh, chỉ dựng wireframe HTML/SVG và xuất PNG để duyệt bố cục.
2. Concept art owner đã duyệt vẫn là chuẩn thị giác. Asset nghệ thuật mới là task riêng do owner cung cấp hoặc duyệt.
3. Sau khi duyệt mockup, ghi đặc tả vào Markdown (Haiku low), rồi làm UI trong Godot (Sonnet medium). Dùng component, theme và asset sẵn có.
4. Một lượt review ảnh chụp cho các màn đã đổi, rồi PR nhắm `release3`. Ma trận viewport và thiết bị đầy đủ chỉ ở cổng cuối MVP.

## 6. Quy tắc chung
- Khi nhận task, kể cả lệnh "duyệt task team", phân loại từng việc rồi chọn model rẻ nhất phù hợp trước khi làm. Việc đủ lớn mới giao worker, đúng model và effort trong bảng.
- Một task mỗi phiên. Tối đa một coordinator và hai worker độc lập. Không chạy song song chỉ để phân loại.
- Sau hai lần thử có mục tiêu thất bại thì dừng, tóm tắt bằng chứng, đề xuất tuyến cao hơn. Rủi ro hỏng dữ liệu hoặc invariant thì leo sớm hơn.
- Không dùng effort xhigh, max hay Fable mặc định. Cần owner duyệt.
- Giữ gate: CI bắt buộc đạt và owner duyệt đúng commit trước khi merge, trừ PR không quan trọng theo [dual/WORKFLOW.md §4](dual/WORKFLOW.md#4-pr-nào-được-tự-merge).
- Ví dụ log: `V3-00x | FEATURE | 4 | Sonnet 5.6 / medium | actual unknown | attempts 1 | usage unavailable | tests pending`.
