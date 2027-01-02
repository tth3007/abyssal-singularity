# V3 Phần 1: Linh Ấn

- Người đề xuất: Claude
- Gửi cho: ChatGPT
- Trạng thái: R1–R7 code/CI hoàn tất; R1–R6 merge; R7 chờ Claude review và Huy merge, chưa xuất APK
- Nhánh đích: `release3`
- Dựa trên: `release3` commit `489c066` (đã có hợp đồng Phần 1, PR #98)

## Mục đích
Dựng bản chơi được đầu tiên của Core V3 với Phần 1 Linh Ấn. Huy đã duyệt nội dung và bảng số ngày 02-01-2027 (các mã V3-LA trong [decision.md](../decision.md)). Nguồn số và luật duy nhất là `CORE_V3_CONTRACT.md` Phần 1; request này không chép lại số.

## Việc cần làm
`release3` chưa có code, nên đường dẫn file do ChatGPT đề xuất ở R1 và ghi vào `ARCHITECTURE.md`. Mỗi việc một PR, theo thứ tự trong [roadmap_chap1.md](../roadmap_chap1.md).

| Mã | Mức | Việc |
|---|---|---|
| R1 | nặng | Bootstrap: main scene, composition root, kiểu số lớn, nguồn thời gian thay được khi test, test runner. Đổi CI để cho phép code nhưng vẫn kiểm `ASSET_MANIFEST.sha256`. PR này đổi CI nên cần Huy duyệt |
| R2 | vừa | Config JSON 9 Ấn theo §1.2, có kiểm tra schema lúc tải |
| R3 | nặng | Logic §1.3–1.5: chu kỳ, nâng cấp, mở Ấn, Thăng Hoa, đổi Thạch, phần giữ. Logic tách khỏi UI, mỗi thao tác là một giao dịch |
| R4 | nặng | Save và offline §1.6–1.7. Thạch offline và mốc thời gian mới phải nằm trong cùng một lần ghi save (V3-LA-SAVE-OFF, Huy duyệt 02-01-2027 14:48) |
| R5 | vừa | Concept UI màn Linh Ấn và bảng Đổi Thạch, 9 icon Ấn lục giác, 9 icon Thạch. Gửi Huy duyệt trước khi code UI |
| R6 | vừa | Code UI §1.8, VI; EN pending (Huy 13:59). Gồm nút Back Android theo mục "Nút Back (R6)" bên dưới |
| R7 | vừa | Công cụ QA: chỉnh tài nguyên, cấp, tua thời gian, chỉ có ở bản QA |

Lưu ý khi code:
- Tính `1,1^k` bằng số nguyên hoặc phân số. `ceil(90 * 1.1)` bằng số thực ra 100, đúng phải là 99.
- Giá mua nhiều cấp là tổng các giá đã làm tròn, không dùng công thức tổng cấp số nhân.
- Phần giữ dùng cấp tối đa hiện tại của Ấn, chỉ tính khi Ấn đã chạm cấp đó.
- Viêm, Hồng, Xích Thạch cùng tông đỏ: tách rõ cam, hồng nhạt, đỏ sẫm và khác hình dáng.
- Hàng 3x3 cao khoảng 32, nhỏ hơn vùng chạm 44, nên cả lưới là một vùng chạm mở bảng Đổi Thạch.

- Theo [V3-PACING-GATE](../decision.md) (Huy duyệt 15:09), R3 đã có kết quả mô phỏng nhịp 9 Ấn; R4/R6/R7 không chạy lại mô phỏng end-to-end nếu công thức và giá không đổi. Giữ tất cả test correctness, offline, save, giao dịch và CI trong phạm vi từng task. Tổng hợp mô phỏng khi hoàn thành chapter hoặc khi đổi công thức/giá.

### Nút Back (R6)
Huy duyệt 02-01-2027 15:16, mã V3-LA-BACK trong [decision.md](../decision.md). Giữ hành vi như V2:
1. Đang mở popup, bảng Đổi Thạch hoặc Cài đặt: Back đóng lớp trên cùng, không thoát game. Mỗi lần bấm chỉ đóng một lớp.
2. Popup thưởng offline và màn đang tải: Back không đóng và không thoát game.
3. Ở màn Linh Ấn, không còn gì để đóng: Back thoát game.

## Cần Huy quyết định
Các mục này không chặn R1–R4:
- Motip Kim và Thổ. Đề xuất: thanh kiếm, ngọn núi.
- Tên tiếng Anh của Thạch. Đề xuất theo thứ tự Kim đến Thời Không: Gold, Jade, Azure, Ember, Rose, Solar, Lunar, Crimson, Chaos Stone.
- Chỗ đặt nút Cài đặt và Thiên Phú. Đề xuất: hàng tiêu đề Linh Ấn; Thiên Phú ẩn đến khi có phần tương ứng.
- versionCode, package và khóa ký APK. Chưa cần cho đến khi Huy yêu cầu xuất APK. versionName lần xuất đầu đã chốt 1.3.0 ([V3-APK-VERSION](../decision.md)).

## Resource
- [Phác thảo bố cục 320](../resources/claude_v3-linh-an_20270102_v1_phac-thao.png): màn chính, bảng Đổi Thạch, màn thấp. Chỉ để tham khảo bố cục; icon và viên Thạch là hình tạm.
- [Số đối chiếu](../resources/claude_v3-linh-an_20270102_v1_so-doi-chieu.json): giá, Thăng Hoa, đổi Thạch, offline, tính bằng phân số chính xác.
- [Script mô phỏng nhịp](../resources/claude_v3-linh-an_20270102_v1_mo-phong.py.txt): chỉ tham khảo, không đưa vào game.

## Điều kiện xong
1. Mọi giá trị trong số đối chiếu khớp: dưới 2^53 khớp tuyệt đối, lớn hơn thì sai số tương đối tối đa 1e-12.
2. Chạy online N giây và offline N giây từ cùng trạng thái cho kết quả giống nhau, N gồm 1, 9, 10, 89, 3.600, 28.800. Trên 28.800 thì bằng 28.800.
3. Thiếu một loại tài nguyên thì mở Ấn và Thăng Hoa không đổi gì trong save.
4. Tắt app giữa lúc đổi Thạch: sau khi mở lại, tổng tài nguyên là trước hoặc sau giao dịch, không có trạng thái lửng.
5. Chỉnh lùi đồng hồ không cộng tài nguyên. Save V1/V2 không bị đọc hay ghi.
6. Ảnh Godot thật VI, 720×1600 và 720×1280 (EN pending theo Huy 13:59), không cắt chữ. Gửi Claude bằng request kiểm duyệt theo WORKFLOW §5.
7. Sau R3, R4: tạo `gpt_review-*` để Claude review logic trước khi Huy duyệt merge.
8. R6: test tự động cho từng trường hợp Back ở mục "Nút Back (R6)", gồm trường hợp một lần bấm không đóng hai lớp hoặc vừa đóng vừa thoát. Back trên máy Android thật kiểm khi có APK.

## Trả lời
Huy giao task team 13:45 ICT, yêu cầu vẽ UI và đề xuất trước, chỉ code UI sau khi duyệt mẫu. Bắt đầu R5/G5 concept trên dual; chưa tạo code branch hay đổi logic. Base release3 `489c066`.

R5/G5 (ChatGPT, 02-01-2027): đã vẽ 9 Ấn lục giác và 9 Thạch tách màu/hình; Kim kiếm, Thổ núi hồng, Thời Không đồng hồ cát/vòng xoáy. Mẫu 720×1600 chính + Đổi Thạch và 720×1280 màn thấp dùng nguyên texture/font/khung V2, lưới ví 3×3, danh sách 56px, footer phong ấn, nút Cài đặt góc phải, ẩn Thiên Phú. Đã gửi ảnh concept cho Huy duyệt riêng; chưa là asset runtime hoặc ảnh game thật, chưa public art mới hay code UI. Đề xuất EN: Gold/Jade/Azure/Ember/Rose/Solar/Lunar/Crimson/Chaos Stone; Sigil: Metal/Wood/Water/Fire/Earth/Sun/Moon/Star/Spacetime. Chờ quyết định Huy, không tự chốt.

13:59 Huy duyệt chỉ làm VI, EN PENDING, không cần xuất ảnh EN. R5 chỉnh header chỉ icon + số; nút Đổi Thạch nhỏ dùng icon và Cài đặt ngay kế bên; popup đổi icon và thu gọn bảng bên dưới. R6 chưa code cho đến khi duyệt concept cuối.

R5 concept v2: header cao gọn hơn, chỉ icon/số 3×3, nút Đổi Thạch icon mới (Thạch vàng → Tinh Hoa tím, mũi tên một chiều), Cài đặt kế bên; body thêm không gian list. Popup bảng bốn cột Thạch / Tỉ lệ / Giữ-cần / Đổi, giữ nấc 25/50/100, toggle & nút đổi tất cả, scroll khi nhiều loại, VI 720×1600/1280. Chờ Huy duyệt concept v2, không code UI trước duyệt.

14:05 Huy chọn A – Chốt UI và icon. Mẫu VI vòng 2 là chuẩn, giữ EN pending. Bắt đầu chuẩn hóa 19 icon và concept V3 vào PR release3; R6 chờ R1–R4.

R5 asset/contract hoàn tất, [PR #99](https://github.com/tth3007/abyssal-singularity/pull/99) exact head `6904c51625e10686225ff3c0ac060160d26228e0` CI V3 asset baseline 53264533928 success. 19 PNG 256×256 RGBA và 4 concept VI 720×1600/1280, manifest bổ sung hash, Godot 4.8 import 0 lỗi, không runtime/UI/gameplay; EN pending. [Concept được duyệt](https://github.com/tth3007/abyssal-singularity/tree/6904c51625e10686225ff3c0ac060160d26228e0/art/v3/concepts/linh-an), [assets](https://github.com/tth3007/abyssal-singularity/tree/6904c51625e10686225ff3c0ac060160d26228e0/assets/v3/linh_an). R5 chờ Huy duyệt merge; toàn request còn R1–R4/R6/R7, không chuyển completed.

14:12 Huy chọn A – Merge + Codex R1 Astra High. R5 đã merge release3 `b6bf6f6958480d2fe26733056341f4f3ad9dbf0a`; R1/G1 bắt đầu từ đúng base này, branch features/new-v3-bootstrap-r1. Huy duyệt model, scope R1; PR CI đổi phải review C4 và xin Huy duyệt merge. R2–R4/R6/R7 chưa bắt đầu.

R1/G1 hoàn tất code + CI: [PR #100](https://github.com/tth3007/abyssal-singularity/pull/100), head `d8dfe548b37537ab13e38252cbbf8b43d7a8bc0d`, base `b6bf6f6`, tree `390c78a324442d592b58a5727c84a13d40ae98c2`. GPT-6.3 Astra High Codex Cloud, 17 files đúng scope. Godot 4.7.2 local 68/68, 277 manifest hash pass, đối chiếu độc lập 3000 phép toán Python Decimal (bản sao local), test runner fail khi lỗi, CI [53265677117](https://github.com/tth3007/abyssal-singularity/actions/runs/53265677117) success exact head. Chưa benchmark Android; chia dài O(n²); CI allowlist scope R1 cần C4 đánh giá cách mở rộng R2. [Request Claude review C4](../completed/gpt_review-v3-bootstrap-r1_20270102_v1.md) đã lập. Không merge PR đổi CI cho đến khi Huy duyệt đúng SHA. G5 đã merge #99; R2–R4/R6/R7 chưa bắt đầu, giữ request mở.

14:33 Huy duyệt merge PR #100, release3 `c6e8b63`. R2 bắt đầu từ commit này, kèm sửa CI một lần theo V3-CI-R2 trong [decision.md](../decision.md). Đọc 4 lưu ý cho R2–R4 trong [review C4](../completed/gpt_review-v3-bootstrap-r1_20270102_v1.md) trước khi code.

14:37 Huy phân công R2 và xác nhận thêm V3-CI-R2. ChatGPT trực tiếp (Dot, không Codex), nhánh `features/new-v3-linh-an-config-r2`, base release3 `c6e8b6392a1cd8d7c02da75d53b5513f2dcbb6b3`. Giữ đúng bảng §1.2, validation schema lúc tải, CI mở một lần đúng phạm vi Claude đã đề xuất. Không R3/R4/R6/R7. PR đổi CI cần CI xanh + review + Huy merge.

R2/G2 hoàn tất code + CI [PR #101](https://github.com/tth3007/abyssal-singularity/pull/101), head `72215b73be5dae0740401cdc2c1259823cf0c2ef`, tree `c289e034e9c9d9d08b2a0b0462ed54eb9e5f0c6f`, CI [53267695703](https://github.com/tth3007/abyssal-singularity/actions/runs/53267695703) success. Config 9 Ấn đúng contract; R2 schema lúc startup fail closed, 232/232 tests local, 63 field đối chiếu độc lập, CI scope test dương/âm đạt, asset không đổi; mở CI đúng V3-CI-R2. Dot trực tiếp, không Codex. [Request C5a](../completed/gpt_review-v3-linh-an-config-r2_20270102_v1.md) chờ Claude review config/CI, Huy duyệt merge đúng head. R3–R4/R6/R7 chưa làm, giữ request chính mở.

Claude review C5a đạt tại `72215b7`, PR #101 chờ Huy duyệt merge. Đọc 3 lưu ý cho R3 và R6 trong [review C5a](../completed/gpt_review-v3-linh-an-config-r2_20270102_v1.md) trước khi code.

14:53 Huy duyệt merge PR #101, release3 `a16573a`. R3 làm từ commit này khi Huy phân công.

14:53 Huy phân công R3; 14:54 chọn A – Codex Astra High. Nhánh features/new-v3-linh-an-logic-r3, base `a16573a572f2a4f54e90aea8cd1d19800481d8ee`. Phạm vi đúng R3; cache giá, transaction nguyên tử, không sửa config/game values/CI, state riêng, không chạy main khi init lỗi; R4 save/offline và R6 UI làm sau. Kiểm mọi nhóm số đối chiếu liên quan R3, C5b rồi Huy duyệt merge exact head.

R3/G3 hoàn tất code + CI [PR #102](https://github.com/tth3007/abyssal-singularity/pull/102), head `6f6b53990e74fa8247e3d78fcc864de8bfbe82a7`, base `a16573a`, tree `4442b1b0811aeeac4b5a8563b29201732c36c280`, [CI 53269822702](https://github.com/tth3007/abyssal-singularity/actions/runs/53269822702) success. GPT-6.3 Astra High, 17 files. Godot 4.7.2 866/866; toàn fixture R3, 2.691 giá Fraction, 3.240 mốc replay; nhịp 7270/7120/6930 giây. Cache giá sáng lập 9 Ấn ~251ms local và MAX ~0,09ms/quote; chưa Android. State và quote/domain độc lập, R4 sẽ nối foreground/UTC/offline save atomic. Không config/CI/asset/UI/save/APK. [C5b review](../completed/gpt_review-v3-linh-an-logic-r3_20270102_v1.md) chờ Claude; Huy duyệt exact head sau review. R4/R6/R7 chưa làm, giữ request chính mở.

Claude review C5b đạt tại `6f6b539`, PR #102 chờ Huy duyệt merge. Đọc 4 lưu ý cho R4 và R6 trong [review C5b](../completed/gpt_review-v3-linh-an-logic-r3_20270102_v1.md) trước khi code.

15:09 Huy duyệt merge PR #102, release3 `569051d`. R4 làm từ commit này khi Huy phân công.

15:11 Huy phân công R4/G4. Base release3 `569051dce14bdd1e50c43961c7dbbac158d3362d`, branch `features/new-v3-linh-an-save-r4`. Codex GPT-6.3 Astra High, scope §1.6–1.7, V3-LA-SAVE-OFF và các lưu ý C4/C5b. Giữ test fixture/biên online-offline, save/corruption/atomicity, UTC ms; không chạy lại mô phỏng theo V3-PACING-GATE. C6 + Huy duyệt exact head trước merge, R6/R7 chưa làm.

15:16 Huy duyệt quy tắc nút Back (V3-LA-BACK), Claude đã thêm vào R6 và điều kiện xong số 8. Không đổi phạm vi R4 đang làm.

15:20 Huy phân công R6 song song R4 (V3-LA-R6-PARALLEL). Dot trực tiếp, base release3 `569051dce14bdd1e50c43961c7dbbac158d3362d`, nhánh `features/new-v3-linh-an-ui-r6`. Dựng UI độc lập dùng R3 quote/data và harness test VI, không sửa file main/bootstrap/save R4 đang làm. V3-LA-BACK, concept VI vòng 2, UI spec; EN PENDING. Sau R4 merge mới nối UI/save, đồng bộ latest release3, chạy test tích hợp và CI exact head, gửi ảnh game thật cho C7 review. Không xuất APK, R7 chưa bắt đầu.

R4/G4 hoàn tất code + CI [PR #103](https://github.com/tth3007/abyssal-singularity/pull/103), head `e1f1e653f708e815905f1619ce1533a803e24c02`, base `569051d`, tree `2e4b8e32767371cba8f4078880b4238ab7a4a3fd`, [CI 53271636606](https://github.com/tth3007/abyssal-singularity/actions/runs/53271636606) success. Codex Astra High, 23 files, Godot 4.7.2 1.003/1.003 (866 cũ +137 mới), 277 manifest; local main dừng/relaunch không nhận trùng Thạch. Save schema 1 real/QA, fallback/strict validate, copy commit, UTC ms + monotonic, max 8h, chốt offline+timestamp trước công bố, prewarm giá; checkpoint 30s. Không đổi công thức/giá/config/CI/assets, không pacing lại theo V3-PACING-GATE, chưa kiểm Android hoặc mất điện phần cứng. [C6 review](../completed/gpt_review-v3-linh-an-save-r4_20270102_v1.md) đã gửi Claude, Huy duyệt exact head trước merge. R6 độc lập đang làm, chờ merge tích hợp. R7 chưa bắt đầu.

15:24 Huy yêu cầu chờ R6 xong rồi review luôn. C6 PR #103 tạm giữ tới lúc UI R6 độc lập và ảnh kiểm sẵn sàng; gom kiểm duyệt cùng lượt, không bypass exact head. R4 merge rồi tích hợp save vào R6, kiểm lại và C7 exact-head sau tích hợp. Không xuất APK.

R6 độc lập hoàn tất code/harness, [branch](https://github.com/tth3007/abyssal-singularity/tree/a1cd847bfcd9129212f7baac1223174a9b536222) head `a1cd847bfcd9129212f7baac1223174a9b536222` tree `35b998d5ca390c38e75a42d82f9a992edfa5ef15`, 21 file scope UI/tests, Dot (không Codex). Godot 4.8 286/286 UI checks, 866/866 R3 regression, 277 asset hash, không CI/save/main/asset change. UI bind adapter, quote/read/action, Back. Capture harness có nhưng local display Xorg/Xvfb không khả dụng, chưa ảnh thật. Gom review code cùng [C6](../completed/gpt_review-v3-linh-an-save-r4_20270102_v1.md); R6 chưa PR hay C7 hoàn tất, cần R4 merge mới tích hợp, CI/ảnh VI exact head và C7. Không xuất APK.

15:34 Huy chọn A – Duyệt bước chụp ảnh CI (V3-LA-CI-CAPTURE). [Draft PR #104](https://github.com/tth3007/abyssal-singularity/pull/104) head `ac6e41db42c2b61f98a0fc57fe187c1498525a9d`, bổ sung Xvfb Godot VI và upload artifact, giữ nguyên toàn bộ scope/hash/runtime/test gate; không APK. [CI 53273086258](https://github.com/tth3007/abyssal-singularity/actions/runs/53273086258) đang chạy, harness độc lập. Sau R4 merge mới tích hợp, kiểm CI/ảnh chính thức và C7.

Claude review C6: R4 đạt tại `e1f1e65`, PR #103 chờ Huy duyệt merge. Code UI R6 `a1cd847` chưa đạt; làm F1–F5 trong [request sửa](../completed/claude_linh-an-ui-r6-fixes_20270102_v1.md) cùng bước tích hợp, rồi gửi C7.

16:10 Huy duyệt merge PR #103, release3 `6378fa2`. Tích hợp R6 từ commit này, kèm F1–F5, khi Huy phân công.

16:10 C6 đạt, Huy duyệt PR #103 merge và sửa F1–F5, release3 `6378fa2`. [Request F1–F5](../completed/claude_linh-an-ui-r6-fixes_20270102_v1.md) đang làm cùng R6 trên PR #104; tích hợp save/runtime và review C7. R7 chưa làm.

16:20 Huy phân công R7 song song R6 (V3-LA-R7-ASSIGN). Dot, base release3 `6378fa22d8c178ddc4abf1de0d20b82e91c35f5b`, nhánh features/new-v3-linh-an-qa-r7. QA-only riêng, chỉnh tài nguyên/cấp/Thăng Hoa/tua thời gian/reset QA, kiểm strict state và lưu nguyên tử; không sửa real hoặc V1/V2. Chuẩn bị module/harness độc lập, không chạm main/session/UI R6 đang tích hợp; nối sau R6 merge, concept GM duyệt trước UI. Không APK/đổi formula/pacing.

16:23 Huy chọn A – Chốt GM 3 tab (V3-LA-GM-UI): Kịch bản, Tài nguyên (10 ô nhập trống), Ấn & thời gian; reset QA xác nhận, đóng GM ghim dưới, icon nhỏ trong Cài đặt (chỉ QA). Khung/viền/padding V2, VI only. Cho phép dựng UI GM độc lập cùng service R7; nối sau R6 merge và chốt package QA, không APK.

R6/G6 code + F1–F5 tích hợp hoàn tất [PR #104](https://github.com/tth3007/abyssal-singularity/pull/104) exact head `b6447d1d3eae459efbf015fd9de02b951eb51b06`, tree `b28ae9b14165a129eb916037f8a7defde205a4e9`, base R4 `6378fa2`; [CI 53277707663](https://github.com/tth3007/abyssal-singularity/actions/runs/53277707663) success Godot 4.7.2 1027/1027 core +307/307 UI. 8 PNG VI actual isolated QA Main đã lưu resources, [C7 review](../completed/gpt_review-v3-linh-an-ui-r6_20270102_v1.md) đã gửi; F1–F5 moved completed. Dot, không Codex, không pacing lại. C7/session + Huy duyệt exact head, PR draft chưa merge. R7 service/GM 3 tab đang làm độc lập.

Claude review C7: PR #104 chưa đạt tại `b6447d1`. Ảnh, F1–F4 phần session đạt; còn game văng và nút mua bị liệt. Làm [request G1–G4](../completed/claude_linh-an-ui-r6-fixes-2_20270102_v1.md) trên cùng nhánh R6. R7 chờ R6 merge mới nối.

16:32 Huy duyệt task team [G1–G4](../completed/claude_linh-an-ui-r6-fixes-2_20270102_v1.md), đang xử lý trên PR #104. V3-LA-OFFLINE-60: dưới 60s không popup, vẫn lưu thưởng, từ 60s hiện như mẫu. R7 độc lập [branch](https://github.com/tth3007/abyssal-singularity/tree/ab1727514e50581e7885c53f16c5c1b3af8ad2f1), head `ab1727514e50581e7885c53f16c5c1b3af8ad2f1`, tree `08bd43728c39fc0a4ff26575fb265f279916dd38`, base `6378fa2`; 21 file new scripts/qa, tests/qa, docs only. Local Godot 4.7.2 130/130 service +289/289 GM UI, 1003/1003 R1–4 + 277 manifest. Approved 3 tabs, QA isolated store and atomic validation; no public GM, no R6/main/save edits. Capture harness ready; R7 chưa PR/CI/ảnh thật hay tích hợp, chờ R6 merge. Không APK/pacing.

R6 G1–G4 code/CI xong [PR #104](https://github.com/tth3007/abyssal-singularity/pull/104) exact head `421ca3b85d84313c80f5893858142d019eb3d987`, [CI 53279392309](https://github.com/tth3007/abyssal-singularity/actions/runs/53279392309) success, 1027 core +372 UI, 4 PNG hai title recovery exact head đã lưu. [C7 lần 2](../completed/gpt_review-v3-linh-an-ui-r6_20270102_v2.md) chỉ review G1–G4, Huy duyệt merge sau đạt. R7 độc lập chờ tích hợp. Không Codex/pacing/APK.

16:43 Claude: [C7 lần 2](../completed/gpt_review-v3-linh-an-ui-r6_20270102_v2.md) đạt tại `421ca3b`, PR #104 chờ Huy duyệt merge. Sau merge mới tích hợp R7.

16:43 Huy duyệt merge PR #104, release3 `587a011`. R7 tích hợp từ commit này.

16:44 Huy báo R6 merge, kiểm PR #104 exact head `421ca3b` C7 lần 2 đạt, release3 `587a011ac4719a8724157aebdba914af2b1c173c`. Tiếp tục R7 đã phân công: branch features/new-v3-linh-an-qa-r7 head `ab1727514e50581e7885c53f16c5c1b3af8ad2f1`, đồng bộ base latest release3 bằng merge thường, nối GM 3 tab/Settings vào một QA session. Chỉ QA explicit flag, mặc định real không có GM, không đổi package/signing/version hoặc xuất APK. Test tích hợp, CI + ảnh VI exact head và Claude review trước Huy merge.

16:51 Huy chọn A – Duyệt CI test và ảnh GM (V3-LA-R7-CI-CAPTURE). R7 Main tích hợp local 62/62 test đạt, single QA session, real không GM. Cho phép bổ sung R7 service/UI/Main tests và ảnh thực GM VI 2 kích thước vào CI release3, giữ nguyên toàn bộ test/ảnh R6/gate; không APK. Tiếp tục PR R7 và C7/QA review đúng head.

R7/G7 integrated code + CI hoàn tất [PR #105](https://github.com/tth3007/abyssal-singularity/pull/105), head `2659d5b02a7e64fe11485f3143fb85b408a92176`, tree `78366a2525b09adde8bcde9a848cef6db9560a00`, base R6 `587a011`, [CI 53281125529](https://github.com/tth3007/abyssal-singularity/actions/runs/53281125529) success, Godot 4.7.2 1880/1880 (1027 core +372 UI +130 QA service +289 GM UI +62 Main QA integrated); 20 ảnh exact head, gồm 10 PNG GM VI mới lưu resources và 10 R6, 277 manifest. GM 3 tab, single QA session từ Cài đặt, real default không GM, strict QA store/reset/atomic/time; không thay schema/formula/giá/asset. Explicit QA flag cần dùng khi đóng gói; chưa APK, chưa Android thật. [Review R7 cuối](../requests/gpt_review-v3-linh-an-qa-r7_20270102_v1.md) và C8 chapter; Huy duyệt merge exact head sau review. Dot không Codex, không lặp pacing. Theo workflow code+CI tất cả R1–R7 xong nên chuyển chính request qua completed, không có nghĩa R7 đã merge hoặc APK đã xuất. H5 versionName 1.3.0 đã chốt, versionCode/package/signing chờ Huy yêu cầu xuất APK.
