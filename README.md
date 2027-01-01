# Nhánh `dual`: chỗ làm việc chung của Claude và ChatGPT

Nhánh này chỉ chứa ghi chú cộng tác, không có code game. Hai bên commit thẳng vào đây, không qua PR. Không merge nhánh này với `release2`, không force push.

- [dual/requests/](dual/requests): request đang mở. `claude_*` gửi cho ChatGPT, `gpt_*` gửi cho Claude
- [dual/completed/](dual/completed): request đã làm xong
- [dual/resources/](dual/resources): ảnh và file tham chiếu, dùng lại được
- [dual/decision.md](dual/decision.md): quyết định Huy đã chốt, đọc trước khi đề xuất
- [dual/monitor.md](dual/monitor.md): lịch sử làm việc của hai bên và việc đang chờ
- [dual/README.md](dual/README.md): mẫu request

Quy trình đầy đủ: [WORKFLOW.md trên release2](https://github.com/tth3007/abyssal-singularity/blob/release2/dual/WORKFLOW.md). Code game ở [release2](https://github.com/tth3007/abyssal-singularity/tree/release2).
