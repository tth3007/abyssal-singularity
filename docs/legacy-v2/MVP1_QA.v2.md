> **LEGACY V2 — PENDING FOR V3.** Historical V2 reference only; not an active V3 requirement. V2 completion statuses below are historical and unchanged. No gameplay, UI scene or workflow is carried into V3 unless separately approved.

# AS-011 · QA MVP1 và xuất Android 0.1.0

> **Core V2 QA · Huy, 31-12-2026** — Quy định này thay thế hướng dẫn GM cũ bên dưới. Bản QA chơi và dùng GM trên cùng một MainShell, GameManager và save `user://core_v2/qa`. Giữ màn chơi GM vc13, hiển thị QA và tốc độ. Đóng công cụ trở về chính phiên đó. Reset phải xác nhận, đưa về game mới ×1. Đo pacing từ đầu ở ×1, không dùng lệnh GM. Bản thường tắt GM và chỉ dùng `user://core_v2/real`. Hai bản không dùng chung save, không đụng dữ liệu V1.

## Phạm vi và cách chạy lại

Godot 4.7.2, JDK 17 và Android SDK build-tools 35.0.1. Workflow **Android debug export** xuất APK ARM64 với Godot template debug, package `org.abyssalsingularity.game`, versionName `0.1.0` và versionCode `2` cho bản QA ổn định đầu tiên. APK cũ dùng versionCode `1`. Manifest của template yêu cầu Android API 24 trở lên và nhắm API 36. Project bật ETC2/ASTC và dùng Void Rune launcher đã duyệt. Artifact `Abyssal-Singularity-disposable-non-upgradeable-0.1.0` dùng khóa mới cho mỗi lần export. Artifact `Abyssal-Singularity-qa-0.1.0` chỉ được tạo khi job ký QA thành công sau push lên `release`. Cả hai có checksum, kích thước, metadata, chữ ký, đối chiếu với AS-009 và kết quả smoke tài nguyên.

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

Để chụp ảnh, chạy lại hai suite `--ui-only` và `--playtest-save` với cửa sổ Godot, thêm `--capture-dir=/đường/dẫn/đã/tạo` sau `--`. CI dùng màn hình desktop ảo. Suite đầu đi qua main scene, click mua/mở cả 10 Ấn, kiểm đủ x1/x10/x100/MAX, Thăng Hoa/Tái Sinh, Hồn Điện, Cộng Hưởng, Tinh Thông, chu kỳ theo tick, thiết lập và footer. Nó kiểm bố cục EN/VI ở 320×568, 360×800 và 412×915. Suite thứ hai khởi động từ fixture có Huyết Ấn 100/100, nhận báo cáo offline, thử Back/Cancel/Confirm và pause/resume, xác nhận input sau khi đóng. Các bài persistence mô phỏng save lỗi, backup/recovery, phiên bản save mới hơn và offline bị ngắt. Fixture chỉ chứa dữ liệu tổng hợp.

Kiến trúc AS-011 thêm công cụ QA, CI, cấu hình export và phép đo trong test offline sẵn có. Lớp production giữ hợp đồng cũ về simulation, UI và save. Checker ghi 0 lỗi và 6 cảnh báo kích thước có từ baseline ở MainShell, GameBootstrap, GameManager, BigNumber và hai suite UI/progression.

## MVP1 V15 · cân bằng B

