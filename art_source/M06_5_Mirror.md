# M06.5 · Nữ Hoàng Băng và Điện Gương

Codex (GPT-6) tự kiểm ngày 17/12/2026. So [Lò Thiên Thạch](M06_5_Furnace.md) `a40e5ab4470f7ff9467d2b9615ced307be445bd00e323074ef1cfef281ad9cf4` với `fd3e2cfbe35c0c0a24282292ad989fa7a86aa7674bcfc8a8202ec1c2e907aaa2`. Windows, Godot 4.7.2, Vulkan Forward+, RTX 4050 Laptop, Ryzen 5 7535HS, 1280 × 720. Seed 2088. Các lượt dùng input tự động và hồ sơ riêng.

![Cột trái trước, cột phải sau. Từ trên xuống là Tia gương, cận chiến sau khi phá trụ và Dấu băng có Tro lạnh.](M06_5_Mirror.png)

## Đọc hướng đánh

- Nữ Hoàng cao hơn 20% ở phần hiển thị để đưa mắt lên trên vòng khóa mục tiêu. Tóc có từng lọn, tay co duỗi ở khuỷu và ngón. Hướng mặt và viên ngọc trên tay bám hướng bắn đã khóa. Viên ngọc giữ cao 1,04 m đến hết tám tick hoạt động của tia. Chưa đo mọi trường hợp khuất mặt khi áp sát.
- Bầu trời cực quang và chân vách băng dành cho Điện Gương. Kính đổi độ sáng theo góc nhìn. Gương đang dẫn tia phản chuyển sang màu hổ phách. Khi camera lùi qua trụ, đế vẫn có dấu hướng hoặc chữ X. Trụ vỡ để lại mảnh kính. Không thay đổi cỡ va chạm, luật, input hoặc camera.
- Hơi nước của Tro lạnh chuyển ra vành trong của Dấu băng. F1 và Low giữ họa tiết trên sàn và bỏ lớp hơi dựng đứng. Dấu chân, nhánh băng và hơi cùng mất khi chiêu nổ hoặc bị ngắt.

## Kiểm tia và Dấu băng

![Low pha II. Cột trái ở tick 56, bên phải ở 89. Ba hàng lần lượt là gương nguyên, đóng và vỡ.](M06_5_Glass.png)

| Tình huống kiểm soát | Quan sát |
|---|---|
| Gương nguyên | Hai đoạn cùng bắn ở tick 84. Pha II đổi góc phản 18°. |
| Trả ấn băng | E ở 17, đóng gương ở 22. Tia đi chạm ở 89 vì có 5 tick hit stop. Hồi chiêu từ 55 lên 85 tick. |
| Phá gương | K ở 17, vỡ ở 33, chỉ mất đoạn phản. Tia đi giữ nguyên điểm cuối và chạm ở 84. Hồi 55 tick. |
| Dấu băng | Không trả ấn nổ ở 66. Với Tro lạnh, E ở 7, ấn lửa chạm ở 12, nổ ở 95. Chênh 29 tick gồm 24 tick hoạt động và 5 tick hit stop của E. Trợ lực cộng 12 tick cho cả hai. |

Ở Low, quay tám góc cho mỗi trạng thái trụ trong pha II. Mặt kính ẩn ở 3/8 góc với gương nguyên hoặc đóng, 8/8 khi vỡ. Cảnh hai đoạn thẳng hàng chỉ ghi một lần trúng ở tick 84, HP từ 100 còn 78. Các ảnh xoay giữ nguyên tick 56, có một số góc camera tự do bị nhân vật hoặc trụ che một phần.

Với Dấu băng có Tro lạnh pha I tick 52, đo cửa sổ 236 × 60 pixel từ (461, 458) trên ảnh gốc. Đếm pixel có độ sáng theo tổng trọng số RGB ≥ 0,85. Chỉ so đúng bố cục này.

| Preset | Trước | Sau |
|---|---:|---:|
| Mặc định | 7.032 | 287 |
| F1 | 6.961 | 286 |
| Low | 7.221 | 317 |

Hai clip kiểm soát có 30 cảnh, 270 ảnh và 2.908 frame mỗi bên. Mỗi lần ghi có một lần resume. Không mất tick. Hai trace 2.886 tick khớp từng byte, kể cả camera, SHA-256 `073fd40230d1e25a7ab2a4d887b7077dbdd883e9c0a617a745ac7e5e30cff9ce`.

## Kiểm lại cả ba trận

Bản làm việc và bản sao sạch đạt 754/754 test, 67 ca chuyển động (7.744 frame), 45 ca phản hồi và bench smoke. Sáu CSV khớp bản Lò Thiên Thạch, gồm 352 ca marker, 24 cặp vũ khí và kỹ năng, 12 tổ hợp trận, vũ khí và độ khó cùng replay hai boss sau. Bộ test phát hiện bộ đếm mảnh vỡ còn giá trị cũ khi gương hồi phục. Đã sửa và kiểm lại cả sáu trường hợp.

| Clip trên bản tích hợp | Tick đến khi thắng | HP còn | Frame AVI | Resume |
|---|---:|---:|---:|---:|
| `Ky-Si.avi` | 4.266 | 100 | 4.288 | 0 |
| `Rong-Lua.avi` | 4.462 | 64 | 4.484 | 1 |
| `Nu-Hoang.avi` | 5.507 | 82 | 5.529 | 0 |

