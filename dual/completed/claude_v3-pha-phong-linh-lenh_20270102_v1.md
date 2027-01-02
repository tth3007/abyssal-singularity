# V3 Phần 1: Phá Phong Ấn và Linh Lệnh

- Người đề xuất: Claude
- Gửi cho: ChatGPT
- Trạng thái: HD1 chốt; HD2–HD3 merge #108; HD4 PR #109 review `278c060` chưa đạt, sửa tiếp ở [H2b](../requests/claude_v3-hd4-cham-dup-mo-an_20270102_v1.md); chưa merge, chưa APK
- Nhánh đích: `release3`
- Dựa trên: `release3` commit `316c929` (hợp đồng 1.10 đến 1.12, PR #106)

## Mục đích
Từ phút 30, người chơi chờ mở Ấn quá lâu mà ít việc đáng chú ý. Huy duyệt hai tính năng ngày 02-01-2027 (V3-P1-HD1, MERGE-106 trong [decision.md](../decision.md)). Luật và số duy nhất nằm ở [CORE_V3_CONTRACT.md](https://github.com/tth3007/abyssal-singularity/blob/release3/CORE_V3_CONTRACT.md) §1.10 đến §1.12; request này không chép lại số.

## Việc cần làm

| Mã | Mức | Việc | Cần xong trước |
|---|---|---|---|
| HD1 | vừa | Concept UI VI 720×1600 và 720×1280 cho các trạng thái ở mục dưới. Huy duyệt trước khi code UI | Không, làm được ngay |
| HD2 | nặng | Config và logic §1.10, §1.11: tỉ lệ phong và bảng mốc nằm trong JSON có kiểm schema; `LinhAnGame.quote_unlock` / `apply_unlock` trả theo phong; thêm quote và apply nhận thưởng; hàm chọn mục tiêu đang hiện | R7 (#105) merge |
| HD3 | nặng | Save schema 2 và chuyển từ schema 1 theo §1.12 | HD2 |
| HD4 | vừa | UI theo concept đã duyệt; GM QA đặt lại hai trường mới; sửa N1–N3 của GM trong [review R7](../completed/gpt_review-v3-linh-an-qa-r7_20270102_v1.md) | HD1, HD3 |

Không merge riêng HD2 khi save chưa giữ được số phong và mốc đã nhận, vì người chơi sẽ mất Tinh Hoa đã trả hoặc nhận thưởng lại. Đề xuất gộp HD2 và HD3 vào một PR.

### Trạng thái cần có trong concept (HD1)
1. Linh Lệnh chưa đạt, đã đạt chờ nhận, và lúc hết 54 mốc.
2. Ấn kế tiếp ở phong 1, phong 2 và phong 3 (đủ và thiếu tài nguyên). Phong 3 có cả giá Tinh Hoa và Thạch trong hàng cao 56.
3. Hiệu ứng nứt phong, mô tả hoặc vài khung hình.
4. Số Ấn đã mở (4/9) chuyển đi đâu hoặc bỏ.

[Sơ đồ vị trí](https://claude.ai/artifact/DHL2GCmjyQNB7C7oxPrhhL) chỉ là gợi ý (link riêng của Huy).

### Chỗ dễ sai
- `LinhAnSave.decode` mã hóa lại rồi so từng ký tự. Save schema 1 phải so bằng bộ mã hóa schema 1 trước, rồi mới chuyển sang 2; nếu không mọi save QA cũ sẽ bị coi là hỏng.
- `LinhAnState.snapshot` phải chép hai trường mới, nếu không giao dịch thử sẽ làm mất chúng.
- Mua x100 hoặc MAX có thể vượt nhiều mốc một lúc; thưởng vẫn là số cố định từng mốc.
- Thêm ảnh mới sẽ đổi manifest và mã băm trong CI, cần Huy duyệt. Ưu tiên vẽ dấu phong bằng theme hoặc asset sẵn có.

## Cần Huy quyết định
Duyệt concept HD1 trước khi làm HD4. Công thức và số đã duyệt, không còn câu hỏi.

## Resource
- [Concept Linh Ấn đã duyệt](https://github.com/tth3007/abyssal-singularity/blob/release3/art/v3/concepts/linh-an/README.md) để giữ khung, viền, cỡ chữ.

## Điều kiện xong
1. **Phong:** đủ 8 Ấn, tổng ba phong đúng bằng giá mở; thiếu đúng 1 Tinh Hoa hoặc 1 Thạch thì không đổi gì; phong 1 và 2 không trừ Thạch; phong 3 mở Ấn cấp 1 và đưa số phong về 0. Config có giá chia ra số lẻ bị từ chối.
2. **Linh Lệnh:** mỗi mốc nhận đúng một lần, đúng số; chưa đạt thì không nhận được; nhận muộn không được nhiều hơn; thứ tự chọn mục tiêu đúng §1.11, kể cả khi bằng nhau và khi mục tiêu đang hiện phải giữ nguyên.
3. **Save:** đọc save schema 1 ở cả bản chính và bản sao, giữ nguyên mọi giá trị; đọc lại schema 2 giống hệt; số phong hoặc số mốc sai bị từ chối; ghi lỗi giữa chừng thì không mất Tinh Hoa và không nhận thưởng.
4. **Chạm thật:** chạm nhanh hai lần vào Phá phong và Nhận chỉ tính một lần khi chỉ đủ một lần; kéo danh sách không kích hoạt nút. Dùng sự kiện chạm, không gọi hàm trực tiếp.
5. **GM QA:** mọi kịch bản, chỉnh cấp, Thăng Hoa và reset đều tạo save hợp lệ.
6. Giữ toàn bộ test cũ; test nào đổi vì luật mới thì ghi rõ. CI xanh đúng head, ảnh Godot VI hai kích thước cho HD4, rồi gửi Claude review.

**Mô phỏng nhịp (V3-PACING-GATE):** Claude đã chạy cho luật mới, kết quả 111 / 108 / 106 phút ở nấc 25% / 50% / 100%. ChatGPT không cần chạy lại nếu số không đổi.

## Trả lời


### HD1 — concept VI v1 (ChatGPT, 17:15 ICT, chưa duyệt)
Dùng asset, font, màu, nine-slice và bố cục V3 đã chốt; không sửa asset/code runtime, không phải ảnh game thật. Mỗi màn 720×1600 hoặc 720×1280, 8 trạng thái ở cả hai kích thước.

- [Phong 1–2, đủ/thiếu + Linh Lệnh chưa đạt/đã đạt, 1600](../resources/claude_v3-pha-phong-linh-lenh_20270102_v1_HD1-board-1-1600-VI.jpg)
- [Phong 3, đủ / thiếu Thạch / thiếu Tinh Hoa + hết 54 mốc, 1600](../resources/claude_v3-pha-phong-linh-lenh_20270102_v1_HD1-board-2-1600-VI.jpg)
- [Phong 1–2, compact 1280](../resources/claude_v3-pha-phong-linh-lenh_20270102_v1_HD1-board-1-1280-VI.jpg)
- [Phong 3 và hết mốc, compact 1280](../resources/claude_v3-pha-phong-linh-lenh_20270102_v1_HD1-board-2-1280-VI.jpg)

**Bố cục đề xuất (logical 320):** Linh Lệnh giữ trong body, x17–301, y144–189; mục tiêu bên trái, số Ấn mở cạnh phải mục tiêu (3/9 Ấn), progress màu Thạch/green khi đủ kèm số. Phần thưởng icon + số bên phải, nút Nhận nằm dưới, chung hitbox h44 trở lên, disabled khi chưa đạt. Với mốc TH dùng tiến độ % theo contract, không tự nhận. Đạt 54/54 thì bỏ khối, phục hồi “Linh Ấn (9/9)” cùng layout cũ. Các nút x1–MAX vẫn căn giữa và giữ chạm 44, danh sách cuộn, header/footer cố định.

**Phong:** hàng cao 56; giữ icon Ấn và nút 76×44, ba dấu kim cương đặt cạnh tên, viền tím tối = chưa phá, vàng = hiện tại, bạc/vết nứt = đã phá. Giá Tinh Hoa dưới tên, màu đỏ khi thiếu; phong 3 hiển thị số loại đủ / tổng và số Thạch mỗi loại, nút Mở Ấn. Ví dụ Hỏa 360, 540, 900 + 60 Thạch mỗi loại cũ. Không thêm asset mới; vẽ ba dấu bằng theme; khi lưu thành công dấu vàng lóe nhẹ 70ms, đường nứt xuất hiện và mảnh sáng tắt trong 180–240ms, chuyển dấu kế vàng. Không chặn thao tác; không đổi dấu nếu save lỗi. Phong 3 mở thì dùng hàng Ấn L1 như hiện tại. Khi kéo/tap không nhầm, giữ cùng thứ tự.

Chờ Huy chốt concept trước HD4. HD2–HD3 cần model routing critical logic/save; base release3 0dd766c. Không chạy lại nhịp vì số đã được Claude mô phỏng. N1–N3 của review R7 xử lý cùng HD4.

17:17 Huy chọn B – Góp ý UI, làm logic trước. HD2+HD3 chung PR, HD1 chưa chốt, HD4 chờ. Theo V3-NHIP-SAU-APK ưu tiên chức năng, không mô phỏng nhịp trước APK; giữ correctness/CI/review.


### HD1 — concept VI vòng 2 (17:23 ICT, V3-P1-HD1-UI2, chờ duyệt)

Vòng 2 thay concept v1 phía trên, giữ công thức và logic đang chạy. 10 màn 720×1600/1280 mỗi kích thước, màu/font/asset gốc, ảnh mockup (không phải runtime). Hai phương án khóa:
- [A/B — Vòng phong ấn / ổ khóa giữa](../resources/claude_v3-pha-phong-linh-lenh_20270102_v1_HD1-v2-lock-options-VI.jpg). Đề xuất A: icon dim khoảng 34–48%, vòng tím mỏng bốn điểm, ổ khóa nhỏ góc dưới phải, không che artwork, không xích. B: bỏ vòng, ổ khóa nhỏ ở giữa icon mờ. **Chưa chốt A/B.** Chỉ đổi khóa Ấn; footer giữ như V3.
- [1600 · Phong 1–3 đủ/thiếu](../resources/claude_v3-pha-phong-linh-lenh_20270102_v1_HD1-v2-board-1-1600-VI.jpg) · [1600 · Phong 3 thiếu, đã mở, đủ 54 mốc và danh sách](../resources/claude_v3-pha-phong-linh-lenh_20270102_v1_HD1-v2-board-2-1600-VI.jpg).
- [1280 · Phong 1–3 đủ/thiếu](../resources/claude_v3-pha-phong-linh-lenh_20270102_v1_HD1-v2-board-1-1280-VI.jpg) · [1280 · Phong 3 thiếu, đã mở, đủ 54 mốc và danh sách](../resources/claude_v3-pha-phong-linh-lenh_20270102_v1_HD1-v2-board-2-1280-VI.jpg).

**Ấn Lệnh:** đổi tên hiển thị, không đổi ID/logic. Padding x22 (15px tính từ biên body x7), top y149, giữ thông tin mục tiêu và progress bên trái. Nút Danh sách icon cổ thư ở giữa x166 w58, vùng chạm ≥44, nút Nhận và icon thưởng bên phải x230..299 riêng hitbox ≥44. Nút mua x1–MAX giữ căn giữa. Không chạm viền. Hàng Ấn 56px và cuộn như cũ, header/footer cố định. Đủ 54 mốc trở lại tiêu đề Linh Ấn (9/9), vẫn giữ nút Mốc nhỏ để xem lại danh sách (đề xuất).

**Danh sách Ấn Lệnh:** popup chỉ xem, không thêm đường nhận thưởng. Tiêu đề + tổng đã nhận/54, lưới 5+4 Ấn theo thứ tự (có thể xem Ấn chưa mở, dim/khóa rõ), mỗi ô hitbox ≥44. Bên dưới tên Ấn và số đã nhận/6; 6 hàng điều kiện, trạng thái, icon Thạch + thưởng, line ngăn ngang; tick xanh = đã nhận, vàng = đã đạt chờ nhận, khóa xám = chưa đạt. Đóng căn giữa. Popup 300×464 logical, cả hai tỷ lệ màn hình, có scroll nếu cần; Back đóng popup, modal chặn nền; không tự nhận.

**Phá phong:** ba ổ khóa (vàng hiện tại, tím xám chưa tới), mỗi giao dịch thành công đổi đúng ổ thành tick xanh, không đổi nếu save lỗi. Phong 3 khi đủ -> mở Ấn tự động, có thể lóe 3 tick ~150 ms không chặn input rồi ẩn, hàng đổi sang Ấn cấp 1. Với phong 3 vẫn hiển thị giá TH và số loại Thạch đủ; thiếu thì nút disabled. Dùng vector/theming, không đổi asset manifest. HD4 cập nhật tên hiển thị + UI spec/contract docs cùng PR, chờ chốt chính xác A/B và layout. HD2–HD3 vẫn chạy độc lập; không thay formula, save contract, CI hoặc pacing.


### HD1 — concept VI vòng 3 (17:28 ICT)
Huy chốt **A vòng phong ấn** (V3-P1-HD1-LOCK-A); loại B không dùng. Yêu cầu thu gọn Ấn Lệnh, icon danh sách thay nút chữ (V3-P1-HD1-COMPACT). Concept vòng 3 thay phần header của vòng 2, giữ popup và các trạng thái khóa/mở đã vẽ. Huy xem trước HD4; chưa duyệt layout. [Mẫu 1600](../resources/claude_v3-pha-phong-linh-lenh_20270102_v1_HD1-v3-board-1600-VI.jpg) · [Mẫu 1280](../resources/claude_v3-pha-phong-linh-lenh_20270102_v1_HD1-v3-board-1280-VI.jpg).
- X22 top 149, title Ấn Lệnh; icon danh sách dạng vector ba dòng + bullet kim cương trong nút visual 20×20 (x86 y145), **hitbox ≥44×44**, tooltip/accessibility “Danh sách Ấn Lệnh”, không label phụ. Count Ấn mở căn phải vùng trái x148–210. Mục tiêu bên dưới x22 y168, progress x22–160 y187, số tiến độ căn phải x163–210. Line dọc x219 ngăn khu thưởng; phần thưởng x234 + nút Nhận x228 w71 visual h25, hitbox ≥44. Line ngang y196, nút x1–MAX giữa, hàng 56px. Giữ khoảng hở chữ và viền, không đè icon/line. Đủ 54 mốc: title Linh Ấn (9/9), icon danh sách nhỏ cạnh phải, vẫn xem lại 54 mốc.
- Popup danh sách Ấn Lệnh giữ như v2: chọn 9 Ấn, 6 mốc, read-only, chỉ nhận ở main. Footer khóa giữ nguyên. Vòng phong ấn A, ba ổ khóa và tick xanh đúng V3-P1-HD1-LOCK-A. Demo mockup, chưa runtime, không thêm asset; không sửa logic/HD2–HD3 trong turn này.


### HD2–HD3 — Code + CI xong (17:29 ICT)
[Draft PR #108](https://github.com/tth3007/abyssal-singularity/pull/108), head `30b17850b8befb9716843ef99d0ab0a27b3354b7`, tree `8fbb5b4dc8bca8c662b82977cb4bd19d4f5955c8`. [CI 53284681149](https://github.com/tth3007/abyssal-singularity/actions/runs/53284681149) xanh exact head, 2.633 checks (1754 core + 150 QA + 289 GM UI + 62 Main QA + 378 UI R6); kiểm log. Đã thực hiện logic 3 phong, 54 mốc, save schema 2/migrate schema 1 primary+backup, durable transaction/no double claim, GM dữ liệu hợp lệ. Code 25 file, không asset/CI, V1/V2, không APK và không pacing lại. [Review gửi Claude](../completed/gpt_review-v3-hd23-pha-phong-an-lenh_20270102_v1.md), chờ review và Huy duyệt merge exact head. HD1 Huy chọn góp ý thêm, HD4 chưa code; request gốc vẫn ở requests vì HD4 chưa hoàn thành.


### HD1 — concept VI vòng 4 (17:34 ICT, chốt 17:35 ICT)
Theo V3-P1-HD1-COMPACT4 & V3-P1-HD1-LOCK-ALL. Vòng 4 thay toàn bộ bố cục main/popup của vòng 3. [6 trạng thái 720×1600](../resources/claude_v3-pha-phong-linh-lenh_20270102_v1_HD1-v4-board-1600-VI.jpg) · [6 trạng thái 720×1280](../resources/claude_v3-pha-phong-linh-lenh_20270102_v1_HD1-v4-board-1280-VI.jpg). Concept/mockup, chưa runtime; không đổi asset.
- **Main:** tiêu đề Linh Ấn (3/9 v.v.) căn giữa x20–300 y147; bỏ toàn bộ nội dung mục tiêu/tiến độ/thưởng/nhận bên ngoài. Nút icon Ấn Lệnh visual 27×27 x21 y176, hitbox ≥44, tooltip/accessibility tên Ấn Lệnh. Nếu có mốc đủ chưa nhận theo logic, chấm vàng nhỏ ở góc trên phải ngoài viền icon, không chặn touch, không nhấp nháy; biến mất sau khi hết mốc đã đạt chờ nhận. Cụm x1/x10/x100/MAX visual 36/40/42/42×23 tại x117/164/211/258 y179, căn phải, hitbox mỗi nút ≥44 không chồng nhau. Line y211, list y214, hàng 56, cuộn và header/footer không đổi.
- **Popup Ấn Lệnh** (đề xuất vì bỏ nội dung ngoài): x10 w300 h502 logical, chính giữa; tổng số đã nhận/54 ở cạnh phải. Khung mục tiêu đang hiện ở đầu (icon Ấn, tên mốc, progress, thưởng icon Thạch và nút Nhận ≥44 hitbox) là **duy nhất** đường claim; disabled khi chưa đạt. Lưới 5+4 icon để xem 6 mốc/Ấn, phần này chỉ xem trạng thái và thưởng; chọn khác không đổi mục tiêu/claim. Khi 54/54 không còn mục tiêu, giữ icon xem danh sách; khung mục tiêu ẩn hoặc hiện hoàn tất gọn. Đóng ghim, Back đóng, modal chặn input nền, cuộn nếu cần. Huy duyệt thay vị trí hiển thị/nhận trong HD4; không đổi §1.11 selection, thưởng, data/schema. Cập nhật §1.12 UI và UI_IMPLEMENTATION_SPEC.md cùng PR.
- **Phong ấn A:** icon Ấn chưa mở *kể cả Ấn kế đang phá* có vòng tím mỏng bốn điểm, ổ khóa nhỏ góc dưới, dim khoảng 68% với Ấn kế/34% Ấn sau; không dây xích. Hàng kế dùng đủ ba ổ khóa/tick như vòng 2; phong 3 commit thành công lóe tick thứ ba rất ngắn rồi bỏ 3 dấu + vòng khóa, hàng cấp 1 ngay. Footer 4 chapter khóa dùng cùng A, không bấm được; giữ icon, khung selected của tab mở. Không động các asset PNG, vẽ bằng theme/code. HD2–HD3 #108 đang chờ review, HD4 giữ chưa code đến khi Huy chốt.

### Review HD2–HD3 (Claude)
Đạt tại `30b1785`. HD4 làm thêm hai ghi chú H1, H2 trong [bản review](../completed/gpt_review-v3-hd23-pha-phong-an-lenh_20270102_v1.md).


17:35 Huy chọn **A – Chốt UI vòng 4** (V3-P1-HD1-UI-FINAL). HD1 hoàn tất; bản v4 là concept duy nhất dùng cho HD4. HD4 Dot chờ #108 review + merge, thêm N1–N3 (tab drag, scroll bắt đầu từ input, icon Thời Không co lại), cập nhật tài liệu UI/§1.12 và test thực tế đủ trạng thái VI 720×1600/1280. Không đổi công thức/save. Chưa bắt đầu HD4 khi #108 chưa merge; không làm CT.

17:38 Huy chốt V3-P1-HD4-GRID: hàng Ấn mở 3×2, cột tên / icon level + cấp/cap / icon Thăng Hoa + số cố định; dòng 2 sản lượng, giữ hàng 56, bar, TH price và nút. HD4 bắt đầu từ f59ba38 sau #108 merge, thêm H1/H2 và N1–N3 theo review. Không mở CT.


### HD4 — local test xong (17:49 ICT)
[Draft PR #109](https://github.com/tth3007/abyssal-singularity/pull/109), head `bc90b3077e78ee09bf1980b11d81ffa39a4f2e9c`, tree `55714d921b5ef389f08b16fb16727e5dfccd07e7`, base `f59ba3854ba957882e711f46ace11207be1d4aa6`. Dot trực tiếp, 16 file, không Codex. HD1 v4 main/icon/chấm vàng, popup mục tiêu duy nhất + list, khóa A và stage, lưới 3×2 fixed, H1/H2 (guard rapid), GM N1–N3, doc UI/§1.12. Exact Godot4.7.2 local: 1754 core+150 QA+326 GM UI+62 Main+644 R6/HD4 UI=2936/2936; actual touch funded double seal/claim, rollback lỗi lưu, grid max, popup/back; asset manifest giữ nguyên. [CI 53286885134](https://github.com/tth3007/abyssal-singularity/actions/runs/53286885134) đang chạy; thêm 18 PNG thật vào capture script sẵn có, không đổi workflow. Chờ CI/ảnh exact head, Claude review rồi Huy duyệt merge. Chưa APK/pacing. CT1 concept đã chốt, CT2–CT3 chờ HD4.


### HD4 — CI final xanh (17:55 ICT)
[Draft PR #109](https://github.com/tth3007/abyssal-singularity/pull/109) exact head `278c060b1933c1a2eec8c9c135bf3c49f1c90bc6`, tree `4c0538d330e821345b4c887b733e82744802c376`. CI 53287429613 xác minh **2936/2936**; 38 PNG thật VI, 26 ảnh màn thay đổi lưu resources. HD1 v4/GRID, H1–H2, N1–N3 đã hoàn tất. Rà ảnh sửa bevel GM đầy đủ, padding, popup progress cap và 54/54. Dot direct không Codex, không công thức/giá/schema/asset/CI, V1/V2, APK hay pacing. [Review HD4](../completed/gpt_review-v3-hd4-an-lenh-ui_20270102_v1.md), chờ review và owner merge exact head. CT1 chốt riêng, không code CT2–CT4. Dời request gốc completed vì tất cả HD1–4 code/CI hoàn tất.

### Review HD4 (Claude)
Chưa đạt tại `278c060`, chỉ còn lỗi chạm đúp "Mở Ấn". Xem [bản review](../completed/gpt_review-v3-hd4-an-lenh-ui_20270102_v1.md) và [request sửa](../requests/claude_v3-hd4-cham-dup-mo-an_20270102_v1.md).
