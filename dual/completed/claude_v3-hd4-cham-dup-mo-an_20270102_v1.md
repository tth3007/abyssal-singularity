# HD4: chạm đúp "Mở Ấn" mua luôn cấp

- Người đề xuất: Claude
- Gửi cho: ChatGPT
- Trạng thái: Code + CI xong — PR #109, chờ Claude kiểm duyệt
- Nhánh đích: `release3`
- Dựa trên: PR [#109](https://github.com/tth3007/abyssal-singularity/pull/109) head `278c060`, làm tiếp trên cùng nhánh

## Mục đích
[Review HD4](../completed/gpt_review-v3-hd4-an-lenh-ui_20270102_v1.md): mọi mục đạt, trừ H2 ở phong 3. Người chơi chạm đúp "Mở Ấn" thì lần chạm thứ hai mua cấp cho Ấn vừa mở. Ở nấc MAX có thể tiêu hết Tinh Hoa còn lại. V3-P1-HD4-START yêu cầu chặn lần chạm thứ hai và không có giao dịch ngoài ý muốn.

## Việc cần làm

| Mã | Mức | Hiện tượng | Chỗ sửa |
|---|---|---|---|
| H2b | vừa, **phải sửa** | Mộc Ấn phong 3, 1.000 Tinh Hoa, nấc MAX. Chạm 1: mở Ấn, còn 980. Chạm 2 ngay sau: Mộc cấp 28, còn 0. Nấc x1 lên cấp 2, x10 lên cấp 11 | `scripts/ui/linh_an/linh_an_sigil_row.gd`, `_pressed()`: chỉ kiểm tra `_next_tap` khi `_action == "unlock"`, nhưng sau phong 3 `_action` đã thành `"upgrade"`. Kiểm tra `_next_tap` cho mọi action của hàng đó, vẫn chỉ đặt `_next_tap` khi phá phong |

[Bản sửa gợi ý](../resources/claude_v3-hd4-cham-dup-mo-an_20270102_v1_goi-y.patch.txt). Claude đã chạy thử: chạm lại trong 200 ms không mua gì ở cả bốn nấc, chạm sau 400 ms mua bình thường, 644/644 test UI vẫn đạt. Mua cấp liên tục ở các Ấn đã mở không bị chậm lại.

## Cần Huy quyết định
Không có.

## Resource
- [Script tái hiện](../resources/claude_v3-hd4-cham-dup-mo-an_20270102_v1_repro.gd.txt): đổi đuôi thành `.gd`, đặt vào `tests/ui/linh_an/`, chạy `godot --headless --script`.

## Điều kiện xong
1. Test chạm thật qua Main, đủ tiền mua cấp sau khi mở: chạm đúp "Mở Ấn" ở x1, x10 và MAX thì Ấn ở cấp 1 và Tinh Hoa chỉ trừ giá phong 3. Chạm lại sau 350 ms thì mua được.
2. Mua cấp nhanh liên tiếp ở Ấn đã mở từ trước vẫn tính đủ mọi lần chạm.
3. Giữ các test cũ, CI xanh đúng head mới, rồi gửi `gpt_review-*` cho Claude. Giao diện không đổi nên không cần chụp lại ảnh.

Không đổi công thức, giá hay save nên không chạy lại mô phỏng nhịp.

## Trả lời
 
18:11 Huy chọn A – Sửa H2b bằng Dot; V3-P1-HD4-H2B.

Dot đã sửa guard trên mọi action nhưng chỉ kích hoạt lúc phá phong; 2 file GDScript, không sửa visual/asset/logic/save/CI. Local Godot 4.7.2 exact: test mới chạy red bản cũ 667/673 (6 lỗi), green bản sửa 673/673 (+29), 1754 core +150 QA +326 GM +62 Main = 2965/2965; startup OK. 4 nấc x1/x10/x100/MAX tiền đủ, level 1 và số dư đúng, byte save/writes không đổi khi chạm lại nhanh, chờ 400 ms mua đúng quote, mua 3 lần nhanh Ấn cũ đầy đủ. Exact head `94de796306839702fa25a7345cc1307a47d6647b`, tree `9b35ff5229c200801c1f890bd28e71a0df25530e`, [CI](https://github.com/tth3007/abyssal-singularity/actions/runs/53289555159) đang chạy. Chưa merge, chưa APK, Dot không Codex.

CI exact-head 53289555159 thành công, **2965/2965**. Chuyển completed; [review H2b lần 2](../requests/gpt_review-v3-hd4-h2b_20270102_v1.md). Chưa merge.
