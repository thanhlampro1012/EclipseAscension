# 06 · VFX, cinematic và âm thanh

Nguyên tắc đọc hình từ ưu tiên cao xuống thấp là đòn sắp chạm, vị trí hai chân, kết quả thao tác, trang trí. Vòng nguy hiểm không dùng chung pool với tia trúng. HUD không lắc theo camera. Mọi tín hiệu cần ít nhất hai kênh gồm dáng, hình học, chữ hoặc âm. Dùng ảnh xám để xem liệu chỉ màu mới giúp phân biệt.

## Hiện trạng và đích

- Prototype có sky shader thủ tục, hai đèn định hướng, đèn điểm ở thân, glow, bụi GPU, vòng mesh, 20 cụm FX tái dùng và dải kiếm theo 7 mẫu vị trí. Chưa có hậu kỳ riêng từng vùng, animation rig hoặc âm nhạc. F1 tắt chuyển động máy Q, rung, vệt, glow, bụi và giảm mảnh. F2 điều khiển rung. F4 hạ render scale 3D xuống 78%, bỏ bóng chính, glow, bụi và giảm FX. Chưa có chứng nhận an toàn nhạy sáng.
- Trong S, hiển thị vùng báo bằng mesh sát nền có depth bias nhỏ và mask sàn. Một decal cho vết nóng khi cần, tự tắt trong 0,5 giây. Kéo trail theo socket thật, reset sau teleport. Tắt particle trang trí trước khi giảm dấu hiệu nguy hiểm. Ưu tiên GPUParticles3D cho số lượng lớn, mesh instancing cho mảnh có silhouette.
- Phản chuẩn cần âm kim loại ngắn, nêm sáng xuất phát từ điểm tiếp xúc và một tia chạy về ô ấn. Không chớp toàn màn. Trên bản giảm FX, thay tia bằng đổi hình dạng ô ấn. Không phủ mờ vũ khí boss khi dấu hiệu kế tiếp xuất hiện.

## Storyboard Q · Tận nhật

| Tick | Camera, hình và âm mục tiêu |
|---|---|
| 1–7 | Kéo nhẹ lại, đường kiếm sáng dần, lọc bớt nhạc. Kiểm người và boss vẫn trong khung |
| 8–17 | Vành trên trời và ấn hội tụ thành đường cắt. Không tự đổi hướng input, không cắt sang camera khác |
| 18 | Một điểm va, vòng xung kích, transient trầm, hit stop. Không xếp thêm flash trắng |
| 19–35 | Mảnh đồng tan dọc đường, trả nhạc, giữ tín hiệu đòn tới đọc được |
| 36–52 | Trả FOV và góc, cho buffer lệnh kế. Nếu tắt cinematic, giữ thời lượng gameplay như cũ |

Hiện Q dùng cung camera, FOV, vòng, mảnh, âm đơn và miễn trúng. Chất lượng đích cần dàn dựng và ghi hình thực. Không khóa camera dài khi boss có thể đánh. Nếu người chơi tắt hiệu ứng mà đòn khó đọc hơn, coi là lỗi gameplay.

## Âm thanh

Prototype tổng hợp 8 tần số thành mono PCM 22,05 kHz trong RAM, 8 voice. F3 tắt âm. Với S, ưu tiên crest âm đặc trưng cho parry, tiếng kim loại mềm cho hụt, chuông đơn cho trảm, chuông đôi cho hồi, tiếng gió thấp báo sóng. Tạo nhạc nguyên bản 6/8 gõ kim loại và dây trầm, thêm lớp đối nhịp ở pha cánh. Chuẩn bị stem chung BPM và độ dài, tránh pop khi chuyển loop. Tách Master, Music, Combat, UI, Ambient. Khi có warn, giảm Music/Ambient khoảng 3–5 dB trong 180 ms, không giảm cue gameplay. Giới hạn đồng thời từng nhóm. Kiểm peak không clip, mono, tai nghe, loa laptop, tắt âm hoàn toàn và volume persist. Người khiếm thính phải thấy đủ thông tin qua hình.
