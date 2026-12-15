# ADR 002 · Gameplay 60 Hz độc lập với presentation

**Đã triển khai ở mức prototype.** Đặt simulation trong RefCounted, vùng đánh giải tích, script điều phối input một lần mỗi tick. Dùng chung dữ liệu để vẽ cảnh báo và tính trúng. Chi phí là mô hình đơn giản hóa thân người, sàn phẳng và chưa có sweep theo blade. Duy trì test biên khi đưa rig vào. Nếu chuyển collision, chạy song song hai detector ở chế độ debug, log sai lệch và chỉ đổi sau đánh giá. Rollback bằng adapter cũ. Không trộn animation callback với damage.

## Sự kiện trong một tick · 15/12/2026

Trong [lượt thử P01](../../planning/reports/P01-0.1.1.md), hai bên trúng cùng tick khiến log gắn `hurt` cho cả nhát đánh của người chơi. `Duel.effect()` lưu thêm `action` tại lúc phát. Tách `heal` khỏi `perfect` để đếm đúng né chuẩn. HUD, FX, âm và log đọc cùng sự kiện. Số HP hiện ra tính sau giới hạn máu. Hit stop vẫn dựa trên sức đòn trước giới hạn. Thay đổi chỉ áp dụng trong RAM và log thử, không cần chuyển đổi profile. Nếu cần hoàn tác, khôi phục đồng bộ bên phát và bên đọc theo ứng viên A01 `3747c0380066`, rồi đối chiếu lại [trace Q01](../../planning/reports/Q01-0.1.1.md).

## Nhịp trận, trả ấn và seed · 15/12/2026

Tự kiểm [P04a](../../planning/reports/P04-0.1.1.md) trên `a6ec626` xác nhận K lặp thắng trong 1.259 tick với bốn lần phá thế. J kèm né lấy cả phản kích miễn phí và năng lượng như khi phản. Cùng kịch bản cho cùng thứ tự chiêu qua 20 trận. Lâm yêu cầu xử lý sớm phần kỹ thuật. P04 vẫn cần P03 và người chơi thật.

Giữ 1.150 HP, ngưỡng chuyển pha, hình học, nhịp báo và cửa sổ phòng thủ. Điều chỉnh [sát thương, thế và năng lượng](../03_COMBAT.md) để tránh vòng lặp phá thế bằng đòn thường. Giảm thời gian tiếp cận sau đòn. Khi phản thành công, `parry_open` mở trong trạng thái hồi và được xóa ở lần `begin` tiếp theo. Kiểm thưởng E vào tick trúng. Phản rồi J vẫn có thời gian nối E. Trận đấu dùng cùng quy tắc ở mọi thời điểm, kể cả trước 90 giây.

Mỗi `Duel` sở hữu một bộ rút chiêu và RNG riêng. Trận mới lấy seed lúc tạo, `tools/playtest.gd` ghi seed theo trận. `Duel.new(seed)` cho phép lặp lại với cùng input và cùng phiên bản engine. Stress và bench chỉ định seed. Bộ rút giới hạn chuỗi giống nhau khi áp sát và giữ chiêu mở pha dễ học. [Quy tắc chọn chiêu](../04_BOSSES.md) chạy trước khi báo. Nhát nối giữ báo riêng. Bản lưu cũ vẫn đọc được nhưng thời gian kỷ lục hai bản khác cân bằng, cần so trên cùng mã game.

Để hoàn tác, khôi phục `game/core/duel.gd`, `game/core/knight.gd`, seed ở `Arena.launch`, `tools/playtest.gd`, `tests/bench.gd` và các con số liên quan trong suite theo `a6ec626`. Đồng bộ gợi ý HUD với quy tắc cũ. Chạy lại kịch bản trước/sau và ghi các test thắng sớm trượt. Không đổi schema profile.
