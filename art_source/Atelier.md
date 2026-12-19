# Pha 2 · Bốn model Tinh Vũ

Codex (GPT-6) tự kiểm ngày 18/12/2026 trên Blender 4.3.2 và Godot 4.7.2 Forward+ Vulkan, RTX 4050 Laptop. Đây là kết quả kỹ thuật và nhận xét hình ảnh của người dựng. T15 và duyệt M vẫn chờ người chơi và Lâm.

| Bản | SHA-256 theo `tools/playtest.py` |
|---|---|
| [Pha 1](LookDev.md) | `0d17129ebc7a60aa08f357e7e8f4449a7a643256f89612e1fb37fbe94b862b90` |
| Pha 2 | `55143bd737567c53e494f11cfdcd8bc055f7582f02a22e3aab60c0d617facfd7` |

## Xem model

![Hai góc của từng nhân vật trong Godot, từ trên xuống là Warden, Kỵ Sĩ, Rồng Lửa và Nữ Hoàng](Atelier/Overview.png)

Mỗi bảng có tám cột, bắt đầu từ chính diện và xoay 45° mỗi lần. Ba cặp hàng từ trên xuống tương ứng 2, 5 và 12 m. Trong mỗi cặp, hàng trên có màu, hàng dưới là ảnh xám. Tắt glow và vệt kiếm. Giữ phát sáng cục bộ ở rãnh kiếm, lò lửa và tinh thể.

| Nhân vật | Turntable pha II | Ảnh cận 1920 × 1080 |
|---|---|---|
| Warden | [8 hướng](Atelier/Warden.png) | [Mặt](Atelier/Warden_face.png) · [Kiếm Đơn](Atelier/Warden_grip.png) · [Song Nhận trái](Atelier/Warden_twin_L.png) · [phải](Atelier/Warden_twin_R.png) |
| Kỵ Sĩ | [8 hướng](Atelier/Knight.png) | [Mũ](Atelier/Knight_face.png) · [Tay kiếm](Atelier/Knight_grip.png) |
| Rồng Lửa | [8 hướng](Atelier/Drake.png) | [Đầu](Atelier/Drake_face.png) · [Màng cánh](Atelier/Drake_wing.png) |
| Nữ Hoàng Băng | [8 hướng](Atelier/Empress.png) | [Mặt](Atelier/Empress_face.png) · [Tay dẫn tia](Atelier/Empress_hand.png) |

[Trình chụp](atelier_review.gd) dùng SubViewport riêng. Ở 2 m, camera perspective ngắm đầu. Các góc chéo sau nhìn xuống để thấy chân sừng và lông mũ. Riêng Rồng, gốc sừng vẫn che một phần đầu ở 135° và 225°. Ở 5 m, camera orthographic giữ toàn thân và đầu cánh trong khung. Ở 12 m, camera perspective dùng chung FOV 40°. Không so kích thước pixel giữa ba cự ly để suy ra tỉ lệ. [CSV](Atelier/views.csv) ghi khoảng cách, độ bão hòa và chiều cao khung orthographic. Cột FOV chỉ dùng cho perspective.

Trong `build/phase2/phaseI` và `phaseII` có 8 bảng 5120 × 2160, 384 ảnh gốc và 20 ảnh cận. Đã kiểm kích thước và khoảng cách, 48 ảnh khác nhau mỗi bảng. Trong hàng xám, chênh lệch lớn nhất giữa ba kênh RGB bằng 0. Warden dùng cùng tư thế ở cả hai pha.

## Hình học, rig và chi phí

| Nhân vật | LOD0 thân, gồm phụ kiện | Lưỡi và chuôi mỗi vũ khí | Xương | Vật liệu riêng | Δ texture + buffer | VRAM lúc chụp mặt |
|---|---:|---:|---:|---:|---:|---:|
| Warden | 30.190 | 1.704 Kiếm Đơn hoặc 1.704 mỗi nhận | 35 | 4 | 24,85 MiB | 282,02 MiB |
| Kỵ Sĩ | 31.248 + 11.392 cánh | 1.708 | 27 | 2 | 25,51 MiB | 282,68 MiB |
| Rồng Lửa | 48.532 | — | 35 | 2 | 25,53 MiB | 282,70 MiB |
| Nữ Hoàng Băng | 36.510 | — | 69 | 4 | 24,23 MiB | 281,40 MiB |

Đếm tam giác bằng index GLB. Thân Warden có 29.224 tam giác cộng 966 cho bàn tay trái. Khi dùng Song Nhận, mesh `twin_left` gộp tay trái và kiếm thành 2.670, thay cho `free_hand`. Tính cả hai bản bàn tay lưu trong GLB thì thân là 31.156. Đếm vật liệu dùng chung một lần trên mỗi GLB. [Register](../planning/ASSET_REGISTER.csv) ghi từng mesh và hash.

