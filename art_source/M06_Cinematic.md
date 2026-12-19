# M06 · Hình ảnh và dàn cảnh giao chiến

Codex (GPT-6) tự kiểm ngày 17/12/2026. Đối chứng [M06.7](M06_7.md) `3bcc1f8d3ed93b1a6b49fa60cb044ab7ca0d60d52299fd01ddc7087e4c8d520f`. Ứng viên `f59d01e8fece84986568cc9c8d7e2aeeec2348c503f6ac63e75fe34830172c43`. SHA-256 tính trên `game/` và `project.godot` theo `tools/playtest.py`.

![Cột trái là bản trước, cột phải là ứng viên. Ba hàng lần lượt là phản Trảm nguyệt, Q và đỡ Hỏa tức.](M06_Cinematic.png)

Hai cột dùng cùng vùng cắt 700 × 436 px của camera chơi ở 720p. Từ trên xuống là Kỵ Sĩ tick 114 trong hit stop, Kỵ Sĩ tick 929 và Rồng Lửa tick 163. Ảnh giữ màu và mật độ pixel gốc.

Ở Hỏa tức tick 163, trong vùng 56 × 138 px trên thân Warden, số pixel cam nóng giảm từ 5.018 xuống 580 trên 7.728 pixel. Vùng đo bắt đầu ở (562, 307). Script lọc theo kênh màu RGB. Đây là số đo ở đúng một góc phản.

Khi Q trùng chuyển pha Điện Gương, nét cắt đầu tiên làm lóa cả mặt. Hạ nét xuống giáp ngực 46 cm, giữ nguyên vành và giảm năng lượng đèn từ 2,1 xuống 0,24 riêng cho Q ở sân này. Tại tick 2.693, trong vùng 40 × 36 px từ (639, 195), số pixel có độ sáng từ 0,85 giảm từ 1.440 ở lượt thử xuống 426. M06.7 có 71. Mắt nhìn rõ trở lại nhưng mặt vẫn sáng hơn trước. [Ảnh đối chứng](M06_Phase.png) có thêm khung 2.728 sau khi nét cắt tắt.

## Những thay đổi giữ lại

- Tia lửa bay từ điểm chạm, tách thành hai hướng và rơi dần theo trọng lực. 54 vệt dùng chung một mesh. Tốc độ giảm trong hit stop rồi trở lại theo đồng hồ của hiệu ứng. Ánh hắt dùng một đèn cục bộ không bóng, ưu tiên va chạm gần nhất. Trả ấn đổi sang xanh. Low và F1 bỏ cả hai lớp phụ.
- Thử đẩy cả vòng Q ra trước làm sáng kín thân Kỵ Sĩ. Bản giữ lại chỉ đẩy nét cắt ra 0,74 m, để vành nguyệt thực phía sau giáp. Đòn chí mạng chỉ phát dấu kết liễu. Hỏa tức khi phản thành công mở khoảng trống theo đường nhìn tới Warden. Mép vùng nguy hiểm và lối nguội vẫn do simulation quyết định.
- Tóc đuôi ngựa, khăn, ruy băng và năm tà áo trễ nhịp khác nhau sau phản, trả ấn, Q và lúc trúng đòn. Độ trễ dựa vào tuổi động tác nên không cộng dồn khi dừng. Warden khép mí, hạ mày và tập trung mắt lúc boss báo đòn. Thép bắt một dải sáng hẹp, lụa sáng rìa, vân tóc giảm dần ở xa.
- Kỵ Sĩ khép cánh khi vỡ thế pha II. Rồng ghì cánh và truyền chuyển động từ hông tới chóp đuôi khi đáp. Nữ Hoàng cúi nhìn theo trục trụ đã khóa, gập cổ tay rồi mở từng ngón. Giữ nguyên điểm phát tia, grip, chân trụ, thời điểm nhận lệnh và camera.

## Tự kiểm bảy hạng mục

Ở mỗi hàng, dùng cùng tên ảnh trong hai thư mục trước và sau. Các số là draw calls và primitives từ Godot sau khi vẽ khung. Primitives gồm cả hình học phụ. Cần đo thời gian thực ở M06.8 để biết chi phí ánh sáng, độ phủ trong suốt và shader.

