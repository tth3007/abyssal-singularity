> **LEGACY V2 — PENDING FOR V3.** Historical V2 reference only; not an active V3 requirement. V2 completion statuses below are historical and unchanged. No gameplay, UI scene or workflow is carried into V3 unless separately approved.

# MVP2 — Kế hoạch Tinh Thông (Mastery)

> **Core V2 (target, chưa áp dụng runtime vc13):** Xem [CORE_V2_CONTRACT.md](CORE_V2_CONTRACT.md). Khi AS-CORE2-A/B triển khai, contract mới có ưu tiên đối với các công thức, mốc economy, offline và save đã thay đổi; nội dung cũ dưới đây là baseline Core V1/vc13. Core V2 dùng save mới tách biệt real/QA, không migrate hoặc ghi vào save V1. Tinh Thông giữ counter/mốc/huy hiệu; bonus áp Power trực tiếp. Offline counter batch từ snapshot, bonus mới chỉ hiệu lực khi resume, không hồi tố.

**Huy đã duyệt hướng planning ngày 2026-12-29; tỷ lệ là phương án đề xuất để AS-012 duyệt cấu hình ban đầu và kiểm an toàn/khả thi hẹp trước khi triển khai; tuning nhịp/hiệu ứng ở AS-021/024. Chưa thay đổi balance.** Tích hợp chốt contract ở AS-012 và triển khai cùng AS-013 (Siêu Việt + Thiên Phú) sau khi duyệt thiết kế.

## 1. Hiện trạng MVP1
- Mastery của mỗi Ấn là tổng chu kỳ sản xuất hợp lệ (BigNumber); lưu và tích lũy ngầm theo các mốc 100, 10.000, 1.000.000; UI đã ẩn từ V8. Chưa có passive thưởng.
- Giữ Tinh Thông qua Thăng Hoa và Tái Sinh. V4 đổi sang reset Tinh Thông theo vòng ở Đột Phá 1–9; lịch sử thống kê lifetime riêng. Hợp Nhất giữ build theo ngoại lệ cần chốt AS-012.
- Không thay đổi cách tích chu kỳ hoặc balance của MVP1. Tiếp tục tích cho từng Ấn cả khi bonus chưa mở.

## 2. Mở khóa và phần thưởng đề xuất
Mở hiệu lực phần thưởng khi Siêu Việt (10 lần Tái Sinh, theo GDD). Trước đó chỉ tích lũy ngầm; UI Tinh Thông (mốc, số đếm, bonus và tooltip) ẩn hoàn toàn trên chi tiết Ấn, không hiển thị sớm ở MVP1. Khi mở Siêu Việt, tự áp dụng mốc cao nhất đã đạt của từng Ấn, kể cả mốc đạt từ MVP1. Không cần nhấn nhận. Tinh Thông giữ qua Thăng Hoa/Tái Sinh, reset theo vòng tại Đột Phá 1–9; mở lại thưởng khi Siêu Việt vòng mới.

| Mốc chu kỳ tích lũy của Ấn | Thưởng Tinh Thông đề xuất (tổng hiện hành) |
|---|---|
| Dưới 100 | +0% |
| 100 | +1% lượng Sức Mạnh sinh mỗi chu kỳ |
| 10.000 | +3% lượng Sức Mạnh sinh mỗi chu kỳ |
| 1.000.000 | +5% lượng Sức Mạnh sinh mỗi chu kỳ |

Chỉ lấy mức thưởng cao nhất, **không cộng dồn các hàng**, tức đạt 1e6 thưởng +5%, không phải +9%. Mỗi Ấn độc lập. Không tăng trực tiếp tốc độ, số mũ tổng, Vàng, sát thương trực tiếp hay tỷ lệ thưởng. Không áp dụng bonus lặp lên Sức Mạnh đã tích lũy. Đề xuất mức trần 5% trong MVP2; chưa cần mốc mới trước khi đo.

