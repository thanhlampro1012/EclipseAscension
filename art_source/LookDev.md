# Pha 1 · Vật liệu và ánh sáng anime

Ngày 18/12/2026 · Codex (GPT-6) tự kiểm · Godot 4.7.2 Forward+ Vulkan · RTX 4050 Laptop

| Mốc | SHA-256 nguồn game |
|---|---|
| Trước | `8cb05b4349bf04c125b17dfda07448f291c9660567ebe5838ff91607843070f1` |
| Sau | `0d17129ebc7a60aa08f357e7e8f4449a7a643256f89612e1fb37fbe94b862b90` |

[Ảnh giao chiến](LookDev_Scene.png) · [Khuôn mặt 2 m](LookDev_Face.png) · [Vật liệu 5 m](LookDev_Coat.png) · [Số đo 45 cặp](LookDev.csv)

Các bảng xem nhanh đặt bản gốc bên trái, bản mới bên phải. Từ trên xuống là Đài Tàn Nhật, Lò Thiên Thạch và Điện Gương. Đây là vùng cắt nguyên tỉ lệ từ góc Normal 1080p. Tệp `build/EclipseAscension-LookDev-0d17129ebc7a.zip` chứa 12 bảng toàn khung, dữ liệu đo từng frame và các bảng A04. Từng bảng toàn khung xếp ba hàng Normal, F1 và Low. Chữ `play` chỉ camera gameplay 720p. Các ảnh 2 m, 5 m và 12 m dùng camera kiểm tra ở 1080p.

## Những thay đổi nhìn thấy được

- Trước đây tóc, giáp và vải dùng hướng sáng cố định. [Shader mới](../game/art/star_cloth.gdshader) lấy hướng, màu, khoảng cách và bóng từng đèn qua `light()`. Vùng tối ngả chàm. Viền sáng phụ thuộc hướng nhìn và đèn ngược. Dải tóc lọc theo độ rộng pixel, giáp lóe dọc tiếp tuyến và lụa phản sáng rộng. Chi tiết normal và AO có sẵn vẫn được dùng. Không còn phần màu cố định đẩy qua EMISSION.
- [Mặt](../game/art/star_face.gdshader) dùng trục đầu của xương hiển thị, chuyển sáng theo gò má và vùng cằm, giữ chút sắc ấm ở Điện Gương. Đầu tóc thật chắn nắng khi có shadow map. Vùng bóng mái mềm bổ sung là đường cong xấp xỉ dịch theo hướng đèn. Mống mắt dịch nhẹ theo góc nhìn, hai điểm bắt sáng ở độ sâu khác nhau.
- [Viền](../game/art/star_ink.gdshader) dùng inverted hull có màu lấy từ vật liệu. Trên nút gốc Arena trong Inspector, bỏ chọn **Character Outlines** để tắt. Độ rộng khoảng 1,12 đến 0,76 px, giảm từ 7 m về 0 ở 10,5 m. Từ 11 m ngắt cả lượt vẽ. Viền chỉ gắn cho vật liệu trang phục, tóc và trang bị của Warden, Kỵ Sĩ. Rồng và Nữ Hoàng dùng vật liệu riêng, cùng hưởng ánh sáng và hậu kỳ của sân.
- [Sân](../game/art/sanctum.gd) có key cùng phương ngang với Nhật Thực, fill lạnh, lọc bóng mềm, ACES, điều chỉnh độ tương phản và bão hòa riêng. Chọn depth fog từ 9,5 đến 43 m để giữ rõ mặt sàn gần. Lò có hắt cam theo hướng dòng dung nham. Điện Gương có hắt xanh ngọc. F1 và Low tắt SSAO, glow phụ và viền. Low tắt thêm bóng hướng và giữ tỉ lệ render 0,78. Volumetric fog tắt cả ba preset.

## Cách đo

[Script chụp](look_review.gd) dùng profile riêng, seed 2088, tick 22 khi boss báo đòn. Kỵ Sĩ dùng Trảm nguyệt, Rồng dùng Chấn địa và Nữ Hoàng dùng tia gương. Chụp cùng góc gameplay ở cả hai độ phân giải. Chỉ camera kiểm tra đổi sang góc chính diện đầu ở 2 m (FOV 22°) và góc từ sau ở 5 m, 12 m (40°). Ảnh kiểm tra ẩn HUD. Không sửa camera gameplay.

