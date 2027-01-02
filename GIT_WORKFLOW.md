# Git Workflow — Core V3
- `release`: V1 giữ nguyên; `release2`: V2 độc lập; `release3`: chỉ V3. Tách từ exact baseline 70652d0. Không merge V3 vào V1/V2, không đồng bộ gameplay giữa các phiên bản.
- Mọi work/PR V3 từ latest origin/release3, target release3. Branch naming features/new-..., features/update-..., fixbugs/<version>-..., test/<version>-...; không force-push, không delete ref hoặc thay đổi cài đặt repo. V3 chưa chốt version APK.
- `dual` là nhánh trao đổi; mỗi request/decision/monitor phải ghi rõ target. Đọc decision.md và request mới nhất; không tự chuyển yêu cầu V2 sang V3. Không merge dual vào code.
- Code/design quan trọng, công thức, save, config, workflow và merge cần owner quyết định, đúng SHA và CI đạt; quy tắc minor PR đã chốt trong dual áp dụng theo target rõ ràng. Assets chỉ được dùng lại từ repository; không upload dữ liệu thật/secret.
- Khi asset-only merge xong, chưa mở gameplay. Trước code chốt contract; trước APK chốt version/package/save namespace và signing/release riêng. Không export APK bằng cấu hình V2.

## Git flow V3 (giữ nguyên quy trình V2, Huy chốt 02-01-2027)
1. Đọc AGENTS, CLAUDE, contract, roadmap, decision.md và request mới nhất. Task không ghi version mặc định target release3; request V2 cũ không tự đổi target. Chỉ làm việc đã duyệt và được giao, kiểm tra PR đang mở để không trùng.
2. Fetch origin, xác minh latest release3, workspace sạch; mỗi task tạo branch từ đúng HEAD, không stack nhánh. Feature/update/fix/test theo quy ước cũ. Giữ V1/V2 và nhánh dual độc lập.
3. Mark request đang làm; xác nhận phạm vi/model, implement và test đúng hợp đồng, giữ architecture/quality gate. Code/doc/data vào PR release3, trao đổi request/resources/decision/monitor chỉ commit trực tiếp vào dual. Không tự request lại quyết định đã chốt.
4. Kiểm tra diff, scoped local tests, exact-head CI bắt buộc, ảnh Godot VI/EN khi thay UI (720×1600/1280 nếu đổi layout); Claude review khi yêu cầu. Không build APK chỉ vì chạy CI. Khi code/CI xong cập nhật request và chuyển completed; người review kiểm tra request gốc, cập nhật monitor.
5. PR quan trọng (gameplay, công thức, save, giá/mốc, layout mới, workflow/CI) phải có duyệt Huy đúng head. PR nhỏ đủ điều kiện theo quy trình dual có thể tự merge khi CI đúng head xanh, reviewer đạt nếu cần, không conflict. Không force-push, không bypass kiểm tra, không tự merge branch khác. Sau merge xác minh release3 và ghi monitor.
6. Chỉ khi Huy yêu cầu xuất APK: version-only PR theo cơ chế đã duyệt của V2, CI exact head, verify metadata/signature trước giao file. Chính sách versionName, versionCode, package và save namespace V3 chưa chốt, không lấy cấu hình V2. Không phát hành public nếu chưa yêu cầu.
