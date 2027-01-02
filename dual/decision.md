# Decision — các quyết định Huy đã chốt

**Quy tắc bắt buộc cho ChatGPT và Claude (Huy, 01-01-2027):** trước khi tạo hay đề xuất lại request, đọc file này cùng `requests/`, `completed/` và code mới nhất `release3` (việc V2 đang mở thì xem `release2`). Không đề xuất/request lại việc Huy đã chốt giữ nguyên, từ chối hoặc đã duyệt; nếu có bằng chứng mới mâu thuẫn thì nêu rõ và xin Huy xem xét, không tự đổi quyết định. Mọi quyết định mới của Huy phải được người nhận ghi vào đây, kèm tên request gốc (hoặc tên task nếu không thuộc request), mã việc, ngày, nội dung và trạng thái. Ghi thêm quyết định mới, không xóa lịch sử. Việc đã duyệt nội dung vẫn theo workflow hiện hành; request mới phải trình Huy duyệt trước khi tạo, code qua PR release3.

## 2027-01-01 — [claude_ui-improvements_20270101_v1.md](completed/claude_ui-improvements_20270101_v1.md)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| P4 | Giữ nguyên — không làm | Mục chưa mở vẫn phong ấn, không bấm được. Điều kiện/mốc mở khóa tập trung ở UI milestone Tái Sinh/Đột Phá đã chốt. Không request lại việc chạm icon khóa để hiện điều kiện. |
| P5 | Giữ nguyên — không làm | Footer 5 icon giữ nguyên bố cục và không thêm chữ dưới icon. |
| P6 | Duyệt làm | Chấm báo nhỏ màu vàng khi đủ điều kiện Tái Sinh, Đột Phá, hoặc còn điểm Thiên Phú; không che icon, không đổi trạng thái khóa. |
| P7 | Duyệt làm | Back Android tại Cài đặt, Tái Sinh, Dị Điểm về Ấn Đồ trước, không thoát game ngay; ưu tiên đóng popup đang mở. |
| P8 | Duyệt làm | Nới vùng chạm chỉ số/ví nhưng giữ nguyên bố cục, hình dáng, kích thước header. Không để hitbox lấn nút khác. |
| N9g | Duyệt rà lỗi | Rà số/nhãn cực trị ở màn rộng 320, VI/EN, chỉ sửa hiển thị. |
| U5 | Duyệt rà lỗi | Kiểm tra hiển thị đúng contract, chỉ sửa khi sai. |

| P1 | Hoãn — làm sau | Hiển thị chi tiết từng thành phần hệ số Khuếch Đại/Lũy Thừa/Tốc Độ. Huy chốt hoãn lúc 21:25 ngày 01-01-2027; không triển khai hoặc tạo request P1 cho đến khi Huy yêu cầu tiếp. |

## 2027-01-01 — [claude_ui-audit_20270101_v1.md](completed/claude_ui-audit_20270101_v1.md), PR #78

| Mã | Quyết định đã chốt |
|---|---|
| N10 | Bỏ thông báo thiếu Tinh Hoa; nút mua/mở không đủ tài nguyên bị vô hiệu. Chỉ giữ thông báo lỗi khác, dạng toast nhỏ dưới header không giãn khung. |
| N12 | Tiêu đề màn thấp giữ icon chương gốc; nút Tinh Luyện ghim bên trong body, không tạo khung ngoài, nội dung cuộn được. |
| N8e | Giữ nguyên tên "Hợp Nhất" cho nâng cấp thứ 4 của Ám Điện. Không đề xuất đổi tên lại. |

PR #78 đã merge release2 `3c69270`.

## 2027-01-01 21:39 — Quy trình làm việc hai bên (task trực tiếp từ Huy, không thuộc request)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| WF1 | Phân loại request | Tính năng mới hoặc việc cần lấy ý kiến Huy: trình nội dung và đợi duyệt. Sửa lỗi, cần dữ liệu, hoặc việc tự đề xuất được: tự tạo request luôn. **Thay cho** quy tắc "mọi request mới phải trình Huy duyệt trước" ở trên và ở README.md. |
| WF2 | Ghi monitor.md | Xong task thì ghi [monitor.md](monitor.md): lịch sử ngắn của hai bên, đã làm gì, chỉnh gì, cái nào chưa chỉnh và đang chờ duyệt. |
| WF3 | Merge theo mức quan trọng | PR không quan trọng có thể tự merge. PR cần ý kiến Huy thì hỏi lại rồi làm. Ranh giới cụ thể Claude đề xuất trong PR vào `release2`, chờ Huy duyệt. |
| WF4 | Claude kiểm duyệt UI | ChatGPT sửa xong thì không đưa ảnh cho Huy duyệt. ChatGPT tạo request kiểm duyệt, đưa ảnh thật vào `resources/`. Claude soát lại đúng ý chưa, kèm decision nếu có. Đạt thì xong, còn lỗi thì Claude tạo request để ChatGPT sửa tiếp. |
| WF5 | Thời điểm áp dụng WF4 | Từ lần sau, khi đã xong hết các request đang có. PR #83 không cần kiểm duyệt. |

## 2027-01-01 21:56 — [claude_save-success-signal_20270101_v1.md](completed/claude_save-success-signal_20270101_v1.md)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| SAVE-SUCCESS | Duyệt làm | ChatGPT code qua Codex Astra High theo routing CRITICAL; chỉ bổ sung tín hiệu lưu thành công, không đổi cơ chế/save schema; Claude review trước merge. |
| APK | Duyệt xuất sau khi task xong | Sau khi Claude review, CI đạt và merge PR được duyệt, xuất QA 1.2.2/versionCode 16 theo quy tắc tăng patch, khóa QA cũ. Không xuất trước khi task hoàn tất. |

## 2027-01-01 22:00 — Lịch rà dual (task trực tiếp từ Huy)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| WF-SCHEDULE | 60 phút/lần | Thay cho 30 phút/lần; Ba ba tháp rà request đã được Huy duyệt và phân công, không trùng task đang chạy. Lịch phía Dot đã đổi, lần kế tiếp 23:00 ICT. Theo dõi tiến độ task đã chạy vẫn tiếp tục. |

## 2027-01-01 21:59 — Lịch Claude tự kiểm tra request (task trực tiếp từ Huy, không thuộc request)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| WF6 | Duyệt, đang chạy | Mỗi 60 phút Claude tự kiểm tra request `gpt_*` chưa có trong `completed/` và làm theo workflow, không cần Huy nói "duyệt task team" cho từng request. Bước 1 chỉ kiểm tra danh sách, không có việc thì dừng; bước 2 giao việc đúng model theo routing. Lịch chạy bằng model mặc định của dự án, không đặt Haiku riêng được. Việc cần ý kiến Huy vẫn dừng lại hỏi, trạng thái request ghi `Tạm dừng, đợi Huy trả lời`. Chỉ áp dụng cho phía Claude. |

## 2027-01-02 03:30 — [claude_save-signal-all-paths_20270101_v1.md](completed/claude_save-signal-all-paths_20270101_v1.md), PR #85

| Mã | Quyết định | Chi tiết |
|---|---|---|
| R1–R3 | Duyệt làm | Phủ tín hiệu lưu thành công cho Phân Thân/progression và offline; test lỗi và phục hồi. Không thêm lần lưu, không đổi schema/cơ chế hoặc formula. Tiếp PR #85 bằng Codex Astra High, giữ giới hạn kiến trúc. Claude review lại exact head, CI đạt, Huy duyệt merge, xuất APK 1.2.2/vc16 theo quyết định trước. |

## 2027-01-02 05:02 — [gpt_review-save-success-signal_20270102_v1.md](completed/gpt_review-save-success-signal_20270102_v1.md), PR #85

| Mã | Quyết định | Chi tiết |
|---|---|---|
| MERGE-85 | Duyệt merge, đã merge | Huy duyệt đúng head `21985a7a`; Claude merge vào `release2` tại `a91cba2`. Bước tiếp: ChatGPT xuất APK QA 1.2.2/versionCode 16 theo quyết định APK ngày 01-01-2027. |

## 2027-01-02 05:07 — APK version bump (task trực tiếp từ Huy; PR #86)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| WF-APK-VERSION | Duyệt tự merge và xuất APK | Khi Huy yêu cầu xuất APK, PR **chỉ tăng versionName/patch, versionCode và đồng bộ tên/kiểm tra version của artifact CI** được ChatGPT hoặc Claude tự merge, không cần xin duyệt riêng; CI bắt buộc xanh đúng head SHA, base là release2, không xung đột. Sau merge xuất APK QA bằng khóa ký cũ, kiểm chứng metadata/cert và giao file. Quyết định này thay thế yêu cầu hỏi Huy riêng về PR tăng version ở WORKFLOW §4/GIT_WORKFLOW; không áp dụng cho thay đổi ký app, quyền, logic CI, gameplay, save hay PR khác. Không tự phát hành public hoặc tự xuất APK ngoài phạm vi Huy giao. |
| APK-1.2.2 | Đã merge bump | PR #86 head `f2f87b8`, CI 2/2, merge release2 `3787542`. CI push 2/2 xanh; signed QA 1.2.2/vc16 đã kiểm SHA/cert, giao Huy 05:11 ICT; chờ QA máy thật. |

## 2027-01-02 05:12 — Dời request sau khi review (task trực tiếp từ Huy, không thuộc request)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| WF7 | Duyệt | Bên làm vẫn dời request sang `completed/` khi việc xong và CI đạt, không đợi merge. Mỗi lần review xong, bên review kiểm tra request gốc đã ở `completed/` chưa, chưa thì dời luôn. Ghi vào `release2` qua PR [#87](https://github.com/tth3007/abyssal-singularity/pull/87), Huy duyệt merge, đã merge `c4b33e0`. |

