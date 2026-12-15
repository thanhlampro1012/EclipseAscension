# Sổ tay thực hiện · GPT-6.3 Astra

Dùng một ngữ cảnh làm việc cho toàn bộ vòng lặp. High và XHigh đều có thể đảm nhiệm mọi mục. Làm trọn một thay đổi có thể kiểm chứng rồi tự đọc lại bản ứng viên từ góc nhìn người chơi.

| Phạm vi | Cách làm | Bằng chứng cần giữ |
|---|---|---|
| Thiết kế, gameplay, camera | Tách sai lệch mô phỏng khỏi góc nhìn. Chỉ đổi một biến cân bằng mỗi phép so sánh | Tick trace, input tái hiện và clip trước/sau |
| Mô hình, animation | So dáng ở ba cự ly, kiểm xương, socket, điểm đặt chân. Xuất GLB từ nguồn riêng | Turntable 8 góc, lệch contact, nguồn và giấy phép |
| Shader, ánh sáng, VFX | Kiểm hình báo khi bloom tắt, hai pha, lúc ở trên không và cấu hình thấp | Ảnh cùng camera, thời gian GPU và số draw |
| Âm thanh, giao diện | Kiểm cue trùng, tắt âm, giảm rung, phím, controller và font tiếng Việt | Clip và kết quả T07–T10 |
| Tối ưu và build | So mức dùng CPU, GPU, RAM, VRAM tại cùng preset. Kiểm EXE và PCK offline | Profile gốc, log khởi động, SHA-256 |
| Tự kiểm thử | Viết trường hợp phản ví dụ trước khi sửa. Sau sửa chạy lại lỗi gốc và toàn bộ phần bị ảnh hưởng | Báo cáo theo planning/SELF_REVIEW.md, liệt kê cả NOT RUN |

## Ưu tiên ở lần mở đầu

1. P01 kiểm tra import, chạy editor, log và cách điều khiển. P02 kiểm dash xuyên tâm, camera sát biên và khóa lại lúc đang bay.
2. A01 xem silhouette, ánh sáng và cue ở ba cự ly. Q01 thử input xung đột, combo sát đất, mất focus hoặc controller, bản lưu hỏng và chết cùng tick.
3. P03 tập trung hitbox và hình báo, đặc biệt cú lao và vùng sát thương khi ở trên không. P04 đo vì sao script có thể thắng trong khoảng 21 giây. Tránh chỉ tăng máu boss.
4. Dùng planning/ACCEPTANCE.md để kết luận từng cổng. Không báo đạt vì chỉ hoàn thành một danh sách chức năng.

Nếu thiếu thiết bị, tách rõ phần logic có thể kiểm khỏi phần trải nghiệm còn đợi. Không tự chấm điểm hình ảnh chỉ qua dữ liệu hình học. Không nới assertion để che lỗi.
