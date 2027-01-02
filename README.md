# Vực Thẳm Vô Tận — Core V3
**Trạng thái: Asset-only / thiết kế PENDING.** Nhánh `release3` độc lập, tách từ V2 1.2.4 tại `70652d018a0b4aa55c028dd2803b36c89e52e385`. Huy chốt 02-01-2027: thiết kế lại toàn bộ tính năng, bỏ logic và UI thực thi cũ, giữ concept, artwork, khung, viền, kích cỡ và padding để gắn lại sau.

- `assets/`: icon, texture, khung, background, font và license, shader thuần hình ảnh, atlas.
- `art/`: concept và artwork tham chiếu. Tên V1/V2 chỉ là tên asset, không phải cơ chế V3.
- `resources/themes/dark_fantasy.tres`: theme hình thức có thể dùng lại, không có gameplay.
- `project.godot`: mở trong Godot Editor được, không có main scene/autoload. Chưa chạy game hay xuất APK.
- [Tài liệu V2 lưu tham chiếu](docs/legacy-v2/INDEX.md) — mọi tính năng V2 là PENDING đối với V3, không thay đổi trạng thái thật của release2.

Đọc [CORE_V3_CONTRACT.md](CORE_V3_CONTRACT.md), [ROADMAP.md](ROADMAP.md), [UI_DESIGN.md](UI_DESIGN.md), [GIT_WORKFLOW.md](GIT_WORKFLOW.md) trước khi dựng mới. Không migrate hoặc ghi save V1/V2. Không xuất APK cho đến khi Huy chốt riêng.
