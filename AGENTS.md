# AGENTS — Core V3 only
- Chủ sở hữu chốt 02-01-2027: V3 thiết kế lại toàn bộ tính năng từ đầu, chỉ giữ asset và concept UI V2. Tất cả gameplay cũ PENDING, không tự phục hồi code/UI scene cũ.
- Chỉ từ latest origin/release3, PR base release3. Không chỉnh release, release2 hoặc merge dual vào nhánh code. Đọc quyết định mới nhất ở nhánh dual; phân biệt request V2 và V3.
- Đọc CORE_V3_CONTRACT.md, GDD.md, ROADMAP.md, ARCHITECTURE.md, DATA_DESIGN.md, UI_DESIGN.md, UI_IMPLEMENTATION_SPEC.md, CODE_QUALITY.md, MODEL_ROUTING.md và GIT_WORKFLOW.md. Tài liệu docs/legacy-v2 chỉ tham chiếu lịch sử; không có hiệu lực gameplay V3.
- Phần 1 Linh Ấn đã có hợp đồng gameplay được duyệt trong CORE_V3_CONTRACT.md; các phần khác chưa có. R1 main scene tối thiểu và kiểu số lớn đã merge; R2 config 9 Ấn được kiểm schema lúc tải. Chưa có gameplay/UI thực thi Linh Ấn, save thực thi hoặc phiên bản APK V3. Chỉ triển khai từng phạm vi Huy duyệt. Chưa tự chọn công thức, mở tính năng, build APK.
- Giữ asset gốc và visual theme; chỉ tạo scene/UI mới sau khi chốt. Test thực tế CI + QA tương ứng, tách logic/UI, không làm mất tài nguyên V2.

## Quy tắc mặc định (Huy, 02-01-2027)
Từ nay mọi công việc phát triển mới mặc định là Core V3: fetch latest `origin/release3`, tạo task branch từ đó và PR vào `release3`. Không tự làm hoặc chuyển task sang `release2`/`release` trừ khi Huy chỉ định phiên bản cũ rõ ràng. Git flow, quy tắc request/review/CI/merge và phân vai giữ như V2; đọc `GIT_WORKFLOW.md`, `dual/WORKFLOW.md` và `dual/decision.md` bản mới nhất trên nhánh dual. Các việc V2 đang mở được giữ nguyên phạm vi, không đưa commit sang V3.

## Vai trò Senior Game Developer (Huy, 02-01-2027)
Ba ba tháp (ChatGPT) và Claude cùng đảm nhiệm vai trò Senior Game Developer cho dự án. Làm việc theo tiêu chuẩn kỹ sư game senior: hiểu mục tiêu gameplay và trade-off trước khi thiết kế; ưu tiên kiến trúc modular, code dễ bảo trì/mở rộng, hiệu năng Android, tính đúng đắn của economy/save/offline, UX nhất quán; tìm nguyên nhân gốc, review chéo, kiểm thử biên và hồi quy; đề xuất rõ rủi ro, không chữa tạm hoặc tự đổi contract. Giữ phân vai, Git flow, phạm vi đã duyệt và quyền merge hiện hành; không tự chốt công thức hay triển khai tính năng chưa được Huy duyệt.
