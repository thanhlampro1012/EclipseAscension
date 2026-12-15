# Mẫu tự rà soát · GPT-6.3 Astra

Sao chép vào planning/reports/ theo mã công việc và phiên bản. Đây là lượt kiểm tra lại của cùng mô hình. Trạng thái ban đầu là NOT RUN.

| Mục | Nội dung |
|---|---|
| Đối tượng kiểm | Task, mã T, SHA hoặc hash bản nguồn, file đã sửa |
| Giả thuyết | Thay đổi cần có tác dụng gì, bằng chứng nào cho thấy giả thuyết sai |
| Môi trường | OS, Godot, driver, thiết bị nhập, preset và độ phân giải |
| Kiểm trước sửa | Lệnh hoặc thao tác, đầu vào, kỳ vọng và thực tế |
| Thử phản ví dụ | Giá trị biên, chuỗi lệnh mới, góc khó, trạng thái gián đoạn và hồi phục |
| Sửa và kiểm lại | Nguyên nhân, thay đổi tối thiểu, hash mới, test cũ và hồi quy |
| Kết quả | PASS, FAIL, NOT RUN hoặc HOLD cho từng mục, log và đường dẫn minh chứng |
| Còn thiếu | Điều chưa có điều kiện thử, lý do, cách kiểm tiếp và tình trạng cổng |

Giữ nguyên mã nguồn khi rà soát ứng viên. Sau mỗi sửa đổi, chốt lại phiên bản và kiểm lại phần bị ảnh hưởng. Lỗi P0 gồm mất dữ liệu, crash, không chạy hoặc kẹt tiến trình. P1 gồm hỏng combat, camera che chiêu, mất điều khiển hoặc trượt ngưỡng hiệu năng. P2 gây khó hiểu nhưng có đường tránh. P3 là lỗi thẩm mỹ nhỏ. Không đóng lỗi chỉ dựa trên việc đọc code. Phân biệt rõ kết quả máy, quan sát trực tiếp và nhận xét từ người chơi thật.
