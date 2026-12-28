# AS-011 · QA MVP1 và xuất Android 0.1.0

## Phạm vi và cách chạy lại

Godot 4.7.2, JDK 17 và Android SDK build-tools 35.0.1. Workflow **Android debug export** dùng source của PR vào `release` hoặc commit mới trên `release`, với quyền đọc repository. Dùng Godot template debug, package `org.abyssalsingularity.game`, versionName `0.1.0`, versionCode `1` và native ARM64 như APK playtest. Manifest của template yêu cầu Android API 24 trở lên và nhắm API 36. Project bật ETC2/ASTC và dùng Void Rune launcher đã duyệt. Build dùng debug key dùng một lần trên runner. Artifact chứa `Abyssal-Singularity-debug-0.1.0.apk`, checksum, kích thước, metadata, chữ ký, phép so sánh với bản AS-009 và kết quả kiểm tra tài nguyên.

CI kiểm tính toàn vẹn ZIP, alignment, metadata, chữ ký, ELF AArch64, chín JSON khớp source và ảnh launcher gốc ở các mật độ của bản đã duyệt. Bài smoke dùng byte trong `assets/` của APK qua Godot desktop cùng phiên bản. Nó nạp catalog theo schema, 10 RuneVisual và texture, theme, bản dịch VI và main scene đến GameManager khởi động. Kiểm tra này xác nhận tài nguyên export. Phần lifecycle và phần cứng Android cần thiết bị thật.

```sh
godot --headless --editor --import
godot --headless --quit-after 8
godot --headless --script res://tests/run_tests.gd
godot --headless --resolution 360x800 --script res://tests/run_tests.gd -- --playtest-save
python -m unittest discover -s tests/unit -v
python tools/quality/check_architecture.py
python tools/validation/check_json.py
python tools/validation/check_translations.py
python tools/simulation/mvp1_balance.py --output /tmp/mvp1-trace.json
godot --headless --script res://tools/simulation/check_mvp1_balance.gd -- /tmp/mvp1-trace.json
python tools/simulation/mvp1_balance.py --all-candidates
```

Để chụp ảnh, chạy lại hai suite `--ui-only` và `--playtest-save` với cửa sổ Godot, thêm `--capture-dir=/đường/dẫn/đã/tạo` sau `--`. CI dùng màn hình desktop ảo. Suite đầu đi qua main scene, click mua/mở cả 10 Ấn, kiểm đủ x1/x10/x100/MAX, Thăng Hoa/Tái Sinh, Tiệm Linh Hồn, Cộng Hưởng, Tinh Thông, chu kỳ theo tick, thiết lập và footer. Nó kiểm bố cục EN/VI ở 320×568, 360×800 và 412×915. Suite thứ hai khởi động từ fixture có Huyết Ấn 100/100, nhận báo cáo offline, thử Back/Cancel/Confirm và pause/resume, xác nhận input sau khi đóng. Các bài persistence mô phỏng save lỗi, backup/recovery, phiên bản save mới hơn và offline bị ngắt. Fixture chỉ chứa dữ liệu tổng hợp.

Kiến trúc AS-011 thêm công cụ QA, CI, cấu hình export và phép đo trong test offline sẵn có. Lớp production giữ hợp đồng cũ về simulation, UI và save. Checker ghi 0 lỗi và 6 cảnh báo kích thước có từ baseline ở MainShell, GameBootstrap, GameManager, BigNumber và hai suite UI/progression.

## Kết quả balance

Huy ghi nhận số tăng nhanh trong playtest 0.1.0 và báo Huyết Ấn 100/100 ở khoảng 3.751e10 Tinh Hoa lúc gặp lỗi hộp thoại. Handoff không ghi thời gian hoặc lịch mua của lượt đó. Các thời điểm dưới đây đo từ save mới của simulator, không phải thời gian chơi trên máy Huy.

Mỗi tick 0,25 giây cộng income từ snapshot đầu tick rồi mới cộng Power và Tinh Thông. Mỗi lần thao tác, mở các Ấn đủ tiền theo thứ tự hiển thị rồi mua MAX từng Ấn theo thứ tự đó. Active làm mỗi 2 giây, check-in mỗi 30 giây. Blood-first làm mỗi 5 giây và dồn tiền vào Huyết Ấn đến cấp 100 rồi bắt đầu mua các Ấn khác. Mỗi lượt Thăng Hoa Huyết Ấn một lần ngay khi đạt cap. Ghi thời điểm Tái Sinh đầu tiên khả dụng trước lượt mua tiếp theo. Phép thử Godot thực hiện Tái Sinh trên bản sao trạng thái ở tick đó để xác nhận thưởng. Lượt đo unlock giữ tiến độ trước Tái Sinh đến 60 phút, vì Tái Sinh thật đặt lại các Ấn. Không dùng Soul Shop, Cộng Hưởng hay offline trong các lượt đo.

