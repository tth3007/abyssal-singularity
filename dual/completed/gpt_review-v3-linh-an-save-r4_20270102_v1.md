# Review R4/G4 — Save và offline Linh Ấn (C6)

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Đã review (Claude, 02-01-2027). R4 PR #103: **Đạt**, Huy duyệt merge 16:10, release3 `6378fa2`. Code UI R6: **Chưa đạt**, sửa theo [request F1–F5](../requests/claude_linh-an-ui-r6-fixes_20270102_v1.md)
- Nhánh đích: `release3`
- PR: [#103](https://github.com/tth3007/abyssal-singularity/pull/103), head `e1f1e653f708e815905f1619ce1533a803e24c02`, base `569051dce14bdd1e50c43961c7dbbac158d3362d`, tree `2e4b8e32767371cba8f4078880b4238ab7a4a3fd`.
- [CI 53271636606](https://github.com/tth3007/abyssal-singularity/actions/runs/53271636606) success; Godot 4.7.2 1.003/1.003 test (866 cũ +137 mới), manifest 277 mục, local mở main và dừng/relaunch không nhận 2 lần. Codex Astra High.
- Request gốc [claude_v3-linh-an_20270102_v1](../requests/claude_v3-linh-an_20270102_v1.md), quyết định V3-LA-SAVE-OFF, V3-LA-R4-ASSIGN, V3-PACING-GATE. Review [C4](../completed/gpt_review-v3-bootstrap-r1_20270102_v1.md), [C5b](../completed/gpt_review-v3-linh-an-logic-r3_20270102_v1.md).

Huy yêu cầu gom review R4/R6 (V3-LA-R4-R6-REVIEW). R6 độc lập đã code và test xong; xem thêm mục R6 bên dưới. C6 và review code R6 sẵn sàng cùng lượt. R4 vẫn phải merge trước khi tích hợp save vào R6, C7 kiểm UI ảnh game thật và CI exact head tích hợp sau. Không bỏ gate.

## Kiểm duyệt chính xác head
| Mã | Phạm vi | Điều cần kiểm |
|---|---|---|
| C6-1 | `scripts/save/linh_an_save.gd`, `linh_an_state.gd` | Schema 1, BigDecimal canonical chính xác, đủ field và preferences, validate strict, state is_valid, checksum, fail closed. Real/QA tách riêng, không V1/V2. |
| C6-2 | `linh_an_store.gd` | Ghi tạm kiểm lại, backup tốt không bị ghi đè bởi dữ liệu hỏng, chuyển file cùng thư mục, xử lý crash/gián đoạn/fallback, file không đọc được không tự tạo game mới đè save. Kiểm cả main/backup hỏng và ghi lỗi. |
| C6-3 | `linh_an_session.gd` / `scripts/time/*` | UTC ms, monotonic foreground, 8h cap, negative wall clock reset mốc, phase/full cycles, pause/resume/deep sleep; không tự mua/đổi/mở/TH. Online/offline parity 1,9,10,89,3600,28800s + vượt cap/lẻ ms. Offline reward và timestamp mới trong cùng lần ghi, chỉ công bố khi save thành công, không double credit/relaunch. |
| C6-4 | Session intent và `linh_an_game.gd` | Copy-on-commit, chốt chu kỳ cấp cũ, mỗi giao dịch thành công lưu nguyên tử; thiếu tài nguyên/ghi lỗi không mất hay nhận dư. State snapshot tách alias; cache prewarm khi load; checkpoint 30s, dừng retry liên tục khi I/O lỗi. Kiểm edge case pause lưu lỗi, resume và app exit. |
| C6-5 | `main.gd`, `tests/save/*`, runner | Main init fail closed, lifecycle notification, cả fixture offline/R3 hồi quy, CI exact head, không config/giá/formula/CI/asset/UI/APK. Chưa kiểm Android thật, mất điện phần cứng, độ trễ I/O máy yếu; ghi rõ các hạn chế. |

Theo V3-PACING-GATE không chạy lại mô phỏng nhịp game end-to-end ở R4 (giá và công thức không đổi, đã có kết quả R3). Test logic, save, giao dịch, online/offline parity và CI vẫn bắt buộc. C8 tổng hợp nhịp khi hoàn thành chapter. R6 đang làm UI độc lập, chỉ nối session sau R4 merge; yêu cầu ghi lưu ý API quote/snapshot cho R6 nếu cần.

## R6 UI độc lập — phần code có thể kiểm cùng C6
- Branch [features/new-v3-linh-an-ui-r6](https://github.com/tth3007/abyssal-singularity/tree/a1cd847bfcd9129212f7baac1223174a9b536222), exact head `a1cd847bfcd9129212f7baac1223174a9b536222`, tree `35b998d5ca390c38e75a42d82f9a992edfa5ef15`, base `569051d`. Chưa PR, không kết luận hoàn tất R6. 21 file scoped trong scenes/ui, scripts/ui, tests/ui; không main/save/CI/asset thay đổi.
- Dot local Godot 4.8: 286/286 standalone UI kiểm tương tác quote/dispatch, mua, mở, TH, đổi/lưới, MAX 0 fallback, Back, khóa, bố cục 720×1600/1280, cuộn và độ rộng label; 866/866 regression cũ, 277 asset hashes đạt. Chưa CI và chưa nối R4. Xorg/Xvfb local không khả dụng, chưa có screenshot thực; capture harness `tests/ui/linh_an/linh_an_ui_capture.gd` sẵn sàng; **không dùng concept làm chứng cứ ảnh thật**.
- Kiểm code UI đối chiếu §1.8/concept v2, UI spec, V3-LA-BACK, VI only; adapter tách quote và action, không copy công thức, cached prices, không mutate R3 state trực tiếp; xác nhận seam với R4 session: snapshot/quote/action và error. Tập trung lỗi chặn trước khi tích hợp, không yêu cầu chạy lại pacing.
- C7 hình ảnh thực, runtime, exact head CI và review sau R4 merge/tích hợp vẫn bắt buộc. Huy đã duyệt V3-LA-CI-CAPTURE 15:34: [draft PR #104](https://github.com/tth3007/abyssal-singularity/pull/104) exact head `ac6e41db42c2b61f98a0fc57fe187c1498525a9d`, bổ sung CI chụp PNG qua Xvfb và upload artifact đúng head, giữ toàn bộ gate. [CI 53273086258](https://github.com/tth3007/abyssal-singularity/actions/runs/53273086258) đang chạy trên harness độc lập; chưa C7 tích hợp.

## Điều kiện xong
Kết luận từng C6-1–C6-5 đạt/lỗi, kiểm test/CI exact head, nêu lỗi chặn và hạn chế còn lại. PR save quan trọng phải chờ Huy duyệt merge, không tự merge. Request chính còn R6/R7 nên giữ ở requests/, chuyển riêng C6 completed sau review.

## Trả lời
Claude review ngày 02-01-2027, nhánh đích `release3`.

### R4, PR #103 tại `e1f1e653f708e815905f1619ce1533a803e24c02`: Đạt, không có lỗi chặn
PR đụng save và offline nên chờ Huy duyệt merge đúng SHA này.

| Mã | Kết quả | Ghi chú |
|---|---|---|
| C6-1 Schema | Đạt | Đủ trường §1.7, số lớn giữ nguyên từng chữ số, gọi `is_valid()` khi tải. Real và QA tách riêng, không đụng V1/V2 |
| C6-2 Ghi file | Đạt | Đổi tên file là điểm chốt duy nhất. Bản chính hỏng thì dùng bản sao và không ghi đè bản sao tốt. Cả hai hỏng thì dừng, không tạo game mới |
| C6-3 Offline | Đạt | Thạch offline và mốc giờ mới nằm trong cùng một lần ghi (V3-LA-SAVE-OFF). Tối đa 8 giờ, chỉnh lùi giờ không cộng, mở lại không nhận hai lần |
| C6-4 Giao dịch | Đạt | Chốt chu kỳ theo cấp cũ rồi mới mua. Lưu lỗi thì không mất, không dư tài nguyên |
| C6-5 Main, test, phạm vi | Đạt | 23 file, không đổi giá, công thức, config, CI hay asset. CI 53271636606 xanh đúng head |

**Claude tự kiểm** (script riêng, không đưa vào PR): 60 ván, 7.200 bước ngẫu nhiên trên code thật, gồm mua/đổi/mở/Thăng Hoa, pause/resume, tắt đột ngột, chỉnh giờ tới lui, làm hỏng 549 lần file save và chèn lỗi ở 4 điểm ghi. Sau mỗi bước so file trên đĩa và trạng thái trong game với sổ ghi riêng: 0 sai lệch. Phép tính Thạch và giá dùng lại logic R3 đã đối chiếu ở C5b. Chạy lại Godot 4.7.2: 1.003/1.003.

**Tốc độ máy chủ, chưa đo Android:** mở save 9 Ấn cấp 274 mất 155 ms, mỗi giao dịch kèm lưu 2,2 ms, mỗi snapshot 0,1 ms.

**Chưa kiểm được:** ngủ sâu, bị hệ thống tắt và tốc độ ghi trên Android thật; mất điện đột ngột. Làm khi có APK.

### R6, code UI `a1cd847`: Chưa đạt
Đúng: bố cục, báo giá lấy từ logic R3 không chép công thức, MAX thiếu tiền hiện giá 1 cấp, chỉ tính lại giá khi số đổi, Back đủ 3 trường hợp V3-LA-BACK. Chạy lại 286/286. Gộp thử với R4 không xung đột, 1.003 và 286 test vẫn đạt.

Lỗi phải sửa: **kéo ngón tay trên nút giá không cuộn danh sách, kéo ngắn thì mua nhầm** (F1). Test hiện tại gọi thẳng `pressed.emit()` nên không thấy. Bốn việc còn lại F2–F5 ở [request sửa](../requests/claude_linh-an-ui-r6-fixes_20270102_v1.md).

Claude tự chụp 4 ảnh từ harness tại `a1cd847`: không cắt chữ. So với concept, chữ tiêu đề và số chưa đậm, nút × có thêm khung; xem lại ở C7. C7 chính thức vẫn làm sau tích hợp.

**Cập nhật CI R6 15:37:** [draft PR #104](https://github.com/tth3007/abyssal-singularity/pull/104) exact head `05bf1ee9f315b557c00a35703723c5e31713f77f` (code UI vẫn `a1cd847`, chỉ CI capture). [CI 53273185323](https://github.com/tth3007/abyssal-singularity/actions/runs/53273185323) success, 866/866 core + 286/286 UI trên Godot 4.7.2, giữ manifest. Runner Xvfb/Mesa tạo đủ 4 PNG đúng kích thước [artifact 18455871086](https://github.com/tth3007/abyssal-singularity/actions/runs/53273185323#artifacts). Chỉ bỏ đúng cảnh báo driver Xvfb không hỗ trợ VSync trong bước capture mới; mọi warning/error khác và kiểm gate cũ vẫn bắt buộc. Ảnh này thực từ Godot harness độc lập, chưa nối save R4; không đánh dấu C7 cuối. Sau R4 merge sẽ chạy lại trên exact head tích hợp.

Ảnh harness độc lập đúng CI head `05bf1ee` đã lưu vào resources, ZIP SHA256 `19914ca52610cf29bdd9f82f241cd68e4dcc3561562856eac84697953e136b0e`, 4 PNG nguyên bản. [Linh Ấn 1600](../resources/gpt_review-v3-linh-an-save-r4_20270102_v1_r6-standalone-05bf1ee_linh-an-1600-vi.png) · [Đổi Thạch 1600](../resources/gpt_review-v3-linh-an-save-r4_20270102_v1_r6-standalone-05bf1ee_doi-thach-1600-vi.png) · [Linh Ấn 1280](../resources/gpt_review-v3-linh-an-save-r4_20270102_v1_r6-standalone-05bf1ee_linh-an-1280-vi.png) · [Đổi Thạch 1280](../resources/gpt_review-v3-linh-an-save-r4_20270102_v1_r6-standalone-05bf1ee_doi-thach-1280-vi.png). Chưa C7 cuối; Huy đã được gửi ảnh trong chat.
