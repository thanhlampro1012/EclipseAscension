# ADR 008 · Võ kỹ theo vũ khí và góc máy khi khóa mục tiêu

Ngày 18/12/2026. Codex (GPT-6) triển khai cục bộ theo yêu cầu của Lâm về bộ chiêu và camera đặc biệt. Chờ đánh giá cảm giác chơi.

## Lý do

Người chơi cần lựa chọn giữa dùng một phần năng lượng ngay và giữ đủ 100 cho Tận nhật. Kiếm Đơn ưu tiên áp sát hoặc phá thế. Song Nhận cho phép đổi hướng hoặc tập trung sát thương. Góc máy khi ra đòn cần cho thấy cả hai nhân vật mà vẫn điều khiển được.

## Quyết định

- Nhận tổ hợp ở cạnh nhấn J hoặc K khi đang giữ đỡ trên đất. Dùng lại mapping đỡ và hai nút đánh. J ưu tiên phản kích nếu còn cửa sổ. Lệnh đánh đã đệm trước khi đỡ không tự đổi sang võ kỹ.
- Trừ 20 hoặc 45 khi vào chiêu. Từ chối khi thiếu năng lượng hoặc boss chuyển pha. Đánh hụt hoặc bị ngắt vẫn mất phí. Không thêm bất tử hay hoàn năng lượng khi trúng. Giữ bước simulation 60 Hz, một lần kiểm tra trúng tại contact và cơ chế hit stop hiện có. [Thông số](../../art_source/M06_Arts.md) nằm trong WeaponSpec. Không thay schema save, EncounterSpec hay bộ trang bị.
- Camera thêm góc xoay, độ nghiêng, khoảng cách và FOV theo tuổi chiêu khi khóa mục tiêu. Hướng điều khiển vẫn tính theo yaw theo dõi. Giảm biên độ từ 4 đến 9 m. Khi boss báo đòn, dừng kéo máy cho bốn võ kỹ. Tận nhật giữ cảnh riêng với thời gian bất tử vốn có. Góc tự do, tắt rung và Giảm FX bỏ chuyển động này.

## Rủi ro và hoàn tác

Kiểm tra lại tính hữu ích của Q, tần suất vô tình tiêu năng lượng, độ rõ báo đòn và khó chịu khi lia máy với người chơi. Kiểm tự động nằm trong `tests/weapon_arts.gd`. Có thể tắt riêng chuyển động mới bằng F2. Để hoàn tác từng phần, bỏ khối framing trong Orbit hoặc bỏ nhận tổ hợp trong Duel trước khi tháo dữ liệu, HUD, hiệu ứng, âm và test đi kèm. Giữ nguyên thay đổi M04–M06.9 có trước bản này. Không cần chuyển đổi save.