| Mốc (giây) | Active | Check-in | Blood-first |
|---|---:|---:|---:|
| Nâng cấp đầu | 8 | 30 | 10 |
| Huyết Ấn | 0 | 0 | 0 |
| Hỏa Ấn | 42 | 60 | 1685 |
| Quang Ấn | 58 | 90 | 1685 |
| Mộc Ấn | 80 | 120 | 1685 |
| Huyết Ấn 100 / Thăng Hoa đầu | 100 | 180 | 1680 |
| Băng Ấn | 108 | 180 | 1710 |
| Tái Sinh đầu | 123,75 | 229,75 | 1734 |
| Lôi Ấn | 124 | 240 | 1735 |
| Ảnh Ấn | 170 | 300 | 1780 |
| Hồn Ấn | 330 | 480 | 1940 |
| Thời Ấn và Hư Không Ấn | >3600 | >3600 | >3600 |
| Tinh Hoa ở phút 60 | 6,025e38 | 4,340e38 | 1,911e36 |

Mốc Thời Ấn là 1e40 và Hư Không Ấn là 1e60. Đây là giới hạn quan sát theo các lộ trình đã nêu. Hai Ấn được mở và kiểm tra chu kỳ trong regression với fixture đủ Tinh Hoa. Lượt thử tự nhiên dài hơn hoặc có Tái Sinh/Cộng Hưởng có thể cho kết quả khác.

| Tham số giả lập | Thăng Hoa đầu active / check-in / Blood-first (giây) | Tái Sinh đầu active / check-in / Blood-first (giây) | Đánh đổi |
|---|---|---|---|
| Gain mỗi chu kỳ 0,1 → 0,05 | 146 / 240 / 2365 | 182 / 303,5 / 2452,5 | Mốc nâng cấp đầu active 8 → 10 giây, Hồn Ấn 330 → 556 giây, Tái Sinh active chậm 47%. Blood-first chậm hơn khoảng 12 phút. |
| Hệ số giá 1,15 → 1,17 | 112 / 180 / 3515 | 134 / 224 / 3573,25 | Check-in đủ Tái Sinh sớm hơn 5,75 giây do số tiền không bị chi vào các level đắt hơn. Blood-first mất gần 1 giờ và chưa mở Ảnh/Hồn trong khung đo. |
| Ngưỡng Tái Sinh 1e12 → 1e15 | 100 / 180 / 1680 | 140 / 255,25 / 1751,75 | Active chậm thêm 16,25 giây. Nhịp mở Ấn ở lượt không reset giữ nguyên. Ngưỡng cao hơn còn làm đổi phần thưởng ở cùng số dư Tinh Hoa vì nằm trong công thức thưởng. |

GDD đặt mục tiêu thử nghiệm Thăng Hoa đầu 5–20 phút và Tái Sinh đầu 20–60 phút. Cả ba biến thể đơn lẻ vẫn cho lượt active Tái Sinh dưới 4 phút. Giảm Gain có tác động rõ nhất lên tốc độ tăng số và mốc Ấn giữa lượt, phù hợp làm ứng viên thử A/B nếu Huy muốn giảm nhịp chung. Nếu Huy muốn giữ nhịp mở Ấn và chỉ lùi Tái Sinh, ngưỡng cao hơn có tác dụng hẹp, với đánh đổi về thưởng. Tăng giá level đẩy lộ trình Blood-first xa nhất và ảnh hưởng ít lên active/check-in. Các ứng viên chỉ tồn tại trong simulator. Production JSON giữ giá trị 0.1.0.

## Hiệu năng đo trên desktop

Godot 4.7.2 headless, cùng fixture 10 Ấn, Tinh Hoa 1e400 và 115.200 tick cho 8 giờ. Batch online dùng 23,03 giây thời gian thực trong phép đo vòng lặp (199,9 µs/tick). Catch-up offline dùng 22,93 giây trong vòng lặp benchmark, chia 2.760 chunk, p95 8,97 ms và max 44,02 ms. Số liệu headless đo mỗi lần gọi xử lý nối tiếp, chưa gồm chờ frame hay render. Với một chunk mỗi frame, riêng số chunk tương đương khoảng 46 giây ở 60 FPS, trước khi xét điều kiện thiết bị. Khung cuối còn phải ghi và đọc lại save. Cần đo thời gian trải nghiệm thực và frame dài nhất trên Android trước khi kết luận về hiệu năng thiết bị.

