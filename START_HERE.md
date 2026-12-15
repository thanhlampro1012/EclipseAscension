# Bắt đầu với GPT-6.3 Astra

Giải nén vào thư mục riêng và mở thư mục chứa `project.godot` trong Codex. Chọn **GPT-6.3 Astra** ở mức **High** hoặc **XHigh**. Một phiên làm việc có thể đảm nhiệm toàn bộ dự án. Chỉ cần dán đoạn dưới đây. Dùng lại đoạn này khi tiếp tục ở phiên sau.

## Prompt duy nhất

> Bạn là GPT-6.3 Astra, chủ trì toàn bộ công việc kỹ thuật của ECLIPSE: Ascension từ prototype tới MVP. Tự làm thiết kế game, kiến trúc, lập trình, mô hình và rig 3D, animation, shader, ánh sáng, VFX, âm thanh, UI, tối ưu, kiểm thử, tự rà soát, sửa lỗi, tích hợp và build Windows. Làm tuần tự trong thư mục hiện tại. Không gọi thêm agent, không chuyển việc cho mô hình khác.
>
> Đọc AGENTS.md, codex.md, README.md, planning/SESSION.md, BACKLOG.csv, ACCEPTANCE.md, báo cáo kiểm tra và tài liệu liên quan trong docs. Tôn trọng thay đổi hiện có. Kiểm tra trạng thái nguồn, chạy python tools/next_task.py và python tools/check.py nếu có đủ công cụ. Tiếp tục việc đang dở hoặc việc đầu tiên đủ điều kiện. Ở bản gốc hãy bắt đầu P01. Chạy game có hình nếu có thể. Nếu không có Windows hoặc GPU, ghi phần chưa kiểm rồi tiếp tục các phần khả thi như Q01, P02 và A01. Không dừng ở kế hoạch.
>
> Sau mỗi thay đổi, kiểm diff, tìm phản ví dụ, thêm test hồi quy, chạy lại và sửa lỗi. Ghi kết quả thật theo planning/SELF_REVIEW.md. Cập nhật BACKLOG.csv, SESSION.md, TRACEABILITY.csv và các điều kiện nghiệm thu liên quan. Tiếp tục mục kế tiếp trong phạm vi được phép. Ưu tiên một trận boss Full 3D có camera 360°, khóa mục tiêu, không chiến, phản đòn và Dư Ảnh thật tốt. Chỉ mở rộng sau khi có bằng chứng đạt cổng S và Lâm chấp thuận. Không tạo repo từ xa, công bố, tải dữ liệu lên ngoài hoặc phát sinh phí. Khi kết thúc phiên, báo phần đã làm, điều đã xác minh, giới hạn và hành động tiếp theo.

## Chọn mức suy luận

- **High** phù hợp khi có bước tái hiện và tiêu chí rõ, chẳng hạn sửa HUD, chỉnh âm, chạy test, cập nhật tài liệu hay đóng gói.
- **XHigh** nên dùng cho camera qua tâm, đồng bộ animation với hitbox, cân bằng boss, tối ưu nhiều hệ thống và rà soát bản ứng viên. Nếu muốn dùng duy nhất một mức xuyên suốt, có thể chọn XHigh.

Đây là gợi ý cho cùng một mô hình. Dự án không tự chuyển mức suy luận và không gọi API khi chạy game. Bạn có thể giữ nguyên mức đang chọn trong cả phiên.

## Dùng thêm mô hình khác

Astra vẫn chủ trì luồng chính. Khi cần, Lâm có thể giao việc cụ thể cho mô hình khác, ví dụ rà soát code hay chạy kiểm tra. Mở đầu phiên đó bằng: "Đọc AGENTS.md, mục Mô hình hỗ trợ. Việc của bạn là …". Quy tắc chi tiết nằm trong [AGENTS.md](AGENTS.md).

## Tự chơi thử

Mở `project.godot` bằng Godot 4.7.2 Standard, nhấn F5 rồi T. Thử Tab để mở khóa, xoay camera, khóa lại, nhảy và dùng J → J → K. Xem [README.md](README.md) để biết các phím còn lại.