Số đo lấy từ RenderingServer trên cảnh kiểm tra tĩnh. Δ là tổng chênh lệch texture và buffer sau khi thêm từng actor so với cảnh trống ngay trước đó. Mỗi atlas 2048² RGBA8 có mipmap chiếm khoảng 21,33 MiB. Cột cuối là số Godot báo cho toàn cảnh, bao gồm viewport và tài nguyên dùng chung. Ở Warden, tổng bộ nhớ còn tăng khoảng 30 MiB ngoài texture và buffer trong lượt đầu. Không cộng bốn số toàn cảnh để tính VRAM chơi thật.

- **Warden** giữ chiều dài chân và điểm đặt vai của StarPose, thu eo, tạo gờ vai, mắt lõm, sống mũi, môi, cằm, tai và ba lớp tóc. Đuôi tóc có hai đốt mới với vùng chuyển weight. Năm tà có nếp theo chiều dài, mặt lót ngọc và gờ đồng. Bốn ngón gập và ngón cái nối chung lưới với lòng găng. Lưỡi có hai mặt vát, rãnh và lõi phát sáng.
- **Kỵ Sĩ** có vòng thiên văn trên trán và ngực, gờ vai, lông mũ chia dải và hai lớp cánh ngắn sau lớp dài. Giữ tiết diện lưỡi gốc sau khi tìm thấy giao cắt trong Xuyên nhật.
- **Rồng** dùng ba xương cổ, hàm, họng, hai khớp mỗi cánh, bốn chân và bảy điểm dọc đuôi. Vảy và gai bám theo các khớp. Rách mép màng tạo bằng hình học. Giữ vật liệu pinion, hơi lửa và tro. Socket `fx_mouth` theo hàm.
- **Nữ Hoàng** có vương miện, tóc dài với bốn cặp xương, 12 tà hai lớp, một lớp bán trong suốt, hai cổ tay và hai đoạn cho mỗi ngón. Ngọc phát tia vẫn theo thời điểm của Điện Gương.

Bốn model là tài sản nguyên bản của dự án. [Nguồn hình học](atelier.py) và [pipeline Blender](star_blend.py) dùng UV0 cho normal tiếp tuyến XY, AO và roughness do Cycles bake, UV1 cho tọa độ cục bộ. Mặt có hình khối và nhận normal/AO, vẫn dùng SDF cho mắt, môi, biểu cảm và chớp mắt. Bevel được bake từ node Bevel trên mesh nguồn. Đây chưa phải quy trình chiếu từ bản sculpt high-poly riêng. Kiểm UV trong giới hạn, tối đa bốn weight, tổng bằng 1. Trong Blender, mỗi cạnh của phần găng gắn `grip_R` ở Warden và Kỵ Sĩ thuộc đúng hai tam giác.

[StarSkin](../game/art/star_skin.gd) tạo biến thể shader lúc nạp để đọc kênh roughness, mask pha lê và tông lạnh của Nữ Hoàng. Không ghi đè file shader Pha 1. Nếu đổi cấu trúc fragment sau này, kiểm lại chỗ chèn trước light(). Đã đối chiếu với `build/phase2/prior.zip`, giữ nguyên shader, core, input, orbit, vessel, pair_rig và các GLB animation cũ. Cả 33 transform bind gốc của Warden và 27 của Kỵ Sĩ đều khớp. Các chuyển động tiếp tục lấy từ đồng hồ của game.

## Tự kiểm va chạm