Mỗi góc bỏ 32 frame đầu, đo 96 frame tiếp theo, chụp sau khi đo. Loại cả lượt nếu mất focus và có menu tạm dừng. [Script đối chiếu](look_metrics.py) so biến đổi camera, FOV, tick và thứ tự mẫu rồi tính trung vị và p95 theo hạng gần trên. [Script ghép](look_compare.gd) sao pixel trực tiếp, không chỉnh màu. Thời gian frame là khoảng thực giữa hai tín hiệu `frame_post_draw`. GPU là thời gian viewport do RenderingServer báo. VSync tắt, bước thời gian game cố định 60 Hz, audio Dummy.

Đây là chi phí render một tư thế đứng yên ở mỗi sân. Thông số có thể dao động theo xung GPU, hoạt động nền và hạt bụi. Không dùng để suy ra FPS cả trận, độ trễ trình chiếu, ngân sách dư 10 ms hay kết luận vượt T15.

## Kết quả Trước → Sau

Khớp 45/45 cặp góc nhìn và 4.320/4.320 mẫu mỗi bản về camera, FOV và tick. Các trường chi phí bên dưới đo độc lập. Viền trên Warden và next pass đã được kiểm trong cả bốn góc, cùng trạng thái SSAO, glow và volumetric fog theo preset.

### Gameplay 1080p

| Sân | Preset | Draw p50 | Primitive p50 | Frame p50 (ms) | Frame p95 (ms) | GPU p50 (ms) | GPU p95 (ms) |
|---|---|---:|---:|---:|---:|---:|---:|
| Đài | Normal | 123 → 142 | 256.189 → 414.665 | 2,619 → 3,709 | 4,556 → 4,477 | 2,521 → 3,632 | 4,505 → 4,493 |
| Đài | F1 | 118 → 132 | 241.489 → 275.737 | 2,067 → 2,306 | 2,774 → 3,037 | 1,991 → 2,252 | 2,768 → 2,986 |
| Đài | Low | 75 → 75 | 86.309 → 86.309 | 1,294 → 1,410 | 1,710 → 1,686 | 0,649 → 0,825 | 1,156 → 1,284 |
| Lò | Normal | 350 → 343 | 147.747 → 306.083 | 2,608 → 3,425 | 3,061 → 4,251 | 2,511 → 3,452 | 2,954 → 4,290 |
| Lò | F1 | 345 → 333 | 133.047 → 167.155 | 2,107 → 2,300 | 2,981 → 2,871 | 2,089 → 2,054 | 2,813 → 3,054 |
| Lò | Low | 143 → 143 | 48.667 → 48.667 | 1,399 → 1,393 | 1,844 → 1,814 | 0,629 → 0,687 | 1,000 → 1,297 |
| Điện | Normal | 280 → 305 | 171.927 → 329.427 | 2,502 → 3,351 | 3,074 → 4,126 | 2,377 → 3,062 | 3,034 → 4,135 |
| Điện | F1 | 275 → 295 | 157.227 → 190.499 | 2,056 → 2,244 | 2,563 → 2,791 | 1,817 → 1,970 | 2,399 → 2,804 |
| Điện | Low | 122 → 122 | 62.319 → 62.319 | 1,496 → 1,591 | 1,836 → 1,870 | 0,628 → 0,684 | 1,247 → 1,293 |

### Gameplay 720p

| Sân | Preset | Draw p50 | Primitive p50 | Frame p50 (ms) | Frame p95 (ms) | GPU p50 (ms) | GPU p95 (ms) |
|---|---|---:|---:|---:|---:|---:|---:|
| Đài | Normal | 123 → 142 | 255.265 → 411.893 | 1,454 → 2,414 | 1,884 → 5,903 | 1,211 → 2,101 | 1,806 → 5,859 |
| Đài | F1 | 118 → 132 | 240.565 → 274.351 | 1,486 → 1,899 | 4,233 → 2,372 | 1,385 → 1,239 | 4,185 → 2,075 |
| Đài | Low | 75 → 75 | 85.847 → 85.847 | 0,657 → 1,353 | 1,099 → 1,722 | 0,323 → 0,345 | 0,344 → 0,355 |
| Lò | Normal | 350 → 343 | 146.823 → 303.311 | 2,422 → 2,619 | 4,353 → 4,551 | 1,225 → 1,726 | 1,818 → 3,262 |
| Lò | F1 | 345 → 333 | 132.123 → 165.769 | 1,331 → 2,298 | 1,912 → 2,694 | 0,876 → 1,301 | 1,295 → 2,132 |
| Lò | Low | 143 → 143 | 48.205 → 48.205 | 1,371 → 1,798 | 1,928 → 2,108 | 0,309 → 0,707 | 0,332 → 2,136 |
| Điện | Normal | 280 → 305 | 171.003 → 326.655 | 1,825 → 2,499 | 2,284 → 2,916 | 1,017 → 1,503 | 1,689 → 2,575 |
| Điện | F1 | 275 → 295 | 156.303 → 189.113 | 1,650 → 2,164 | 2,224 → 2,558 | 0,861 → 1,289 | 1,550 → 1,946 |
| Điện | Low | 122 → 122 | 61.857 → 61.857 | 1,337 → 1,635 | 2,292 → 2,187 | 0,315 → 0,359 | 0,341 → 0,369 |

