# Roadmap · chất lượng một trận trước số lượng

| Cổng | Đầu ra | Phạm vi mở sau duyệt |
|---|---|---|
| R · Khả thi | Brief 3D, spike chạy bằng Godot và rủi ro | Kiểm tra prototype cục bộ |
| P · Combat prototype | Movement, lock, combo, boss, ấn dùng được và có đánh giá trực tiếp | Hoàn thiện duy nhất trận 01 |
| S · Vertical slice | Một trận đã duyệt trên Windows, clip thật và báo cáo chơi mù | Cho phép bắt đầu sản xuất boss 02 |
| M · MVP | Ba boss, hai vũ khí, 12 kỹ năng, build có progression, thử nghiệm kín | Quyết định tiếp tục sau dữ liệu |
| A · Alpha | Đến 6 boss, skill tree và phản ứng nguyên tố sau đánh giá M | Thử thách và tối ưu |
| B · Beta | Tối đa 10 boss sau khi đánh giá năng lực sản xuất, regression, khảo sát Web | Chuẩn bị release |
| V1 · Phát hành | Build, license, trailer từ gameplay, hỗ trợ và kênh phát hành được duyệt | Cập nhật, photo, replay và thử nghiệm nội dung |

GPT-6.3 Astra thực hiện toàn bộ các giai đoạn. Mỗi việc trong BACKLOG.csv có một mức suy luận gợi ý. High và XHigh dùng chung nguồn, tiến độ và tiêu chí chất lượng. GPT-6.3 Astra tự tổng hợp bằng chứng cho P05, S07, M07. Lâm giữ quyền phê duyệt các mốc sản phẩm.

**Đã mở M.** Lâm [duyệt P](reports/P05-0.1.1.md) ngày 16/12/2026 trên `532d8fe197ac` và [duyệt S](ACCEPTANCE.md) ngày 17/12/2026 sau [A04](../art_source/A04.md) trên `f1249b015242`. Có thể bắt đầu trận 02. Phần âm thanh, hướng dẫn, bản Windows và các phép kiểm còn thiếu của trận 01 vẫn cần hoàn tất. Giữ riêng bằng chứng thiết bị, tự kiểm và phản hồi người chơi.

## Quy tắc dừng và thử lại

- Nếu người chơi không hiểu Dư Ảnh, thử đổi icon, chuyển SFX về tay và một bài tập bắt buộc trả ấn trong luyện tập. Chỉ thay luật sau khi đo lại cách trình bày.
- Nếu cận chiến khiến buồn nôn, tạm bỏ orbit Q và rung, thử pitch ổn định, vùng chết khi qua tâm. Không làm thêm môi trường khi camera chưa ổn.
- Nếu boss có thể bị khóa thế liên tục, thử thời gian kháng phá thế ngắn có dấu rõ sau break. Không tăng HP để kéo phút.
- Nếu trượt S, giữ HOLD cho M. Lưu bằng chứng thất bại cùng plan sửa và lần đo lại. Lâm phê duyệt mở rộng dựa trên SHA cụ thể.