- Bản thử đầu có 5 frame liên tiếp cắt thân Warden ở Xuyên nhật 15 m, cả khi trúng và đỡ sớm. Tái hiện ở `star_spine` tick 50–54. Sau khi khôi phục lưỡi gốc và giữ trang trí mới dưới `fx_base`, ca trúng 15 m còn 0. Không sửa test, simulation, hitbox hoặc thời điểm contact.
- 67 ca Kỵ Sĩ, 7.744 frame. Hai bên tự cắt thân 0 frame. Chuỗi dài nhất khi cắt đối thủ là 2 frame vào Warden và 1 frame vào Kỵ Sĩ. Khoảng hở hai lưỡi khi đỡ tối đa 1,54 mm, lệch dấu 1,44 mm. Đế thấp nhất còn trên sàn 1,49 mm. Trượt cổ chân khi chạy thẳng tối đa 0,56 cm, phép thử đổi tám hướng qua ngưỡng dưới 5 cm. Sai số đầu Song Nhận 0,0065 mm.
- [Kiểm thêm mõm Rồng](atelier_contact.gd) tách khỏi gate chính. Quét 9.328 đỉnh đầu, 1.921 đỉnh hàm và 1.338 đỉnh họng gắn cứng, chiếu theo trục nối boss và Warden. Với Hỏa tức, Long kích và Chấn địa ở 6 khoảng cách, 2 pha, 36 ca và 3.060 frame, cận dưới khoảng cách ngang đến tâm Warden là 44,43 cm. Trừ bán kính 35 cm còn ít nhất 9,43 cm. Bốn chân trôi 0 m khi lấy hơi. Sai số socket phun lửa dưới 0,001 mm. Phép đo này không bao phủ mọi đường di chuyển trong trận.
- A04 qua 144/144 mẫu ở Normal, Low và giảm FX. Loại 3 lần pause trước khi lấy lại mẫu. Mất 28/726.449 pixel theo ngưỡng màu, cao nhất 12/5.873 (0,204%) ở Normal, tick 42, hướng 4. Lượt Pha 1 cao nhất 0,461% ở mẫu khác. Độ dễ đọc còn cần người chơi kiểm.

## Đối chiếu trực tiếp với nguồn của Lâm

Đã đối chiếu SHA-256 của ba JPG và `(1) Facebook.mp4` với [mốc T15](../planning/MVP_COMPARISON.md). Xem trực tiếp ảnh và giải mã cục bộ đủ 150 khung AV1 1280 × 720. Nguồn không có thang thời gian đã xác minh. Số khung là thứ tự hiển thị. Không suy ra FPS, nhịp thực hoặc âm thanh. Không đưa ảnh gốc và khung trích video vào game hay gói tự kiểm.

| Mốc | Cảnh ECLIPSE | Nhận xét tự kiểm |
|---|---|---|
| Ảnh 2 | [Phản ở tick 109](Atelier/knight-109.png), [trả ấn 136](Atelier/knight-136.png) | Ảnh gốc cho thấy hai cạnh kiếm chéo và cổ tay chịu lực. Trong game, tâm lóe nằm trên giao điểm, hai màu thép tách được khi thu đòn. Ở tick 109, dấu vàng còn che cổ tay và một phần cạnh kiếm. Ảnh 2 thuyết phục hơn ở cách dồn lực. |
| Ảnh 5 | [Tận nhật 940](Atelier/knight-940.png), [Nữ Hoàng 997](Atelier/empress-997.png) | Tóc sáng, vai và tà áo Warden tách nền khi xoay. Vương miện và vòng sau đầu giúp nhận ra Nữ Hoàng từ xa. Ảnh 5 giữ nhiều khoảng trống quanh kiếm và tóc hơn. Ở Điện Gương, vòng phản và giáp băng còn hòa vào nhau lúc vỡ giáp. |
| Ảnh 6 | [Lấy hơi 132](Atelier/dragon-132.png), [phun lửa 163](Atelier/dragon-163.png) | Sừng phân nhánh và khoảng mở hai cánh tạo sức ép ngang. Họng sáng giúp thấy trục phun từ trước contact. Ảnh 6 nhấn mạnh hơn vào chênh lệch khối lượng và lớp bụi. Rồng còn lộ gờ tròn ở lõi họng và khoảng chuyển giữa chân với thân khi nhìn gần. |
| Video | Khung 1, 43, 85, 133 so với [phản](Atelier/knight-109.png), [thu kiếm](Atelier/knight-136.png) và [bảng từ sau](Atelier/Warden.png) | Dải tóc tách khỏi áo, đuôi tóc có độ trễ và chuôi nằm trong nắm tay. Ở video, bước hạ trọng tâm và đoạn vung ngang rõ hơn. Khi camera thẳng sau lưng, tóc và lưng Warden còn chồng nhau. |

Các ảnh giao chiến dùng camera game 720p, seed 2088, input tự động trên preset Normal. [Trình chạy](cinematic_review.gd) đi đến tick 961, 1.077 và 1.029 tương ứng với Kỵ Sĩ, Rồng và Nữ Hoàng. Ba đoạn đều có 0 lỗi và 0 lần resume. Đây là các đoạn đầu trận. [Bài Low](arena_angles.gd) qua 88 cặp trước và tại contact ở hai pha, đủ hai vũ khí và hai mức trợ lực. P01 smoke qua với profile riêng.

## Gate và thời gian