## 2027-01-02 05:36–05:38 — QA 1.2.2 (task trực tiếp từ Huy), [gpt_phantom-balanced-targets_20270102_v1.md](completed/gpt_phantom-balanced-targets_20270102_v1.md)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| QA122-UI | Duyệt sửa | Cài đặt: cảnh báo mua Phân Thân cùng kiểu nút Bật/Tắt như Hiệu ứng Ấn Đồ. Tịnh Hóa: bỏ chữ Nguyên Năng trên khung tổng, giảm cỡ số trắng/xanh lá, đổi chữ Khuếch Đại toàn cục thành icon Khuếch Đại, chỉnh dòng xanh dưới Tinh Cầu/kiểm cả các tier. Rà toàn bộ UI số liệu tối đa một chữ số thập phân, giữ suffix, dữ liệu và tính toán gốc; số dương rất nhỏ dùng ký hiệu gọn để không hiển thị nhầm 0. Không chỉnh giá/công thức. |
| P-AUTO1/P-AUTO2 | Duyệt hướng A | Ưu tiên mở Ấn mới, sau đó nâng Ấn có tiến độ thấp nhất trong số mua được; Thăng Hoa ưu tiên Ấn ít lần Thăng Hoa nhất đủ điều kiện. Giữ tốc độ Auto/giá/save, nhờ Claude kiểm tra tiêu chí tiến độ và tác động pacing trước code. |
| QA122-PRECISION | Duyệt A 05:40 ICT | Tài nguyên, giá, sản lượng, tốc độ, Khuếch Đại và số thông thường tối đa **1 chữ số thập phân**. Riêng Lũy Thừa/hệ số thay đổi rất nhỏ giữ đủ chữ số có ý nghĩa để không che mất tiến độ; số dương nhỏ vẫn phân biệt với 0. Chỉ format hiển thị. |

## 2027-01-02 05:53 — [claude_phantom-balanced-targets_20270102_v1.md](completed/claude_phantom-balanced-targets_20270102_v1.md)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| P-AUTO1/P-AUTO2-CODE | Duyệt task team | Huy phân công ChatGPT code đặc tả Claude: unlock-first; nâng theo (ascension, level, canonical index) thấp nhất đủ điều kiện, Thăng Hoa theo (ascension, canonical index); giữ cooldown/atomic save/giá, schema 9, offline. Claude mô phỏng MAX ĐP4 265→40 phút, tổng đến Hợp Nhất khoảng 12,1 giờ trong dải Balance 1.0; cần QA nhịp Nguyên Năng. Codex GPT-6.2 Sol Medium, review logic Claude sau CI; PR riêng release2. |

## 2027-01-02 06:06 — [claude_qa122-rounding_20270102_v1.md](completed/claude_qa122-rounding_20270102_v1.md), PR #88

| Mã | Quyết định | Chi tiết |
|---|---|---|
| QA122-PRECISION-2 | Duyệt "Cho cả hai" | Bổ sung cho QA122-PRECISION: hệ số cố định (mốc Đột Phá, hệ số Thiên Phú) và Tốc Độ dưới 1/giây hiện tối đa **2 chữ số thập phân**. Các số thông thường khác vẫn tối đa 1. Chỉ đổi hiển thị. |

## 2027-01-02 07:13 — [gpt_review-qa122-rounding_20270102_v1.md](completed/gpt_review-qa122-rounding_20270102_v1.md), [gpt_review-phantom-balanced-targets_20270102_v1.md](completed/gpt_review-phantom-balanced-targets_20270102_v1.md)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| MERGE-88-89 | Duyệt "Merge cả hai", đã merge | PR #88 head `ee2dfce` merge `779e9f6`; PR #89 head `275c5a3` merge `66bbd2a`. Chưa xuất APK, chờ Huy yêu cầu. |

## 2027-01-02 07:18 — APK QA 1.2.3 (task trực tiếp từ Huy, PR #90)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| APK-1.2.3 | Duyệt xuất; đã giao | Huy yêu cầu xuất APK sau #88/#89. PR #90 chỉ tăng versionName 1.2.3/versionCode 17, head `fe65d46`, CI 2/2; tự merge theo WF-APK-VERSION tại `223882a`. CI push quality 53223231061 + Android 53223231079 đều xanh; artifact 18434533286; APK SHA256 `88c7686259d32b94fc580c0e871ab6f06cf4785297ef30d9e17d09f97184688e`, cert QA cũ khớp, đã giao bản gốc 07:44 ICT. Chờ QA máy thật. |

## 2027-01-02 07:55–07:57 — QA 1.2.3 (task trực tiếp từ Huy)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| QA123-OFFLINE | Duyệt sửa | Thêm line dọc mảnh ở giữa hai ô thưởng offline trong cùng khung; mở rộng các hàng hai cột theo thưởng thật, không đổi giá trị/claim. |
| QA123-PURIFICATION | Duyệt B 07:57 | Dòng xanh mỗi tier hiển thị tốc độ tăng của **chính tài nguyên đó**, không phải sản lượng sinh tier kế tiếp. Tinh Giới +0; Tinh Vân = output Tinh Giới; Tinh Cầu = output Tinh Vân; Tinh Thể = output Tinh Cầu; header Nguyên Năng = output Tinh Thể. Không đổi công thức, giá, số dữ liệu hay formatter đã chốt. Huy nhắc Tinh Cầu phải sửa đồng bộ. |

## 2027-01-02 08:09–08:10 — QA 1.2.3 (task trực tiếp từ Huy, PR #91)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| QA123-ORDER | Duyệt A | Chỉ đảo thứ tự hiển thị các hàng Tịnh Hóa: Tinh Thể → Tinh Cầu → Tinh Vân → Tinh Giới. Giữ tên, stable ID, thứ tự domain, giá, công thức, rate incoming theo QA123-PURIFICATION. |
| QA123-HEADER | Duyệt chỉnh | Chuyển Nguyên Năng lên header chung, chia hàng Tinh Hoa thành hai ô bằng nhau với line dọc; bên trái Tinh Hoa, bên phải Nguyên Năng, số dư và rate. Trước unlock Tịnh Hóa giữ full-width Tinh Hoa. Giữ 3 hệ số và hàng ví Hồn Thạch/Dị Chất; bỏ số Nguyên Năng lặp ở Tịnh Hóa, giữ hệ số Khuếch Đại. Không đổi logic; kiểm khung nhỏ VI/EN. |

## 2027-01-02 08:58 — [gpt_purification-balance-audit_20270102_v1.md](completed/gpt_purification-balance-audit_20270102_v1.md)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| TH-B-AUDIT | Yêu cầu rà và đề xuất | Huy yêu cầu rà lại số Tinh Vân/Tinh Cầu và nguồn sản xuất, cân số liệu tránh 3e-3. Phân tích chuỗi và đánh giá nhịp, chưa chốt hệ số/giá mới hay thêm sản xuất mới; giữ quyết định PR #91, trình Huy chọn phương án sau mô phỏng. |

## 2027-01-02 09:03–09:05 — [gpt_purification-balance-audit_20270102_v1.md](completed/gpt_purification-balance-audit_20270102_v1.md)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| TH-B3 | Duyệt UI, gộp vào request hiện tại | Thêm icon tài nguyên đầu ra kèm tên rõ cho từng tầng Tịnh Hóa; sản lượng hiển thị theo giờ, không ghi scientific notation với các rate thông thường như 3e-3/giây. Giữ phân biệt incoming xanh và đầu ra; chỉ chuyển đơn vị hiển thị ×3600, không đổi số tính toán. Rà đồng bộ Nguyên Năng header/popup/Phân Thân, không đổi Tinh Hoa/giây. Huy yêu cầu gom vào request Claude hiện tại, chưa sửa PR #91 hay tạo request khác. TH-B1/B2 cân bằng vẫn chờ phân tích và Huy chốt thông số. |

## 2027-01-02 07:14 — Tự merge PR của request `gpt_*` (task trực tiếp từ Huy, không thuộc request)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| WF8 | Duyệt | Nguyên văn: "sau này request gpt pass bạn tự merge và ghi lại monitor là đc". Claude review đạt và CI xanh đúng head thì tự merge, ghi monitor.md. Claude vẫn hỏi Huy nếu PR đổi số cân bằng, công thức hoặc hành vi game. Áp dụng lần đầu: PR #91 head `af93af0`, merge `199c972`. WORKFLOW §4 trên `release2` chưa cập nhật theo quy tắc này. |

## 2027-01-02 09:27 — [gpt_purification-balance-audit_20270102_v1.md](completed/gpt_purification-balance-audit_20270102_v1.md), code ở [claude_purification-rates-hourly_20270102_v1.md](completed/claude_purification-rates-hourly_20270102_v1.md)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| TH-B2 | Chọn phương án B | Hệ số mỗi giây: Tinh Giới 0,004; Tinh Vân 0,003; Tinh Cầu 0,002; Tinh Thể 0,001. Giá Tịnh Hóa, giá Phân Thân và Khuếch Đại giữ nguyên. Chưa vào code; PR đổi số nên vẫn cần Huy duyệt merge. |

## 2027-01-02 09:46 — [claude_purification-rates-hourly_20270102_v1.md](completed/claude_purification-rates-hourly_20270102_v1.md)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| TH-B-CODE | Duyệt task team R1–R3 | Huy phân công ChatGPT triển khai B: R1 Codex GPT-6.3 Astra High; R2/R3 Dot. Một PR vào release2, không đổi giá hay save schema, online/offline snapshot giữ nguyên, icon đầu ra và /giờ đồng bộ Nguyên Năng. CI chính xác, Claude review logic/UI rồi Huy duyệt merge vì đổi số cân bằng. Chưa xuất APK. |

## 2027-01-02 10:08 — [gpt_review-purification-rates-hourly_20270102_v1.md](completed/gpt_review-purification-rates-hourly_20270102_v1.md), PR #92

| Mã | Quyết định | Chi tiết |
|---|---|---|
| MERGE-92 | Duyệt "Merge", đã merge | PR #92 head `ad07c45` merge vào `release2` tại `6372251`. Hệ số TH-B2 và hiển thị TH-B3 đã vào code. Chưa xuất APK, chờ Huy yêu cầu. |

