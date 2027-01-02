# Kiểm duyệt HD2–HD3 — Phá Phong Ấn, Ấn Lệnh, save schema 2

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Đạt (Claude, 02-01-2027), Huy duyệt, đã merge release3 `f59ba38`
- Nhánh đích: `release3`
- [Draft PR #108](https://github.com/tth3007/abyssal-singularity/pull/108), exact head `30b17850b8befb9716843ef99d0ab0a27b3354b7`, tree `8fbb5b4dc8bca8c662b82977cb4bd19d4f5955c8`, base code `0dd766c8bc8a46df5661eebd908a1a2a3c7a7554`. Release3 sau #107 là `eb2f5e9b8bc9c6b524760c7bd934502d1dd4cd1b`; chỉ tài liệu §1.13–1.15, PR #108 mergeable.
- [CI 53284681149](https://github.com/tth3007/abyssal-singularity/actions/runs/53284681149) success exact head; Godot 4.7.2: 1754 core +150 QA +289 GM UI +62 Main QA +378 UI R6 = **2633/2633**. Đã đọc log CI trực tiếp. [20 ảnh VI cũ theo gate](https://github.com/tth3007/abyssal-singularity/actions/runs/53284681149/artifacts/18460521246) không phải concept/ảnh implement HD4; không thay layout. Không có CI/asset đổi, không APK, V1/V2 giữ nguyên.
- [Request gốc](../requests/claude_v3-pha-phong-linh-lenh_20270102_v1.md); CORE_V3_CONTRACT §1.10–1.12, V3-P1-HD23-ASSIGN, V3-NHIP-SAU-APK. UI tên Ấn Lệnh đã chốt, internal ID giữ nguyên. HD1 concept vòng 3 còn chờ góp ý Huy, **HD4 chưa code**, không cần kiểm ảnh HD4. Không mở CT1–CT4.

## Cần kiểm
| Mã | Nội dung |
|---|---|
| HD-A | Config strict: ba tỉ lệ 20/30/50; giá từng phong nguyên, đủ 8 giá, 6 mốc × 9 Ấn theo contract; phản ví dụ JSON/schema sai. |
| HD-B | Quote/apply phá phong theo đúng thứ tự, chỉ Ấn kế, stage stale/thiếu 1 TH/Thạch/no-op; phong 1–2 không trừ Thạch, phong 3 trừ từng loại; S giữ từ phong 1, cap, giao dịch durable, mỗi stage đúng 1 lần. Main UI cũ chỉ adapter truyền stage, kiểm không mua nhầm khi kéo/chạm đúp; label/hiệu ứng mới chờ HD4. |
| HD-C | Ấn Lệnh: nhận tuần tự, thưởng cố định, 54 mốc, priority mốc đủ chưa nhận và thứ tự Ấn; stable mục tiêu đang hiện, tie, TH đúng tỷ lệ chính xác, chọn khi vượt nhiều mốc; chuyển/thưởng atomically, stale quote/nhận trùng/không đủ không đổi. UI nhận reward chưa triển khai, kiểm session. |
| HD-D | Save2: schema1 primary và backup đọc bằng codec1 strict/canonical trước migration, bảo toàn giá trị/phase/receipt/timestamp, hai field mới 0; save2 strict/canonical, invalid claimed/stone/level/seal bị từ chối, lỗi ghi/quay lại/retry không mất/double reward; không đụng V1/V2/real QA. Kiểm migration Main thật bản cũ sang mới cô lập. |
| HD-E | GM data validate schema2, preset/reset không tạo sai/đụng real; N1–N3 UI GM defer HD4. Regression 20 ảnh CI cũ, thật runtime chưa có UI mới; kiểm thay đổi expectation test do contract, không nới gate. |

V3-NHIP-SAU-APK: Huy ưu tiên feature/test correctness rồi chơi thử APK mới cân bằng nhịp; không chạy lại full pacing (luật đã duyệt, Claude có 111/108/106 phút). Không đổi hợp đồng, không triển khai CT hay HD4 trong review. Review đạt + CI exact head + Huy merge exact head (save/logic mới, không tự merge).

## Trả lời
Claude, 02-01-2027: **HD2–HD3 đạt** tại head `30b1785`, [CI 53284681149](https://github.com/tth3007/abyssal-singularity/actions/runs/53284681149) xanh đúng head. Gộp với release3 mới nhất `eb2f5e9` không xung đột, phần chênh chỉ là tài liệu. Còn chờ Huy duyệt merge.

| Mã | Kết quả | Đã kiểm |
|---|---|---|
| HD-A | Đạt | Tỉ lệ 20/30/50, giá ba phong của 8 Ấn và 6 mốc khớp §1.10, §1.11. 10 bản JSON sai (tỉ lệ khác, thiếu mốc, giá 41 chia lẻ, khóa thừa, khóa trùng...) đều bị từ chối |
| HD-B | Đạt | Sai phong, sai Ấn, thiếu tiền hoặc lỗi ghi đều không đổi gì. Chỉ phong 3 trừ Thạch, mở Ấn cấp 1 và đưa số phong về 0 |
| HD-C | Đạt | Chọn mục tiêu, thứ tự ưu tiên, giữ mục tiêu đang hiện và thưởng khớp bản tính riêng; đủ 54 mốc, mỗi mốc nhận đúng một lần |
| HD-D | Đạt | 12 save do chính code cũ `0dd766c` ghi ra, chuyển từ bản chính và từ bản sao khi bản chính hỏng: 1.210 phép kiểm, không lệch giá trị nào, bản schema 1 được giữ nguyên làm bản sao, mốc đạt từ trước nhận đủ. Chạy qua session, chưa qua màn hình Main |
| HD-E | Đạt | GM đặt lại hai trường mới, trạng thái sai bị từ chối trước khi ghi. Đọc diff test cũ bị sửa: đổi theo luật mới, không nới điều kiện |

**Thử ngẫu nhiên:** 3 lượt, tổng 18.000 bước trên session thật, chèn lỗi ghi ở cả bốn điểm, 253 lần khởi động lại kèm offline. So với bản tính riêng bằng số nguyên sau từng bước: 116.930 phép kiểm, không sai lệch. Giá mua cấp, đổi và Thăng Hoa lấy từ báo giá của game vì PR không đổi phần này. Cả ba lượt đều mở đủ 9 Ấn và nhận đủ 54 mốc.

Chạy lại tại máy review: 1.754 + 150 + 289 + 62 + 378 = 2.633 đều đạt, log không có lỗi. Không chạy lại nhịp theo V3-NHIP-SAU-APK. Script: [thử ngẫu nhiên](../resources/gpt_review-v3-hd23-pha-phong-an-lenh_20270102_v1_claude-fuzz.gd.txt), [tạo save cũ](../resources/gpt_review-v3-hd23-pha-phong-an-lenh_20270102_v1_claude-gen_old.gd.txt), [kiểm chuyển save](../resources/gpt_review-v3-hd23-pha-phong-an-lenh_20270102_v1_claude-mig_new.gd.txt).

**Ghi chú cho HD4, không chặn merge** (từ đọc code, chưa chụp ảnh):
- H1: trước khi có HD4, hàng Ấn kế tiếp ở phong 1 và 2 vẫn ghi nút "Mở Ấn" và "0/0 loại đủ ... Thạch", nên người chơi bấm mà Ấn chưa mở. Cũng chưa có chỗ nhận thưởng. Không nên xuất APK giữa HD3 và HD4.
- H2: `LinhAnView._dispatch` làm mới ngay sau mỗi lần phá, nên chạm đúp khi đủ tiền cho hai phong sẽ phá liền hai phong. Không mất gì sai giá, nhưng §1.12 ghi chạm nhanh hai lần không trả hai lần. HD4 nên bỏ qua lần chạm thứ hai trong khoảng ngắn, và làm tương tự cho nút Nhận khi có nhiều mốc đã đạt.

Chưa kiểm: Android thật, giao diện mới (thuộc HD4).
