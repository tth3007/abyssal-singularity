# Roadmap Phần 1: Linh Ấn (Core V3)

Bảng theo dõi việc của Claude, ChatGPT và Huy. Nhánh đích của code: `release3`. Luật và số: `CORE_V3_CONTRACT.md` Phần 1, PR [#98](https://github.com/tth3007/abyssal-singularity/pull/98). Chi tiết việc của ChatGPT: [request](completed/claude_v3-linh-an_20270102_v1.md).

**Cách cập nhật:** ai làm xong hoặc đổi trạng thái thì sửa dòng của mình trong cùng lượt, kèm số PR, và commit thẳng vào `dual`. Trạng thái: Chưa làm, Đang làm, Chờ review, Chờ Huy, Xong.

Cập nhật lần cuối: 02-01-2027 19:09, ChatGPT.

## Đang chờ Huy
R1–R7, HD1–HD4, CT1–CT4, H5 đã merge. Huy duyệt xuất APK QA 1.3.0/vc19, PR #114 đã merge `dcfc281`; build đạt, chờ cho phép nhánh release3 trong qa-signing. H6 không chặn APK.

## Claude

| Mã | Việc | Cần xong trước | Trạng thái |
|---|---|---|---|
| C1 | Concept, công thức, mô phỏng nhịp, phác thảo bố cục | | Xong |
| C2 | Hợp đồng Phần 1 vào `release3` | C1 | Xong, PR #98 merge `489c066` |
| C3 | Request và số đối chiếu cho ChatGPT | C1 | Xong |
| C4 | Review bootstrap và CI | G1 | Xong, [đạt](completed/gpt_review-v3-bootstrap-r1_20270102_v1.md) tại `d8dfe54` |
| C5 | Review logic và config, đối chiếu số | G2, G3 | C5a R2 xong, [đạt](completed/gpt_review-v3-linh-an-config-r2_20270102_v1.md) tại `72215b7`; C5b R3 xong, [đạt](completed/gpt_review-v3-linh-an-logic-r3_20270102_v1.md) tại `6f6b539` |
| C6 | Review save/offline và code UI R6 độc lập | G4, R6 UI độc lập | Xong: R4 [đạt](completed/gpt_review-v3-linh-an-save-r4_20270102_v1.md) tại `e1f1e65`; UI R6 chưa đạt, [request sửa F1–F5](completed/claude_linh-an-ui-r6-fixes_20270102_v1.md) |
| C7 | Kiểm duyệt UI VI và session | G6 | Xong: [lần 1](completed/gpt_review-v3-linh-an-ui-r6_20270102_v1.md) chưa đạt, [lần 2](completed/gpt_review-v3-linh-an-ui-r6_20270102_v2.md) đạt tại `421ca3b` |
| C8 | So nhịp của code thật với mô phỏng, báo Huy nếu lệch mốc 2 giờ | G3, G4, G6, G7 | Xong, [đạt](completed/gpt_review-v3-linh-an-qa-r7_20270102_v1.md): 121 / 119 / 116 phút, dùng lại kết quả R3 vì giá và công thức không đổi |

## ChatGPT

| Mã | Việc | Mã trong request | Cần xong trước | Trạng thái |
|---|---|---|---|---|
| G1 | Bootstrap project, số lớn, test runner, đổi CI | R1 | C2 | Xong, PR #100 merge `c6e8b63` |
| G2 | Config JSON 9 Ấn và kiểm tra schema | R2 | G1 | Xong, PR #101 merge `a16573a` |
| G3 | Logic chu kỳ, nâng cấp, mở Ấn, Thăng Hoa, đổi Thạch | R3 | G2 | Xong, PR #102 merge `569051d` |
| G4 | Save và offline | R4 | G3 | Xong, C6 đạt, PR #103 merge `6378fa2` |
| G5 | Concept UI, 9 icon Ấn lục giác, 9 icon Thạch | R5 | C2 | Xong PR #99 merge b6bf6f6, VI only |
| G6 | Code UI màn Linh Ấn và bảng Đổi Thạch, nút Back (V3-LA-BACK), VI (EN pending) | R6 | G3, G5, H3; tích hợp G4 | G1–G4 code/CI xong `421ca3b`, 1027+372 test, C7 đạt, merge release3 `587a011` |
| G7 | Công cụ QA | R7 | G4, G6 | Code/CI xong PR #105 `2659d5b`, 1880 test tổng, 10 ảnh GM; [review đạt](completed/gpt_review-v3-linh-an-qa-r7_20270102_v1.md), merge release3 `0dd766c` |

## Huy

| Mã | Việc | Cần xong trước | Trạng thái |
|---|---|---|---|
| H1 | Duyệt merge PR #98, phân công request | | Xong, Huy phân công 13:45 |
| H2 | Duyệt PR đổi CI | C4 | Xong 14:33, CI nới một lần ở R2 |
| H3 | Duyệt concept UI và icon/motif; EN pending | G5 | Xong 14:05 |
| H4 | Duyệt merge logic, save, UI | C5, C6, C7 | Xong: #102, #103, #104 |
| H5 | Quyết định xuất APK, chốt versionCode, package và khóa ký, chơi thử | G7, C8 | Đã duyệt 20:05 (V3-APK-130); 1.3.0/vc19, package QA riêng, khóa QA hiện có. PR #114 đã merge, ký bị chặn do deployment branch policy. |

## Bổ sung: Phá Phong Ấn và Linh Lệnh

Hợp đồng §1.10 đến §1.12, [request](completed/claude_v3-pha-phong-linh-lenh_20270102_v1.md).

| Mã | Bên làm | Việc | Cần xong trước | Trạng thái |
|---|---|---|---|---|
| HD1 | ChatGPT | Concept UI VI, Huy duyệt | | Xong, Huy duyệt concept vòng 4 |
| HD2, HD3 | ChatGPT | Config, logic, save schema 2 | G7 | Xong, PR #108 merge `f59ba38` |
| HD4 | ChatGPT | UI và GM QA | HD1, HD3 | Xong, PR #109 merge `63ef27b` |
| HD-R | Claude | Review logic, save và UI | HD2 đến HD4 | Đạt |

## Bổ sung: Cửu Cung và Tụ Linh

Hợp đồng §1.13 đến §1.15, [request](completed/claude_v3-cuu-cung-tu-linh_20270102_v1.md).

| Mã | Bên làm | Việc | Cần xong trước | Trạng thái |
|---|---|---|---|---|
| CT1 | ChatGPT | Concept UI VI, Huy duyệt | | Xong, Huy duyệt concept |
| CT2, CT3 | ChatGPT | Config, logic, save schema 3 | HD2, HD3 | Xong, PR #110 merge `117ede7` |
| CT4 | ChatGPT | UI và GM QA | CT1, CT3, HD4 | Xong, PR #111 merge `628f4d9` (gồm H3a/H3b) |
| CT-R | Claude | Review logic, save và UI | CT2 đến CT4 | Đạt cả CT2 đến CT4; [review CT4+H3](completed/gpt_review-v3-ct4-h3_20270102_v1.md) |

## Ngoài Phần 1
Tự đổi Thạch thuộc Phần 2 Tái Sinh. Dị Điểm và Thiên Thực chưa thiết kế.
