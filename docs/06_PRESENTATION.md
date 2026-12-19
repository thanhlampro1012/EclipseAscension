# 06 · VFX, cinematic và âm thanh

Nguyên tắc đọc hình từ ưu tiên cao xuống thấp là đòn sắp chạm, vị trí hai chân, kết quả thao tác, trang trí. Vòng nguy hiểm không dùng chung pool với tia trúng. HUD không lắc theo camera. Mọi tín hiệu cần ít nhất hai kênh gồm dáng, hình học, chữ hoặc âm. Dùng ảnh xám để xem liệu chỉ màu mới giúp phân biệt.

## Hiện trạng và đích

- [MVP sau M05](../art_source/MVP_ART.md) nội suy bảy mẫu lưỡi kiếm trong không gian thế giới. Sống sáng và hai nét mảnh thu dần về đuôi. Phản thành công có vòng khắc vạch quanh dấu thoi. F1 và F4 tắt vệt kiếm cùng vòng phụ, giữ dấu thoi và tín hiệu báo chiêu. F4 còn ẩn tám đảo cây ngoài sân.

- Trận 01 có sky shader thủ tục, hai đèn định hướng, đèn điểm ở thân, glow, bụi GPU, vòng mesh, 20 cụm FX tái dùng và dải kiếm theo 7 mẫu vị trí. [S03](../art_source/S03.md) đã có rig và clip đánh. Chưa có hậu kỳ riêng từng vùng. F1 tắt chuyển động máy Q, rung, vệt, glow, bụi và giảm mảnh. F2 điều khiển rung. F4 hạ render scale 3D xuống 78%, bỏ bóng chính, glow, bụi và giảm FX. Chưa có chứng nhận an toàn nhạy sáng.
- [P03a](../planning/reports/P03a-0.1.1.md) vẽ một đường viền capsule hoặc đĩa trên mesh sát nền, cắt tại mép sân. Viền theo vị trí chân và bán kính người chơi. Thanh trên HUD đếm nhịp. Chữ báo ngoài tầm theo vị trí hiện tại và phân biệt sóng sát đất với đòn có thể trúng trên không. Cả F1 và F4 đều giữ các dấu hiệu này.
- [A01d](../planning/reports/A01d-0.1.1.md) đặt pha, máu và thế của kỵ sĩ ở góc trên trái để chừa khoảng trống cho mũ khi dùng Q. Tên chiêu ở hàng dưới, bên cạnh gợi ý phòng thủ và thanh đếm nhịp. Riêng Vỡ vành nhật có dấu thoi dưới mốc nửa thanh để căn nhảy. Khi chuyển pha hoặc vỡ giáp, cùng hàng đó hiện trạng thái. F5 hiện số liệu ở góc trên phải.
- [A01c](../planning/reports/A01c-0.1.1.md) dùng cung xanh cho chém, dấu thoi vàng khi đoạt ấn và tia đỏ khi mất máu. Dấu Dư Ảnh hiện trước giáp boss. Nét chéo chỉ đòn trảm, ba nét dọc chỉ Thiên thạch và nét giao nhau chỉ phá thế. Vệt lấy đà của người chơi tắt khi chạm. Đòn lao có vệt dọc theo đoạn đã khóa. Cung Song trảm tắt trước lúc báo Hồi kiếm. F1 và F4 giữ hình chính, bỏ quầng và giảm từ tám mảnh xuống ba mảnh mỗi cụm.
- [P03b](../planning/reports/P03b-0.1.1.md) căn tay phải và lưỡi kiếm theo hướng đã khóa của Xuyên nhật và Hồi kiếm. Vệt kiếm lấy mẫu ngay khi bắt đầu khựng, tắt khi boss vỡ giáp, chuyển pha hoặc bị hạ. Xuyên nhật xóa dải lấy đà khi lao để tránh nối dải kiếm qua cả sân.
- Trong S, kiểm depth bias của mesh báo và mask sàn trên đấu trường hoàn chỉnh. Một decal cho vết nóng khi cần, tự tắt trong 0,5 giây. Kéo trail theo socket thật, reset sau teleport. Tắt particle trang trí trước khi giảm dấu hiệu nguy hiểm. Ưu tiên GPUParticles3D cho số lượng lớn, mesh instancing cho mảnh có silhouette.
- Từ [A04](../art_source/A04.md) đến [M06.4](../art_source/M06_4.md), dấu phản Kiếm Đơn bám giao điểm hai lưỡi ở bốn chiêu đường thẳng của Kỵ Sĩ. Ấn về tay phải trong 6 tick rồi bay tới ô mới nhất trong 15 tick. F1 và F4 thay đường bay bằng hai nét kẹp tĩnh, kể cả khi đã có ba ấn. Các chiêu chưa khớp điểm chạm trên rig dùng vị trí đỡ hoặc né. J phản kích giữ ấn, E trả ấn. Chỉ hiện phím khi động tác cho phép, dùng đúng phím đã gán.
- Đỡ thường có hai cung xanh lạnh, mất một phần HP và không nhận ấn. Vỡ thế có mảnh đồng rơi. Tia và mảnh vỡ trôi chậm trong hit stop, kết thúc đúng thời điểm cũ. Tên đấu trường chỉ xuất hiện ngắn khi vào trận thường từ sảnh. Enter hoặc bắt đầu di chuyển, chiến đấu sẽ ẩn tên ngay. Đấu lại vào thẳng trận.

