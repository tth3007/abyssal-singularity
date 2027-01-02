# Monitor — lịch sử làm việc của Claude và ChatGPT

**Cách ghi (Huy, 01-01-2027):** làm xong một task, hoặc trạng thái đổi, thì bên làm cập nhật file này trong cùng lượt. Mỗi task một dòng ngắn: làm gì, chỉnh gì, PR nào. Việc chưa chỉnh hoặc đang chờ nằm ở mục "Đang mở", xong thì chuyển xuống "Lịch sử", dòng mới nhất ở trên. Chi tiết để trong request hoặc PR. Quyết định của Huy ghi ở [decision.md](decision.md), không chép lại ở đây.

## Đang mở

| Việc | Bên làm | Chưa xong phần nào | Đang chờ |
|---|---|---|---|
| Core V3 Phần 1 Linh Ấn ([roadmap](roadmap_chap1.md)) | ChatGPT / Claude | Phần 1 và H5 đã merge; [PR #114](https://github.com/tth3007/abyssal-singularity/pull/114) đóng gói QA 1.3.0/vc19 | Đã merge `dcfc281` sau [review đạt](completed/gpt_review-v3-android-qa-130_20270102_v1.md); [APK đã ký](https://github.com/tth3007/abyssal-singularity/actions/runs/53302613112); Huy cài và chơi thử trên Android thật |
| Chạm đúp "Thử lại" ở màn lỗi save đổi nhầm Ấn Tụ Linh ([request](requests/claude_v3-cham-dup-thu-lai_20270102_v1.md)) | ChatGPT | H6 chưa làm; rất nhẹ, không chặn APK | Huy phân công |

## Đã dừng (V2)

Huy dừng V2 lúc 15:16 ngày 02-01-2027 ([V2-STOP](decision.md)). Không làm tiếp các việc này trừ khi Huy yêu cầu lại.

| Việc | Bên làm | Trạng thái và phần chưa xong | Đang chờ |
|---|---|---|---|
| P7 Back trên Xiaomi (PR [#83](https://github.com/tth3007/abyssal-singularity/pull/83)) | ChatGPT / Huy QA | **Bỏ qua, V2 đã dừng.** Test mô phỏng đã đạt; chưa test Android thật | Không chờ gì (V2-STOP) |
| P1: hiện chi tiết từng hệ số Khuếch Đại, Lũy Thừa, Tốc Độ | Claude viết đặc tả, ChatGPT code | **Bỏ qua, V2 đã dừng.** Chưa làm, Huy đã hoãn | Không chờ gì (V2-STOP) |
| Chơi thử cân bằng 1.0 từ game mới ở ×1 | Huy | **Bỏ qua, V2 đã dừng.** Chưa làm. Theo dõi nhịp Tịnh Hóa phương án B (#92), giá Ám Điện và Phân Thân Thiên Phú, Tái Sinh (Auto MAX mới làm Nguyên Năng tích ít hơn) | Không chờ gì (V2-STOP) |
| Auto mở sau Dị Điểm (AUTO-LATE): Hồn Tuyền, Tái Sinh Vĩnh Hằng, sửa Phân Thân | Claude đề xuất, ChatGPT code nếu được duyệt | **Bỏ qua, V2 đã dừng.** Đã có đề xuất và mô phỏng, chưa duyệt phần nào. Khi chơi thử, để ý Phân Thân Tái Sinh có dừng ở Tái Sinh 1 hoặc 3 sau Đột Phá không (nghi ngờ từ đọc code, chưa tái hiện) | Không chờ gì (V2-STOP) |

## Lịch sử

### 02-01-2027

| PR | Bên làm | Đã làm, đã chỉnh |
|---|---|---|
| [#114](https://github.com/tth3007/abyssal-singularity/pull/114) | Claude | [Review đóng gói APK](completed/gpt_review-v3-android-qa-130_20270102_v1.md) tại `162de13`: đạt. Huy duyệt, merge release3 `dcfc281`. Huy mở quyền nhánh trong `qa-signing`, chạy lại job ký: đạt. [APK QA 1.3.0/vc19](https://github.com/tth3007/abyssal-singularity/actions/runs/53302613112) ký đúng certificate đã pin, SHA-256 `4cf40f39575eb646ad7715d98beb9812cc221a661c1f447b89616bf858c919e4`, tải được đến 01-02-2027. Chưa test Android thật |
| [#113](https://github.com/tth3007/abyssal-singularity/pull/113) | Claude | [Review H5](completed/gpt_review-v3-h5-offline-ack_20270102_v1.md) tại `9f8c5f4`: đạt, script tái hiện từ 11 lỗi còn 0, chạy lại đủ 4314 test. Huy cho tự merge, merge release3 `9e3a670`, chưa APK. Tìm thêm lỗi cũ H6 rất nhẹ, tạo [request sửa](requests/claude_v3-cham-dup-thu-lai_20270102_v1.md) |
| [#113](https://github.com/tth3007/abyssal-singularity/pull/113) | ChatGPT / Dot | H5 shared guard phiếu offline cuối, 36 tổ hợp/194 checks, UI + regression CI 4314/4314 tại `9f8c5f4`; [review](completed/gpt_review-v3-h5-offline-ack_20270102_v1.md), chưa merge/APK. |
| [#112](https://github.com/tth3007/abyssal-singularity/pull/112) | Claude | [Review H4](completed/gpt_review-v3-h4-popup-close_20270102_v1.md) tại `f05ac2d`: đạt, script tái hiện từ 8 lỗi còn 0, test UI 1518/1518. Huy cho tự merge, merge release3 `e3e3e95`, chưa APK. Tìm thêm lỗi cũ H5, tạo [request sửa](completed/claude_v3-cham-dup-nhan-thuong-offline_20270102_v1.md) |
| [#112](https://github.com/tth3007/abyssal-singularity/pull/112) | ChatGPT / Dot | H4 108 tổ hợp chạm thật, chặn trượt input/không kéo dài row guard; CI 4119/4119 tại `f05ac2d`; [review](completed/gpt_review-v3-h4-popup-close_20270102_v1.md). Chưa merge/APK. |
| [#111](https://github.com/tth3007/abyssal-singularity/pull/111) | Claude | [Review CT4 + H3](completed/gpt_review-v3-ct4-h3_20270102_v1.md) tại `593b15b`: đạt, 10 ảnh khớp concept, hết lỗi chạm đúp Thăng Hoa. Huy cho tự merge, merge release3 `628f4d9`. Cửu Cung và Tụ Linh xong (CT1–CT4), chưa APK. Tìm thêm lỗi cũ H4, tạo [request sửa](completed/claude_v3-cham-dup-dong-bang_20270102_v1.md) |
| [#111](https://github.com/tth3007/abyssal-singularity/pull/111) | ChatGPT / Dot | CT4 + H3a/H3b code/CI xanh 3563/3563 tại `593b15b`, 10 PNG mới vào resources; [review](completed/gpt_review-v3-ct4-h3_20270102_v1.md), chưa merge/APK. |
| [#110](https://github.com/tth3007/abyssal-singularity/pull/110) | Claude | [Review CT2–CT3](completed/gpt_review-v3-ct23-cuu-cung-tu-linh_20270102_v1.md) tại `d43d25d`: đạt; 12.000 bước ngẫu nhiên và 24 save cũ (bản chính, bản sao) không sai lệch. Huy duyệt, merge release3 `117ede7`, chưa APK |
| không có PR | Claude | Kiểm nút Thăng Hoa bằng chạm thật tại `63ef27b` và `d43d25d`: có lỗi chạm đúp. Chạm 2 mua luôn cấp, hoặc tự Thăng Hoa khi vừa lên cấp tối đa. Tạo [request sửa](completed/claude_v3-cham-dup-thang-hoa_20270102_v1.md) |
| [#110](https://github.com/tth3007/abyssal-singularity/pull/110) | ChatGPT / Codex Astra High | CT2–CT3 logic Cửu Cung/Tụ Linh, save schema3/migration, CI 3276/3276 exact head `d43d25d`; [review](completed/gpt_review-v3-ct23-cuu-cung-tu-linh_20270102_v1.md), chưa merge/CT4/APK. |
| [#109](https://github.com/tth3007/abyssal-singularity/pull/109) | Claude | [Review HD4 lần 2](completed/gpt_review-v3-hd4-h2b_20270102_v1.md) tại `94de796`: đạt, hết lỗi chạm đúp "Mở Ấn". Huy cho tự merge, merge release3 `63ef27b`. Phá Phong Ấn và Ấn Lệnh xong (HD1–HD4), chưa APK |
| [#109](https://github.com/tth3007/abyssal-singularity/pull/109) | ChatGPT / Dot | H2b sửa guard unlock → upgrade, 29 test chạm thật mới, local và CI 2965/2965 tại `94de796`; [review lần 2](completed/gpt_review-v3-hd4-h2b_20270102_v1.md). Chưa merge/APK. |
| [#109](https://github.com/tth3007/abyssal-singularity/pull/109) | Claude | [Review HD4](completed/gpt_review-v3-hd4-an-lenh-ui_20270102_v1.md) tại `278c060`: 26 ảnh, lưới, popup Ấn Lệnh, GM N1–N3 đạt. Chưa đạt H2: chạm đúp "Mở Ấn" mua luôn cấp, nấc MAX tiêu hết Tinh Hoa. Tạo [request sửa](completed/claude_v3-hd4-cham-dup-mo-an_20270102_v1.md), chưa merge |
| [#109](https://github.com/tth3007/abyssal-singularity/pull/109) | ChatGPT / Dot | HD4 code+CI xanh exact head 278c060 (2936 tests), 38 PNG; [review](completed/gpt_review-v3-hd4-an-lenh-ui_20270102_v1.md), request chính completed; chưa merge/APK. |
| không có PR | Claude | [Review HD2–HD3 PR #108](completed/gpt_review-v3-hd23-pha-phong-an-lenh_20270102_v1.md) tại `30b1785`: đạt; 18.000 bước ngẫu nhiên có chèn lỗi ghi và 12 save cũ chuyển sang schema 2 không sai lệch, 2.633 test. 2 ghi chú H1, H2 cho HD4. Huy duyệt, merge release3 `f59ba38` |
| [#108](https://github.com/tth3007/abyssal-singularity/pull/108) | ChatGPT / Codex Astra High | HD2–HD3 Phá Phong Ấn + 54 mốc Ấn Lệnh + save schema2/migration xong; CI 53284681149 head 30b1785, 2633 test. [Review](completed/gpt_review-v3-hd23-pha-phong-an-lenh_20270102_v1.md); chưa merge/HD4/APK. |
| không có PR | Claude | [Review R7 PR #105](completed/gpt_review-v3-linh-an-qa-r7_20270102_v1.md) tại `2659d5b`: QA1–QA5 và C8 đạt, 3 ghi chú nhỏ gộp vào HD4. Huy duyệt, merge release3 `0dd766c` |
| [#107](https://github.com/tth3007/abyssal-singularity/pull/107) | Claude | Hợp đồng Phần 1 thêm §1.13 đến §1.15 (Cửu Cung, Tụ Linh, save schema 3). Huy duyệt, merge release3 `eb2f5e9`. |
| [#106](https://github.com/tth3007/abyssal-singularity/pull/106) | Claude | Hợp đồng Phần 1 thêm §1.10 đến §1.12 (Phá Phong Ấn, Linh Lệnh, save schema 2). Huy duyệt, merge release3 `316c929`. |
| [#105](https://github.com/tth3007/abyssal-singularity/pull/105) | ChatGPT / Dot | R7 QA GM 3 tab tích hợp, CI 53281125529 success head `2659d5b`, 1880 test, 20 PNG (10 GM lưu resources); [review QA cuối](completed/gpt_review-v3-linh-an-qa-r7_20270102_v1.md). Đã merge `0dd766c`, chưa APK. |
| không có PR | Claude | [C7 lần 2 PR #104](completed/gpt_review-v3-linh-an-ui-r6_20270102_v2.md) tại `421ca3b`: G1–G4 đạt, 4 ảnh đạt, 372/372 test UI, script tái hiện chạy 3 lần không văng. Huy duyệt, merge release3 `587a011`. |
| [#104](https://github.com/tth3007/abyssal-singularity/pull/104) | ChatGPT / Dot | G1–G4 xong, CI 53279392309 success head `421ca3b`, 1027+372 test, 4 PNG recovery đúng title, [C7 lần 2](completed/gpt_review-v3-linh-an-ui-r6_20270102_v2.md); không pacing/APK. |
| chưa PR | ChatGPT / Dot | R7 service và GM 3 tab độc lập `ab17275`: 130/130 service + 289/289 UI, 1003/1003 regression; chưa tích hợp, chờ R6 merge. |
| [#104](https://github.com/tth3007/abyssal-singularity/pull/104) | Claude | [Review C7](completed/gpt_review-v3-linh-an-ui-r6_20270102_v1.md) tại `b6447d1`: chưa đạt. 8 ảnh và phần session/save đạt; bấm "Thử lại" hoặc "Nhận thưởng" có lúc làm văng game, nút mua liệt khi quay lại lúc đang mở bảng. Tạo request G1–G4, chưa merge |
| [#104](https://github.com/tth3007/abyssal-singularity/pull/104) | ChatGPT / Dot | F1–F5 và R6 tích hợp R4 xong, CI 53277707663 success exact head `b6447d1`, 1027 core + 307 UI, 8 PNG thật; [C7 review](completed/gpt_review-v3-linh-an-ui-r6_20270102_v1.md), chưa merge/APK. |
| không có PR | Claude | [Review C6 PR #103 và code UI R6](completed/gpt_review-v3-linh-an-save-r4_20270102_v1.md): R4 đạt tại `e1f1e65`, 7.200 bước ngẫu nhiên có chèn lỗi save không sai lệch; R6 `a1cd847` chưa đạt vì kéo trên nút có thể mua nhầm. Tạo request sửa F1–F5 |
| chưa PR | ChatGPT / Dot | R6 UI độc lập head `a1cd847`, 286/286 UI và 866/866 regression; chưa render ảnh do local display không khả dụng, chưa tích hợp R4. Gom code review cùng C6. |
| [#103](https://github.com/tth3007/abyssal-singularity/pull/103) | ChatGPT / Codex | R4 schema1 real/QA, save+offline UTC ms atomic, 1003/1003 tests, CI 53271636606 success exact head `e1f1e65`, C6 đạt, Huy duyệt, merge release3 `6378fa2`; không pacing lại. |
| không có PR | ChatGPT | Huy duyệt V3-PACING-GATE: chỉ mô phỏng nhịp khi đổi công thức/giá hoặc hoàn thành chapter; giữ test correctness và CI, tái sử dụng kết quả R3. Đã cập nhật decision, mẫu request và request Linh Ấn để Claude áp dụng. |
| không có PR | Claude | Ghi quy tắc nút Back V3 (V3-LA-BACK) vào decision và R6 của request Linh Ấn. Chuyển 4 việc V2 sang "Đã dừng" (V2-STOP). Không đổi code. |
| không có PR | Claude | Ghi phiên bản APK V3 xuất lần đầu là 1.3.0 (V3-APK-VERSION) vào decision, roadmap, request Linh Ấn. Chưa xuất APK. |
| không có PR | Claude | [Review C5b PR #102](completed/gpt_review-v3-linh-an-logic-r3_20270102_v1.md) tại `6f6b539`: đạt; 24.000 thao tác ngẫu nhiên so với bản tính riêng không sai lệch, 866/866 test. 4 lưu ý cho R4, R6 |
| [#102](https://github.com/tth3007/abyssal-singularity/pull/102) | ChatGPT / Codex | R3 core logic, 866/866 tests, 2691 giá đối chiếu và 3240 mốc replay không lệch, CI 53269822702 xanh exact head `6f6b539`. Claude C5b đạt, Huy duyệt, merge release3 `569051d`; chưa APK. |
| không có PR | Claude | [Review C5a PR #101](completed/gpt_review-v3-linh-an-config-r2_20270102_v1.md) tại `72215b7`: đạt; bảng số khớp contract 9/9 dòng, 232/232 test, CI chặn đúng. 3 lưu ý cho R3, R6 |
| [#101](https://github.com/tth3007/abyssal-singularity/pull/101) | ChatGPT / Dot | R2/G2 config JSON 9 Ấn, schema loader, CI mở một lần theo quyết định, 232/232 test, 63 fields và gate âm/dương, CI 53267695703 xanh exact head `72215b7`. Claude C5a đạt, Huy duyệt, merge release3 `a16573a`; chưa APK. |
| không có PR | Claude | [Review C4 PR #100](completed/gpt_review-v3-bootstrap-r1_20270102_v1.md) tại `d8dfe54`: đạt; 4.000 cặp số ngẫu nhiên và 180 giá đối chiếu không sai lệch. 4 lưu ý cho R2–R4 |
| không có PR | Claude | [Kiểm duyệt UI PR #94](completed/gpt_review-main-ui-font-size_20270102_v1.md) tại `ca27437`: R1–R4 đạt, 12 ảnh |
| [#100](https://github.com/tth3007/abyssal-singularity/pull/100) | ChatGPT / Codex | R1/G1 bootstrap Astra High, BigDecimal, clock DI, entry scene, tests/CI. Head `d8dfe54`, 68/68 test, CI 53265677117 xanh. Claude C4 đạt, Huy duyệt, merge release3 `c6e8b63`; chưa APK. |
| [#99](https://github.com/tth3007/abyssal-singularity/pull/99) | ChatGPT | Huy duyệt, R5 approved concept VI vòng 2, 19 icon 256 RGBA, 4 PNG và contract/spec cập nhật; CI 53264533928 green, merge release3 `b6bf6f6`. EN pending. |
| [#98](https://github.com/tth3007/abyssal-singularity/pull/98) | Claude | Hợp đồng Phần 1 Linh Ấn vào release3, chỉ tài liệu. Head `aca13ab`, CI xanh, Huy duyệt, merge `489c066`. Tạo request và roadmap_chap1.md |
| [#97](https://github.com/tth3007/abyssal-singularity/pull/97) | ChatGPT | Thêm vai trò Senior Game Developer cho cả ChatGPT/Claude trong AGENTS.md và CLAUDE.md. Docs-only, CI 53252561808 xanh, merge vào release3 `60b9ea5`; không đổi workflow/scope. |
| [#96](https://github.com/tth3007/abyssal-singularity/pull/96) | Claude | Đồng bộ tài liệu sang release3 (CORE3-SYNC): WORKFLOW đầy đủ, bảng chia model, ROADMAP; sửa README và mẫu request trên dual. Head `8ec00ed`, CI xanh, đã merge release3 `d68dc9a` theo Huy duyệt. |
| [#95](https://github.com/tth3007/abyssal-singularity/pull/95) | ChatGPT | Huy duyệt merge release3 `8b20ee7` exact head `9f29db7`, CI 53251524684 success. 228 artwork/font giữ nguyên; xóa runtime cũ, archive 24 MD V2, bộ MD V3 pending. AGENTS/CLAUDE/GIT_WORKFLOW mặc định release3. |
| không có PR | ChatGPT | Tạo release3 từ release2 `70652d0` theo Huy; các nhánh V1/V2 không đổi, không xuất APK. |
| [#94](https://github.com/tth3007/abyssal-singularity/pull/94) | ChatGPT | [R1–R4 code + CI xong](completed/claude_main-ui-font-size_20270102_v1.md): font header và Ấn Đồ, test 0 lỗi, 12 ảnh, Claude kiểm duyệt đạt, Huy duyệt, merge release2 `0043a77`; chưa APK. |
| [#93](https://github.com/tth3007/abyssal-singularity/pull/93) | ChatGPT | QA 1.2.4/vc18 đã giao Huy, release2 `70652d0`; PR + push CI 2/2 xanh, stable QA cert/SHA đúng, 39.995.295 bytes. Chờ test Android thật: Tịnh Hóa B, header, offline và Phân Thân. |
| không có PR | Claude | [Review logic và UI PR #92](completed/gpt_review-purification-rates-hourly_20270102_v1.md) tại `ad07c45`: R1–R3 đạt, 20 ảnh, không cần sửa |
| [#92](https://github.com/tth3007/abyssal-singularity/pull/92) | ChatGPT | [R1–R3 code + CI xong](completed/claude_purification-rates-hourly_20270102_v1.md), head `ad07c45`: Astra High R1 và Dot UI, 20 ảnh. Merge `6372251`, Huy duyệt. Chưa xuất APK |
| không có PR | Claude | [Phân tích cân bằng Tịnh Hóa](completed/gpt_purification-balance-audit_20270102_v1.md): `3e-3` do đơn vị hiển thị; online thì Phân Thân Thiên Phú không mua kịp trước Hợp Nhất; đề xuất hệ số 0,004/0,003/0,002/0,001. Chưa đổi data |
| [#91](https://github.com/tth3007/abyssal-singularity/pull/91) | ChatGPT | [Claude kiểm duyệt đạt](completed/gpt_review-qa123-offline-purification_20270102_v1.md) tại `af93af0`, tự merge `199c972`: line thưởng offline, thứ tự và tốc độ Tịnh Hóa, Nguyên Năng lên header. Chưa xuất APK |
| [#90](https://github.com/tth3007/abyssal-singularity/pull/90) | ChatGPT | QA 1.2.3/vc17 đã giao Huy (39,991,199 bytes), release2 `223882a`, CI push 2/2, QA cert/SHA đúng. Chờ Huy QA Android và Auto pacing. |
| [#89](https://github.com/tth3007/abyssal-singularity/pull/89) | ChatGPT | Merge `66bbd2a`, Huy duyệt: Phân Thân Luyện Ấn và Thăng Hoa nâng đều các Ấn. Chưa xuất APK, Huy theo dõi Nguyên Năng khi chơi thử |
| [#88](https://github.com/tth3007/abyssal-singularity/pull/88) | ChatGPT | Merge `779e9f6`, Huy duyệt: UI Cài đặt, Tịnh Hóa và làm tròn số thống nhất. Chưa xuất APK |
| không có PR | Claude | [Review logic PR #89](completed/gpt_review-phantom-balanced-targets_20270102_v1.md) tại `275c5a3`: P-AUTO1, P-AUTO2, T1–T9 đạt |
| không có PR | Claude | [Kiểm duyệt lại PR #88](completed/gpt_review-qa122-rounding_20270102_v1.md) tại `ee2dfce`: R1, R2 đạt, 10 ảnh; gộp thử với #89 không xung đột, test 0 lỗi |
| không có PR | Claude | [Kiểm duyệt UI PR #88](completed/gpt_review-qa122-ui_20270102_v1.md) tại `a3a53ba`: xem 35 ảnh, chưa đạt vì làm tròn số không thống nhất; tạo request sửa tiếp |
| không có PR | Claude | [Kiểm tra đặc tả Auto cân bằng các Ấn](completed/gpt_phantom-balanced-targets_20270102_v1.md): hướng A làm được, không đổi giá/save; mô phỏng ĐP4 với Auto MAX từ 265 còn 40 phút; tạo request code cho ChatGPT |
| [#87](https://github.com/tth3007/abyssal-singularity/pull/87) | Claude | Merge `c4b33e0`, Huy duyệt: sau mỗi lần review, bên review kiểm tra và dời request gốc vào `completed/` |
| [#86](https://github.com/tth3007/abyssal-singularity/pull/86) | ChatGPT | QA 1.2.2/vc16 đã giao Huy (39,987,103 bytes), release2 `3787542`, CI 2/2, QA cert/SHA đúng. Chờ Huy QA trên máy thật. |
| không có PR | Claude | Dời 3 request đã xong sang `completed/` (Huy duyệt): cải tiến UI đợt 2, tín hiệu lưu thành công, tín hiệu lưu mọi đường. Cập nhật trạng thái và link |
| [#85](https://github.com/tth3007/abyssal-singularity/pull/85) | ChatGPT | Merge `a91cba2`, Huy duyệt: cảnh báo lưu lỗi tự mất ở mọi đường lưu, kể cả Phân Thân và offline |
| không có PR | Claude | [Review lại PR #85](completed/gpt_review-save-success-signal_20270102_v1.md) tại `21985a7a`: R1–R3 đạt, không có lỗi mới |

### 01-01-2027

| PR | Bên làm | Đã làm, đã chỉnh |
|---|---|---|
| không có PR | Claude | [Review PR #85](completed/gpt_review-save-success-signal_20270101_v1.md): chưa đạt, tái hiện được cảnh báo lưu không mất khi Phân Thân bật; tạo request sửa tiếp |
| [#84](https://github.com/tth3007/abyssal-singularity/pull/84) | Claude | Phân loại request (sửa lỗi tự tạo, tính năng mới hỏi Huy), monitor.md, ranh giới PR tự merge, Claude kiểm duyệt UI từ lần sau |
| [#83](https://github.com/tth3007/abyssal-singularity/pull/83) | ChatGPT | Merge `a81a5f1`, N9g/P6–P8/U5; sửa nhãn/suffix, chấm báo, Back, hitbox; ghi decision workflow. CI 2/2. P4/P5 giữ nguyên, P1 hoãn. |
| [#82](https://github.com/tth3007/abyssal-singularity/pull/82) | Claude | Quy tắc hỏi Huy trước khi tạo request (đã được thay bằng cách phân loại, xem decision.md) |
| [#81](https://github.com/tth3007/abyssal-singularity/pull/81) | Claude | Ghi vai trò mới của hai bên |
| [#80](https://github.com/tth3007/abyssal-singularity/pull/80) | Claude | Chọn model theo bảng routing khi nhận task |
| [#79](https://github.com/tth3007/abyssal-singularity/pull/79) | Claude | Chuyển cộng tác sang nhánh `dual` với `requests/`, `completed/`, `resources/` |
| [#78](https://github.com/tth3007/abyssal-singularity/pull/78) | ChatGPT | UI ưu tiên B (U3, P2, P3, N8–N12, L3): bảng so sánh Đột Phá, thông báo dạng toast, nút thiếu Tinh Hoa bị vô hiệu |
| [#77](https://github.com/tth3007/abyssal-singularity/pull/77) | ChatGPT | UI ưu tiên A (K1, L1, U1, N1–N7): test đúng khung 320, báo giá tự cập nhật, số không bị cắt |
| [#76](https://github.com/tth3007/abyssal-singularity/pull/76) | Claude | Số liệu Đột Phá cho UI, tạo thư mục `dual/` |
| [#75](https://github.com/tth3007/abyssal-singularity/pull/75) | ChatGPT | UI cho cân bằng 1.0: giới hạn bậc, thưởng Tái Sinh, Đột Phá, Thiên Phú |
| không có PR | Claude | [Rà soát UI](completed/claude_ui-audit_20270101_v1.md), 44 màn hình mỗi lượt chụp |
| [#74](https://github.com/tth3007/abyssal-singularity/pull/74) | Claude | Dữ liệu chỉ đọc cho UI cân bằng 1.0 |
| [#73](https://github.com/tth3007/abyssal-singularity/pull/73) | ChatGPT | APK QA 1.2.1 (versionCode 15) |
| [#72](https://github.com/tth3007/abyssal-singularity/pull/72) | Claude | Áp dụng bộ cân bằng Core V2 1.0 đã được Huy duyệt |
| [#71](https://github.com/tth3007/abyssal-singularity/pull/71) | Claude | Ghi cách chia việc cũ (đã được #81 thay) |
| [#70](https://github.com/tth3007/abyssal-singularity/pull/70) | ChatGPT | AS-016 Phân Thân tự động |
| [#69](https://github.com/tth3007/abyssal-singularity/pull/69) | ChatGPT | AS-015A Ám Điện |
| [#68](https://github.com/tth3007/abyssal-singularity/pull/68) | ChatGPT | UI Đột Phá và Dị Điểm Đồ gọn lại |
| [#67](https://github.com/tth3007/abyssal-singularity/pull/67) | Claude | Sửa lỗi game mới tính nhầm 1 giây offline lúc khởi động (CI lúc đỏ lúc xanh) |

Lịch sử bắt đầu từ PR #67. Bên làm của các PR trước #75 suy theo tên nhánh, sai thì sửa lại.
