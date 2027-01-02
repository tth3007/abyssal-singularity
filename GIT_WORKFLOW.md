# Git Workflow — Core V3
- `release`: V1 giữ nguyên; `release2`: V2 độc lập; `release3`: chỉ V3. Tách từ exact baseline 70652d0. Không merge V3 vào V1/V2, không đồng bộ gameplay giữa các phiên bản.
- Mọi work/PR V3 từ latest origin/release3, target release3. Branch naming features/new-..., features/update-..., fixbugs/<version>-..., test/<version>-...; không force-push, không delete ref hoặc thay đổi cài đặt repo. V3 chưa chốt version APK.
- `dual` là nhánh trao đổi; mỗi request/decision/monitor phải ghi rõ target. Đọc decision.md và request mới nhất; không tự chuyển yêu cầu V2 sang V3. Không merge dual vào code.
- Code/design quan trọng, công thức, save, config, workflow và merge cần owner quyết định, đúng SHA và CI đạt; quy tắc minor PR đã chốt trong dual áp dụng theo target rõ ràng. Assets chỉ được dùng lại từ repository; không upload dữ liệu thật/secret.
- Khi asset-only merge xong, chưa mở gameplay. Trước code chốt contract; trước APK chốt version/package/save namespace và signing/release riêng. Không export APK bằng cấu hình V2.
