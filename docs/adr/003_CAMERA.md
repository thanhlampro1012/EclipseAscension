# ADR 003 · Camera khóa khi lướt qua tâm

**15/12/2026 · Đã thử trên prototype P02.** Lâm chưa duyệt trải nghiệm. Giữ camera third-person, điều khiển tự do 360° và simulation 60 Hz theo ADR 000 và 002.

## Vấn đề

Khi lướt thẳng qua boss, hướng ngắm có thể đổi gần 180° trong một tick. Camera cũ đổi yaw tới 30,152°/tick. Khi nhảy sát mép, đường ngắm tới ngực đã thoáng nhưng đá vẫn che đường tới chân.

## Quyết định và tác động

- Trong lúc dash và cách tâm boss dưới 0,65 m trên mặt sân, giữ yaw và đặt tốc độ quay về 0. Ra khỏi vùng này, giới hạn tốc độ ở 480°/s và gia tốc ở 7.200°/s². Ở góc gần 180° trong sai số 0,001 rad, giữ chiều đang quay, mặc định chiều dương khi đứng yên. Đặt lại tốc độ khi đặt lại camera hoặc bỏ khóa.
- Ẩn đá nếu tâm đá cách một trong hai đoạn từ camera tới ngực hoặc chân không quá 1,5 m. Cách này có thể làm đá biến mất sớm hơn. Vẫn cần kiểm toàn bộ hình người và vật cản khi làm bản S.
- Yaw tối đa đo được giảm còn 8°/tick. Khi khóa ngược, điểm đo trên boss ra ngoài vùng theo dõi lâu hơn, từ 5 lên 13 tick trong suite. Tập mở rộng có tối đa 14 tick. Hướng di chuyển tương đối với camera đổi theo nhịp quay mới. Chưa đo cảm giác bằng người chơi thật. Xem [tự kiểm P02](../../planning/reports/P02-0.1.1.md).

## Hoàn tác

Dùng bản ZIP 0.1.1 đã đối chiếu MANIFEST.sha256. Khôi phục riêng phần bám yaw của `game/art/orbit.gd` về `lerp_angle` và phần xét đá trong `Arena.refresh` về đường ngắm tới ngực. Giữ các sửa đổi input của Q01 trong cùng file. Chạy lại suite và so ba cảnh dash, nhảy sát mép, khóa ngược với clip P02. Ghi rõ các ngưỡng bị trượt khi quay lại hành vi cũ.
