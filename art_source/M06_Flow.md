# M06.3 · Nhịp ra đòn và thu kiếm

Lâm muốn chiêu thức chân thật hơn và bớt khựng. Codex (GPT-6) tự kiểm trên Godot 4.7.2 ngày 17/12/2026. Mốc đối chứng là [bản dàn cảnh](M06_Cinematic.md) `f59d01e8fece`. Thay đổi thuộc phần hiển thị của Warden. Giữ nguyên simulation, camera, input, thời gian hit stop và các mốc gây sát thương.

![Q Song Nhận. Trái là bản trước, phải là bản mới.](M06_Flow.png)

Hai cột dùng cùng góc camera, vị trí và khung cắt. Từ trên xuống là tuổi động tác 14, 17, 18 ở cuối hit stop và 21. Ở bản trước, đến tuổi 17 hai tay vẫn dang rộng rồi lập tức khép vào trong một tick. Bản mới cho thân xoay trước, vai dẫn đường, khuỷu gập khi rút tay, lưỡi kiếm đi qua mục tiêu rồi mới thu về. Nhát có ít thời gian lấy đà dùng cung ngắn hơn. Hai chân giữ độ rộng khi dồn lực. Đầu gối co theo độ cao thay vì chuyển thẳng sang dáng nhảy.

## Cách đo

[Phép thử quỹ đạo](../tests/hero_motion.gd) đặt gốc nhân vật đứng yên để tách chuyển động tay khỏi dịch chuyển trong game. Đo từng tick ở 11 chiêu với Kiếm Đơn và Song Nhận. Với Song Nhận, so từng tay với chính tay đó rồi lấy giá trị lớn hơn. Không nối mũi kiếm trái sang phải. Có 813 mẫu theo tay mỗi bản. Cột mũi kiếm và cổ tay là quãng đường giữa hai tick liên tiếp, tính bằng mét.

| Tình huống | Mũi kiếm trước → sau | Cổ tay trước → sau | Góc đổi hướng lưỡi trước → sau |
|---|---:|---:|---:|
| Q Song Nhận vào tick 18 | 2,766 → 0,551 | 1,575 → 0,159 | 110,7° → 20,8° |
| E Song Nhận vào tick 6 | 2,459 → 0,365 | 0,842 → 0,150 | 100,6° → 11,1° |
| Phản kích Kiếm Đơn vào tick 3 | 1,971 → 0,544 | 0,640 → 0,280 | 80,8° → 13,6° |
| Nhát đầu trên không Song Nhận vào tick 3 | 1,818 → 0,945 | 0,610 → 0,332 | 80,3° → 31,7° |
| Q Kiếm Đơn vào tick 18 | 0,662 → 0,758 | 0,863 → 0,204 | 25,8° → 20,8° |
| Cực đại riêng từng cột qua 22 tổ hợp | 2,845 → 1,088 | 1,575 → 0,358 | 110,7° → 34,6° |

Q Kiếm Đơn đi xa hơn 9,6 cm ở tick trúng vì giờ mũi kiếm hướng về mục tiêu. Giữ nhịp này vì cổ tay và góc xoay đều bớt giật. Độ lệch lớn nhất của cổ chân so với lúc đứng giảm từ 9,96 cm xuống dưới 1 mm trong phép đo cố định gốc. Bước nhảy lớn nhất của mũi kiếm lúc trở về idle giảm từ 87,5 cm xuống 15,4 cm. Các ngưỡng trong test dùng để phát hiện hồi quy trên rig này, không đại diện cho mọi cơ thể hay cảm nhận của người chơi.

![Từ trên xuống là đòn nặng, trả ấn và bổ trên không.](M06_Combos.png)

Mỗi hàng theo thứ tự hai tick trước, một tick trước, cuối hit stop và ba tick hồi. [Đoạn luyện tập](hero_flow_review.gd) dùng seed 2088, Kỵ Sĩ đứng trong tầm, cấp sẵn một ấn và năng lượng. Đưa lệnh qua queue của game ở 60 Hz. Hai lượt mỗi lượt 318 tick, tổng cộng 18 lần trúng đòn. CSV trước, sau và quay chậm khớp từng byte về lệnh, action, age, freeze, sự kiện, vị trí, HP boss và camera. SHA-256 của trace là `dc5681a5acb9086e550e686619e8c8a134edc2205caa9973bf8c88f51552b4c8`. Bản 0,25× giữ mỗi tick bốn khung hình. Chỉ dùng để soi động tác, âm thanh không được kéo chậm theo.

## Kiểm sau khi chỉnh né

Đoạn quay dùng `898e8f754dfc`. Tự kiểm riêng phát hiện khi né ở tick đầu của đòn liên hoàn từ 4 m, thân Warden còn chạm lưỡi Kỵ Sĩ bốn khung liên tiếp. Bản cuối `e3ae1a3e4599bf7859c5c5a04b66f1d0d6165a2933317c4714ba064198f790b5` hạ thân ngay khi đòn vừa đi qua rồi đứng dậy dần. Không đổi luật né. Kiểm 67 ca với 7.744 khung trên bản cuối cho chuỗi xuyên dài nhất hai khung. Xem `evade/knight.csv` trong thư mục review. Đoạn luyện tập không dùng dash. Toàn bộ 813 mẫu quỹ đạo của bản quay và bản cuối khớp từng byte trong `flow.csv` và `verified.csv`.

Hai lượt `tools/check.py` trên workspace và bản sao không có cache cùng hash, qua 846/846, 67 ca chuyển động Kỵ Sĩ, 22 tổ hợp chiêu Warden, 45 ca impact và bench smoke. P01 smoke qua. Log gốc là `gate-evade.log` và `review.log`. Bản 1× ghi 661 khung AVI 60 fps, bản 0,25× ghi 2.569 khung tính cả khởi tạo và đóng cảnh. Movie Maker dùng nhịp cố định nên không đo được hiện tượng tụt fps khi chơi trực tiếp.

## Tái hiện

Thư mục cục bộ `%LOCALAPPDATA%/EclipseAscension/review/M06-motion-f59d01e8fece` có `before.avi`, `flow.avi`, `slow.avi` và CSV gốc. Không đóng gói clip vào game. Chọn đường dẫn mới cho mỗi lần chạy.

```powershell
$out = Join-Path $env:LOCALAPPDATA ("EclipseAscension/review/flow-" + (Get-Date -Format yyyyMMdd-HHmmss))
New-Item -ItemType Directory -Path $out
& $env:GODOT --headless --script tests/hero_motion.gd -- "$out/pose.csv"
& $env:GODOT --resolution 1280x720 --fixed-fps 60 --write-movie "$out/flow.avi" --script art_source/hero_flow_review.gd -- "$out/flow"
& $env:GODOT --resolution 1280x720 --fixed-fps 60 --write-movie "$out/slow.avi" --script art_source/hero_flow_review.gd -- "$out/slow" slow
python -B tools/check.py
```

Để tạo ảnh đối chứng, chạy cùng script quay ở bản gốc với tên `before` rồi chạy `& $env:GODOT --headless --script art_source/hero_flow_compare.gd -- $out "$out/proof"`. Đây là tự kiểm động tác. Cần đo riêng frame time trên bản release ở M06.8 và kiểm cảm giác với người chơi. Chưa chấm T15.
