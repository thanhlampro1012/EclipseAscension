# 06 · VFX, cinematic và âm thanh

Nguyên tắc đọc hình từ ưu tiên cao xuống thấp là đòn sắp chạm, vị trí hai chân, kết quả thao tác, trang trí. Vòng nguy hiểm không dùng chung pool với tia trúng. HUD không lắc theo camera. Mọi tín hiệu cần ít nhất hai kênh gồm dáng, hình học, chữ hoặc âm. Dùng ảnh xám để xem liệu chỉ màu mới giúp phân biệt.

## Hiện trạng và đích

- Trận 01 có sky shader thủ tục, hai đèn định hướng, đèn điểm ở thân, glow, bụi GPU, vòng mesh, 20 cụm FX tái dùng và dải kiếm theo 7 mẫu vị trí. [S03](../art_source/S03.md) đã có rig và clip đánh. Chưa có hậu kỳ riêng từng vùng. F1 tắt chuyển động máy Q, rung, vệt, glow, bụi và giảm mảnh. F2 điều khiển rung. F4 hạ render scale 3D xuống 78%, bỏ bóng chính, glow, bụi và giảm FX. Chưa có chứng nhận an toàn nhạy sáng.
- [P03a](../planning/reports/P03a-0.1.1.md) vẽ một đường viền capsule hoặc đĩa trên mesh sát nền, cắt tại mép sân. Viền theo vị trí chân và bán kính người chơi. Thanh trên HUD đếm nhịp. Chữ báo ngoài tầm theo vị trí hiện tại và phân biệt sóng sát đất với đòn có thể trúng trên không. Cả F1 và F4 đều giữ các dấu hiệu này.
- [A01d](../planning/reports/A01d-0.1.1.md) đặt pha, máu và thế của kỵ sĩ ở góc trên trái để chừa khoảng trống cho mũ khi dùng Q. Tên chiêu ở hàng dưới, bên cạnh gợi ý phòng thủ và thanh đếm nhịp. Riêng Vỡ vành nhật có dấu thoi dưới mốc nửa thanh để căn nhảy. Khi chuyển pha hoặc vỡ giáp, cùng hàng đó hiện trạng thái. F5 hiện số liệu ở góc trên phải.
- [A01c](../planning/reports/A01c-0.1.1.md) dùng cung xanh cho chém, dấu thoi vàng khi đoạt ấn và tia đỏ khi mất máu. Dấu Dư Ảnh hiện trước giáp boss. Nét chéo chỉ đòn trảm, ba nét dọc chỉ Thiên thạch và nét giao nhau chỉ phá thế. Vệt lấy đà của người chơi tắt khi chạm. Đòn lao có vệt dọc theo đoạn đã khóa. Cung Song trảm tắt trước lúc báo Hồi kiếm. F1 và F4 giữ hình chính, bỏ quầng và giảm từ tám mảnh xuống ba mảnh mỗi cụm.
- [P03b](../planning/reports/P03b-0.1.1.md) căn tay phải và lưỡi kiếm theo hướng đã khóa của Xuyên nhật và Hồi kiếm. Vệt kiếm lấy mẫu ngay khi bắt đầu khựng, tắt khi boss vỡ giáp, chuyển pha hoặc bị hạ. Xuyên nhật xóa dải lấy đà khi lao để tránh nối dải kiếm qua cả sân.
- Trong S, kiểm depth bias của mesh báo và mask sàn trên đấu trường hoàn chỉnh. Một decal cho vết nóng khi cần, tự tắt trong 0,5 giây. Kéo trail theo socket thật, reset sau teleport. Tắt particle trang trí trước khi giảm dấu hiệu nguy hiểm. Ưu tiên GPUParticles3D cho số lượng lớn, mesh instancing cho mảnh có silhouette.
- [A04](../art_source/A04.md) đặt dấu phản Trảm nguyệt tại điểm hai lưỡi kiếm chạm nhau. Tia về ô Dư Ảnh mới nhất trong 18 tick. F1 và F4 thay tia bằng hai nét kẹp tĩnh, kể cả khi đã có ba ấn. Không chớp toàn màn. Các chiêu chưa khớp điểm chạm trên rig vẫn dùng vị trí đỡ hoặc né.

## Storyboard Q · Tận nhật

| Tick | Camera, hình và âm mục tiêu |
|---|---|
| 1–7 | Kéo nhẹ lại, đường kiếm sáng dần, lọc bớt nhạc. Kiểm người và boss vẫn trong khung |
| 8–17 | Vành trên trời và ấn hội tụ thành đường cắt. Không tự đổi hướng input, không cắt sang camera khác |
| 18 | Một điểm va, vòng xung kích, transient trầm, hit stop. Không xếp thêm flash trắng |
| 19–35 | Mảnh đồng tan dọc đường, trả nhạc, giữ tín hiệu đòn tới đọc được |
| 36–52 | Trả FOV và góc, cho buffer lệnh kế. Nếu tắt cinematic, giữ thời lượng gameplay như cũ |

Hiện Q dùng cung camera, FOV, âm đơn và miễn trúng. Hai cung hội tụ trong 17 tick lấy đà, để trống tâm cho dáng boss. Tick 18 hiện vành nhật thực với 12 tia, hai nửa xanh và vàng cùng một nét cắt chéo. Nếu kết liễu, một vành vàng tách làm hai dọc đường cắt. Giữ dáng này khi giảm FX, bỏ quầng và bớt mảnh. Không khóa camera dài khi boss có thể đánh. Nếu người chơi tắt hiệu ứng mà đòn khó đọc hơn, coi là lỗi gameplay.

## Âm thanh

**S04 đang làm.** [Mã tạo âm](../art_source/bake_score.py) dùng thư viện chuẩn Python để tạo ba WAV stereo PCM 22,05 kHz, mỗi tệp dài 470.400 mẫu mỗi kênh. Nhạc 6/8 có 16 ô nhịp, 90 phách đen chấm dôi mỗi phút. [AudioStreamSynchronized](https://docs.godotengine.org/en/stable/classes/class_audiostreamsynchronized.html) chạy hai lớp nhạc. Pha II tăng dần lớp gõ và dây trầm trong một phách. Gió phát qua Ambient. Master nhận Music, Combat, UI và Ambient. F3 bật tắt toàn bộ âm ở sảnh hoặc lúc tạm dừng.

Combat dùng 8 voice, có chuông đơn cho Song trảm, chuông đôi cho Hồi kiếm và tín hiệu riêng theo chiêu. Khi có `warn`, code hạ nhạc và gió 4 dB, trả dần trong 50 ms cuối của khoảng 180 ms. Codex (GPT-6) đã tạo lại và so SHA-256 cả ba tệp ở M01. Còn đo riêng cue, gain, điểm lặp, tắt âm, pause và đấu lại ở T09–T10. Cần kiểm mono, tai nghe, loa laptop và lưu volume. Hình phải đủ thông tin khi tắt âm.
