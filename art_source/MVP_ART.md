# MVP · Tạo hình và chuyển động sau M05

Codex (GPT-6) tự kiểm ngày 17/12/2026 trên Windows. Bản M05 có mã nguồn `243c9c87b528`. Mã SHA-256 của ứng viên theo `tools.playtest.source_hash()` là `8500c8b933cafc15da28b8939848ed8c22c74a803843a85d39a513f0852b879a`. Mã này bao gồm `project.godot` và `game/`.

## Xem bản dựng

Mở `%LOCALAPPDATA%/EclipseAscension/review/MVP-art-243c9c87b528/` trên máy tự kiểm. Clip, ảnh, profile tạm và script ghi hình ở ngoài Git.

- `hd/Ascension.avi` ghi ba đoạn đấu tự động, mỗi đoạn 360 tick. Kỵ Sĩ ở giây 0, Rồng Lửa ở giây 6 và Nữ Hoàng Băng ở giây 12. Sáu lần phản thành công. Dùng seed 2088, input từ bộ replay và hồ sơ tạm đã mở ba trận. Bản sao dùng `override.cfg` để ghi 1080p, giữ tỉ lệ HUD gốc. Đã đọc 1.099 frame JPEG 1920 × 1080 và các khối PCM. SHA-256 của clip là `3d07d54cf6657ad16b71ebd37a45e8224567437c0c6397d15a4972c0e9f7e38e`.
- `before-view/scene.avi` và `final-view/scene.avi` cùng có 533 frame 720p, 23 ảnh mỗi bên. Xem `frame0.png`, `frame103.png`, `hero4.png`, `wind1.png` và `wind2.png`. Kịch bản dừng ngắn để chụp ảnh, quay tám hướng và đặt pha II để kiểm cánh. Cả hai lượt đạt 27/27. Lượt F1 ở `reduced/` đạt 35/35. Log vị trí, chiêu, máu, tick và phản trong 200 tick đầu khớp từng byte ở ba lượt.

## Thay đổi và tái tạo

Giáp có gân nổi và viền kim loại, tà áo dệt bằng màu đỉnh, kiếm có sống phát sáng. Cập nhật chi tiết đầu rồng và trang phục Nữ Hoàng. Khớp hông, gối và cổ chân theo quãng đường thực. Đường kiếm lấy nhịp từ tick của đòn. Giữ nguyên simulation, camera và marker. Tám đảo cây dùng hai mesh tạo bằng seed cố định, nằm ngoài sân. Vật liệu sàn dùng chung hàm nhiễu. Tất cả hình học và shader là tài sản gốc của dự án. Video tham khảo chỉ dùng để so phong cách.

Để tạo lại hai GLB trong một bản sao, đặt `$env:GODOT` trỏ đến Godot 4.7.2 console rồi chạy ở gốc dự án.

```powershell
& $env:GODOT --headless --path . --script art_source/bake_pair.gd
& $env:GODOT --headless --path . --import
Get-FileHash game/assets/knight/Knight.glb, game/assets/warden/Warden.glb
python -B tools/check.py
python -B tools/playtest.py --smoke
```

Bake lại trên bản sao riêng cho cùng hai SHA-256 trong [sổ tài sản](../planning/ASSET_REGISTER.csv). Kỵ Sĩ có 28 xương, Warden có 27. Bản đầu bị trượt 88,48 cm lúc khởi động ngược hướng nhìn. Sau khi cho cổ chân bắt đầu dưới hông, độ lệch lớn nhất còn 5,6 mm trong bài chạy thẳng tới, lùi và ngang của hai nhân vật. Phép đo so vị trí cổ chân với frame đầu mỗi lần trụ. Chưa đo đường chạy vòng hoặc đổi hướng đột ngột.

## Hồi quy và chi phí hình ảnh

Workspace và bản sao sạch 136 tệp cùng đạt 513/513, bench smoke và P01 smoke. Sáu CSV khớp M05. Bộ S02 có 352 ca, 20.720 mẫu. Cả 24 mốc Xuyên nhật ở chế độ thường có sự kiện chạm tại tick 50. Ma trận gồm 24 cặp kỹ năng và vũ khí, 12 trận, 56.432 tick. Xem `verify.log`, `workspace/`, `after/`, `final.sha256` và `reduced/scene.log`.

Các mẫu sau lấy từ Godot Forward+ trên RTX 4050 Laptop, đầu ra 1280 × 720, cùng kịch bản. Mỗi ô ghi draw call / primitive. So sánh `cost-before/scene.log` với `final-view/scene.log`.

| Mẫu | M05 | Ứng viên |
|---|---:|---:|
| Mở trận Kỵ Sĩ | 337 / 75.480 | 377 / 150.638 |
| Phản Trảm nguyệt | 140 / 83.433 | 142 / 171.609 |
| Xuyên nhật pha II, F4 | 130 / 36.483 | 131 / 57.379 |
| Hỏa tức | 367 / 50.257 | 420 / 81.775 |
| Tia gương | 323 / 58.787 | 356 / 85.833 |

Movie Maker đặt nhịp 60 FPS cố định. Cần đo frame time trong trận thực, nhất là trên cấu hình thấp. Lớp phản sáng ở sàn chàm có thể làm vòng vàng kém nổi khi đứng ngược nắng. M06 cần rà góc này, kiểm cả F1 và F4, thử đổi hướng đột ngột và xem người chơi có đọc kịp chiêu hay không. Chưa có đánh giá của người chơi về bản này hoặc kết luận vượt video tham khảo.
