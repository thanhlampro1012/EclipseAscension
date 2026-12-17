# 08 · Test plan

## Mỗi thay đổi

GPT-6.3 Astra thực hiện kiểm tra kỹ thuật trong một lượt riêng, ghi theo [mẫu tự rà soát](../planning/SELF_REVIEW.md). Phần T13 vẫn cần dữ liệu từ người chơi thật.

Chạy python tools/check.py từ gốc. Bộ này kiểm tra phiên bản, import, khởi động, tests/suite.gd và khởi động harness bench ngắn. Muốn kiểm riêng dùng godot --headless --script tests/suite.gd. Mã thoát 0 của Godot chưa đủ nếu còn SCRIPT ERROR, SHADER ERROR hoặc resource leak. Không dùng thư mục save thật để thử lỗi ghi. Muốn dựng lại dữ liệu hình học, chạy godot --headless --script tests/geometry.gd, nhận ba JSON vị trí mesh và camera trong user://. Chúng không phải ảnh hoặc benchmark.

| ID | Cách thử | Kỳ vọng và bằng chứng |
|---|---|---|
| T01 | Chạy suite với ngưỡng F 1,9,10,13,14 và né 1,6,7,14,15 | Đúng hai độ khó khi thử đầy đủ, hit stop giữ buffer, log không lỗi |
| T02 | Vào và ra biên capsule 1 mm, dịch khỏi tâm thiên thạch. Quay 8 hướng với debug overlay trước S | Khớp hình báo và contact. Ghi riêng lệch logic và lệch animation |
| T03 | Space, J, J, K. Thử sát mép, gần mặt đất, giữ input và khi hạ FPS | Không reset nhảy vô hạn, damage mỗi nhát một lần, đáp đúng y=0 |
| T04 | F vào nhát đầu, né thay F, ép ngưỡng 575 HP trong lúc boss chuẩn bị đánh, Q cùng tick | Nhát nối có báo riêng, phản cắt chuỗi, chuyển pha đúng một lần và không còn hit cũ |
| T05 | Nhảy qua sóng, lấy 4 ấn, dùng E ba lần. Phản rồi J | Đẩy ấn cũ nhất, tiêu ấn mới nhất, hồi không vượt trần, Q chỉ ở 100 |
| T06 | Tab, xoay liên tục, khóa lại, dash xuyên, đứng sát 8 đá, nhảy lúc boss lao | Mục tiêu giữ trong vùng nhìn, kể cả lúc đổi chiều. Không kẹt mô hình, ghi clip 60 fps |
| T07 | Chạy 30 rematch, lặp focus out/in, Esc, thay tay cầm, đổi thiết bị giữa combo. Đổi nút ở sảnh và khi tạm dừng, chỉnh hai cần riêng, mở lại game | Không tự đánh, không giữ phím cũ, pause không trôi tick. Từng cần hoạt động sau khi về giữa. HUD, thao tác và log khớp nút đã lưu |
| T08 | Lưu hai kỷ lục, đổi ngôn ngữ hệ thống, phá file chính trong hồ sơ thử, thư mục chỉ đọc | Khôi phục backup, không lẫn trợ lực hoặc training. Cảnh báo mà không crash |
| T09 | So clip ở 720p, 1080p, cửa sổ 16:10, F1–F4, ảnh xám và tắt âm | Không mất chữ/dấu tiếng Việt. Vòng nguy hiểm vẫn đọc được và Q không rung khi giảm FX |
| T10 | Quay J1, K, parry, Q, shift ở 60 fps, xem 0,25× | Lệch contact ≤2 tick, không xuyên sàn, cue âm và VFX bám hit. So đầu vào đến pose bằng video tốc độ cao |
| T11 | Theo docs/07, 3 lượt mỗi máy và 30 rematch | Có CSV gốc, cấu hình, số đo frame, RAM/VRAM, không tăng tài nguyên liên tục |
| T12 | Export release, giải nén máy Windows sạch, tắt mạng, di chuyển thư mục có dấu | Chạy không editor, không yêu cầu admin, save/reload, đóng mở lại và chơi đủ trận |
| T13 | Thử người mới không có hướng dẫn miệng từ tác giả | Người chơi tự nhận ra cơ chế, thấy công bằng và muốn thử lại |
| T14 | Sau S, ma trận 3 boss × 2 vũ khí × 2 khó, 12 kỹ năng và save migration | Mỗi tổ hợp hoàn thành được, mở khóa không kẹt, không nhân tài nguyên khi tải lại |

### T14 · Tự kiểm M03

[Skill matrix](../tests/skill_matrix.gd) thử tác dụng và giới hạn của mỗi kỹ năng trên cả hai vũ khí. Sau đó chạy riêng 12 trận nền với bốn ô trống và phát lại từng tick. Đối chiếu CSV Kiếm Đơn với M02. [Hồ sơ M03](../art_source/M03.md) ghi các tình huống và cách dựng lại. Kiểm mở khóa và migration khi có M04.

## Playtest mù

Mời tối thiểu 8 người tự nguyện, gồm 4 người ít chơi hành động. Dùng mã vô danh. Xin phép riêng trước khi quay, không tải clip lên ngoài. Phiên 12 phút gồm 2 phút tự khám phá, 7 phút thử, 3 phút trao đổi. Ghi từng người, không ghi đè lượt thất bại. Nếu không ai thua thì tiêu chí retry chưa có mẫu. Tách dữ liệu người đã biết trò chơi.

Đề nghị họ thử đánh bại kỵ sĩ. Không giải thích E trước. Sau trận hỏi “Bạn nghĩ mình vừa mất máu vì điều gì?”, “Có chiêu nào bạn cố tình chờ không?”, “Nếu còn hai phút bạn muốn làm gì?”, “Khi nào camera khiến bạn mất phương hướng?”. Ghi từ khóa thật, lần tự bấm E, lần chọn rematch, số lần lỗi camera và mức công bằng 1–5. Xem ngưỡng S ở planning/ACCEPTANCE.md. Kết quả nhóm nhỏ giúp lựa chọn thiết kế, không ngoại suy lượng người dùng.
