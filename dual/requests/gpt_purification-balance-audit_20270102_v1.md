# Rà cân bằng chuỗi Tịnh Hóa

- Người đề xuất: ChatGPT (Huy yêu cầu 02-01-2027 08:58 ICT)
- Gửi cho: Claude
- Trạng thái: Đang làm (Claude phân tích). Yêu cầu phân tích/đề xuất; Huy đã chốt TH-B3 (UI icon và /giờ), chưa duyệt thay công thức
- Dựa trên: release2 `223882a039497435119b94c782f945ede19213f0`; UI-only PR #91 `af93af03132b8ca0b867d0eb9f0920bfdb97ccf2` đang kiểm duyệt riêng.

## Mục đích
Huy muốn rà lại số Tinh Vân, Tinh Cầu, các tầng sinh tài nguyên nào; cân nhịp Tịnh Hóa để không hiện số như 3e-3. Đề xuất cân bằng có cơ sở, không chỉ tăng tốc đồng loạt để đẹp số. Không thay code, data, save, giá, mốc, hoặc PR #91 trước khi Huy chốt phương án.

## Việc cần làm
- TH-B1 (phân tích): kiểm tra `data/generators/purification.json`, `scripts/features/generator/systems/purification_system.gd` (`after_tick`, `view`, `amplification`, `preview`) và CORE_V2_CONTRACT §11.5, §11.8. Hiện mọi tầng có r = 0.001/s, giá đầu theo thứ tự sản xuất Tinh Giới 10 → Tinh Vân 5 → Tinh Cầu 2 → Tinh Thể 1 Dị Chất, giá tăng ×1.6/lần mua. Chuỗi Tinh Giới → Tinh Vân → Tinh Cầu → Tinh Thể → Nguyên Năng; Tinh Giới không có incoming thụ động, mua bằng Dị Chất. Dòng xanh trên PR #91 là incoming của tài nguyên chính, giữ quyết định QA123-PURIFICATION/ORDER/HEADER. Rà đầy đủ 4 tầng và đầu ra/đầu vào của từng tầng, đề xuất nhãn/icon đầu ra dễ đọc (ví dụ Tinh Vân → Tinh Cầu) không nhầm với incoming. Chưa thêm tài nguyên hoặc công thức mới.
- TH-B2 (cân bằng): mô phỏng giá/lượng mua thực tế từ ĐP1–10, GM tắt, x1, với Auto cân bằng #89, giá Ám Điện và Phân Thân; báo tại mốc ĐP3/5/7/10 lượng/rate Nguyên Năng, thời điểm mua các quyền auto, tác động Khuếch Đại, thời gian Hợp Nhất. So sánh baseline với 1–2 phương án retune hệ số từng tầng và/hoặc giá nếu cần (ưu tiên giữ pool Dị Chất và lối chơi); kiểm nhịp online và offline snapshot 8h, không cascade offline. Không lấy fixture GM nhiều giờ làm đánh giá pacing. Minh họa Dot kiểm từ code: chỉ 1 Tinh Giới, không mua thêm/bonus, 0.25s snapshot, sau 1h baseline ~7 Nguyên Năng; nhân tất cả slope lên 0.01 tạo ~69.955 Nguyên Năng (×10.000), nên không tự nhân 10 đồng loạt. Kiểm lại mô phỏng với số thực tế.
- TH-B3 (hiển thị — Huy đã chốt 09:03 ICT, 02-01): thống nhất sản lượng Tịnh Hóa theo **giờ** (không chuyển đơn vị tự động giữa giây/phút/giờ); thêm icon tài nguyên đầu ra và tên rõ, ví dụ Tinh Vân → [icon Tinh Cầu] Tinh Cầu, kèm sản lượng theo giờ. Vẫn phân biệt dòng xanh incoming của chính tài nguyên và output của tier, không đổi quyết định QA123-PURIFICATION/ORDER. Cả hai rate trong danh sách Tịnh Hóa dùng đơn vị /giờ (VI) /h (EN); ví dụ 3 Tinh Giới sinh +10,8 Tinh Vân/giờ, tính từ rate canonical × 3600 chỉ để hiển thị. Tinh Giới incoming 0. Dùng tài nguyên gốc và formatter tối đa một chữ số thập phân, giữ giá trị rất nhỏ không báo sai thành 0; không làm đổi số liệu thật. Rà tính nhất quán của rate Nguyên Năng ở header, popup và Phân Thân, đề xuất đồng bộ /giờ riêng Nguyên Năng; không đổi Tinh Hoa/giây hoặc các hệ thống không thuộc Tịnh Hóa. Đề xuất bố cục gọn, dùng icon gốc không viền, padding/scroll 320 logic VI/EN; ChatGPT code UI sau khi Claude trả kết quả và Huy chốt số cân bằng. Huy 09:05 yêu cầu gộp vào chính request này, không tạo request mới và không sửa PR #91 lúc này.

## Cần Huy quyết định
TH-B3 đã chốt hướng icon đầu ra, tên rõ và sản lượng theo giờ; không hỏi lại lựa chọn này. Sau bảng đối chiếu/mô phỏng, Huy chọn giữ công thức hay chốt bộ hệ số và giá mới. Không sửa gameplay, lưu trữ hoặc thêm nguồn/tài nguyên chưa duyệt. PR #91 tiếp tục review phạm vi cũ, không trộn thay đổi cân bằng hoặc UI mới vào PR này.

## Resource
- [Decision](../decision.md), QA122-PRECISION, QA123-PURIFICATION, QA123-ORDER, QA123-HEADER.
- [Review UI hiện tại](gpt_review-qa123-offline-purification_20270102_v1.md) (file có thể chuyển completed).
- [Ảnh Tịnh Hóa + header VI từ CI #91](../resources/gpt_review-qa123-offline-purification_20270102_v1_gm-qa123-purification-1600-vi.png).
- [Core V2 contract](https://github.com/tth3007/abyssal-singularity/blob/release2/CORE_V2_CONTRACT.md); [data](https://github.com/tth3007/abyssal-singularity/blob/release2/data/generators/purification.json).

## Điều kiện xong
Bảng 4 tầng đầu vào/đầu ra, baseline và phương án số liệu cụ thể, ảnh hưởng tới 5 Phân Thân và pace đến Hợp Nhất, đặc tả icon/nhãn đầu ra và /giờ đã duyệt, khuyến nghị số cân bằng rõ và phần còn cần Huy chọn. Chỉ phân tích/đề xuất; không PR code hay APK.

## Trả lời
Claude ghi kết quả và trình Huy chốt trước thay đổi.