## 3. Công thức và ràng buộc
- effective_gain_per_cycle = gain_per_cycle_without_mastery × (1 + mastery_bonus_for_this_rune), với đúng một vị trí modifier trong production pipeline.
- Tinh Thông là hàm dẫn xuất từ counter và mốc mở Siêu Việt, không lưu thêm tổng thưởng hoặc cờ nhận thưởng. Save v3 giữ `mastery` làm counter vòng và thêm `mastery_lifetime`. Migration v0/v1/v2 khởi tạo cả hai từ counter hợp lệ cũ. Reload giữ số đã lưu và không cấp thưởng lại.
- Thống nhất trình tự modifier với Cổ Vật, Thiên Phú, Cộng Hưởng, Thăng Hoa; tránh nhân trùng. Vì Sức Mạnh Ấn có thể được nhân với nhau, nếu cả 10 đạt +5% và mọi yếu tố khác giữ nguyên, phép nhân riêng các hệ số là 1.05^10 ≈ 1.63; không phải kết quả mô phỏng gameplay.
- Không cộng bonus ngược vào lượng Sức Mạnh đã sinh. Snapshot đầu tick 0,25 giây chọn một tier cho toàn bộ batch. Khi vượt một hoặc nhiều mốc, tick kế tiếp mới dùng tier cao nhất mới. Online và offline dùng cùng một đường tính.
- Phải giữ BigNumber, chặn NaN/Infinity và dữ liệu không hợp lệ; threshold và tỷ lệ là data config, không hardcode.

## 4. UI 0.2.0
- Rune detail: Khi TS vòng ≥ 10, Ấn đã mở dùng vòng nguyệt quế đồng, bạc hoặc vàng theo mốc cao nhất đã đạt trong vòng hiện tại. Huy hiệu ôm nửa dưới chân dung Ấn trong danh sách Ấn Đồ, không xuất hiện trên vòng Ấn ở body, và xuất hiện cạnh cấp/Thăng Hoa trong chi tiết. Dưới 100, chi tiết dùng ký hiệu trung tính. Trước Siêu Việt hoặc khi Ấn bị Phong Ấn, ẩn cả huy hiệu và ký hiệu.
- Chạm ký hiệu Tinh Thông cạnh cấp và Thăng Hoa trong chi tiết Ấn để mở popup giữa màn hình với ba huy hiệu, mốc, phần thưởng và trạng thái có nhãn. Giữ vùng chạm hiện tại và chiều cao card. Nếu max, hiển thị "Tinh Thông tối đa" và +5%.
- Không dùng icon màu sắc là cách duy nhất thể hiện đạt/khóa. EN/VI, reduced motion, số lớn.

## 5. Roadmap và model
1. AS-012 — contract + kiểm an toàn hẹp: chốt mốc 100 / 1e4 / 1e6, tỷ lệ khởi điểm 0/1/3/5% nếu được duyệt, modifier order, batch qua ngưỡng, phạm vi số lớn, reset và online/offline. Kiểm vài fixture ranh giới, không chạy sweep 3 lối chơi, đo 10 Tái Sinh, thời gian tới Dị Điểm hoặc tuning nhiều tỷ lệ trước code. **Sol Medium**, Astra High review invariant nếu có vấn đề critical. Duyệt giá trị trước implementation.
2. AS-013 — triển khai phần thưởng khi Siêu Việt nếu AS-012 được duyệt. **Sol Medium**, Astra High nếu phải sửa core BigNumber/tick/reset/offline.
3. AS-021/024 — đo tác động tích lũy 10 Ấn, thời gian milestone, modifier Cổ Vật/Thiên Phú và nhịp tiến triển trong vertical slice/tích hợp; đề xuất tuning dựa trên số liệu, duyệt trước chỉnh. QA cuối MVP2 — kiểm thử 99→100, 9999→10000, 999999→1000000; tick vượt nhiều ngưỡng; save/load cũ; Thăng Hoa/Tái Sinh giữ counter, Đột Phá 1–9 reset counter vòng và Siêu Việt, ẩn UI trước Siêu Việt, đạt trước Siêu Việt áp dụng đúng mốc cho gain mới sau mở, không hồi tố Sức Mạnh đã sinh, không cộng hai lần, online/offline parity, bất hoạt Rune; tất cả 10 Rune và build kết hợp. UI portrait không cuộn, kiểm tra trên Android thật. CI giữ nguyên.

AS-013 giữ cả hai bộ đếm qua Thăng Hoa và Tái Sinh. AS-014 sẽ xóa bộ đếm vòng và phân bổ Thiên Phú khi Đột Phá 1–9, giữ lịch sử lifetime. Hợp Nhất giữ cả hai bộ đếm và build. Tỷ lệ cuối cùng thuộc đợt tuning AS-021/024.