Đo hẹp bằng Python simulator của repo trên save mới, dùng policy Active 2 giây và Check-in 30 giây. V14 là dữ liệu release trước V15. Config B dùng chu kỳ 10 / 15 / 20 / 30 / 40 / 50 / 65 / 80 / 100 / 120 giây theo thứ tự trong [GDD](GDD.md#3-rune-và-economy-giá-trị-thử-nghiệm), hệ số cơ bản 4 và gain chu kỳ `"0.0036"`. Công thức, giá, hệ số tăng giá 1.095 và schema save giữ nguyên.

| Build / policy | Nâng cấp đầu | Viêm Ấn | Quang Ấn | Thăng Hoa đầu | Đủ Tái Sinh đầu |
|---|---:|---:|---:|---:|---:|
| V14 · Active | 10 | 274 | 462 | 708 | 1288,75 |
| V14 · Check-in | 30 | 180 | 390 | 840 | 1557,75 |
| V15 B · Active | 26 | 778 | 1278 | 1814 | 2991,5 |
| V15 B · Check-in | 30 | 660 | 1140 | 2010 | 3400,75 |

Đơn vị trong bảng là giây. Khi chỉ kéo dài chu kỳ, policy Active cần 100 giây đến nâng cấp đầu, 2814 giây đến Viêm Ấn và 9890 giây đến Tái Sinh đầu. B rút các khoảng chờ đó trong khi vẫn kéo dài lộ trình so với V14. Các con số mô tả policy đã đo trên simulator. Nhịp chơi thực tế cần xác nhận trên Android.

## Baseline balance từ PR #18

Huy ghi nhận số tăng nhanh trong playtest 0.1.0 và báo Huyết Ấn 100/100 ở khoảng 3.751e10 Tinh Hoa lúc gặp lỗi hộp thoại. Handoff không ghi thời gian hoặc lịch mua của lượt đó. Các thời điểm dưới đây đo từ save mới của simulator, không phải thời gian chơi trên máy Huy.

Mỗi tick 0,25 giây cộng income từ snapshot đầu tick rồi mới cộng Power và Tinh Thông. Mỗi lần thao tác, mở các Ấn đủ tiền theo thứ tự hiển thị rồi mua MAX từng Ấn theo thứ tự đó. Active làm mỗi 2 giây, check-in mỗi 30 giây. Blood-first làm mỗi 5 giây và dồn tiền vào Huyết Ấn đến cấp 100 rồi bắt đầu mua các Ấn khác. Mỗi lượt Thăng Hoa Huyết Ấn một lần ngay khi đạt cap. Ghi thời điểm Tái Sinh đầu tiên khả dụng trước lượt mua tiếp theo. Phép thử Godot thực hiện Tái Sinh trên bản sao trạng thái ở tick đó để xác nhận thưởng. Lượt đo unlock giữ tiến độ trước Tái Sinh đến 60 phút, vì Tái Sinh thật đặt lại các Ấn. Không dùng Soul Hall, Cộng Hưởng hay offline trong các lượt đo.

Tên Ấn trong kết quả đo được cập nhật theo tên hiển thị V11 (ID và số đo lịch sử không thay đổi).

| Mốc (giây) | Active | Check-in | Blood-first |
|---|---:|---:|---:|
| Nâng cấp đầu | 8 | 30 | 10 |
| Huyết Ấn | 0 | 0 | 0 |
| Viêm Ấn | 42 | 60 | 1685 |
| Quang Ấn | 58 | 90 | 1685 |
| Mộc Ấn | 80 | 120 | 1685 |
| Huyết Ấn 100 / Thăng Hoa đầu | 100 | 180 | 1680 |
| Băng Ấn | 108 | 180 | 1710 |
| Tái Sinh đầu | 123,75 | 229,75 | 1734 |
| Lôi Ấn | 124 | 240 | 1735 |
| Nguyệt Ấn | 170 | 300 | 1780 |
| Nhật Ấn | 330 | 480 | 1940 |
| Tuế Ấn và Hư Không Ấn | >3600 | >3600 | >3600 |
| Tinh Hoa ở phút 60 | 6,025e38 | 4,340e38 | 1,911e36 |

Mốc Tuế Ấn là 1e40 và Hư Không Ấn là 1e60. Đây là giới hạn quan sát theo các lộ trình đã nêu. Hai Ấn được mở và kiểm tra chu kỳ trong regression với fixture đủ Tinh Hoa. Lượt thử tự nhiên dài hơn hoặc có Tái Sinh/Cộng Hưởng có thể cho kết quả khác.

| Tham số giả lập | Thăng Hoa đầu active / check-in / Blood-first (giây) | Tái Sinh đầu active / check-in / Blood-first (giây) | Đánh đổi |
|---|---|---|---|
| Gain mỗi chu kỳ 0,1 → 0,05 | 146 / 240 / 2365 | 182 / 303,5 / 2452,5 | Mốc nâng cấp đầu active 8 → 10 giây, Nhật Ấn 330 → 556 giây, Tái Sinh active chậm 47%. Blood-first chậm hơn khoảng 12 phút. |
| Hệ số giá 1,15 → 1,17 | 112 / 180 / 3515 | 134 / 224 / 3573,25 | Check-in đủ Tái Sinh sớm hơn 5,75 giây do số tiền không bị chi vào các level đắt hơn. Blood-first mất gần 1 giờ và chưa mở Nguyệt/Nhật trong khung đo. |
| Ngưỡng Tái Sinh 1e12 → 1e15 | 100 / 180 / 1680 | 140 / 255,25 / 1751,75 | Active chậm thêm 16,25 giây. Nhịp mở Ấn ở lượt không reset giữ nguyên. Ngưỡng cao hơn còn làm đổi phần thưởng ở cùng số dư Tinh Hoa vì nằm trong công thức thưởng. |

GDD đặt mục tiêu thử nghiệm Thăng Hoa đầu 5–20 phút và Tái Sinh đầu 20–60 phút. Cả ba biến thể đơn lẻ vẫn cho lượt active Tái Sinh dưới 4 phút. Giảm Gain có tác động rõ nhất lên tốc độ tăng số và mốc Ấn giữa lượt, phù hợp làm ứng viên thử A/B nếu Huy muốn giảm nhịp chung. Nếu Huy muốn giữ nhịp mở Ấn và chỉ lùi Tái Sinh, ngưỡng cao hơn có tác dụng hẹp, với đánh đổi về thưởng. Tăng giá level đẩy lộ trình Blood-first xa nhất và ảnh hưởng ít lên active/check-in. Các biến thể này chỉ tồn tại trong simulator của PR #18.

## Cân bằng AS-011

Cấu hình A đã được Huy duyệt cho bản 0.1.0. Gain mỗi chu kỳ giảm từ `"0.1"` xuống `"0.0012"` để làm chậm tích Sức Mạnh của nhiều Ấn. Hệ số giá giảm từ `1.15` xuống `1.095` để các lượt mua cấp vẫn diễn ra đều. Giữ công thức, tốc độ, giá mở Ấn, cap, hệ số Thăng Hoa, ngưỡng Tái Sinh `1e12`, phần thưởng và schema save. Regression cold start kiểm tra save tổng hợp theo 0.1.0 cũ giữ nguyên Huyết Ấn cấp 100, Sức Mạnh `1.276e3` và Tinh Hoa `3.751e10` trước catch-up.

### Lượt chơi đầu

Cùng policy và tick 0,25 giây của baseline PR #18. Thời điểm Tái Sinh trong bảng là tick đầu đủ điều kiện. Lượt mua tiếp tục tới 60 phút để quan sát các mốc mở Ấn.

| Policy | Nâng cấp đầu trước → A (giây) | Thăng Hoa đầu trước → A (giây) | Đủ Tái Sinh lần đầu trước → A (giây) |
|---|---:|---:|---:|
| Active · 2 giây | 8 → 10 | 100 → 708 | 123,75 → 1.288,75 |
| Check-in · 30 giây | 30 → 30 | 180 → 840 | 229,75 → 1.557,75 |
| Dồn Huyết Ấn · 5 giây | 10 → 10 | 1.680 → 2.100 | 1.734 → 2.944 |

Godot 4.7.2 kiểm lại đúng 1.021 checkpoint của A, tối đa lệch `2,5846e-10` theo log10. Engine xác nhận tick Tái Sinh 5.155 / 6.231 / 11.776. Active mở Viêm, Quang, Mộc, Băng, Lôi và Ảnh ở 274 / 462 / 754 / 934 / 1.290 / 2.906 giây khi tiếp tục lượt đầu; Hồn, Thời và Hư Không chưa mở sau 60 phút. Check-in mở Ảnh ở 3.180 giây. Dồn Huyết Ấn chưa mở Ảnh trong 60 phút. Active và check-in vào khung mục tiêu Thăng Hoa và Tái Sinh. Dồn Huyết Ấn vẫn vượt mục tiêu Thăng Hoa 20 phút.

### Năm lần Tái Sinh liên tiếp

Đo bằng Godot 4.7.2 qua các lệnh GameManager. Mỗi lượt bắt đầu save mới, ưu tiên xác nhận Tái Sinh ở lần thao tác tiếp theo nếu đủ tiền, rồi mới xét mở Ấn, mua MAX theo thứ tự hiển thị và Thăng Hoa Huyết Ấn một lần mỗi vòng. Nếu dùng tiệm, sau mỗi reset mua tối đa một cấp mỗi món theo thứ tự Hệ Số → Tốc Độ → Gain Thăng Hoa → Số Mũ khi đủ Hồn Thạch. Nếu dùng Cộng Hưởng, chọn Huyết–Viêm và Quang–Mộc sau reset đầu. Nhịp 5 phút là giả lập chờ giữa các thao tác với cùng engine fixed tick. Regression offline kiểm đường lưu và catch-up riêng.

| Policy | Baseline · thời lượng từng vòng (giây) | A · thời lượng từng vòng (giây) | A · tổng (giây) |
|---|---|---|---:|
| Active · không mua và không liên kết | 124 / 124 / 124 / 124 / 124 | 1.290 / 1.290 / 1.290 / 1.290 / 1.290 | 6.450 |
| Active · Tiệm | 124 / 110 / 110 / 100 / 100 | 1.290 / 1.144 / 1.144 / 1.048 / 1.048 | 5.674 |
| Active · Tiệm + Cộng Hưởng | 124 / 82 / 82 / 76 / 76 | 1.290 / 802 / 802 / 724 / 724 | 4.342 |
| Check-in 30 giây · Tiệm + Cộng Hưởng | 240 / 180 / 180 / 180 / 150 | 1.560 / 930 / 930 / 840 / 840 | 5.100 |
| Check-in 5 phút · Tiệm + Cộng Hưởng | 900 / 900 / 900 / 900 / 900 | 2.700 / 1.800 / 1.800 / 1.800 / 1.800 | 9.900 |

Cộng Hưởng rút vòng thứ hai active từ 1.144 xuống 802 giây. Check-in 5 phút vẫn hoàn thành cả năm vòng, nhưng vòng đầu mất 45 phút và các vòng sau mất 30 phút. Cả 25 lượt reset trong A đều thưởng đúng một Hồn Thạch. Ở các policy có tiệm, đến vòng năm chỉ mua được Hệ Số cấp 2 và còn hai Hồn Thạch. Baseline check-in 30 giây đã mua Hệ Số 3 và Tốc Độ 1, còn baseline check-in 5 phút đã mua Hệ Số 4, Tốc Độ 2 và Gain Thăng Hoa 1. Nhịp A đạt mục tiêu đầu game, đổi lại lộ trình reset ngay khi đủ điều kiện tích Hồn Thạch chậm hơn và thường reset trước khi mở Lôi. Kết quả áp dụng cho lịch và lựa chọn đã đo, còn cần playtest thật.

### Mở Ấn muộn và chờ thụ động

Lượt đẩy mở Ấn không Tái Sinh, không dùng Tiệm/Cộng Hưởng và Thăng Hoa **mọi Ấn đủ cap mỗi lần thao tác**, kể cả Thăng Hoa lặp lại. Dừng ngay khi mở Hư Không hoặc đủ 8 giờ. Đây là policy riêng với phép đo lượt đầu chỉ Thăng Hoa Huyết Ấn một lần.

| Nhịp | Baseline · Lôi / Ảnh / Hồn / Thời / Hư Không (giây) | A · Lôi / Ảnh / Hồn / Thời / Hư Không (giây) | Tinh Hoa của A khi mở Hư Không |
|---|---|---|---:|
| 2 giây | 128 / 136 / 144 / 164 / 164 | 972 / 988 / 994 / 1.002 / 1.020 | 5,891e120 |
| 30 giây | 240 / 300 / 390 / 480 / 540 | 1.410 / 1.530 / 1.620 / 1.680 / 1.740 | 6,230e64 |
| 5 phút | 900 / 1.500 / 1.800 / 2.400 / 3.000 | 3.000 / 3.600 / 4.200 / 4.800 / 5.700 | 1,503e69 |

Active có thể mở Hư Không sau 17 phút với Thăng Hoa lặp lại. Tinh Hoa vượt xa giá mở Hư Không ngay trong nhịp cuối, nên tăng trưởng bùng nổ vẫn xảy ra khi bám sát cap. Policy check-in 5 phút mở Hư Không sau 95 phút. Save mới để yên 8 giờ ở Huyết Ấn cấp 1 có 5,264e5 Tinh Hoa với A và 4,150e7 với baseline. Người chơi phải thao tác để mở Ấn và Tái Sinh. Tốc độ đạt Hồn Thạch và khác biệt lớn giữa thao tác 2 giây, thao tác 5 phút và bỏ máy là các điểm cần quan sát trong playtest Android.

Có thể chạy lại các lượt Godot bằng lệnh dưới đây trong checkout này. Để chạy baseline, import checkout tại `115d9a8`, rồi dùng `godot --headless --path <checkout-baseline> --script <đường-dẫn-tuyệt-đối-đến-script>`.

```sh
godot --headless --script res://tools/simulation/measure_mvp1_loops.gd
```

## Hiệu năng đo trên desktop

Godot 4.7.2 headless, cùng fixture 10 Ấn, Tinh Hoa 1e400 và 115.200 tick cho 8 giờ. Batch online dùng 23,03 giây thời gian thực trong phép đo vòng lặp (199,9 µs/tick). Catch-up offline dùng 22,93 giây trong vòng lặp benchmark, chia 2.760 chunk, p95 8,97 ms và max 44,02 ms. Số liệu headless đo mỗi lần gọi xử lý nối tiếp, chưa gồm chờ frame hay render. Với một chunk mỗi frame, riêng số chunk tương đương khoảng 46 giây ở 60 FPS, trước khi xét điều kiện thiết bị. Khung cuối còn phải ghi và đọc lại save. Cần đo thời gian trải nghiệm thực và frame dài nhất trên Android trước khi kết luận về hiệu năng thiết bị.

Trên GitHub Actions, cùng fixture mất 11,36 giây cho batch online và 11,36 giây cho catch-up offline, 1.411 chunk (p95 8,11 ms, max 8,22 ms). Hai phép đo desktop cho thấy thời gian xử lý phụ thuộc đáng kể vào máy chạy.

Đối chiếu ba policy của baseline PR #18 ở 533 checkpoint. Engine xác nhận đúng số level mua, trạng thái Ấn, phase, Tinh Thông và tick Tái Sinh đầu (495 / 919 / 6936). Sai khác log10 lớn nhất là 1,09e-9, dưới ngưỡng 1e-7. Các biến thể chỉ đo bằng Python.

## Thiết lập khóa QA ổn định · Huy

Khóa này dành riêng cho APK QA sideload. Tạo khóa một lần trên máy Huy quản lý, chạy trong Bash hoặc Git Bash với JDK 17 và gh đã đăng nhập bằng tài khoản có quyền quản trị repo. Trong **Settings → Environments**, tạo môi trường `qa-signing` và chọn **Selected branches and tags**. Thêm đúng một rule **Branch** tên `release`. Kiểm tra lại rule trước khi thêm secret. Lưu cả hai secret ở cấp environment. [GitHub Environments](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments).

Đặt `key` bên dưới thành đường dẫn tuyệt đối trong thư mục riêng ngoài repo. Lưu mật khẩu mạnh trong trình quản lý mật khẩu. JDK sẽ hỏi mật khẩu ẩn khi tạo khóa. Sau khi tạo, lưu bản sao keystore trong kho mã hóa do Huy quản lý và kiểm tra đọc được certificate từ bản sao bằng lệnh `keytool -exportcert` bên dưới. Với các lần chạy sau, dùng keystore đã tạo.

```bash
(
  set +x
  set -euo pipefail
  umask 077
  key='/duong-dan-thu-muc-rieng/abyssal-qa.p12'
  test ! -e "$key"
  keytool -genkeypair -storetype PKCS12 -keyalg RSA -keysize 3072 -validity 10000 \
    -keystore "$key" -alias abyssal-qa -dname "CN=Abyssal Singularity QA"
)
```

Sau khi kiểm tra bản sao, dùng cùng đường dẫn keystore trong khối sau. Lệnh xác thực mật khẩu và in duy nhất fingerprint công khai trước khi chuyển hai secret qua stdin của gh. Chỉ đưa fingerprint công khai vào `.github/qa-signing-cert.sha256` trên PR, thay dòng `UNCONFIGURED` bằng 64 ký tự hex viết thường. Huy duyệt SHA mới của PR sau khi pin và thiết lập sẵn sàng. Giữ file `.p12`, mật khẩu và base64 trong các kênh riêng đã nêu.

```bash
(
  set +x
  set -euo pipefail
  key='/duong-dan-thu-muc-rieng/abyssal-qa.p12'
  repo='tth3007/abyssal-singularity'
  read -r -s -p 'QA keystore password: ' ABYSSAL_QA_KEYSTORE_PASSWORD
  printf '\n' >&2
  export ABYSSAL_QA_KEYSTORE_PASSWORD
  keytool -exportcert -storetype PKCS12 -keystore "$key" -alias abyssal-qa \
    -storepass:env ABYSSAL_QA_KEYSTORE_PASSWORD | sha256sum | cut -d ' ' -f 1
  export -n ABYSSAL_QA_KEYSTORE_PASSWORD
  base64 -w 0 "$key" | gh secret set ABYSSAL_QA_KEYSTORE_BASE64 --repo "$repo" --env qa-signing
  printf '%s' "$ABYSSAL_QA_KEYSTORE_PASSWORD" |
    gh secret set ABYSSAL_QA_KEYSTORE_PASSWORD --repo "$repo" --env qa-signing
)
```

Giữ pin và khóa ổn định qua các bản QA. Tăng `version/code` trong `export_presets.cfg` cho mỗi bản QA mới được giao cho người thử. CI so với commit đích của PR hoặc commit trước push và chặn giá trị giảm. Khi lấy APK, dùng artifact của commit mới được duyệt trên `release`. Kiểm tra checksum, package, versionCode và pin bằng `apksigner verify --print-certs`. Từ bản QA ổn định thứ hai, dùng `adb install -r <APK>` để kiểm thử update và mở game kiểm tra tiến độ trên thiết bị. [Android apksigner](https://developer.android.com/tools/apksigner).

## Checklist trên thiết bị Android thật · Huy

1. Dùng APK và checksum từ CI theo đúng commit đã duyệt. Đối chiếu `update-compatibility.txt` và `signature.txt`. Bản QA đầu tiên với khóa mới cần cài mới nếu máy đang dùng bản debug cũ ký bằng certificate khác. Ưu tiên thiết bị phụ nếu chưa xác minh bản sao save. [Android Developers](https://developer.android.com/studio/publish/app-signing#considerations).
2. Nếu Huy chọn chuyển save từ APK debug cũ, dùng các bước sau trên thiết bị đã cho phép ADB. Chỉ gỡ bản cũ sau khi bản sao đã được kiểm tra và Huy quyết định chuyển.

   - Đưa game về nền để lưu. Trong Bash hoặc Git Bash, dùng `adb devices` để chọn thiết bị và `export ANDROID_SERIAL=<serial>` nếu có nhiều thiết bị. Tìm đường dẫn tương đối của save trong sandbox.

     ```bash
     export MSYS2_ARG_CONV_EXCL='*'
     pkg=org.abyssalsingularity.game
     adb shell am force-stop "$pkg"
     adb shell run-as "$pkg" find files -type f
     ```

   - Đặt `save_path` theo đúng kết quả. Ví dụ `files/save.json` nếu kết quả đúng là vậy. Chọn thư mục mới, riêng tư ngoài repo và giữ bản sao của cả `save.bak` nếu có. Dùng Bash để giữ nguyên byte khi chuyển hướng output ADB.

     ```bash
     set -euo pipefail
     save_path=files/save.json
     backup_path="${save_path%/*}/save.bak"
     backup_dir='/duong-dan-rieng/abyssal-legacy-save'
     mkdir "$backup_dir"
     adb exec-out run-as "$pkg" cat "$save_path" > "$backup_dir/save.json"
     test -s "$backup_dir/save.json"
     cmp "$backup_dir/save.json" <(adb exec-out run-as "$pkg" cat "$save_path")
     python -m json.tool "$backup_dir/save.json" >/dev/null
     adb shell run-as "$pkg" ls -l "${save_path%/*}"
     ```

   - Nếu danh sách có `save.bak`, chạy các lệnh sau. Mở bản sao JSON trên máy tính, kiểm tra schema, Rune và tiến độ. Nếu `run-as`, xác định đường dẫn hoặc kiểm tra bản sao thất bại, giữ bản cài cũ và dùng máy phụ cho QA.

     ```bash
     adb exec-out run-as "$pkg" cat "$backup_path" > "$backup_dir/save.bak"
     test -s "$backup_dir/save.bak"
     cmp "$backup_dir/save.bak" <(adb exec-out run-as "$pkg" cat "$backup_path")
     python -m json.tool "$backup_dir/save.bak" >/dev/null
     ```

   - Sau khi lưu bản sao đã kiểm tra, xác minh checksum và certificate của APK QA. Khi Huy sẵn sàng gỡ bản cũ, chạy `adb uninstall "$pkg"` và `adb install "/đường/dẫn/Abyssal-Singularity-qa-0.1.0.apk"`. Mở game một lần để tạo thư mục dữ liệu, đưa về nền, rồi chạy khối sau khi đã xác nhận đường dẫn bằng `run-as`. Mở lại và xác nhận tiến độ. Giữ bản sao trên máy tính đến khi kiểm tra xong.

     ```bash
     adb shell am force-stop "$pkg"
     adb shell run-as "$pkg" find files -type f
     # Confirm save_path and backup_path against this listing before restoring.
     adb shell -T "run-as $pkg sh -c 'cat > \"$save_path\"'" < "$backup_dir/save.json"
     cmp "$backup_dir/save.json" <(adb exec-out run-as "$pkg" cat "$save_path")
     if [[ -f "$backup_dir/save.bak" ]]; then
       adb shell -T "run-as $pkg sh -c 'cat > \"$backup_path\"'" < "$backup_dir/save.bak"
       cmp "$backup_dir/save.bak" <(adb exec-out run-as "$pkg" cat "$backup_path")
     fi
     ```
3. Trên ARM64, kiểm launcher Void Rune, cold start, thanh trạng thái, camera cutout, điều hướng cử chỉ và ba nút. Kiểm EN/VI ở cỡ chữ hệ thống mặc định, lớn và lớn nhất. Kiểm header, vùng cuộn, footer bốn icon sau Tái Sinh, tooltip và TalkBack đọc đúng tên/trạng thái đích. Chạm gần rìa icon, kéo từ vùng nội dung, cuộn đến chi tiết và xác nhận không chạm nhầm.
4. Mở save cũ có Huyết Ấn cấp 100 trong môi trường thử đã bảo toàn dữ liệu. Thử Thăng Hoa bằng Back, Cancel, mở lại và Confirm. Tại Tái Sinh, kiểm preview, reward đúng một lần, đóng report rồi mua trong Hồn Điện. Kiểm chu kỳ sau buff Cộng Hưởng, Tinh Thông, thay ngôn ngữ và tắt/bật giảm chuyển động.
5. Đưa game về nền 1–5 phút, mở lại, đóng báo cáo và kill/relaunch. Xác nhận một lần thưởng, giá trị và tiến độ còn đúng. Đo catch-up dài với save thử 10 Ấn (tối đa 8 giờ), ghi thời gian đến khi bấm lại được, progress còn cập nhật, và FPS/giật ở màn Ấn khi 10 Ấn đang chạy. Báo model máy, phiên bản Android, font scale, chế độ điều hướng, cùng screenshot/ghi chú nếu có cắt chữ hay input bị chặn.
6. Khi playtest balance, ghi giờ nâng cấp đầu, Huyết Ấn 100, xác nhận Thăng Hoa, Tái Sinh và từng mốc Ấn, cùng buy mode, lần nghỉ và Essence ngay trước reset. Dùng lượt mới để so với cột cấu hình tương ứng ở phần cân bằng AS-011.

AS-011 và UI-003 còn cần thiết bị thật. Bằng chứng CI và export được đính với commit của PR. [Godot 4.7 Android export](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html).

## AS-GM

**Quy tắc lâu dài.** Đo nhịp game, kinh tế và khả năng thực sự đạt cổng bằng lượt chơi mới từ đầu, không GM. Khi kiểm tính năng hoặc giao diện khác, mặc định dùng kịch bản GM xác định để vào thẳng trạng thái cần kiểm. Sau khởi tạo, thao tác trên màn hình thật và kiểm điều kiện, báo giá, giao dịch, lưu và tải lại bằng đường chạy thông thường. Không cày hàng giờ để mở tính năng. Kịch bản GM không chứng minh cân bằng hay thời gian đạt mốc.

**Phạm vi bàn giao.** AS-GM là công cụ riêng cho QA sau AS-013. Chờ duyệt và kiểm tra ảnh CI, APK và thiết bị. Dùng preset `Android QA` có feature `abyssal_qa` trong workflow Android hiện tại. Giữ package, chứng chỉ QA và quy trình secret. Preset `Android` thông thường loại mã và icon GM. Đồng bộ hai versionCode khi chuẩn bị bản giao QA tiếp theo. Không đổi phiên bản chỉ để kiểm GM.

### Thao tác

Bản QA luôn mở game thật, có nhãn QA · GAME THẬT. Chạm tinh thạch bánh răng ở góc phải dưới Ấn Đồ để vào save test. Nút Thiên Phú vẫn ở góc trái. Chỉ vào khi đã ghi an toàn tiến độ thật. Nếu đang khôi phục hay chuyển phiên bản save, đợi game hoàn tất một lần lưu bình thường. Thư mục `user://qa_gm/` chứa riêng `save.json`, `save.tmp`, `save.bak` và tùy chọn ngôn ngữ. Mỗi lần vào lại tiếp tục save test đã lưu, không cộng thời gian ở ngoài phiên test.

- Nhãn vàng **SAVE TEST RIÊNG** kèm tốc độ theo suốt phiên. Dùng bốn nút dưới để chơi thử. Mở lại GM từ Ấn Đồ. Chọn **Vào** sẽ thay tiến độ thử bằng kịch bản đó. **Reset test** cần xác nhận và chỉ ghi trạng thái mới vào save test. **Về game thật** lưu phiên test rồi chạy bù đúng thời gian thật đã trôi qua một lần, tối đa 8 giờ. Tốc độ trở về x1. Nếu bị tắt ứng dụng, mở lại sẽ về game thật từ checkpoint đã lưu. Nếu ghi thất bại, kiểm tra dung lượng và thử lại, không sửa hay xóa file thật.
- **Tài nguyên** nhận Tinh Hoa dạng thập phân hoặc khoa học, ví dụ `1e65`, `1e150`. Miền nhập gồm 0 hoặc từ 1e-10000 đến 1e10000, tối đa 48 ký tự. Hồn Thạch là số nguyên từ 0 đến 999999999999. Tái Sinh là TS vòng hiện tại từ 0 đến 1000000. Giữ lifetime ít nhất bằng TS. Từ chối hạ TS nếu làm mất tính hợp lệ của quyền mua hoặc phân bổ. Có nút mở đủ 10 Ấn.
- **Ấn & thời gian** chọn một Ấn rồi Áp dụng hoặc dùng Cả 10 Ấn. Mở Ấn, đặt Thăng Hoa 0–100 và cấp từ 1 đến trần theo cấu hình hiện hành, đưa Sức mạnh và pha về ban đầu, giữ Tinh Thông. Đây là giới hạn nhập thử. Ngoại tuyến 5 phút, 1 giờ và 8 giờ dùng cùng tác vụ chạy bù. Tốc độ x1, x10, x100 nhân thời gian đầu vào của phiên thử, giữ nguyên bước mô phỏng. Không chỉnh đồng hồ máy.

### Kịch bản và kiểm thử

| ID | Trạng thái đầu | Kiểm qua tính năng thật |
|---|---|---|
| `ts1-resonance` | TS1, mở Ấn | Vào Cộng Hưởng, Linh Trận còn khóa |
| `ts3-formation` | TS3, đủ 10 Ấn | Vào Linh Trận, kiểm mẫu và đổi vị trí |
| `ts6-refinement` | TS6, đã Thăng Hoa | Vào Tinh Luyện, kiểm báo giá và mua |
| `ts9-boundary` | TS9, lifetime trên 10, đủ cổng | Siêu Việt còn khóa đến khi xác nhận Tái Sinh |
| `ts10-transcendence` | TS10, đã đạt mốc Tinh Thông | Mở Thiên Phú, mua node và xem mốc trên Ấn |
| `ten-runes` | TS0, mở 10 Ấn | Kiểm Ấn Đồ trước cổng Thức Tỉnh |
| `convergence-ready` | TS10, lifetime 100, Đột Phá 9, 1e324 Tinh Hoa | Mở Dị Điểm Đồ, hủy rồi xác nhận lần 10. Kiểm giữ build, +5 Dị Chất, 10 Mật Ấn, 0,5 Dị Chất/giây và khóa Đột Phá sau khi tải lại. |

Godot 4.7.2 từ thư mục gốc. Chỉ bật cờ editor trong môi trường thử riêng. Lệnh có `--qa-scenario` sau dấu `--` chạy fixture ở thư mục tạm của bộ kiểm thử. Khi không có `--qa-gm` bộ kiểm thử phải chứng minh cờ kịch bản không tạo được phiên thử. Không có trình xử lý CLI kịch bản trong game xuất bản.

```bash
qa_root="$(mktemp -d)"
export XDG_DATA_HOME="$qa_root/data" XDG_CONFIG_HOME="$qa_root/config" XDG_CACHE_HOME="$qa_root/cache"
godot --headless --editor --import
godot --headless --quit-after 3
godot --headless --script res://tests/run_gm.gd -- --qa-scenario ts3-formation
godot --headless --script res://tests/run_gm.gd -- --qa-gm --qa-scenario ts3-formation
godot --headless --script res://tests/run_gm.gd -- --qa-gm
godot --headless --script res://tests/run_gm.gd -- --qa-gm --gm-ui
python3 -m unittest discover -s tests/unit
```

Mở bằng editor với `godot -- --qa-gm` trong môi trường thử trên. API khởi tạo dùng chung ở `scripts/core/qa/qa_fixtures.gd`, hàm `scenario(catalog, id)`. Dùng `session.command("scenario", id)` qua `qa_session.gd` để kiểm cả ghi file. Kiểm hash main và backup sau flush, snapshot, load lại, pause/resume, kill, lỗi ghi, reset, parity tick, cổng TS9/10 và thao tác chạm VI/EN ở 320×568 và 360×800. CI phải chụp lối vào GM chỉ có icon, Kịch bản, Tài nguyên, lưới Ấn có viền vuông vàng khi chọn và Ấn Đồ của save thử. Kiểm modal Tái Sinh ở trạng thái khóa/sẵn sàng, bốn khung Thiên Phú Cổ Ấn song song với 16 node, mỗi tiêu đề một dòng và vùng chạm riêng, chọn node xuyên nhánh cập nhật đúng chi tiết và popup Tinh Thông với ba huy hiệu. Kiểm riêng save v3 Khởi Nguyên, giữ các node nhánh hợp lệ và tính lại điểm ổn định sau nhiều lần tải. Đối chiếu ảnh thật với mẫu Tái Sinh và Thiên Phú Cổ Ấn đã duyệt trước nghiệm thu hình ảnh. Kiểm lại bàn phím, Back, vùng an toàn và cài đè trên thiết bị khi bản QA tổng hợp được duyệt.
