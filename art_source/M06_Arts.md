# Võ kỹ của Warden · 18/12/2026

Bản Windows x64 `8cb05b4349bf`. Codex (GPT-6) tự kiểm. [Ảnh sáu cảnh](M06_Arts.png) · [Lý do và cách hoàn tác](../docs/adr/008_WEAPON_ARTS.md) · [Hướng dẫn](../README.md)

## Thử ngay

Nhấn T để luyện tập. Phản đúng nhịp hoặc đánh trúng để lấy năng lượng. Giữ F trên đất đến khi tên chiêu hiện ra. Tiếp tục giữ và bấm J hoặc K. Với tay cầm, giữ LB rồi bấm X hoặc Y. B ở sảnh đổi vũ khí. Hai ô kỹ năng chủ động Z và X vẫn dùng riêng.

| Vũ khí | Chiêu | Nút | Năng lượng | Tick chạm / tổng | Sát thương / phá thế | Cách dùng |
|---|---|---|---:|---:|---:|---|
| Kiếm Đơn | Lưu Tinh | F rồi J | 20 | 9 / 28 | 15 / 14 | Đâm áp sát, tiến tối đa 2,35 m |
| Kiếm Đơn | Triều Nguyệt | F rồi K | 45 | 17 / 42 | 27 / 47 | Bổ vòng cung để phá thế |
| Song Nhận | Ảnh Bộ | F rồi J | 20 | 8 / 25 | 13 / 18 | A hoặc D chọn bên lách, mặc định sang phải |
| Song Nhận | Song Thực | F rồi K | 45 | 12 / 36 | 32 / 28 | Chém chéo bằng cả hai lưỡi, tính một lần trúng |
| Cả hai | Tận nhật | Q | 100 | 18 / 52 | 64 / 64 | Chiêu có sẵn, thêm góc máy và dải sáng |

Thông số cơ bản ở 60 Hz trước thưởng Vỡ giáp và nội tại. Chiêu mới không có khung bất tử. Mất năng lượng khi xuất chiêu, kể cả hụt. J ưu tiên phản kích miễn phí khi có cơ hội. Đèn trên thanh năng lượng đánh dấu 20 và 45. F2 tắt rung và lia máy. F1 giảm cả hiệu ứng phụ. Góc tự do giữ quyền điều khiển.

## Hình ảnh, nhịp và âm thanh

- Hai lớp núi sau biển mây tạo chiều sâu cho nền. Phân tách sắc độ tóc, độ bóng giáp và nếp lụa. Vạt áo và tóc trễ nhịp so với chuyển động thân trên.
- Máy quay tiến và nghiêng theo thời gian ra chiêu, kéo ra khi thu đòn. Đã đổi hướng lia sau khi thấy Warden che Nữ Hoàng trong bản thử Ảnh Bộ. Khi boss lấy đà, bốn võ kỹ bỏ pha kéo máy và các dải sáng phụ. Tận nhật có góc máy riêng.
- Dải sáng 3D ôm quanh Warden, màu và số dải đổi theo vũ khí. Bốn chiêu có nhịp ba nốt riêng trước va chạm. Khi có sự kiện trúng, Kỵ Sĩ xoay vai, Rồng Lửa nhấc đầu và Nữ Hoàng ngả thân. Không thêm chuyển động gốc vào simulation.

### Tham khảo thiết kế

