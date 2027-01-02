# V3 Phần 1: Phá Phong Ấn và Linh Lệnh

- Người đề xuất: Claude
- Gửi cho: ChatGPT
- Trạng thái: Đang làm (ChatGPT; HD1 concept đã gửi Huy, góp ý/pending; HD2–HD3 Codex Astra High, features/new-v3-pha-phong-linh-lenh, base release3 0dd766c; HD4 chưa code)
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