| Hạng mục | Hai khung so cùng tick | Chi phí và quyết định |
|---|---|---|
| Nhân vật | [Ảnh cận](M06_Detail.png) ở tick 22, `knight-face` và `knight-grip` | Giữ mí và mày khi tập trung, dùng chung mesh mặt. Ngón siết chuôi còn cứng. Tóc rõ ở 5 m, ở 12 m chủ yếu nhận bóng dáng. |
| Chuyển động | Kỵ Sĩ 119 sau khi hết hit stop và 143 sau trả ấn, kiểm thêm 2541 | Xoay các khớp vải và tóc hiện có. Giữ chân trụ và grip. Còn cần rà chuyển hướng, hụt đòn và ngắt giữa không trung ở 0,25×. |
| Vật liệu | Tick 22 ở ba sân, `face`, `grip`, `back5`, `back12` và Kỵ Sĩ 108 | Giữ vân tóc và phản xạ thép. Tick 108 cùng 127 draw calls, 281.005 primitives. Chưa tách chi phí GPU theo từng vật liệu. |
| Mật độ VFX | Kỵ Sĩ 109–114 và 136, Rồng 163 | Phản ở 109 tăng từ 148 lên 149 draw calls, thêm 108 primitives. Giữ mảnh chính cả khi bỏ vệt phụ. |
| Điện ảnh | Kỵ Sĩ 928–930 và 940, Q trùng chuyển pha Nữ Hoàng 2693 | Q ở 929 tăng từ 132 lên 134 draw calls và từ 274.255 lên 274.365 primitives. Giữ đường cắt độc lập và vành sau giáp. |
| Môi trường | Rồng 162–164, 530 và 544 | So lối nguội, viền Chấn địa và phản sáng. Tách luồng trên mesh lửa hiện có. Ở 163 tính cả phản tăng từ 364 lên 365 draw calls. Chưa thử gió lá đồng, bụi băng lắng và biến dạng không khí ở mép lửa. |
| Cá tính boss | [Cánh ở 2541](M06_Phase.png), Rồng 544, Nữ Hoàng 112 và [ảnh cận](M06_Detail.png) | Cánh khép trong pha II, 160 lên 161 draw calls khi còn tia trả ấn. Đuôi vung dễ thấy hơn từ bên hông. Thêm hai khớp cổ tay, giữ số mesh. Mặt Nữ Hoàng còn góc cạnh. |

Ảnh cận 1920 × 1080 dùng góc kiểm riêng, tắt HUD và glow. Hai hàng đầu nhìn Warden ở 2 m. Hàng tiếp nhìn bàn tay Nữ Hoàng. Hàng cuối nhìn đuôi Rồng sau khi đáp 13 tick hồi chiêu. Chỉ ảnh 720p và clip dùng góc chơi.

## Bản chạy và giới hạn

Godot 4.7.2 Forward+ trên RTX 4050 Laptop, seed 2088, 60 tick/s, camera chơi, HUD thật. Movie Maker ghi 1280 × 720 ở 60 fps. Các mốc ảnh cách điểm chạm −1, 0 và +1 tick. Sau chiến thắng có thêm khung +24 và +75. Mốc trong tên ảnh tính từ lúc vào trận. Clip có cả khung khởi tạo và dọn cảnh. Dùng `trace.csv` để tra tick.

| Trận | Phản | Trả ấn | Vỡ thế hoặc đáp đất | Q | Chuyển pha | Thắng |
|---|---:|---:|---:|---:|---:|---:|
| Kỵ Sĩ Sa Ngã | 109 | 136 | 480 | 929 | 2.200 | 4.266 |
| Rồng Lửa | 163 | 190 | 530 | 1.045 | 2.279 | 4.462 |
| Nữ Hoàng Băng | 144 | 171 | 510 | 997 | 2.693 | 5.507 |

Cả 14.235 dòng dữ liệu trùng M06.7, gồm lệnh, vị trí, HP, trạng thái, hit stop, sự kiện, cảnh báo, transform và FOV camera. Khi mất focus, script tiếp tục trước tick 2.657 ở Rồng và 413, 1.611 ở Nữ Hoàng. Kỵ Sĩ chạy liền mạch. Input là replay có điều khiển. Phép so không chứng minh cảm giác tay của người chơi hay hiệu năng thời gian thực.

| Clip ứng viên | Khung AVI | Đỉnh draw calls và tick | Đỉnh primitives và tick |
|---|---:|---:|---:|
| `candidate-knight.avi` | 4.378 | 169 ở 4.178 | 315.989 ở 3.654 |
| `candidate-dragon.avi` | 4.574 | 389 ở 2.662 | 158.910 ở 18 |
| `candidate-empress.avi` | 5.619 | 316 ở 145 | 179.157 ở 1.177 |

