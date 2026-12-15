# ADR 002 · Gameplay 60 Hz độc lập với presentation

**Đã triển khai ở mức prototype.** Đặt simulation trong RefCounted, vùng đánh giải tích, script điều phối input một lần mỗi tick. Dùng chung dữ liệu để vẽ cảnh báo và tính trúng. Chi phí là mô hình đơn giản hóa thân người, sàn phẳng và chưa có sweep theo blade. Duy trì test biên khi đưa rig vào. Nếu chuyển collision, chạy song song hai detector ở chế độ debug, log sai lệch và chỉ đổi sau đánh giá. Rollback bằng adapter cũ. Không trộn animation callback với damage.

## Sự kiện trong một tick · 15/12/2026

Trong [lượt thử P01](../../planning/reports/P01-0.1.1.md), hai bên trúng cùng tick khiến log gắn `hurt` cho cả nhát đánh của người chơi. `Duel.effect()` lưu thêm `action` tại lúc phát. Tách `heal` khỏi `perfect` để đếm đúng né chuẩn. HUD, FX, âm và log đọc cùng sự kiện. Số HP hiện ra tính sau giới hạn máu. Hit stop vẫn dựa trên sức đòn trước giới hạn. Thay đổi chỉ áp dụng trong RAM và log thử, không cần chuyển đổi profile. Nếu cần hoàn tác, khôi phục đồng bộ bên phát và bên đọc theo ứng viên A01 `3747c0380066`, rồi đối chiếu lại [trace Q01](../../planning/reports/Q01-0.1.1.md).