`python -B tools/check.py` qua 846/846, 67 ca chuyển động Kỵ Sĩ, 26 ca Warden, 24 ca võ kỹ, 45 ca impact và bench smoke trên workspace cuối và bản sao sạch. Giữ nguyên các bài test và ngưỡng. Đo bằng đồng hồ ngoài tiến trình, các lượt có log từng bước dùng `measure.py` bọc `subprocess.run` để ghi thời gian. Bản sao chỉ gồm game, tests, tools, project.godot và export_presets.cfg. Hai hash game khớp với bảng đầu báo cáo.

| Phép đo | Pha 1 (s) | Pha 2 (s) |
|---|---:|---:|
| Workspace trước và sau | 59,26 | 66,17 |
| Bản sao Pha 1 rồi workspace Pha 2 | 84,15 | 64,70 |
| Workspace Pha 2 rồi bản sao Pha 1 | 41,18 | 51,76 |
| Hai bản sao sạch, Pha 1 trước | 41,79 | 48,87 |
| Hai bản sao sạch, Pha 2 trước, kiểm lại | 45,42 | 41,36 |

Trung bình hai cặp bản sao sạch hoàn tất là 43,60 s và 45,12 s, Pha 2 dài hơn khoảng 3,5%. Chênh lệch đảo chiều giữa các lần đo. Chưa xác nhận yêu cầu giữ nguyên tốc độ trong mọi lượt. Đây là thời gian chạy gate, không đo FPS gameplay.

Một lượt bản sao Pha 2 dừng với mã `0xC0000005` sau khi in `HERO_MOTION cases=26 faults=0`. Giữ log `matched.log` và không tính lượt dở vào bảng. Chạy riêng hero_motion xen kẽ năm lần mỗi bản đều thoát 0. Gate đầy đủ sau đó qua cả hai bản trong `recheck.log`. Chưa xác định nguyên nhân lỗi thoát. Cần theo dõi khi kiểm build Windows.

[ZIP ảnh và log tự kiểm](../build/EclipseAscension-Atelier-55143bd73756.zip) có hai pha, CSV đo, ba đoạn gameplay dưới dạng ảnh và trace, 88 cặp Low, A04 và log kể cả lần lỗi. Tài liệu tham chiếu của Lâm ở ngoài gói.

## Tái lập trên Windows

Từ thư mục dự án, đặt `$env:GODOT` tới Godot 4.7.2 console và `$blender` tới Blender 4.3.2. Dùng thư mục tạm mới có `.gdignore` trước khi ghi bất kỳ bản Blender nào. Godot đã quét nhầm bản tạm trong lần import đầu khi thiếu dấu này, báo thiếu đường dẫn Blender rồi thoát `0xC0000005`. Sau khi loại thư mục tạm khỏi import, các lần kiểm sau không gặp lỗi đó. Một lần chạy công cụ đo riêng còn giữ Shader khi thoát. Đã đổi cache dùng chung sang vòng đời từng actor rồi kiểm lại log.

```powershell
$work = Join-Path $PWD ("build/atelier-" + (Get-Date -Format "yyyyMMdd-HHmmss"))
New-Item -ItemType Directory -Path $work
New-Item -ItemType File -Path "$work/.gdignore"
& $env:GODOT --headless --script art_source/star_source.gd -- "$work/source"
& $blender -b --factory-startup --python-exit-code 1 --python art_source/star_blend.py -- $work --craft Warden Knight Drake Empress
```

Lệnh trên tạo bản đối chiếu trong thư mục mới. Để kiểm các GLB đã tích hợp trong game, dùng các lệnh sau. Nếu có thay đổi trực tiếp trong Blender, dùng `--craft --export-only` với các tệp `Warden.blend`, `Knight.blend`, `Drake.blend`, `Empress.blend` trong thư mục làm việc để xuất lại GLB. Tùy chọn này không bake lại atlas.

```powershell
python -B tools/check.py
& $env:GODOT --headless --script art_source/atelier_contact.gd
& $env:GODOT --resolution 480x270 --fixed-fps 60 --disable-vsync --audio-driver Dummy --script art_source/atelier_review.gd -- "$work/phaseI" first
& $env:GODOT --resolution 480x270 --fixed-fps 60 --disable-vsync --audio-driver Dummy --script art_source/atelier_review.gd -- "$work/phaseII"
```

Dùng 1280×720, cùng các cờ tốc độ và audio, với `art_source/outline_review.gd`, `art_source/arena_angles.gd` và `art_source/cinematic_review.gd`. Sau `--` truyền thư mục trống chưa tồn tại cho từng lượt. Với cinematic, thêm tên trận `knight`, `dragon` hoặc `empress`, rồi `normal drain`. Dùng `python -B tools/playtest.py --smoke` cho P01. Không cần thay đổi save cá nhân.