Đã kiểm các khung MJPEG 1280 × 720 và khối âm thanh của năm clip trên gồm hai lượt đối chứng. Với 14.235 tick ở Kiếm Đơn, độ khó thường, chín cột `tick,phase,move,left,state,press,action,hp,bhp` trong ba trace khớp `replays/single.csv`. Riêng trace Rồng Lửa khớp từng byte với lượt `Long-Hoa.avi` không resume ở mốc Lò Thiên Thạch. Các clip chạy tới khi thắng, chưa bao gồm chuyển về sảnh.

![Mỗi cặp gồm khung báo cuối và khung chạm ở Low, Song Nhận, pha II, độ khó thường. Hai hàng đầu là Kỵ Sĩ, tiếp theo là Rồng Lửa và Nữ Hoàng.](M06_5_Contacts.png)

Trong trận Kỵ Sĩ tự động, Song trảm bị ngắt trước Hồi kiếm. Bài dựng riêng để chuỗi chạy tự nhiên tới nhát thứ hai. Ở Low, ghi đủ 88 cặp báo cuối và contact (176 PNG) với 10 chiêu trong pha I, 12 trong pha II, nhân hai vũ khí và hai độ khó. Song trảm chạm ở 43, Hồi kiếm ở 90. Có trợ lực lần lượt là 55 và 114. Đã đối chiếu trạng thái và sự kiện tại từng contact. Mỗi tổ hợp dùng một góc, chưa phải kiểm mọi góc cho mỗi chiêu.

### Viền Warden khi Q chồng Xuyên nhật

- A04 lần đầu có 143/144 mẫu đo được, mất 47/706.955 điểm theo ngưỡng màu. Mặc định góc 0 tick 17 ghi 0 điểm đối chứng dù ảnh có viền. Chưa rõ nguyên nhân, không tính mẫu 0/0 là đạt.
- Chạy lại cả 24 mẫu tick 17 hai lần, giữ riêng `repeat-1-mask-17/` và `repeat-2-mask-17/`. Cùng góc đó đều giữ 5.266/5.266 điểm. Kết hợp từng lượt với 120 mẫu còn lại cho hai bộ đủ 144 mẫu, lần lượt mất 45/712.232 và 59/712.184. Mẫu mất nhiều nhất ở mặc định góc 0 tick 42, mất 17/4.754. F1 góc 3 tick 27 giữ 3.474/3.474.

### Còn chờ

Đây là tự kiểm hình ảnh, từng phần của T02, T06, T09, T10 và T14. Chưa có phản hồi về hướng né, thiết bị thật, lượt quay tốc độ cao, các độ phân giải khác hay số đo release T11. Movie Maker ghi cố định 60 khung/giây. M06.5 còn chuyển cảnh thắng, thứ vừa mở ở sảnh và nhận diện các hiệu ứng phụ. Chưa chấm T15 hay duyệt M.

## Dựng lại

Thư mục `%LOCALAPPDATA%/EclipseAscension/review/M06-5-a40e5ab4470f/` giữ clip và dữ liệu gốc. Dùng `workspace.log`, `review.log`, `clean-review/`, `before/`, **verified/**, `turns/`, `samples/`, `replays/`, `mask-*/`, `angles/` và `sheets/`. Hai thư mục `after/` và `final/` là bản giữa chừng.

PowerShell ở thư mục gốc, biến GODOT trỏ đến Godot console. [Bài chụp Điện Gương](mirror_review.gd) dùng chung bước chờ render và trình điều khiển trận với [Lò Thiên Thạch](furnace_review.gd). [Bảng trước sau](mirror_compare.gd) cần thư mục đối chứng `before` đã lưu. [Bài chụp Low](arena_angles.gd) chỉ chụp hai frame quanh mỗi contact.

```powershell
$review = Join-Path $env:LOCALAPPDATA 'EclipseAscension/review/M06-5-a40e5ab4470f'
$run = Join-Path $review ("local-" + (Get-Date -Format yyyyMMdd-HHmmss))
$view = @('--resolution','1280x720','--fixed-fps','60')
& $env:GODOT @view --write-movie "$run.avi" --script art_source/mirror_review.gd -- $run
& $env:GODOT @view --audio-driver Dummy --script art_source/mirror_review.gd -- "$run-turns" turns
& $env:GODOT --headless --script art_source/mirror_compare.gd -- "$review/before" $run "$run-turns" "$run-samples"
& $env:GODOT @view --write-movie "$run-knight.avi" --script art_source/furnace_review.gd -- "$run-knight" fight knight
& $env:GODOT @view --write-movie "$run-dragon.avi" --script art_source/furnace_review.gd -- "$run-dragon" fight
& $env:GODOT @view --write-movie "$run-empress.avi" --script art_source/mirror_review.gd -- "$run-empress" fight
& $env:GODOT @view --audio-driver Dummy --script art_source/arena_angles.gd -- "$run-angles"
& $env:GODOT --headless --script art_source/arena_contact_sheet.gd -- "$run-angles" "$run-sheets"
python -B tools/check.py
```