[Black Myth: Wukong](https://www.playstation.com/en-us/games/black-myth-wukong/) gợi cách phối hợp kỹ thuật vũ khí và phép. [Genshin Impact](https://blog.playstation.com/2020/11/10/new-characters-and-events-arrive-in-genshin-impacts-first-version-update-out-today/) cho ví dụ về tuyệt kỹ đổi theo thế chiến đấu. [Granblue Fantasy Versus](https://granbluefantasyvs.com/system/versusmode.php) gợi cách dùng phím dễ nhớ và thanh năng lượng. [Phỏng vấn đội Guilty Gear Strive](https://www.unrealengine.com/developer-interviews/how-guilty-gear--strive--hits-an-ultra-combo-with-groundbreaking-visuals-and-gameplay?lang=en-US) gợi cách đặt tư thế chủ đạo và dàn cảnh cho nhân vật 3D. Toàn bộ phần thêm dùng mã, hình, âm và nhân vật của dự án.

## Tự kiểm và giới hạn

- Godot 4.7.2 trên RTX 4050 Laptop. `python -B tools/check.py` qua ở workspace và bản sao sạch. Suite 846/846, Kỵ Sĩ 67, chuyển động Warden 26, võ kỹ 24, impact 45, P01 smoke qua ở cả hai. Có kiểm tra hụt, thiếu năng lượng, gián đoạn, chuyển pha, hit stop, ưu tiên phản kích và camera.
- `art_source/arts_review.gd` chạy sáu cảnh luyện tập × 120 tick. Save riêng, 100 năng lượng ban đầu, kéo dài bước tiếp cận đầu tới 94 tick, ra chiêu ở tick 39. Clip 1280×720 gồm 721 frame MJPEG ở 60 fps, có PCM stereo 48 kHz. Đây là Movie Maker với bước cố định. Không suy ra FPS thực tế hoặc độ trễ điều khiển từ clip.
- Tiêu chuẩn, Thấp và Giảm FX khớp 720/720 dòng ở mười trường đầu của trace. Mỗi cảnh có một lần trúng. FOV nhỏ nhất 51,18° khi bật chuyển động. Ở Giảm FX, góc lia phụ bằng 0 cả 720 tick. Ảnh ghép cắt từ sáu frame tại contact + 4, giữ nguyên tỉ lệ và màu. Còn cần đánh giá chuyển động toàn tốc độ và độ dễ đọc khi boss tấn công.
- Rà tại rìa bằng `art_source/arts_edge.gd` qua 288/288 tổ hợp. Thử cả ba boss × hai vũ khí × hai nút × hai hướng × 12 góc, gắn hai ô chủ động và hai ô nội tại. Kiểm giới hạn sàn và khoảng cách hai nhân vật ở cuối mỗi tick, mức tiêu năng lượng, trang bị và việc bỏ lia máy trong lúc báo đòn.
- So với bản `2e38b6a5b2ca`, chuỗi cũ giữ nguyên 15.457/15.457 dòng từ lúc vào trận. 45 frame ở sảnh khác seed. Bốn lượt theo thứ tự thua Kỵ Sĩ, đấu lại thắng, thắng Rồng rồi thắng Nữ Hoàng. Lượt chạy nhanh ban đầu báo hai ObjectDB khi thoát. Hai lượt theo đồng hồ mặc định, gồm bản cuối với log chi tiết, đều không lặp cảnh báo.
- ZIP được giải nén sang đường dẫn có dấu. Bài `match low` của Kỵ Sĩ ở 1280×720 qua, `BENCH_END ok=true pass=3 scene=edge tick=220 resumes=1`. Có một lần tiếp tục, một phần thời gian chạy cùng trace headless. Không dùng lượt này chốt hiệu năng. Log có cảnh báo Vulkan loader và chuyển RGB8 sang RGBA8 như bản trước. Bốn võ kỹ trên cả ba boss được kiểm riêng ở bản nguồn.
- Nhịp chơi, cân bằng 20/45/100, tay cầm thật, máy L/M, Windows sạch và phiếu T15 vẫn chờ xác minh. Chưa kết luận vượt video, ảnh tham chiếu hay các game thương mại.

### Tệp cục bộ

- Dữ liệu gốc ở `%LOCALAPPDATA%/EclipseAscension/review/M06-arts-2e38b6a5b2ca/`. Tên thư mục theo bản xuất phát. Xem `cinematic`, `low`, `reduced` và `reg-release`.
- Hash nguồn game `8cb05b4349bf04c125b17dfda07448f291c9660567ebe5838ff91607843070f1`.
- `build/EclipseAscension-arts-8cb05b4349bf.avi` có SHA-256 `734544d852ee6230043d1b9a93002105d2163f870374a92109ed54093f314193`.
- `build/EclipseAscension-win64-8cb05b4349bf.zip` có SHA-256 `d8a19188285904fc2aa40330bb21c939dfcb27dd98f989975f1e8e7a7688b036`. CRC và nội dung 5/5 tệp khớp bản export.