Ba file AVI chứa PCM stereo 48 kHz, 16 bit, 800 mẫu mỗi kênh mỗi khung. Không có mẫu chạm hai giới hạn số nguyên. Chưa đánh giá tiếng trên thiết bị thật. Chi phí ở bảng lấy trên các tick chiến đấu, không tính màn kết quả. Ghi hình cố định 60 fps không phải benchmark release. Cần đo thêm thời gian GPU tại Q, Hỏa tức, vỡ thế và chuyển pha trong M06.8.

Kết quả cục bộ nằm ở `%LOCALAPPDATA%/EclipseAscension/review/M06-cinematic-3bcc1f8d3ed9`. Loại lượt `final-knight` vì log mất dòng cuối sau khi màn thắng xóa trạng thái phím W. Công cụ hiện giữ lệnh di chuyển trước khi gửi vào game. Chỉ dùng bộ `candidate-*` để đối chiếu với `base-knight`, `base-empress` và `paired-dragon`. Hai lượt đối chứng chạy nhanh `control-knight` và `base-dragon` có cảnh báo AudioStreamWAV và playback còn tham chiếu khi thoát với Dummy. Đã tách khỏi bộ so. `take-*` là bản trung gian `35459bd4c26f` bị cháy sáng mặt Nữ Hoàng khi Q trùng chuyển pha.

Hai lượt `tools/check.py` tại workspace và bản sao khởi tạo lại cache đều qua 846/846, 67 ca chuyển động với 7.744 khung, 45 ca impact và bench smoke. P01 smoke qua. Các ca impact kiểm thêm tia và ánh hắt tại điểm chạm, chuyển F1 giữa hit stop, dọn lớp sau khi hết thời gian, hướng cắt Q và kết liễu. Bench smoke không xuất mẫu hiệu năng.

[Bảng tín hiệu](M06_Signals.png) đọc từ trái sang phải theo Normal, F1 và Low. Từ trên xuống là phản Trảm nguyệt, Hỏa tức và Tia gương. Mỗi preset phụ khớp 174, 228 và 209 tick đầu của ba trận với Normal khi bỏ hai cột camera và FOV. Khung 163 của lượt Low đầu bị menu pause che do mất focus. Đã loại lượt đó, thêm kiểm tra khi chụp và dùng `retry-low-dragon` có đủ 228 tick không mất focus. Bốn bảng ảnh cuối nằm trong `proof/` và được chép nguyên trạng vào `art_source/`.

Đây là tự kiểm của Codex. Chưa có kết quả T13, T15, cảm nhận tay cầm vật lý hay nghiệm thu M. Đối chiếu tiếp các điểm còn yếu và sáu ảnh trong [phiếu MVP](../planning/MVP_COMPARISON.md). Nhịp và tổng thể video còn chờ nguồn xác minh được thời lượng.

## Chạy lại

Trong thư mục gốc, đặt `$env:GODOT` trỏ tới Godot 4.7.2 console. Chọn thư mục mới cho mỗi lần chạy. Các lệnh dùng profile tách riêng và input theo tick của `tests/dragon_replay.gd`.

```powershell
$out = Join-Path $env:LOCALAPPDATA ("EclipseAscension/review/cinema-" + (Get-Date -Format yyyyMMdd-HHmmss))
New-Item -ItemType Directory -Path $out
foreach ($boss in "knight","dragon","empress") {
    & $env:GODOT --resolution 1280x720 --fixed-fps 60 --write-movie "$out/candidate-$boss.avi" --script art_source/cinematic_review.gd -- "$out/candidate-$boss" $boss normal fight
    foreach ($preset in "reduced","low") {
        & $env:GODOT --resolution 1280x720 --fixed-fps 60 --write-movie "$out/$preset-$boss.avi" --script art_source/cinematic_review.gd -- "$out/$preset-$boss" $boss $preset short
    }
}
& $env:GODOT --fullscreen --resolution 1920x1080 --fixed-fps 60 --audio-driver Dummy --script art_source/cinematic_detail.gd -- "$out/candidate-hd"
python -B tools/check.py
python -B tools/playtest.py --smoke
```

Chạy cùng hai script và `art_source/furnace_review.gd` trong bản nguồn M06.7 riêng. Dùng tiền tố `base-` thay cho `candidate-` trong cùng thư mục kết quả. Với bản đối chứng có thể dùng `--audio-driver Dummy` thay cờ ghi AVI và thêm đối số `drain` sau `fight` khi tắt VSync. Sau đó dựng bảng ảnh bằng `& $env:GODOT --headless --script art_source/cinematic_compare.gd -- $out "$out/boards"`. Giữ ảnh, clip và CSV gốc ngoài Git.
