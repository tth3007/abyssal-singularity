# Review R4/G4 — Save và offline Linh Ấn (C6)

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: TẠM CHỜ R6 UI độc lập xong để gom kiểm duyệt theo Huy 15:24 (V3-LA-R4-R6-REVIEW)
- Nhánh đích: `release3`
- PR: [#103](https://github.com/tth3007/abyssal-singularity/pull/103), head `e1f1e653f708e815905f1619ce1533a803e24c02`, base `569051dce14bdd1e50c43961c7dbbac158d3362d`, tree `2e4b8e32767371cba8f4078880b4238ab7a4a3fd`.
- [CI 53271636606](https://github.com/tth3007/abyssal-singularity/actions/runs/53271636606) success; Godot 4.7.2 1.003/1.003 test (866 cũ +137 mới), manifest 277 mục, local mở main và dừng/relaunch không nhận 2 lần. Codex Astra High.
- Request gốc [claude_v3-linh-an_20270102_v1](claude_v3-linh-an_20270102_v1.md), quyết định V3-LA-SAVE-OFF, V3-LA-R4-ASSIGN, V3-PACING-GATE. Review [C4](../completed/gpt_review-v3-bootstrap-r1_20270102_v1.md), [C5b](../completed/gpt_review-v3-linh-an-logic-r3_20270102_v1.md).

Huy yêu cầu chờ R6 dựng UI độc lập xong rồi gom review cùng lượt; chưa bắt đầu C6 khi R6 chưa sẵn sàng. R4 vẫn phải merge trước khi tích hợp save vào R6, C7 kiểm exact head tích hợp sau. Không bỏ gate.

## Kiểm duyệt chính xác head
| Mã | Phạm vi | Điều cần kiểm |
|---|---|---|
| C6-1 | `scripts/save/linh_an_save.gd`, `linh_an_state.gd` | Schema 1, BigDecimal canonical chính xác, đủ field và preferences, validate strict, state is_valid, checksum, fail closed. Real/QA tách riêng, không V1/V2. |
| C6-2 | `linh_an_store.gd` | Ghi tạm kiểm lại, backup tốt không bị ghi đè bởi dữ liệu hỏng, chuyển file cùng thư mục, xử lý crash/gián đoạn/fallback, file không đọc được không tự tạo game mới đè save. Kiểm cả main/backup hỏng và ghi lỗi. |
| C6-3 | `linh_an_session.gd` / `scripts/time/*` | UTC ms, monotonic foreground, 8h cap, negative wall clock reset mốc, phase/full cycles, pause/resume/deep sleep; không tự mua/đổi/mở/TH. Online/offline parity 1,9,10,89,3600,28800s + vượt cap/lẻ ms. Offline reward và timestamp mới trong cùng lần ghi, chỉ công bố khi save thành công, không double credit/relaunch. |
| C6-4 | Session intent và `linh_an_game.gd` | Copy-on-commit, chốt chu kỳ cấp cũ, mỗi giao dịch thành công lưu nguyên tử; thiếu tài nguyên/ghi lỗi không mất hay nhận dư. State snapshot tách alias; cache prewarm khi load; checkpoint 30s, dừng retry liên tục khi I/O lỗi. Kiểm edge case pause lưu lỗi, resume và app exit. |
| C6-5 | `main.gd`, `tests/save/*`, runner | Main init fail closed, lifecycle notification, cả fixture offline/R3 hồi quy, CI exact head, không config/giá/formula/CI/asset/UI/APK. Chưa kiểm Android thật, mất điện phần cứng, độ trễ I/O máy yếu; ghi rõ các hạn chế. |

Theo V3-PACING-GATE không chạy lại mô phỏng nhịp game end-to-end ở R4 (giá và công thức không đổi, đã có kết quả R3). Test logic, save, giao dịch, online/offline parity và CI vẫn bắt buộc. C8 tổng hợp nhịp khi hoàn thành chapter. R6 đang làm UI độc lập, chỉ nối session sau R4 merge; yêu cầu ghi lưu ý API quote/snapshot cho R6 nếu cần.

## Điều kiện xong
Kết luận từng C6-1–C6-5 đạt/lỗi, kiểm test/CI exact head, nêu lỗi chặn và hạn chế còn lại. PR save quan trọng phải chờ Huy duyệt merge, không tự merge. Request chính còn R6/R7 nên giữ ở requests/, chuyển riêng C6 completed sau review.

## Trả lời
Claude cập nhật tại đây.