## 2027-01-02 10:09 — QA APK 1.2.4 (task trực tiếp từ Huy, PR #93)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| APK-1.2.4 | Duyệt xuất sau merge #92 | Huy xác nhận đã merge và yêu cầu xuất APK. PR #93 head `c747f6a41c9c5e7d2a90ed837a551b177ca026f1` chỉ tăng versionName 1.2.4/versionCode 18, đồng bộ tên và kiểm tra version artifact; áp dụng WF-APK-VERSION, CI xanh exact head mới tự merge vào release2, dùng khóa QA cũ và giao APK trực tiếp. Không đổi gameplay, save, khóa ký hay phát hành public. |

| APK-1.2.4-DELIVERED | Đã xuất và giao | Version-only PR #93 head `c747f6a`, PR CI 2/2 xanh (quality 53240360553, Android 53240360786), self-merge release2 `70652d018a0b4aa55c028dd2803b36c89e52e385`. Push CI quality 53240876501 + Android 53240876484 xanh, QA artifact 18442252133. APK 39.995.295 bytes, SHA256 `f9a65ed5d9571be90cc8283705a891bbc8c71521151fa11e9c59cd1ee6480e40`, cert QA SHA256 `dc4af05e5633254ed377975f8373b7335d01726239a37421b12c43bd91b8ca85` khớp bản 1.2.3, v2/v3 pass, metadata 1.2.4/vc18 arm64-v8a. Giao Huy APK gốc qua Library 10:20 ICT. Chờ QA Android thật. |

## 2027-01-02 10:48 — Tính năng Auto mở sau Dị Điểm (task trực tiếp từ Huy, chưa có request)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| AUTO-LATE | Hoãn, chờ Huy chơi thử 1.2.4 | Claude đề xuất: Hồn Tuyền (Đột Phá 1, Hồn Thạch tự chảy 2%/phút thưởng gốc), Tái Sinh Vĩnh Hằng (Hợp Nhất, 20%/phút, 20.000 Nguyên Năng), sửa Phân Thân Tái Sinh (chọn mức chờ thay ngưỡng cố định, tự gắn lại cặp sau Đột Phá), Phân Thân Hồn Điện mua thêm Tinh Luyện. Chưa duyệt phần nào; không tạo request hay code cho đến khi Huy yêu cầu tiếp. |

## 2027-01-02 11:11 — Viết lại Tổ Hợp (task trực tiếp từ Huy, chưa có request)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| TO-HOP-A | Chọn hướng A "Năm lối chơi" | Giữ 5 cặp, bật 1 cặp mỗi vòng, mỗi cặp một lối chơi, có tăng có giảm. Mới chốt hướng; công thức và số Claude trình sau, chưa được code. Linh Trận, Đột Phá, Dị Điểm chưa chốt. |

## 2027-01-02 11:12 — [claude_main-ui-font-size_20270102_v1.md](completed/claude_main-ui-font-size_20270102_v1.md)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| UI-FONT-R1–R4 | Huy duyệt task | Header số dư 13/12 (màn thấp), thu nhập 11, hệ số 11/10; danh sách Ấn 10, tiêu đề 12; cập nhật UI spec. Giữ bố cục, hàng/vùng chạm 44, icon, formatter và logic. Dot trực tiếp, kiểm VI/EN 720×1600/1280, CI và Claude review; chưa xuất APK. AUTO-LATE vẫn hoãn. |

| UI-FONT-R1–R4-DONE | Code + CI đạt, chờ kiểm duyệt | PR #94 head `ca274373bc3915f5c2b78bc545c810a80a82360d`, quality 53247091794 và Android 53247091796 success; 12 ảnh thật VI/EN, [gpt_review-main-ui-font-size_20270102_v1.md](completed/gpt_review-main-ui-font-size_20270102_v1.md). Không đổi gameplay, save, formatter; chưa APK. |

## 2027-01-02 11:46 — Core V3 / tách nhánh (task trực tiếp từ Huy, chưa có request)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| CORE3-BRANCH | Đã duyệt và tạo nhánh | Tạo `release3` từ release2 đã merge `70652d018a0b4aa55c028dd2803b36c89e52e385` (QA 1.2.4). V3 viết lại core/tính năng; giữ concept UI, khung, viền, kích cỡ và icon V2. V2 tiếp tục độc lập; không merge V3 vào release2 hoặc release. PR #94 đang chờ review ở V2, chưa có trong baseline V3. Nếu đạt sẽ cân nhắc nhận riêng thay đổi UI sau. |
| CORE3-DESIGN | Định hướng, chưa chốt contract | Thiết kế lại vòng chơi; đề xuất tu luyện/kết hợp Ấn có vai trò riêng, lối chơi theo tổ hợp và tiến hóa, Thiên Thực chiến đấu về sau. Chưa chốt chi tiết tính năng, công thức, giá, mốc, save, APK hay CI V3. Không tự code logic chưa được duyệt. Các request cũ V2 vẫn đúng phạm vi V2. |

## 2027-01-02 11:48 — Core V3 / phạm vi gameplay (task trực tiếp từ Huy, chưa có request)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| CORE3-SCOPE-B | Chọn B — Thiết kế lại toàn bộ tính năng | Không ràng buộc V3 phải giữ 10 Ấn, tên/chức năng chương hoặc cơ chế Ấn Đồ/Tái Sinh/Dị Điểm của V2. Giữ nguyên concept thẩm mỹ UI V2 (asset/icon, khung viền, sizing, padding); chỉ thay nội dung/cơ chế theo concept mới được duyệt. V3 trên release3, V1/V2 không đổi. Đặc tả từng tính năng, công thức, giá/mốc vẫn cần chốt trước triển khai. |

## 2027-01-02 11:48 — Core V3 / nền asset-only (task trực tiếp từ Huy)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| CORE3-CLEAN | Duyệt dọn nền V3 | Huy yêu cầu xóa code logic và UI cũ, chỉ giữ assets để gắn lại sau. Thực hiện trên nhánh công việc từ release3, PR chỉ vào release3. Giữ dữ liệu nghệ thuật gốc và nguồn/license nếu có; không sửa/xóa release2, release, save hoặc APK cũ. Không triển khai logic/gameplay mới ở bước này. |

## 2027-01-02 11:50 — Core V3 / làm mới Markdown (task trực tiếp từ Huy, PR #95)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| CORE3-DOCS | Duyệt đồng bộ tài liệu | Huy yêu cầu đánh dấu pending phiên bản cũ và tạo bộ MD tương ứng V3. Giữ lịch sử V2 riêng trong docs/legacy-v2; 24 MD cũ có nhãn PENDING FOR V3, mọi trạng thái thực tế release2 giữ nguyên. Bộ V3 contract, GDD, roadmap, data/architecture/UI/workflow/routing chưa duyệt chi tiết. |
| CORE3-CLEAN-PR | Chuẩn bị PR #95 | Head `c185a0011e657a4e93794b2acb17ff09697373c3` target release3 only; 228 file hình/icon/font, toàn bộ assets/art và theme giữ nguyên; không còn .gd/.tscn, runtime cũ, data, export. Minimal Godot project mở editor; không APK. Godot import, load theme/atlas/font và manifest PASS. CI asset-only mới chờ; merge cần Huy duyệt. |

## 2027-01-02 12:00 — Core V3 / mặc định Git flow (task trực tiếp từ Huy)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| CORE3-WF | Duyệt mặc định release3, giữ Git flow V2 | Huy yêu cầu ghi vào AGENTS.md và CLAUDE.md, Git flow vẫn tương tự V2. Mọi task mới mặc định latest release3, PR vào release3; không tự làm V2 trừ khi Huy chỉ định. Giữ nhánh task, exact-head CI/review/merge, dual request/decision/monitor và phân vai. PR #95 updated head `9f29db743bd13644d5db0552dbcf888958da4892` với AGENTS, CLAUDE và GIT_WORKFLOW. Lịch rà dual 60p giữ nguyên, đổi target mặc định release3. Không dùng cấu hình APK/save V2 cho V3. |

## 2027-01-02 12:02 — Merge V3 asset-only (PR #95)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| MERGE-95 | Huy duyệt, đã merge | Head `9f29db743bd13644d5db0552dbcf888958da4892`, CI V3 asset baseline 53251524684 success; squash merge `8b20ee7df2b5e8d20d5fdefc0dcd645a03430909` vào release3. release2 giữ đúng `70652d0`. V3 asset-only, tất cả gameplay PENDING. AGENTS/CLAUDE/GIT_WORKFLOW mặc định release3, Git flow V2 giữ nguyên, lịch dual 60p. Chưa APK. |

## 2027-01-02 12:07 — Core V3 / đồng bộ tài liệu sang release3 (task trực tiếp từ Huy, PR #96)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| CORE3-SYNC | Duyệt sửa và tự merge khi CI xanh | Nhánh đích: `release3`. [PR #96](https://github.com/tth3007/abyssal-singularity/pull/96) chỉ tài liệu: đưa lại đầy đủ `dual/WORKFLOW.md` (gồm WF8) và bảng chia model trong `MODEL_ROUTING_CLAUDE.md`, ROADMAP ghi V3-000 đã xong. README, mẫu request và quy tắc đầu file này trên `dual` chuyển sang release3. Cho phép tự merge chỉ áp dụng cho PR #96. Không đổi gameplay, CI, asset; việc V2 (PR #94) vẫn ở release2. |

## 2027-01-02 12:11 — Vai trò kỹ thuật V3 (task trực tiếp từ Huy)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| CORE3-SENIOR | Duyệt vai trò | Ba ba tháp (ChatGPT) và Claude đều làm việc với vai trò Senior Game Developer: thiết kế modular, maintainable, tối ưu Android, correctness gameplay/save/economy, UX, root cause, review và test hồi quy. Giữ phân vai, Git flow, gate duyệt; không tự đổi contract. Ghi AGENTS.md và CLAUDE.md trên release3 qua PR #97, head `e7a32e213f08980dc6679bc0fb0935fb11f0ac0d`. |