## Storyboard Q · Tận nhật

Trên cấu hình mặc định, một lớp bụi xoáy theo tuổi động tác về hai cung sáng. Chừa khoảng trống cho ngực boss và đường báo dưới chân. Lớp này biến mất cùng vành lấy đà khi bị ngắt hoặc chạm tick 18. Khi vỡ giáp, hai tia ngắn chạy trên mảnh kim loại. Trụ gương vỡ và ấn trả lại không phát tia điện. Lúc đổi pha, tối đa 12 mảnh đá nổi lên, chậm lại rồi rơi trước đòn mới. F1 và Low bỏ ba lớp phụ, giữ hình chính và mốc va chạm. Xem [ảnh và số đo M06.5](../art_source/M06_5_Eclipse.md).

| Tick | Camera, hình và âm mục tiêu |
|---|---|
| 1–7 | Kéo nhẹ lại, đường kiếm sáng dần, lọc bớt nhạc. Kiểm người và boss vẫn trong khung |
| 8–17 | Vành trên trời và ấn hội tụ thành đường cắt. Không tự đổi hướng input, không cắt sang camera khác |
| 18 | Một điểm va, vòng xung kích, transient trầm, hit stop. Không xếp thêm flash trắng |
| 19–35 | Mảnh đồng tan dọc đường, trả nhạc, giữ tín hiệu đòn tới đọc được |
| 36–52 | Trả FOV và góc, cho buffer lệnh kế. Nếu tắt cinematic, giữ thời lượng gameplay như cũ |

Q dùng cung camera, FOV và miễn trúng. Hai cung hội tụ trong 17 tick lấy đà, để trống tâm cho dáng boss. Tick 18 hiện vành nhật thực với 12 tia, hai nửa xanh và vàng cùng một nét cắt chéo. Nếu kết liễu, một vành vàng tách làm hai dọc đường cắt. Giữ dáng này khi giảm FX, bỏ quầng và bớt mảnh. Nhạc và gió hạ dần 4 dB tới tick 7, giữ qua lúc va chạm rồi trở về mức cũ ở tuổi động tác 35 nếu trận còn tiếp diễn. Dùng một âm va trầm có đuôi kim loại cho Q hoặc kết liễu. Không khóa camera dài khi boss có thể đánh. Nếu người chơi tắt hiệu ứng mà đòn khó đọc hơn, coi là lỗi gameplay.

## Từ chiến thắng đến sảnh

Trong 0,85 giây sau đòn kết liễu, thời gian trận đấu dừng ở tick thắng. HUD chiến đấu ẩn để thấy Warden hạ kiếm và boss gục xuống. Vành nhật thực mở theo nhịp hạ nhạc và gió. Khi hiện kết quả, mỗi trận thắng chính thức có ba nốt chuông riêng. F3 tắt cả ba nốt.