Ở 1080p Normal, GPU trung vị tăng 0,685–1,111 ms và frame trung vị tăng 0,817–1,090 ms. Lượt vẽ bù cho viền và thay đổi chiếu bóng làm tăng lượng hình học cần xử lý. Đài tăng 158.476 primitive ở góc gameplay. Ở góc 12 m khi viền đã tắt, chênh lệch còn 27.200. Hai góc có bố cục khác nhau nên chưa tách được chi phí của từng hiệu ứng. Low giữ số draw và primitive cho cả ba sân ở góc gameplay. Mẫu 720p Normal của Đài có GPU p95 5,859 ms, cao hơn mẫu 1080p. Cần đo nhiều lượt và theo trận liên tục trước khi ước lượng hiệu năng chơi dài.

## Kiểm tra hồi quy

- `python -B tools/check.py` qua 846/846, 67 ca Kỵ Sĩ, 26 ca chuyển động Warden, 24 ca võ kỹ, 45 ca impact và bench smoke. So tệp với nguồn gốc cho thấy thư mục core, input và orbit.gd giữ nguyên.
- [A04](outline_review.gd) đạt 144/144 mẫu ở cả hai bản, mỗi mẫu có pixel viền nhìn thấy. Tỉ lệ mất cao nhất trước là 16/5.097 (0,314%, Normal, tick 17, hướng 7), sau là 22/4.777 (0,461%, Normal, tick 34, hướng 2). Hai cực đại thuộc hai mẫu khác nhau. F1 hướng 3 ở tick 27 giữ đủ 3.802/3.802 pixel. Phép đo dùng ngưỡng màu cố định, cần người chơi kiểm tra độ dễ đọc khi giao chiến.
- Khi cân màu, bản đầu mất chi tiết ở tóc và vai. Bản cuối giữ thêm sắc độ bằng đường cong nén highlight, giảm phản xạ trên vùng sáng và giữ màu da ấm hơn trong Điện Gương. Bóng mái vẫn xấp xỉ hình học từng lọn. Chưa có đánh giá bên ngoài về mức độ chân thực hay độ nhấp nháy khi di chuyển.
- Cửa sổ 1080p ban đầu bị thu còn 1.055 px chiều cao. Dùng toàn màn hình để đạt đúng 1.920 × 1.080. Loại lần chạy bị tạm dừng ở Lò. Khi chạy lại bản gốc 720p, công cụ tự bỏ một lượt mất focus trước khi lấy mẫu mới. Chỉ dùng các thư mục `before720`, `before1080`, `after720`, `after1080`, `base-mask`, `after-mask` trong `build/look-8cb05b4349bf/`.

## Tái lập

Chạy [look_review.gd](look_review.gd) trên từng bản với Godot 4.7.2 console, `--fixed-fps 60 --disable-vsync --audio-driver Dummy` và `--resolution 1280x720` hoặc `--fullscreen --resolution 1920x1080`. Sau `--` truyền thư mục mới tương ứng. Thêm `verify` cho bản sau. Với [outline_review.gd](outline_review.gd) dùng 720p và tên thư mục mask tương ứng. [look_compare.gd](look_compare.gd) nhận thư mục đầu ra mới, thư mục cha và `after`. `python -B art_source/look_metrics.py <thư-mục-cha> after-mask <tệp-csv-mới>` tính lại số đo.

Context7 báo hết hạn mức. Đã đối chiếu [các biến đầu vào của light()](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/spatial_shader.html), [depth fog của Environment](https://docs.godotengine.org/en/stable/classes/class_environment.html) và [lọc bóng cùng thời gian GPU của viewport](https://docs.godotengine.org/en/stable/classes/class_renderingserver.html) với tài liệu Godot và kiểm trực tiếp bằng engine cục bộ.
