# 0.3.0 · 23/12/2026

Mười lăm giờ

- Mỗi đối thủ giữ một giờ trong ngày. Thắng thì giờ đó chạy lại, có một câu ngắn kể chuyện gì vừa trở về. Đủ mười lăm giờ thì mặt trời lặn.
- Nút sau trận thắng dẫn tới giờ chưa lấy lại gần nhất.

Giao diện

- Viết lại toàn bộ giao diện: sảnh, chọn đối thủ, trang bị, cài đặt, tạm dừng, kết quả, tháp, HUD trong trận, bốn chiêu, phím, tập đòn, mô hình riêng.
- Chân dung nhân vật và đối thủ chụp từ chính mô hình trong game. Hai bộ chữ mới, đủ dấu tiếng Việt.
- Có biểu tượng và màn mở đầu riêng.
- Viết lại lời thoại, tên đối thủ, tên đòn và mô tả chiêu. Tên đòn giờ nói đúng việc cần tránh.

Trận đấu

- Sửa đường tính sát thương: chiêu trúng nhưng đối thủ không mất máu.
- Số bay lên là sát thương thật. Máu đối thủ trong trận thường nhân 1,6 để trận không kết thúc quá nhanh.
- Vòng sáng, hố nứt và chớp khi va chạm nhỏ lại để luôn thấy mình, thấy đối thủ và thấy vùng nguy hiểm.
- Mười lăm đối thủ có màu và dáng riêng. Cánh chỉ mở khi bay.
- Thoát game không còn tháo nhạc trong lúc luồng âm thanh đang phát.
- Rời sân lửa khi không còn lối nguội không làm kẹt nhân vật nữa.

Kiểm thử và đóng gói

- Thêm `tests/journey.gd`: đánh thật cả mười lăm trận qua phím bấm, đi hết mười lăm giờ và đoạn kết.
- `tools/check.py` chạy thêm bốn bộ test trước đây phải gọi tay.
- `tools/windows.ps1 export` chép kèm `custom_assets` và giấy phép font.

# 0.1.1 · 14/12/2026

- Chuyển toàn bộ 27 công việc sang GPT-6.3 Astra. High và XHigh là hai mức suy luận gợi ý cho cùng mô hình.
- Dùng một prompt, một bảng công việc và một nhật ký tiến độ. Thêm kiểm tra thứ tự phụ thuộc và mẫu tự rà soát.
- Giữ nguyên mã game, mô hình, bài kiểm tra và yêu cầu playtest thực tế.

# 0.1.0 · 14/12/2026

- Chốt Full 3D góc nhìn thứ ba, Windows Forward+, camera 360° tùy khóa và đấu trường tròn.
- Khởi tạo prototype Kỵ Sĩ Sa Ngã hai pha, kiếm, Dư Ảnh, né, phản, không chiến, Tận nhật, tập luyện, trợ lực và kỷ lục cục bộ.
- Có mô hình thủ tục, dải vệt kiếm, hạt, bầu trời shader, âm tổng hợp và HUD tiếng Việt.
- Sửa đường dẫn backup, độ lệch camera qua vai và hướng lưỡi kiếm. Thêm kiểm tra headless và công cụ benchmark cần renderer thật.
- Chưa phát hành. Xem planning/VERIFICATION.md để biết phạm vi bằng chứng.
