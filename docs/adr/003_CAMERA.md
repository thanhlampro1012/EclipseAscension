# ADR 003 · Camera khóa khi lướt qua tâm và nhảy gần

**15/12/2026 · Đã thử trên prototype P02.** Lâm chưa duyệt trải nghiệm. Giữ camera third-person, điều khiển tự do 360° và simulation 60 Hz theo ADR 000 và 002.

## Vấn đề

Khi lướt thẳng qua boss, hướng ngắm có thể đổi gần 180° trong một tick. Camera cũ đổi yaw tới 30,152°/tick. Khi nhảy sát mép, đường ngắm tới ngực đã thoáng nhưng đá vẫn che đường tới chân.

## Quyết định và tác động

- Trong lúc dash và cách tâm boss dưới 0,65 m trên mặt sân, giữ yaw và đặt tốc độ quay về 0. Ra khỏi vùng này, giới hạn tốc độ ở 480°/s và gia tốc ở 7.200°/s². Ở góc gần 180° trong sai số 0,001 rad, giữ chiều đang quay, mặc định chiều dương khi đứng yên. Đặt lại tốc độ khi đặt lại camera hoặc bỏ khóa.
- Ẩn đá nếu tâm đá cách một trong hai đoạn từ camera tới ngực hoặc chân không quá 1,5 m. Cách này có thể làm đá biến mất sớm hơn. Vẫn cần kiểm toàn bộ hình người và vật cản khi làm bản S.
- Yaw tối đa đo được giảm còn 8°/tick. Khi khóa ngược, điểm đo trên boss ra ngoài vùng theo dõi lâu hơn, từ 5 lên 13 tick trong suite. Tập mở rộng có tối đa 14 tick. Hướng di chuyển tương đối với camera đổi theo nhịp quay mới. Chưa đo cảm giác bằng người chơi thật. Xem [tự kiểm P02](../../planning/reports/P02-0.1.1.md).

## Nhảy gần khi đang khóa · 15/12/2026

Trong cảnh Xuyên nhật của [P02](../../planning/reports/P02-0.1.1.md), hai điểm đo đều nằm trong khung nhưng người chơi che gần hết mũ boss khi nhảy. Ở cự ly 1,60 m, trung bình chỉ thấy 30% diện tích mũ trong các mẫu đã đo.

Khi khóa, dịch thêm tối đa 1,95 m sang bên phải camera. Mức dịch tăng dần theo độ cao đến 1,50 m, giảm dần theo khoảng cách trên mặt sàn từ 2,40 đến 5 m. Giới hạn tốc độ dịch là 7,5 m/s. Khi bỏ khóa, đưa máy dần về vai cũ. Lúc đặt lại cảnh, áp dụng trực tiếp vị trí mới. Giữ cách tính yaw điều khiển, điểm ngắm và FOV. Góc nhìn thực tế lệch thêm so với hướng tiến, cần người chơi đánh giá khi di chuyển ngang và tiếp đất.

Với F1, khoảng cách trên sàn quyết định mức dịch cả khi đứng và khi nhảy. Cách này giúp thấy boss mà không đảo máy qua lại theo độ cao. F2 chỉ điều khiển rung. F4 riêng lẻ vẫn dùng chuyển động như chế độ thường.

## Nhảy chém ở 1,60 m · 15/12/2026

Trên `a6ec626`, khi nối hai nhát chém trên không, khoảng cách ngang nhỏ nhất giữa chân và ngực boss trong `jump_framing` là 54,66 px ở 720p. Mẫu xấu nhất của [phép đo thân và vai](../../planning/reports/P02-0.1.1.md) chỉ còn 66,4% diện tích nhìn thấy. Đo riêng mũ khi nhảy tại chỗ chưa bao quát được tư thế này.

Tăng mức dịch vai tối đa từ 1,95 lên 2,95 m. Khi vượt 1,95 m, máy tiến thêm bằng phần vượt, tối đa 1 m, để giữ kích thước nhân vật. Từng trục dịch tối đa 7,5 m/s. Khi đi chéo, tổng tốc độ phần bù có thể đạt 10,61 m/s. Giữ cùng mức tối đa trong 2,40 m để tránh dịch thêm 1 m với F1 khi Xuyên nhật khép khoảng cách từ 2,39 m. Từ 2,40 đến 5 m, giảm dần về 0 như trước. F1 tiếp tục bỏ qua độ cao khi tính độ lệch vai.

Khoảng cách trong test tăng lên 69,83 px. Góc nhìn chéo hơn hướng di chuyển khi áp sát. Cần Lâm thử đi ngang, nối nhảy chém, tiếp đất và bỏ khóa ở T06. Để hoàn tác riêng thay đổi này, khôi phục phần dịch vai của `game/art/orbit.gd` từ `a6ec626`. Chạy lại `jump_framing`, `camera_motion` và hai phép đo hình ở 1,60 m. Ghi nhận test nhảy chém trượt nếu quay về góc cũ.

## Hoàn tác

Để hoàn tác riêng góc vai, khôi phục `game/art/orbit.gd` từ ứng viên Q01 `c9b7995ba8f2`. Chạy lại `jump_framing`, `camera_motion` và đối chiếu các khung hình P02 cùng cự ly. Ghi lại sai lệch nhìn thấy ở cự ly gần.

Dùng bản ZIP 0.1.1 đã đối chiếu MANIFEST.sha256. Khôi phục riêng phần bám yaw của `game/art/orbit.gd` về `lerp_angle` và phần xét đá trong `Arena.refresh` về đường ngắm tới ngực. Giữ các sửa đổi input của Q01 trong cùng file. Chạy lại suite và so ba cảnh dash, nhảy sát mép, khóa ngược với clip P02. Ghi rõ các ngưỡng bị trượt khi quay lại hành vi cũ.