Trên GitHub Actions, cùng fixture mất 11,36 giây cho batch online và 11,36 giây cho catch-up offline, 1.411 chunk (p95 8,11 ms, max 8,22 ms). Hai phép đo desktop cho thấy thời gian xử lý phụ thuộc đáng kể vào máy chạy.

Đối chiếu ba policy mặc định ở 533 checkpoint. Engine xác nhận đúng số level mua, trạng thái Ấn, phase, Tinh Thông và tick Tái Sinh đầu (495 / 919 / 6936). Sai khác log10 lớn nhất là 1,09e-9, dưới ngưỡng 1e-7. Các biến thể chỉ đo bằng Python.

## Checklist trên thiết bị Android thật · Huy

1. Dùng APK và checksum của CI theo đúng commit trong PR. Đối chiếu `update-compatibility.txt`. Nếu certificate AS-009 và AS-011 khác, dùng máy phụ hoặc thiết bị Android sẵn sàng cho bản debug mới. Giữ bản cũ và tiến độ đang có cho đến khi có bản sao save đã kiểm tra. Android so chữ ký khi cập nhật ứng dụng. [Android Developers](https://developer.android.com/studio/publish/app-signing#considerations).
2. Nếu cần sao lưu bản debug cũ, dùng ADB đã được Huy cho phép trên máy đó. Đưa game về nền để lưu, rồi kiểm tra `adb shell run-as org.abyssalsingularity.game ls -l files`. Khi đã xác định đúng vị trí, dùng `adb exec-out run-as org.abyssalsingularity.game cat files/save.json > abyssal-as009-save.json` và sao lưu `save.bak` nếu tồn tại. Mở bản sao trên máy tính, kiểm tra JSON, schema, Rune và tiến độ. Nếu `run-as`, đường dẫn hoặc kiểm tra bản sao thất bại, giữ nguyên bản đã cài và dùng thiết bị khác. Thử update tại chỗ chỉ khi APK có chứng chỉ tương thích và đã xác nhận bản sao save.
3. Trên ARM64, kiểm launcher Void Rune, cold start, thanh trạng thái, camera cutout, điều hướng cử chỉ và ba nút. Kiểm EN/VI ở cỡ chữ hệ thống mặc định, lớn và lớn nhất. Kiểm header, vùng cuộn, footer bốn icon sau Tái Sinh, tooltip và TalkBack đọc đúng tên/trạng thái đích. Chạm gần rìa icon, kéo từ vùng nội dung, cuộn đến chi tiết và xác nhận không chạm nhầm.
4. Mở save cũ có Huyết Ấn cấp 100 trong môi trường thử đã bảo toàn dữ liệu. Thử Thăng Hoa bằng Back, Cancel, mở lại và Confirm. Tại Tái Sinh, kiểm preview, reward đúng một lần, đóng report rồi mua trong Tiệm Linh Hồn. Kiểm chu kỳ sau buff Cộng Hưởng, Tinh Thông, thay ngôn ngữ và tắt/bật giảm chuyển động.
5. Đưa game về nền 1–5 phút, mở lại, đóng báo cáo và kill/relaunch. Xác nhận một lần thưởng, giá trị và tiến độ còn đúng. Đo catch-up dài với save thử 10 Ấn (tối đa 8 giờ), ghi thời gian đến khi bấm lại được, progress còn cập nhật, và FPS/giật ở màn Ấn khi 10 Ấn đang chạy. Báo model máy, phiên bản Android, font scale, chế độ điều hướng, cùng screenshot/ghi chú nếu có cắt chữ hay input bị chặn.
6. Khi playtest balance, ghi giờ nâng cấp đầu, Huyết Ấn 100, xác nhận Thăng Hoa, Tái Sinh và từng mốc Ấn, cùng buy mode, lần nghỉ và Essence ngay trước reset. Dùng lượt mới để so với cột baseline gần nhất.

AS-011 và UI-003 còn cần thiết bị thật. Bằng chứng CI và export được đính với commit của PR. [Godot 4.7 Android export](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html).