Màn kết quả giữ nhân vật ở giữa, thống kê và phần thưởng ở dưới. Lần đầu thắng mở trang bị và có thể mở đấu trường tiếp theo. Về sảnh giữ nguyên lựa chọn trận. Sân đã thắng hiện mặt trời hé sáng. Vào trận lại khôi phục ánh sáng chiến đấu. Sảnh đọc kỷ lục của hồ sơ để chỉ đường đi tiếp sau khi mở lại game. Xem [ảnh và phép tự kiểm M06.5](../art_source/M06_5_Victory.md).

## Bài học và HUD

[M06.7](../art_source/M06_7.md) dùng bài tập Trảm nguyệt sẵn có. H hoặc RB tại sảnh Kỵ Sĩ mở phần hướng dẫn. Ô cuối trên thanh báo đánh dấu 9 tick phản ở Tiêu chuẩn hoặc 13 tick ở Trợ lực. Khi đã có ấn, hướng dẫn dựa vào trạng thái thật của nhân vật và nút đã gán. Chỉ đánh dấu hoàn thành khi có sự kiện `echo`. Đấu lại bắt đầu lại bài học. Bỏ qua hoặc rời bài không thay đổi tiến trình.

Các ô Dư Ảnh hiện loại ấn bằng chữ, đánh dấu ô sắp trả và ô sắp mất ngay cả khi cả hai trùng nhau. Tên chiêu và lượng HP mất hiện cạnh thanh máu trong 90 tick. Dung nham được ghi riêng với Hỏa tức. V hoặc LB từ kết quả thua chọn sẵn bài tập của chiêu kết thúc, gồm Hỏa tức nếu chết vì dung nham.

Trong Cài đặt, F6 hoặc LB mở Tùy chọn. Có thể đổi Trợ lực ở sảnh. Giảm hiệu ứng tạm tắt rung và giữ tùy chọn rung trước đó. Bảng nút vẫn nhận LB và RB để gán khi đang chờ nút mới.

## Âm thanh

**S04 · [Bản tự kiểm M06.6](../art_source/M06_6.md)**. [Mã tạo âm](../art_source/bake_score.py) dùng thư viện chuẩn Python tạo năm WAV stereo PCM 22,05 kHz, mỗi tệp dài 470.400 mẫu mỗi kênh. Đài Tàn Nhật giữ chủ đề Sunfall. Lò Thiên Thạch có trống và kèn trầm. Điện Gương dùng chuông và dây gảy đối đáp. Cả ba cùng nhịp 6/8, 16 ô nhịp, 90 phách đen chấm dôi mỗi phút. [AudioStreamSynchronized](https://docs.godotengine.org/en/stable/classes/class_audiostreamsynchronized.html) giữ lớp nền và lớp pha II cùng nhịp. Lớp gõ và dây trầm tăng trong 40 tick. Gió chạy riêng trên Ambient.

Combat dùng 8 voice. Lướt, vung kiếm, thép chạm giáp, phản trúng, vỡ thế, vỡ gương và mở đường nguội có âm riêng. Song trảm dùng chuông đơn, Hồi kiếm dùng chuông đôi. Khi có `warn`, nhạc và gió giảm 4 dB trong 180 ms, hồi dần ở 50 ms cuối. Q dùng chung mức hạ này để tránh cộng dồn. Khi chuyển pha, nhạc hạ thêm tối đa 13 dB và gió 6 dB. Khoảng lắng của Kỵ Sĩ, Rồng Lửa và Nữ Hoàng Băng lần lượt dài 0,40, 0,52 và 0,64 giây.

Từ sảnh hoặc pause, mở Điều khiển bằng C hoặc X, sang [Âm thanh](../art_source/M06_6_Mix.png) bằng Tab hoặc RB. Music, Combat, Ambient và UI chỉnh riêng từ 0 đến 100% theo bước 10%. Các mức này lưu cạnh hồ sơ ở `.mix.cfg` để giữ nguyên dữ liệu tiến trình. Nếu tệp hỏng, game thử bản `.bak`, sau đó dùng 100% khi cả hai bản đều lỗi. F3 ở sảnh hoặc pause tắt toàn bộ âm và giữ nguyên các mức đã chọn. Pause thường giữ vị trí nhạc. Sau F3, nhạc bắt đầu lại khi vào trận. Cần kiểm nghe trên loa laptop, tai nghe và thiết bị mono. Hình phải đủ thông tin khi tắt âm.
