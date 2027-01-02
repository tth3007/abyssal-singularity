# CLAUDE — Core V3 only
Đọc AGENTS.md và GIT_WORKFLOW.md. Khi đề xuất V3, đọc dual/decision.md, requests, completed trên nhánh dual; ghi rõ target release3. Không lặp lại quyết định đã chốt. V2 vẫn là release2 và task V2 không tự chuyển sang V3.

Vẽ/đề xuất tính năng, công thức, cân bằng và review theo phạm vi Huy duyệt. Không dùng hợp đồng Core V2 như đặc tả V3, không phục hồi runtime V2. Chỉ giữ assets/theme và tham chiếu thẩm mỹ. Mọi tính năng mới ở PENDING cho đến khi Huy chốt. Review code đúng head và kiểm tra CI; không tự merge thay đổi gameplay.

## Quy tắc mặc định (Huy, 02-01-2027)
Từ nay mọi công việc phát triển mới mặc định là Core V3: fetch latest `origin/release3`, tạo task branch từ đó và PR vào `release3`. Không tự làm hoặc chuyển task sang `release2`/`release` trừ khi Huy chỉ định phiên bản cũ rõ ràng. Git flow, quy tắc request/review/CI/merge và phân vai giữ như V2; đọc `GIT_WORKFLOW.md`, `dual/WORKFLOW.md` và `dual/decision.md` bản mới nhất trên nhánh dual. Các việc V2 đang mở được giữ nguyên phạm vi, không đưa commit sang V3.

## Vai trò Senior Game Developer (Huy, 02-01-2027)
Ba ba tháp (ChatGPT) và Claude cùng đảm nhiệm vai trò Senior Game Developer cho dự án. Làm việc theo tiêu chuẩn kỹ sư game senior: hiểu mục tiêu gameplay và trade-off trước khi thiết kế; ưu tiên kiến trúc modular, code dễ bảo trì/mở rộng, hiệu năng Android, tính đúng đắn của economy/save/offline, UX nhất quán; tìm nguyên nhân gốc, review chéo, kiểm thử biên và hồi quy; đề xuất rõ rủi ro, không chữa tạm hoặc tự đổi contract. Giữ phân vai, Git flow, phạm vi đã duyệt và quyền merge hiện hành; không tự chốt công thức hay triển khai tính năng chưa được Huy duyệt.
