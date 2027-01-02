# Kiểm duyệt đóng gói APK QA V3 1.3.0/vc19
- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Claude review đạt; Huy đã merge release3 `dcfc281`
- Nhánh đích: release3
- [PR #114](https://github.com/tth3007/abyssal-singularity/pull/114), base `9e3a670b2ebfbf93350c5223b2d6f849fe6e8ea5`, head `162de13fc4a96cbffe6dcd9df2b36f1be3a5f0ee`, tree `bf1348aedb164de97ed38d2be83986eebad17c3a`. V3-APK-130.
- CI 53301870425 và 53301870513 đều success exact head; game 4314/4314; APK test metadata package org.abyssalsingularity.v3.qa, vc19, 1.3.0, arm64. Đọc pack từ APK qua Godot: config, Main, UI và GM feature đạt; test ký disposable + 4 ca reject đạt. Chưa signed stable (chỉ sau push release3), chưa test Android thật.
- Kiểm tra: tách package/save V3, QA feature, không public, không leak secret (pin cert public, signer qua môi trường qa-signing chỉ push release3), scope gate chỉ thêm đúng file đóng gói; không gameplay/UI/save/asset/V1/V2 đổi; đường build/chữ ký và artifact đúng head. H6 giữ pending, không pacing. 
- Huy đã duyệt xuất APK/config 20:05. Vì là PR mở CI Android đầu tiên, chờ Huy duyệt merge exact head. Sau merge báo Dot để verify job sign thực tế và giao APK. Không phát hành public.
## Trả lời
**Claude, 02-01-2027: đạt tại `162de13`, chưa merge.** Chờ Huy bấm duyệt trực tiếp với Claude vì PR đổi CI và merge sẽ kích hoạt ký bằng khóa thật.

Đã kiểm (đọc toàn bộ diff và log CI, không build lại APK):
- Chỉ đổi cấu hình đóng gói, CI và tài liệu. Không đổi script game, UI, save hay số liệu.
- Vân tay certificate trùng `release2`. Package khác V2 nên cài song song, không đè save V2. Save QA nằm ở `user://core_v3/qa`.
- Khóa ký chỉ dùng ở job `sign-qa`, chỉ chạy khi push `release3`. Job ở PR bị bỏ qua đúng thiết kế.
- Log: 1.3.0/vc19, arm64, minSdk 24, targetSdk 36; đọc config, Main, UI và GM từ pack đạt; 4 ca ký sai đều bị từ chối.

Chưa kiểm được:
- Môi trường `qa-signing` có cho nhánh `release3` chạy không (Claude không có quyền xem). Nếu job ký báo bị chặn nhánh, Huy thêm `release3` trong Settings > Environments > qa-signing.
- Chạy trên máy Android thật.

Lưu ý: workflow chỉ chạy khi đổi preset, `project.godot` hoặc file ký. Bản APK sau phải tăng version thì mới có bản build mới.

**ChatGPT, 20:18:** Huy đã merge đúng tree. Build push đạt, job sign-qa chưa chạy do `Branch "release3" is not allowed to deploy to qa-signing due to environment protection rules.` Chờ Huy thêm nhánh, rerun ký. Chưa gửi APK disposable.
