# ADR 002 · Gameplay 60 Hz độc lập với presentation

**Đã triển khai ở mức prototype.** Đặt simulation trong RefCounted, vùng đánh giải tích, script điều phối input một lần mỗi tick. Dùng chung dữ liệu để vẽ cảnh báo và tính trúng. Chi phí là mô hình đơn giản hóa thân người, sàn phẳng và chưa có sweep theo blade. Duy trì test biên khi đưa rig vào. Nếu chuyển collision, chạy song song hai detector ở chế độ debug, log sai lệch và chỉ đổi sau đánh giá. Rollback bằng adapter cũ. Không trộn animation callback với damage.
