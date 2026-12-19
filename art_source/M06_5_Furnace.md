# M06.5 · Rồng Lửa và Lò Thiên Thạch

Codex (GPT-6) tự kiểm ngày 17/12/2026. So [Đài Tàn Nhật](M06_5.md) `1fe4838480e5d99619cc707ab2476154dae21dee488cf5a6d582b8130acde2c9` với `a40e5ab4470f7ff9467d2b9615ced307be445bd00e323074ef1cfef281ad9cf4`. Godot 4.7.2, Vulkan Forward+, Windows, Ryzen 5 7535HS, RTX 4050 Laptop, 1280 × 720. Seed 2088, camera trong game, input tự động.

## Đọc Hỏa tức

![Bên trái là bản cũ, bên phải là bản mới. Ba hàng lần lượt là lấy hơi, phản đòn và mở lối nguội.](M06_5_Furnace.png)

- Hàng trên ở tick 84 pha I. Lồng ngực nâng lên, cánh ghì lại. Gạch chéo trên sàn báo vùng sắp nóng. Tro đổi hướng theo pha. Màu trời và đá ngoài vành dịu hơn để thấy vảy, màng cánh và mép đòn.
- Hàng giữa ở tick 102 pha II. Phản ở tick 95, Hỏa tức chạm ở 98. Hai múi dung nham sáng cùng lúc. Luồng lửa tách ở giữa khi phản thành công. Hình giữ theo 6 tick hit stop. F1 và Low giảm lớp lửa.
- Hàng dưới ở tick 135 pha II. Nhấn E ở 122, lối nguội chỉ mở khi trả ấn chạm ở 127. Sau 5 tick hit stop nữa, sàn còn nóng đến hết tick 174, sạch ở 175. Cả sáu lượt giữ 100 HP. Vết cháy phai theo 66 tick hoạt động.
- Với đường rộng 2,10 m cho tâm Warden, suite thử hai bên mép cách 1 cm. Trên ảnh gốc tick 135, chiếu bốn điểm cách mép 5 cm tại z = 6,20 m. Hai điểm ở x = ±1,00 m thiên xanh, hai điểm ở x = ±1,10 m thiên đỏ. 24/24 mẫu đúng với `furnace.hot` trên hai pha × mặc định, F1 và Low. Phép đo chỉ kiểm các điểm này.

## Cận chiến

![Trước và sau khi thu cổ rồng ở tick 162 của Hỏa tức và 337 của Long kích.](M06_5_Dragon.png)

Lượt đầu `Rong-Lua.avi` lộ mõm rồng lấn vào Warden khi áp sát. Lượt cuối `Long-Hoa.avi` thu cổ theo khoảng cách hiện tại và điểm dừng của Long kích. Giữ chân trụ và gốc boss. Với khoảng cách 1,08 / 1,50 / 1,75 / 2,45 m, khoảng cách ngang nhỏ nhất từ điểm đo ở mõm hoặc hàm đến tâm Warden là 0,635 m khi thở và 0,543 m khi lao. Bán kính thân 0,35 m. Chưa kiểm hết từng tam giác của mesh.

Trong cảnh thử Long kích pha II, hai bên cách nhau 11 m. Rồng lao từ tick 51, phản ở 59, chạm ở 62. Tro sau chân chỉ bật khi rồng đã đi quá 0,5 m và tắt khi giảm hiệu ứng.

## Tự kiểm và giới hạn

- Bản làm việc và bản sao sạch đạt 636/636, 67 ca chuyển động với 7.744 frame, 45 ca phản hồi và bench smoke. Có kiểm ngắt, chuyển pha, chiến thắng và đấu lại. Giữ luật, collision, camera, input và timing.
- Hai clip kiểm soát dài 1.330 frame mỗi clip, mỗi bên 105 ảnh và 1.308 tick. Hai `trace.csv` giống từng byte, SHA-256 `3f32dfd21cea9d807de6c8857c114d59f60293cdad039d2dbc90133b469af795`. Trận liền mạch cuối có 4.484 frame, thắng sau 4.462 tick, 64 HP, qua hai pha và không resume. Hai lượt trước và sau chỉnh cổ có cùng trace `7c9e04b22d1279d9694e10aac34900e933b0cba9fdbb5a0eee9bd6820a16e21a`. Đã kiểm các cặp khung MJPEG và khối âm thanh của hai clip kiểm soát và trận cuối.
- Sáu CSV khớp bản Đài Tàn Nhật từng byte. Gồm 352 ca marker với 20.720 mẫu, 24 cặp vũ khí và kỹ năng, 12 trận với hai vũ khí và hai độ khó, sáu replay Rồng Lửa và sáu replay Nữ Hoàng Băng.
- A04 vẫn thấy viền ở 144/144 mẫu Q chồng Xuyên nhật. Theo ngưỡng màu, mất 51/712.245 điểm so với 45/712.228 ở lượt trước. Mặc định mất 43/258.001, F1 mất 0/177.309, Low mất 8/276.935. Mẫu mất nhiều nhất ở mặc định góc 7 tick 27, mất 27/5.240 điểm.
- Movie Maker ghi 60 khung/giây theo bước cố định. Tốc độ chơi trên release còn chờ M06.8. Chưa có đánh giá người chơi, chưa chấm T15.

## Dựng lại

Thư mục `%LOCALAPPDATA%/EclipseAscension/review/M06-5-1fe4838480e5/` giữ ảnh gốc, clip, `samples/` màu và xám, `replays/` và `mask-*/`. Dùng `gate.log`, `clean-review/` và `review.log` cho bản cuối. `clean-final/` và `final.log` thuộc lượt trước khi chỉnh cổ.

PowerShell ở gốc dự án với GODOT trỏ đến Godot console. [Bài chụp](furnace_review.gd) tạo profile riêng cho mỗi lượt. [Bảng ảnh](furnace_compare.gd) dùng hai thư mục đối chứng đã lưu trên máy.

```powershell
$review = Join-Path $env:LOCALAPPDATA 'EclipseAscension/review/M06-5-1fe4838480e5'
$run = Join-Path $review ("local-" + (Get-Date -Format yyyyMMdd-HHmmss))
& $env:GODOT --resolution 1280x720 --fixed-fps 60 --write-movie "$run.avi" --script art_source/furnace_review.gd -- $run
& $env:GODOT --resolution 1280x720 --fixed-fps 60 --write-movie "$run-fight.avi" --script art_source/furnace_review.gd -- "$run-fight" fight
& $env:GODOT --headless --script art_source/furnace_compare.gd -- "$review/before" $run "$review/Rong-Lua" "$run-fight" "$run-samples"
python -B tools/check.py
```