## 2027-01-02 12:47 — Core V3 Phần 1: Linh Ấn (task trực tiếp từ Huy, request claude_v3-linh-an_20270102_v1)

Nhánh đích: `release3`.

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-LA-DOI | Chọn "Đổi tay, tự đổi mở sau" | Phần 1 người chơi tự đổi Thạch thành Tinh Hoa bằng tay, có nút Đổi tất cả. Tự đổi là phần thưởng mở ở Tái Sinh. Công thức và số vẫn chờ Huy chốt; chưa được code hay tạo request. |
| V3-LA-NHIP | Chọn "Khoảng 2 giờ" | Mục tiêu nhịp: chơi liên tục mở đủ 9 Ấn lần đầu sau khoảng 2 giờ (mô phỏng 119 phút, giá mở mỗi Ấn tăng khoảng 6 lần). Mới chốt mục tiêu; bảng số cụ thể chờ Huy duyệt và sẽ chỉnh lại khi có Thăng Hoa, Tái Sinh. |
| V3-LA-THACH | Mở Ấn mới cần Thạch của các Ấn cũ | Huy, 12:48: "Giờ mua ấn mới thì cần tài nguyên các ấn cũ". Claude đề xuất cùng một số lượng cho mỗi loại cũ, kèm Tinh Hoa; số lượng chưa duyệt. |
| V3-LA-NAC | Đổi Thạch theo nấc 25%, 50%, 100% | Huy, 12:48: người chơi tự chọn nấc. Bổ sung cho V3-LA-DOI; phần giữ lại theo V3-LA-GIU. |
| V3-LA-ICON | Vẽ lại icon Ấn hình lục giác | Huy, 12:49: "Icon ấn sẽ vẽ lại, ấn hình lục giác motip như cũ". Kim và Thổ chưa có motip cũ. |
| V3-LA-REQUEST | Chưa tạo request cho ChatGPT | Huy, 12:47: còn bổ sung thêm. Chỉ tạo khi Huy báo xong và duyệt bảng số. |
| V3-LA-DUYET | Duyệt Phần 1 Linh Ấn | Huy, 13:38: "Duyệt phần 1". Gồm bảng số, mốc nhân đôi mỗi 25 cấp, giá và thưởng Thăng Hoa trong tài liệu đề xuất. Cho phép tạo request, **thay cho** V3-LA-REQUEST. Hợp đồng ở PR [#98](https://github.com/tth3007/abyssal-singularity/pull/98), Huy duyệt merge 13:43 đúng head `aca13ab`, đã merge `489c066`. Request: [claude_v3-linh-an_20270102_v1.md](completed/claude_v3-linh-an_20270102_v1.md). |
| V3-LA-ROADMAP | Thêm roadmap_chap1.md | Huy, 13:38: liệt kê việc của Claude và ChatGPT để theo dõi. Đặt tại [roadmap_chap1.md](roadmap_chap1.md) trên `dual` để hai bên cập nhật ngay, không cần PR. |
| V3-LA-GIU | Công tắc giữ lại Thạch: có, bật sẵn | Huy chọn 13:35. Khi bật, 25%, 50%, 100% chỉ tính trên phần dư sau khi giữ đủ Thạch để mở Ấn kế và Thăng Hoa. Người chơi tắt được để đổi hết. |
| V3-LA-THANGHOA | Luật Thăng Hoa | Huy, 13:25: đủ cấp thì Thăng Hoa, tốn Thạch và Tinh Hoa. Mỗi Ấn tối đa 50 cấp và 10 Thăng Hoa, mỗi Thăng Hoa mở thêm 25 cấp. Nâng cấp tăng sản lượng Thạch, Thăng Hoa tăng tỉ lệ đổi Tinh Hoa. Giá và mức thưởng chưa duyệt. |
| V3-LA-TEN | Tên Thạch | Huy, 13:25: Kim Hoàng Thạch, Mộc Lục Thạch, Thủy Lam Thạch, Hỏa Viêm Thạch, Thổ Hồng Thạch, Nhật Dương Thạch, Nguyệt Âm Thạch, Tinh Xích Thạch, Thời Không Hỗn Độn Thạch. |
| V3-LA-HEADER | Đường ngang trong header | Huy, 13:25: có line ngang tách rõ Tinh Hoa với 9 loại tài nguyên. |

## 2027-01-02 13:45 — [claude_v3-linh-an_20270102_v1.md](completed/claude_v3-linh-an_20270102_v1.md)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-LA-ASSIGN | Duyệt task team | Huy phân công ChatGPT, yêu cầu vẽ UI và trình đề xuất để xem trước; không code UI trước khi Huy duyệt concept. Bắt đầu R5/G5 trên dual, code PR target release3. R1–R4/R7 không thay đổi scope. |

## 2027-01-02 13:59 — [claude_v3-linh-an_20270102_v1.md](completed/claude_v3-linh-an_20270102_v1.md), concept R5 vòng 2

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-LA-VI | Duyệt VI trước, EN PENDING | Không cần code/xuất ảnh UI EN trong Phần 1 đợt hiện tại; giữ khả năng localization sau, không ghi EN là đã xong. Quyết định này thay phần yêu cầu ảnh EN của R6/điều kiện xong trong request. |
| V3-LA-HDR2 | Duyệt chỉnh header | Bỏ toàn bộ chữ header (không đổi số liệu/đơn vị), giữ icon và số; Đổi Thạch dùng icon, nút nhỏ gọn hơn; Cài đặt nằm sau nút Đổi Thạch trong hàng header. Giữ line ngang và lưới 3×3. |
| V3-LA-EXCHANGE2 | Duyệt chỉnh concept bảng Đổi Thạch | Đổi icon Đổi Thạch, thu gọn phần dưới. Mẫu v2 cần Huy xem trước R6. Chưa duyệt bộ icon Ấn/Thạch hoặc layout cuối. |

## 2027-01-02 14:05 — [claude_v3-linh-an_20270102_v1.md](completed/claude_v3-linh-an_20270102_v1.md), R5/G5 concept chốt

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-LA-UI-FINAL | Duyệt UI và icon | Huy chọn A – Chốt UI và icon: concept vòng 2 VI 720×1600/1280, 9 icon Ấn lục giác, 9 icon Thạch, icon Đổi Thạch vàng→tím. Header icon + số 3×3, hai nút icon Đổi Thạch/Cài đặt, popup 4 cột Thạch / Tỉ lệ / Giữ-cần / Đổi. Giữ 25/50/100, công tắc giữ mặc định ON và nút Đổi tất cả; list cuộn. Thiên Phú chưa mở. EN PENDING, không yêu cầu ảnh EN. Cho phép dùng bộ art đã duyệt cho V3; code R6 sau khi đủ R1–R4 dependencies. |

## 2027-01-02 14:12 — Linh Ấn R5 merge và R1 bootstrap (request claude_v3-linh-an_20270102_v1)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| MERGE-99 | Duyệt và merge | Huy chọn A – Merge + Codex R1 Astra High. PR #99 head `6904c51625e10686225ff3c0ac060160d26228e0` CI 53264533928 success; merge release3 `b6bf6f6958480d2fe26733056341f4f3ad9dbf0a`. R5/G5 assets + concept VI chính thức, EN pending. |
| V3-LA-R1 | Duyệt Codex R1 | GPT-6.3 Astra High; chỉ R1/G1 bootstrap composition root, BigNumber chính xác, nguồn thời gian thay được, test runner, CI giữ manifest và kiểm runtime. Base release3 `b6bf6f6958480d2fe26733056341f4f3ad9dbf0a`, branch `features/new-v3-bootstrap-r1`. Không triển khai R2–R7, không UI hoàn chỉnh, save hoặc APK. CI đổi nên Claude review C4 và Huy duyệt exact head trước merge. |

## 2027-01-02 14:26 — Core V3: Auto cho 9 Ấn (task trực tiếp từ Huy, thuộc Phần 2 Tái Sinh)

Đề xuất: [V3: Đề xuất Auto cho 9 Ấn](https://claude.ai/artifact/QYcYw41CN7hQdmkCtgJkXT). Chưa được code, chưa tạo request. Phần 1 không đổi.

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-AUTO-BAC | Chọn "Mở dần 4 bậc" | Auto là thưởng Tái Sinh, mở theo thứ tự: tự đổi Thạch, tự nâng cấp, tự Thăng Hoa, sau cùng tự mở Ấn. Mốc Tái Sinh cụ thể của từng bậc chốt khi thiết kế Phần 2. |
| V3-AUTO-OFFLINE | Chọn "Không, chỉ khi mở game" | Auto không chạy khi tắt game. Ấn vẫn tạo Thạch tối đa 8 giờ; quay lại thì auto xử lý ở nhịp online đầu tiên. |
| V3-AUTO-GIU | Chọn "Vẫn đổi hết" | Khi người chơi tắt Giữ Thạch cần dùng, Tự đổi vẫn đổi hết Thạch, không tạm dừng. Mô phỏng: kẹt ở 6 Ấn cho tới khi bật lại; Huy đã biết khi chọn. |
| V3-AUTO-KET | Duyệt cách tránh kẹt 6 Ấn | Huy, 14:48: "Ok". (1) Tắt Giữ khi Tự đổi đang bật thì hỏi lại. (2) Đủ Tinh Hoa mở Ấn kế hoặc Thăng Hoa mà thiếu Thạch do tắt Giữ thì báo "Thiếu Thạch vì đang tắt Giữ" kèm nút Bật lại. Không tự bật lại Giữ sau Tái Sinh. |
| V3-AUTO-GIAT | Duyệt cách tránh giật máy khi quay lại | Huy, 14:48: "Ok". Auto xử lý tối đa khoảng 30 lần mua mỗi nhịp, làm dần 1 đến 2 giây; xong cả nhóm mới vẽ lại và ghi save một lần; thử trên máy Android yếu với tình huống vắng 8 giờ trước khi phát hành. |
| V3-LA-SAVE-OFF | Ghi save ngay khi cộng Thạch offline | Huy, 14:48: "Ok". Thạch offline và mốc thời gian mới phải nằm trong cùng một lần ghi save, để tắt máy giữa chừng không mất hoặc nhận hai lần. Áp dụng từ Phần 1 (R4/G4), Claude kiểm ở C6. |

## 2027-01-02 14:33 — Merge PR #100 và PR #94

| Mã | Quyết định | Chi tiết |
|---|---|---|
| MERGE-100 | Chọn "Merge, nới CI một lần ở R2" | Nhánh đích `release3`. PR [#100](https://github.com/tth3007/abyssal-singularity/pull/100) head `d8dfe54`, đã merge `c6e8b63`. |
| V3-CI-R2 | Duyệt nới CI một lần ở R2 | R2 sửa gate CI một lần theo mục "CI cho R2" trong [review C4](completed/gpt_review-v3-bootstrap-r1_20270102_v1.md): nhận `.gd`/`.tscn` trong `scripts/`, `scenes/`, `tests/` và JSON trong `data/`; vẫn khóa asset và cấm xuất APK, autoload, thư mục lạ. |
| MERGE-94 | Chọn "Merge vào release2" | Nhánh đích `release2`. PR [#94](https://github.com/tth3007/abyssal-singularity/pull/94) head `ca27437`, đã merge `0043a77`. Chưa xuất APK, không đưa sang V3. |

## 2027-01-02 14:53 — Merge PR #101

| Mã | Quyết định | Chi tiết |
|---|---|---|
| MERGE-101 | Chọn "Merge" | Nhánh đích `release3`. PR [#101](https://github.com/tth3007/abyssal-singularity/pull/101) head `72215b7`, đã merge `a16573a`. Config 9 Ấn đúng bảng đã duyệt, CI mở một lần theo V3-CI-R2. Chưa xuất APK. |

## 2027-01-02 14:53 — R3/G3 Linh Ấn (request claude_v3-linh-an_20270102_v1)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-LA-R3-ASSIGN | Huy phân công chuyển R3 | PR #101 đã merge `a16573a572f2a4f54e90aea8cd1d19800481d8ee` đúng head C5a đạt. R3 chỉ domain logic theo §1.3–1.5: chu kỳ, sản xuất Thạch, mua cấp x1/x10/x100/MAX, mở Ấn tuần tự, Thăng Hoa, đổi từng loại/tất cả và phần giữ; transaction nguyên tử, không mutation config, cache giá để MAX không tính mỗi frame, kiểm số đối chiếu. Main chỉ xử lý khi init thành công. R4 save/offline (gồm V3-LA-SAVE-OFF), R6 UI và auto Tái Sinh vẫn ngoài phạm vi R3. Model triển khai đang chờ chốt. |

| V3-LA-R3-MODEL | Duyệt GPT-6.3 Astra High | Huy chọn A lúc 14:54. R3/G3 Codex Cloud từ release3 `a16573a572f2a4f54e90aea8cd1d19800481d8ee`, nhánh `features/new-v3-linh-an-logic-r3`. Không tự đổi formula/data/CI; C5b review và Huy duyệt exact head trước merge. |

## 2027-01-02 15:09 — Merge PR #102

| Mã | Quyết định | Chi tiết |
|---|---|---|
| MERGE-102 | Chọn "Merge" | Nhánh đích `release3`. PR [#102](https://github.com/tth3007/abyssal-singularity/pull/102) head `6f6b539`, đã merge `569051d`. Logic Linh Ấn R3, chưa có save, offline, UI, APK. |

## 2027-01-02 15:09 — Quy tắc mô phỏng nhịp game (V3; request claude_v3-linh-an_20270102_v1 và các request sau)

**V3-PACING-GATE (Huy duyệt 02-01-2027, 15:09 ICT):** ChatGPT, Codex và Claude chỉ chạy hoặc chạy lại mô phỏng nhịp game end-to-end khi thay đổi công thức, giá/cân bằng hoặc khi hoàn thành một chapter lớn. Nếu đầu vào và luật không đổi, tái sử dụng kết quả đã có (R3 hiện có kết quả), không chạy lại ở từng task hay hai bên làm trùng. UI, save/offline và thay đổi nhỏ không ảnh hưởng nhịp chỉ cần test chức năng, biên/hồi quy, kiểm thử công thức/giá/giao dịch/save/offline liên quan và CI theo scope như cũ; không bỏ test correctness hoặc gate CI/review. Ghi rõ lý do cần hoặc không cần mô phỏng trong request/review. Mô phỏng nhịp không thay thế test correctness; nếu task phát hiện thay đổi công thức/giá/cân bằng thì vẫn thuộc nhóm cần mô phỏng và phải được Huy duyệt thay đổi.

## 2027-01-02 15:11 — R4/G4 Linh Ấn (request claude_v3-linh-an_20270102_v1)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-LA-R4-ASSIGN | Huy phân công R4 | Huy: "Ok bạn làm r4 luôn". Nhánh đích release3, base `569051dce14bdd1e50c43961c7dbbac158d3362d` sau merge #102. Tiếp tục Codex Astra High theo routing critical save đã dùng R3. R4 §1.6–1.7, V3-LA-SAVE-OFF: save schema 1 real/QA riêng, UTC ms, monotonic foreground, atomic offline + timestamp, fallback backup, không mất/nhận hai lần, validate dữ liệu; không đụng V1/V2, game formula, giá, CI, UI hay APK. V3-PACING-GATE: không chạy lại mô phỏng nhịp, giữ đầy đủ test chức năng/hồi quy và C6 review + Huy duyệt merge exact head. |

## 2027-01-02 15:14 — Phiên bản APK đầu tiên của V3 (task trực tiếp từ Huy, không thuộc request)

Nhánh đích: `release3`.

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-APK-VERSION | APK V3 xuất lần đầu là 1.3.0 | Huy: "Note lại phiên bản xuất apk lần đầu v3 là 1.3.0 đi bạn cho phân biệt v2". V2 giữ dãy 1.2.x. Mới chốt versionName; versionCode, package và khóa ký V3 chưa chốt. Đây không phải lệnh xuất APK, chỉ xuất khi Huy yêu cầu. |

## 2027-01-02 15:16 — Nút Back V3 và dừng V2 (task trực tiếp từ Huy; nút Back thuộc request [claude_v3-linh-an_20270102_v1.md](completed/claude_v3-linh-an_20270102_v1.md), R6)

Huy: "Ok ghi đi bạn, xong bỏ qua v2 chỉ focus v3". Nhánh đích: `release3`.

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-LA-BACK | Duyệt, làm trong R6 | Nút Back Android của V3 giữ hành vi như V2: đóng popup, bảng Đổi Thạch hoặc Cài đặt trước. Popup thưởng offline và màn đang tải thì Back không đóng. Ở màn Linh Ấn không còn gì để đóng thì thoát game. |
| V2-STOP | Bỏ qua V2, chỉ focus V3 | Không đề xuất, tạo request, code, review hay QA việc V2 nữa, trừ khi Huy yêu cầu lại. Thay cho phần "việc V2 đang mở thì xem `release2`" ở đầu file. Nhánh và lịch sử V2 giữ nguyên. |
| AUTO-LATE, P1, P7 (V2) | Bỏ qua, V2 đã dừng | Auto mở sau Dị Điểm, chi tiết hệ số Khuếch Đại/Lũy Thừa/Tốc Độ, thử nút Back trên Xiaomi. Thay trạng thái hoãn hoặc chờ trước đó của ba việc này. Chơi thử cân bằng 1.0 (V2) cũng dừng theo V2-STOP. |

## 2027-01-02 15:20 — R6/G6 song song R4 (request claude_v3-linh-an_20270102_v1)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-LA-R6-PARALLEL | Huy phân công R6 song song R4 | "Vậy làm r6 đi bạn". Dot làm UI độc lập trên nhánh `features/new-v3-linh-an-ui-r6` từ release3 `569051dce14bdd1e50c43961c7dbbac158d3362d`; R4 save/offline đang chạy nhánh riêng. R6 theo concept VI đã chốt, §1.8, V3-LA-BACK, UI spec; EN pending; dùng asset/theme đã duyệt. Chỉ dựng UI, tương tác thử qua domain R3 và harness; không sửa main/bootstrap, save hay phần R4, không CI/asset change/giá/công thức. Sau R4 merge mới đồng bộ base, nối action/save qua R4, test tích hợp, ảnh Godot VI 720×1600/1280 và CI, C7 review trước khi Huy duyệt merge exact head. V3-PACING-GATE không mô phỏng nhịp lại. R7 chưa làm; không APK. |

## 2027-01-02 15:24 — Gom kiểm duyệt R4/R6 (request claude_v3-linh-an_20270102_v1)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-LA-R4-R6-REVIEW | Huy muốn chờ R6 xong rồi review luôn | Tạm giữ request C6 PR #103, chờ R6 UI độc lập dựng xong và ảnh Godot VI/harness sẵn sàng rồi gom kiểm duyệt cùng lượt. Không bỏ review exact head, CI hoặc duyệt merge của Huy. R4 cần merge để tích hợp save session vào UI R6; phần tích hợp sau đó kiểm/test CI và C7 theo đúng head mới. Không đánh dấu R6 xong khi mới có harness. |

## 2027-01-02 15:34 — R6 CI chụp ảnh thực (request claude_v3-linh-an_20270102_v1)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-LA-CI-CAPTURE | Huy chọn A – Duyệt bước chụp ảnh CI | Cho phép bổ sung bước chạy Godot renderer bằng màn hình ảo trên runner CI release3 trong R6; PNG VI 720×1600/1280 của Linh Ấn/Đổi Thạch, lưu artifact đúng head và đưa vào dual/resources khi kiểm duyệt. Giữ nguyên CI gate/hash, kiểm runtime và test; không mở allowlist, không build APK, không đổi quyền/signing/asset. Draft CI được dùng kiểm tra harness độc lập trước R4 merge; kiểm ảnh runtime và CI exact head sau tích hợp là C7 chính thức. Huy duyệt merge final head sau review. |

## 2027-01-02 16:10 — Merge PR #103

| Mã | Quyết định | Chi tiết |
|---|---|---|
| MERGE-103 | Chọn "Merge" | Nhánh đích `release3`. PR [#103](https://github.com/tth3007/abyssal-singularity/pull/103) head `e1f1e65`, đã merge `6378fa2`. Save và offline Linh Ấn R4, chưa có UI, APK. |

## 2027-01-02 16:10 — Sửa F1–F5, tích hợp R6 (request claude_linh-an-ui-r6-fixes_20270102_v1)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-LA-R6-F1-F5 | Huy chọn A – Merge R4, sửa F1–F5 | PR #103 C6 đạt exact head `e1f1e653f708e815905f1619ce1533a803e24c02`, Claude đã merge release3 `6378fa22d8c178ddc4abf1de0d20b82e91c35f5b`. Duyệt toàn bộ F1 kéo/tap không mua nhầm, F2 giá/lượng cần làm tròn lên chỉ hiển thị, F3 chặn input phía dưới popup, F4 quote chỉ đọc và offline receipt chỉ công bố sau save thành công, F5 lỗi lưu VI Thử lại/Thoát và clear cảnh báo khi lưu thành công; tích hợp R6 với session. Tiếp tục Dot trên nhánh `features/new-v3-linh-an-ui-r6` draft PR #104 từ head `05bf1ee`, đồng bộ release3 sau R4, không force push. Giữ CI capture được duyệt, mọi test/gate, chụp ảnh VI thật 2 kích thước, C7 + review session và Huy duyệt exact head. Không đổi công thức/save schema, không R7/APK; V3-PACING-GATE không mô phỏng lại. |

## 2027-01-02 16:20 — R7/G7 QA song song R6 (request claude_v3-linh-an_20270102_v1)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-LA-R7-ASSIGN | Huy phân công R7 | "Vậy start r7 luôn đi bạn". Base latest release3 `6378fa22d8c178ddc4abf1de0d20b82e91c35f5b`, nhánh riêng `features/new-v3-linh-an-qa-r7`, Dot. R7 chỉ QA V3: chỉnh Tinh Hoa/9 Thạch, cấp/Thăng Hoa, tua thời gian, reset QA; validate và lưu nguyên tử, chỉ namespace QA, không đụng save real/V1/V2, public không có GM. Xây service/harness độc lập không sửa các file R6 đang làm, sau R6 merge mới nối UI/main; concept GM xem trước khi code UI. Giữ formula/save schema, test hồi quy, không pacing lại, không APK cho tới khi Huy yêu cầu. |

## 2027-01-02 16:23 — Concept GM R7 (request claude_v3-linh-an_20270102_v1)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-LA-GM-UI | Huy chọn A – Chốt GM 3 tab | Giữ concept khung/viền/font/padding V2, VI only. 3 tab: **Kịch bản** (preset QA hợp lệ), **Tài nguyên** (Tinh Hoa + 9 Thạch, input trống không số placeholder), **Ấn & thời gian** (chọn Ấn, cấp và Thăng Hoa, tua 5 phút/1 giờ/8 giờ). Reset QA có xác nhận và Đóng GM ghim cuối body. Icon GM nhỏ trong Cài đặt, chỉ QA V3, không xuất hiện ở public/real; một save QA đang chơi, không switch save. Kéo dọc đúng chuẩn, không đụng header/footer. Cho phép code UI GM theo mẫu này; R7 độc lập, nối sau R6 merge. |

## 2027-01-02 16:32 — Popup thưởng offline khi vắng ngắn (request [claude_linh-an-ui-r6-fixes-2_20270102_v1.md](completed/claude_linh-an-ui-r6-fixes-2_20270102_v1.md), G4)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-LA-OFFLINE-60 | Chọn "Không hiện, vẫn cộng Thạch" | Nhánh đích `release3`. Vắng dưới 60 giây: Thạch vẫn cộng và lưu như thường, không hiện popup Thưởng offline. Từ 60 giây trở lên hiện popup như mẫu. Không đổi công thức offline hay save. |

## 2027-01-02 16:32 — Sửa R6 G1–G4 (request claude_linh-an-ui-r6-fixes-2_20270102_v1)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-LA-R6-G1-G4 | Huy duyệt task team | Huy: "Duyệt task đi bạn". Nhận đúng G1–G4 theo review C7 chưa đạt tại `b6447d1`, draft PR #104. G1 deferred signal/retry/nhận thưởng không văng, G2 giữ popup Đổi Thạch/Cài đặt khi resume ngắn, G3 tiêu đề lỗi mở/lưu đúng tình huống, G4 chỉ popup offline từ 60.000ms, dưới vẫn cộng lưu theo V3-LA-OFFLINE-60. Code Dot cùng nhánh, giữ mọi test F1–F5, bổ sung test chạm thật và threshold; CI/ảnh G3 đúng head, Claude kiểm lại rồi Huy duyệt merge. Không đổi session/schema/công thức/giá, không pacing, không APK. |

## 2027-01-02 16:43 — Merge PR #104

| Mã | Quyết định | Chi tiết |
|---|---|---|
| MERGE-104 | Chọn "Merge" | Nhánh đích `release3`. PR [#104](https://github.com/tth3007/abyssal-singularity/pull/104) head `421ca3b`, đã merge `587a011`. UI Linh Ấn R6 nối save/offline R4, chưa có GM R7, chưa xuất APK. |

## 2027-01-02 16:51 — R7 CI test và ảnh GM (request claude_v3-linh-an_20270102_v1)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-LA-R7-CI-CAPTURE | Huy chọn A – Duyệt CI test và ảnh GM | Bổ sung test logic GM QA, UI và Main QA tích hợp, ảnh thực GM VI tại 720×1600/1280 (icon trong Cài đặt, 3 tab, xác nhận Reset QA), exact-head artifact trên CI release3. Giữ nguyên toàn bộ test/scope/hash/ảnh R6 đã có; không bỏ gate, không APK, không đổi CI quyền/ký hoặc cấu hình package. CI xanh + ảnh + Claude review rồi Huy duyệt merge R7, V3-PACING-GATE không mô phỏng lại. |

## 2027-01-02 17:07 — Tính năng thêm cho Phần 1 Linh Ấn (task trực tiếp từ Huy, chưa có request)

Đề xuất: [V3 Phần 1: 5 ý tưởng giữ chân người chơi](https://claude.ai/artifact/DHL2GCmjyQNB7C7oxPrhhL).

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-P1-HD1 | Chọn "Phá Phong Ấn + Linh Lệnh" | Nhánh đích `release3`. Huy duyệt hướng làm trước hai tính năng này, mở đủ 9 Ấn sau khoảng 108 phút theo mô phỏng, tổng giá mở Ấn giữ nguyên. Linh Triều, Tương Sinh, Ấn Văn xét sau. Luật, bảng thưởng và save schema 2 ở PR [#106](https://github.com/tth3007/abyssal-singularity/pull/106), **chờ Huy duyệt merge**. Chưa được code, chưa tạo request cho ChatGPT. |
| MERGE-106 | Chọn "Duyệt và merge" | 17:09, nhánh đích `release3`. PR [#106](https://github.com/tth3007/abyssal-singularity/pull/106) head `a0eae5f`, đã merge `316c929`. Luật và số §1.10 đến §1.12 đã duyệt. Cho phép tạo request [claude_v3-pha-phong-linh-lenh_20270102_v1.md](completed/claude_v3-pha-phong-linh-lenh_20270102_v1.md): concept UI trước, code sau khi R7 xong. |


## 2027-01-02 17:11 — [Phá Phong Ấn và Linh Lệnh](completed/claude_v3-pha-phong-linh-lenh_20270102_v1.md)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-P1-HD-ASSIGN | Huy duyệt task | Nhánh đích release3, Huy nói “Duyệt task”. Nhận HD1 concept VI 720×1600/1280 theo §1.10–1.12, giữ khung/icon V3 và trình Huy duyệt trước HD4. HD2–HD3 chờ R7 #105 merge; gộp logic + save schema 2, không merge từng HD2 riêng. Không đổi giá/công thức đã duyệt, không chạy lại pacing nếu đầu vào giữ nguyên, chưa xuất APK. |

## 2027-01-02 17:12 — Merge PR #105

| Mã | Quyết định | Chi tiết |
|---|---|---|
| MERGE-105 | Chọn "Merge" | Nhánh đích `release3`. PR [#105](https://github.com/tth3007/abyssal-singularity/pull/105) head `2659d5b`, đã merge `0dd766c`. Công cụ GM/QA R7. Ba ghi chú nhỏ N1–N3 làm cùng HD4. Chưa xuất APK. |

## 2027-01-02 17:14 — Cân bằng nhịp Phần 1 sau APK (task trực tiếp từ Huy, chưa có request)

Huy: "Nhịp game bạn note lại sẽ cân bằng sau khi xuất apk và trải nghiệm điều chỉnh sau. Trước mắt ưu tiên tính năng, code đã". Nhánh đích: `release3`.

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-NHIP-SAU-APK | Ưu tiên tính năng và code, cân bằng nhịp sau | Tính năng mới của Phần 1 chưa cần mô phỏng nhịp trước khi code. Ghi lại chỗ cần chỉnh, cân bằng sau khi xuất APK 1.3.0 và Huy chơi thử. Bổ sung cho V3-PACING-GATE. Luật và số mới vẫn cần Huy duyệt trong hợp đồng. Không phải lệnh xuất APK. |

Nhịp cần xem khi chơi thử: thời gian mở đủ 9 Ấn so với mục tiêu khoảng 2 giờ (mô phỏng với Phá Phong Ấn và Linh Lệnh: 108 phút); đoạn chờ trước Ấn 8 và 9; lần Thăng Hoa đầu tiên. Ghi chú cho các ý mới đang chờ Huy chọn nằm trong [đề xuất](https://claude.ai/artifact/YRLvczFyz9gnfZSzUx5jvr) (link riêng của Huy).


## 2027-01-02 17:17 — [Phá Phong Ấn và Linh Lệnh](completed/claude_v3-pha-phong-linh-lenh_20270102_v1.md)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-P1-HD23-ASSIGN | Huy chọn B – Góp ý UI, làm logic trước | HD1 concept VI đã gửi, chưa duyệt. HD2+HD3 một lượt Codex GPT-6.3 Astra High, nhánh features/new-v3-pha-phong-linh-lenh từ release3 0dd766c8bc8a46df5661eebd908a1a2a3c7a7554. Chỉ config/logic/transaction/migration schema 2 theo §1.10–1.12; chỉnh QA data hợp lệ mức cần thiết, chưa HD4/UI/N1–N3, không đổi số, asset, CI, V1/V2, không APK; Claude review và Huy duyệt exact head. V3-NHIP-SAU-APK, không chạy pacing trước APK. |


## 2027-01-02 17:20 — HD1 concept vòng 2 ([request](completed/claude_v3-pha-phong-linh-lenh_20270102_v1.md))

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-P1-HD1-UI2 | Huy góp ý UI | Đổi tên hiển thị Linh Lệnh thành Ấn Lệnh, tăng padding chữ khỏi viền; đề xuất nút xem danh sách 54 mốc. Dấu phong chuyển ổ khóa, sau phá thành tick xanh; phong 3 hoàn tất mở Ấn, ẩn cả 3 dấu. Thay hiệu ứng dây xích chéo trên icon Ấn chưa mở bằng phương án mới đẹp hơn, trình Huy xem; chưa duyệt concept cuối. Không đổi luật/giá (HD2–HD3 đang chạy); HD4 mới đồng bộ tên hiển thị và tài liệu sau chốt. |

## 2027-01-02 17:24 — Cửu Cung và Tụ Linh cho Phần 1 (task trực tiếp từ Huy, chưa có request)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-P1-HD2 | Chọn "Cửu Cung + Tụ Linh" | Nhánh đích `release3`. Huy chọn hướng trên thẻ. Luật, số tạm và save schema 3 ở PR [#107](https://github.com/tth3007/abyssal-singularity/pull/107) (§1.13 đến §1.15), **chờ Huy duyệt merge**. Chưa được code, chưa tạo request. Không đổi phạm vi schema 2 mà ChatGPT đang làm. Lượt Vàng, Linh Triều, Thiên Tính, Hợp Thạch, Tương Sinh, Ấn Văn: xét sau. |


## 2027-01-02 17:26 — HD1 concept vòng 3 ([request](completed/claude_v3-pha-phong-linh-lenh_20270102_v1.md))

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-P1-HD1-LOCK-A | Huy chốt A | Ấn chưa mở dùng vòng phong ấn tím mỏng, icon mờ, ổ khóa nhỏ góc dưới phải; bỏ dây xích chéo trên Ấn. Dấu phá phong là 3 ổ khóa, tick xanh khi phá, ẩn cả 3 khi mở. Footer giữ cũ trừ yêu cầu sau. |
| V3-P1-HD1-COMPACT | Huy yêu cầu thu gọn Ấn Lệnh | Nút Danh sách đổi thành icon danh sách nhỏ; vẫn đủ hitbox 44. Thu gọn bố cục/chữ có padding; gửi concept mới để chốt. HD2–HD3 đang code, không thay logic hoặc save. |

## 2027-01-02 17:27 — Merge PR #107, giao Cửu Cung và Tụ Linh ([request](completed/claude_v3-cuu-cung-tu-linh_20270102_v1.md))

| Mã | Quyết định | Chi tiết |
|---|---|---|
| MERGE-107 | Chọn "Duyệt, merge và tạo request" | Nhánh đích `release3`. PR [#107](https://github.com/tth3007/abyssal-singularity/pull/107) head `08274b8`, CI xanh, đã merge `eb2f5e9`. Luật và số tạm §1.13 đến §1.15 đã duyệt. Request đã tạo: concept UI trước, code sau Phá Phong Ấn và Linh Lệnh. Chưa phân công ChatGPT. |


## 2027-01-02 17:31 — HD1 concept vòng 4 ([request](completed/claude_v3-pha-phong-linh-lenh_20270102_v1.md))

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-P1-HD1-COMPACT4 | Huy chỉnh bố cục Ấn Lệnh | Bỏ nội dung mục tiêu/tiến độ/thưởng Ấn Lệnh ở UI chính; chỉ icon Ấn Lệnh căn trái chung hàng với x1/x10/x100/MAX thu nhỏ căn phải, chấm vàng ngoài icon khi có mốc đạt chờ nhận. Đề xuất chuyển mục tiêu và nút Nhận vào popup, không đổi công thức hay luật chọn/nhận 1 mốc. Huy duyệt concept trước HD4. |
| V3-P1-HD1-LOCK-ALL | Huy chốt đồng bộ phong ấn A | Cả Ấn kế tiếp (đang phá) và Ấn sau nữa chưa mở có dấu phong ấn A trên icon; vẫn ba ổ khóa/tick ở hàng kế tiếp, mở xong bỏ phong và dấu. Footer 4 chapter khóa dùng A thay xích chéo, icon tab mở/selected giữ nguyên. |


## 2027-01-02 17:35 — HD1 chốt cuối ([request](completed/claude_v3-pha-phong-linh-lenh_20270102_v1.md))

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-P1-HD1-UI-FINAL | Huy chọn A – Chốt UI vòng 4 | Duyệt [concept VI 1600](resources/claude_v3-pha-phong-linh-lenh_20270102_v1_HD1-v4-board-1600-VI.jpg) / [1280](resources/claude_v3-pha-phong-linh-lenh_20270102_v1_HD1-v4-board-1280-VI.jpg). Main title Linh Ấn, Ấn Lệnh icon trái + chấm vàng khi có mốc đủ; x1/x10/x100/MAX nhỏ căn phải. Popup có mục tiêu duy nhất + thưởng/nhận, danh sách 9×6 read-only, giữ luật chọn/nhận một mốc (cả 54/54 vẫn xem), Back/Đóng. Vòng phong ấn A cho Ấn kế/Ấn sau và footer khóa; 3 ổ khóa → tick xanh sau durable commit, mở Ẩn 3 dấu và vòng. Giữ header, hàng 56, modal/scroll/touch ≥44, theme/asset V3; VI only. Duyệt **HD4 UI và N1–N3 GM** triển khai bằng Dot sau #108 HD2–HD3 review/merge; cập nhật tên hiển thị Ấn Lệnh, UI spec và §1.12 UI trong PR; không đổi công thức/giá/schema, không asset/CI ngoài yêu cầu ảnh đã duyệt (nếu cần đổi CI trình Huy), không APK/pacing/CT. |

## 2027-01-02 17:36 — Merge PR #108, HD2–HD3 ([review](completed/gpt_review-v3-hd23-pha-phong-an-lenh_20270102_v1.md))

| Mã | Quyết định | Chi tiết |
|---|---|---|
| MERGE-108 | Chọn "Merge PR #108" | Nhánh đích `release3`. PR [#108](https://github.com/tth3007/abyssal-singularity/pull/108) head `30b1785`, đã merge `f59ba38`. Logic Phá Phong Ấn, 54 mốc Ấn Lệnh, save schema 2. HD4 làm thêm ghi chú H1, H2 trong review. Chưa xuất APK. |


## 2027-01-02 17:38 — HD4 hàng Ấn lưới ([request](completed/claude_v3-pha-phong-linh-lenh_20270102_v1.md))

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-P1-HD4-GRID | Huy chốt lưới 3×2 | Hàng Ấn mở 56px: dòng 1 ba cột cố định căn đều, cột 1 tên Ấn, cột 2 icon level + cấp/cap (vd 1/50 theo giá trị thật; không đổi level bắt đầu), cột 3 icon Thăng Hoa + số. Dòng 2 icon Thạch và sản lượng/chu kỳ. Giữ giá/nút, điều kiện TH khi cap, progress, không đẩy chữ theo độ dài tên; test Thời Không, cấp 300/300, TH10. Không đổi logic, tài nguyên, giá. |
| V3-P1-HD4-START | Bắt đầu HD4 | #108 đã Claude đạt HD-A–E và Huy merge `f59ba3854ba957882e711f46ace11207be1d4aa6`. HD4 theo UI vòng 4 + GRID, sửa N1–N3 và H1–H2 (chặn chạm nhanh lần 2 đối với phá phong / nhận thưởng; no stale/accidental double commit), Dot trực tiếp từ latest release3, branch features/new-v3-an-lenh-hd4. Giữ correctness/save, test và ảnh VI 2 kích thước, review/merge theo workflow. Không mở CT, không APK/pacing. |


## 2027-01-02 17:39 — CT1 concept ([request](completed/claude_v3-cuu-cung-tu-linh_20270102_v1.md))

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-P1-CT1-ASSIGN | Huy chọn A – Duyệt CT1 concept trước | Vẽ CT1 VI 720×1600/1280 bằng Dot song song HD4, theo §1.13–1.15 và HD1 v4/HD4 GRID. Chốt hình trước khi code CT4. Chưa chạy CT2–CT3, chờ HD4 để tránh xung đột và chốt model, không tự code logic/save hay APK/pacing. |


## 2027-01-02 17:46 — CT1 chốt ([request](completed/claude_v3-cuu-cung-tu-linh_20270102_v1.md))

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-P1-CT1-UI-FINAL | Huy chọn A – Chốt CT1 concept | Duyệt mẫu VI Tụ Linh/Cửu Cung cả 720×1600/1280, viền vàng Tụ Linh, 3×3 grid 8 đường và chỉ số tổng thưởng/đường gần mốc, tab Đổi Thạch/Cửu Cung, hiệu ứng header lóe nhẹ, nút ghim. Giữ HD1 v4, grid HD4 và khóa A; code CT4 theo mẫu. CT2–CT3 logic + save3 vẫn chờ HD4, chốt model theo workflow; không coi đây là duyệt xuất APK. |

## 2027-01-02 18:03 — CT2–CT3 sau HD4 merge ([request](completed/claude_v3-cuu-cung-tu-linh_20270102_v1.md))

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-P1-CT23-AUTO-START | Huy giao bắt đầu tự động sau HD4 merge | Huy: “Vậy bạn theo dõi pr hd4 nào claude merge start luôn nha”. Theo dõi PR #109; sau Claude review đạt và PR merge thật vào release3 thì tự bắt đầu CT2+CT3 chung một PR từ latest release3, không chờ Huy nhắc lại. Logic Cửu Cung/Tụ Linh, config và save schema 3 theo §1.13–1.15; model routing cho logic/save critical theo quy trình (Astra High như HD2–HD3), kiểm quota trước khi start. Không làm trùng, không CT4, không đổi giá/công thức, không APK/pacing; CI/review và duyệt merge exact head giữ nguyên. |

## 2027-01-02 18:11 — H2b chạm đúp Mở Ấn ([request](completed/claude_v3-hd4-cham-dup-mo-an_20270102_v1.md))

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-P1-HD4-H2B | Huy chọn A – Sửa H2b bằng Dot | Sửa cùng PR #109 từ head `278c060`, kiểm guard sau Mở Ấn với x1/x10/x100/MAX, giữ mua liên tiếp bình thường khi đã mở. Test qua Main, CI exact head, Claude review lại. Không đổi layout/giá/logic/save, không chụp lại ảnh UI không đổi, không APK/pacing. CT2–CT3 vẫn chờ HD4 merge. |

## 2027-01-02 18:31 — Merge PR #109, HD4 ([review](completed/gpt_review-v3-hd4-h2b_20270102_v1.md))

| Mã | Quyết định | Chi tiết |
|---|---|---|
| MERGE-109 | Huy cho Claude tự merge nếu đạt | Nguyên văn 18:01: "Duyệt task, nếu ok bạn tự merge luôn nha". Nhánh đích `release3`. Head `94de796`, đã merge `63ef27b`. Chưa xuất APK. |

## 2027-01-02 18:54 — Merge PR #110, CT2–CT3 ([review](completed/gpt_review-v3-ct23-cuu-cung-tu-linh_20270102_v1.md))

| Mã | Quyết định | Chi tiết |
|---|---|---|
| MERGE-110 | Chọn "Merge PR #110" | Nhánh đích `release3`. PR [#110](https://github.com/tth3007/abyssal-singularity/pull/110) head `d43d25d`, đã merge `117ede7`. Logic Cửu Cung, Tụ Linh, save schema 3. Chưa có UI CT4, chưa xuất APK. |

## 2027-01-02 18:55 — CT4 và H3a/H3b ([CT](completed/claude_v3-cuu-cung-tu-linh_20270102_v1.md), [H3](completed/claude_v3-cham-dup-thang-hoa_20270102_v1.md))

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-P1-CT4-H3-START | Huy chọn B – Gộp sửa cùng CT4 | PR #110 đã Claude đạt và merge release3 `117ede7708646c525a71097a414bd0681c634d31`. Dot triển khai CT4 theo concept CT1 đã chốt, VI only, chọn Tụ Linh chạm icon không mua/không đổi khi kéo, Cửu Cung tab 3x3, bậc 8 đường/tổng thưởng/đường gần mốc, lóe header không chặn thao tác, giữ layout và footer. Gộp H3a/H3b guard chạm nhanh sau đổi chức năng nút (Phá Phong, Mở Ấn, Thăng Hoa và đến cap), không làm chậm mua cấp liên tiếp. Một PR `features/new-v3-cuu-cung-tu-linh-ui-ct4` từ latest release3, correctness tests, ảnh CI VI 2 kích thước, Claude review, Huy duyệt merge exact head; không đổi công thức, giá, schema, APK hoặc pacing. |

## 2027-01-02 19:20 — Merge PR #111, CT4 và H3 ([review](completed/gpt_review-v3-ct4-h3_20270102_v1.md))

| Mã | Quyết định | Chi tiết |
|---|---|---|
| MERGE-111 | Huy: "pass thì merge luôn" (19:05) | Nhánh đích `release3`. PR [#111](https://github.com/tth3007/abyssal-singularity/pull/111) head `593b15b`, đã merge `628f4d9`. UI Cửu Cung, Tụ Linh và chặn chạm đúp Thăng Hoa. Chưa xuất APK. |

## 2027-01-02 19:21 — H4 chạm đúp đóng bảng ([request](completed/claude_v3-cham-dup-dong-bang_20270102_v1.md))

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-P1-H4-ASSIGN | Huy nói “Duyệt task đi bạn” | Nhận H4 sau CT4 #111 merge release3 `628f4d91462c1dda171cc1b2a259284fd3f57c23`. Dot PR nhỏ nhánh `fixbugs/v3-popup-close-double-tap` từ latest release3: chặn giao dịch/mở bảng 350ms sau đóng bằng nút, Back và đóng nội bộ không guard; test chạm thật tất cả bảng và 1–9 Ấn VI 720×1280/1600, sau guard thao tác bình thường. Giữ layout, logic, giá, save/CI; không APK/pacing. CI exact head và gửi Claude review. |

## 2027-01-02 19:36 — Merge PR #112, H4 ([review](completed/gpt_review-v3-h4-popup-close_20270102_v1.md))

| Mã | Quyết định | Chi tiết |
|---|---|---|
| MERGE-112 | Huy: "pass thì merge luôn" (19:05) | Nhánh đích `release3`. PR [#112](https://github.com/tth3007/abyssal-singularity/pull/112) head `f05ac2d`, đã merge `e3e3e95`. Chặn chạm đúp đóng bảng mua nhầm. Chưa xuất APK. |

## 2027-01-02 19:38 — H5 chạm đúp Nhận thưởng offline ([request](completed/claude_v3-cham-dup-nhan-thuong-offline_20270102_v1.md))

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-P1-H5-ASSIGN | Huy nói “Duyệt task” | H5 từ release3 `e3e3e9558e19cf086ea58c9ccf5e5e7742c797b6` sau #112 merge, Dot PR nhỏ `fixbugs/v3-offline-reward-double-tap`. Tái dùng guard H4 khi nhận phiếu offline cuối, không cản các phiếu tiếp theo. Test 1–9 Ấn hai kích thước, cạnh phải, sau 400ms, nhiều phiếu; không đổi logic/giá/save/layout/CI/pacing/APK. CI và Claude review. |

## 2027-01-02 19:55 — Merge PR #113, H5 ([review](completed/gpt_review-v3-h5-offline-ack_20270102_v1.md))

| Mã | Quyết định | Chi tiết |
|---|---|---|
| MERGE-113 | Huy: "pass thì merge luôn" (19:05) | Nhánh đích `release3`. PR [#113](https://github.com/tth3007/abyssal-singularity/pull/113) head `9f8c5f4`, đã merge `9e3a670`. Chặn chạm đúp "Nhận thưởng" offline mua nhầm. Chưa xuất APK. |

## 2027-01-02 20:05 — APK QA V3 đầu tiên (yêu cầu trực tiếp Huy)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| V3-APK-130 | Huy chọn A – Duyệt, xuất APK 1.3.0 | `release3` 9e3a670; versionName 1.3.0, versionCode 19, package riêng `org.abyssalsingularity.v3.qa`, feature `qa` và save QA V3 riêng, dùng certificate QA hiện có; mở CI Android (PR chỉ ký disposable, stable chỉ push release3 qua qa-signing). Không ghi đè V1/V2, không public, không sửa H6 trước APK, không đổi gameplay/UI/save/pacing. [PR #114](https://github.com/tth3007/abyssal-singularity/pull/114). Kiểm tra CI đúng head, metadata/key pin, rồi giao APK trực tiếp. |

## 2027-01-02 20:14 — Duyệt merge PR #114 và ký APK QA V3

| Mã | Quyết định | Chi tiết |
|---|---|---|
| MERGE-114 | Huy chọn A – Duyệt merge và ký APK | [PR #114](https://github.com/tth3007/abyssal-singularity/pull/114) exact head `162de13fc4a96cbffe6dcd9df2b36f1be3a5f0ee`, CI 2/2 xanh (4314/4314, build + resource smoke + ký fixture). Khi Claude review đạt thì merge release3 và ký QA 1.3.0/vc19 theo V3-APK-130. Không phát hành public; Dot verify artifact signed và giao APK. |

PR #114 Huy đã merge lúc 20:16, release3 `dcfc28184698bc229868ef76a2effc087a742ce7`, tree đúng `bf1348aedb164de97ed38d2be83986eebad17c3a`. Build Android push 53302613112 đạt, job sign-qa bị environment protection từ chối `release3`. Đã báo Huy thêm nhánh và giữ các nhánh cũ; chưa xuất APK ký ổn định.

20:28: Huy cho phép ký lại; [CI 53302613112](https://github.com/tth3007/abyssal-singularity/actions/runs/53302613112) build và sign-qa thành công, push baseline cũng đạt. Artifact stable 18467737208; APK 40.874.561 bytes, SHA256 `4cf40f39575eb646ad7715d98beb9812cc221a661c1f447b89616bf858c919e4`, v2/v3 signing verified, certificate khớp pin, package/1.3.0/vc19/arm64 và source commit `dcfc281` đúng. Dot đã giao APK gốc cho Huy qua Library. Chờ Android thật và góp ý cân bằng, H6 pending.
