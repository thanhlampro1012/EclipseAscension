# M06.5 · Điện trên giáp, bụi nhật thực và đá chuyển pha

Codex (GPT-6) tự kiểm ngày 17/12/2026 trên Windows, Godot 4.7.2, Vulkan Forward+, RTX 4050 Laptop và 1280 × 720. Mốc đối chứng là [Chiến thắng và về sảnh](M06_5_Victory.md) trên `ea5a4c69279ae3d9747502cacfbe9629f63c8531cc0aed356c46c49a8d533cea`. Sau khi import tạo UID cho shader mới, hash nguồn game là `477cccb15a2d5541ed78ea5c45bf0a56c1c55bbd57fe30fb2997440eed51f51d`.

![Trái là bản trước, phải là bản mới. Từ trên xuống là vỡ giáp, tụ lực Q và chuyển pha.](M06_5_Eclipse.png)

Cùng vùng 640 × 432 pixel bắt đầu ở (320, 48), giữ nguyên tỉ lệ 1:1 cho cả hai cột trong tệp gốc. Hàng đầu lấy tick 12 của bài phá giáp, tiếp theo là tick 14 của Q và tick 43 lúc đổi pha. [Công cụ ghép bảng](eclipse_compare.gd) lưu thêm các bảng toàn cảnh có HUD và bản xám. Đây là đối chứng giữa hai bản game để tìm lỗi. Chưa dùng cho lượt chấm độc lập với ảnh và video của Lâm.

## Hiệu ứng trong trận

- **Vỡ giáp.** Hai tia ngắn chạy theo hai hướng trên mảnh giáp rời, tắt trong nửa sau của dấu vỡ. Chỉ áp dụng khi boss thật sự vỡ thế tại vị trí bị đánh. Trụ gương bị đập và ấn trả lại không tạo tia. Đã thử riêng tình huống có cả hai sự kiện vỡ trụ và giáp trong một bước.
- **Tận nhật.** Vệt bụi vàng và xanh xoáy vào rìa nhật thực, để hở tâm và phần dưới. Chúng bám theo chuyển động của mặt phẳng lấy đà và dùng tuổi động tác như hai cung sáng. Đến tick 18, bị ngắt hoặc đấu lại, lớp bụi biến mất. Bản nháp có bụi chìm vào cánh Kỵ Sĩ. Bản sau mở rộng vành bụi và đưa nó về phía người chơi một chút.
- **Đổi pha.** Mười hai mảnh đá dùng lại hình học, có bảng màu theo sân. Từng mảnh nổi lệch nhịp, chậm dần và rơi theo quỹ đạo chịu gia tốc 13,5 m/s². Dùng đồng hồ chuyển pha của boss để đứng yên trong hit stop. Thu nhỏ mảnh sát chân Warden, ẩn ngoài mép sân và thu hết trước đòn kế. Bổ sung bóng đổ sau lượt thử đầu để nhìn rõ khoảng cách với sàn.
- F1 và Low bỏ cả ba lớp phụ. Giao diện, đòn chính, phím, nhịp camera, va chạm và sát thương giữ nguyên. Không thêm hệ nguyên tố hay tài sản ngoài.

## So cùng input

[Bài dựng cảnh](eclipse_review.gd) dùng seed 2088 và hồ sơ riêng. Kiếm Đơn đánh nhẹ ở cự ly 3 m khi boss đã có 98 điểm mất thế hoặc còn 1 HP trên ngưỡng đổi pha. Hàng Q dùng Xuyên nhật pha II ở cự ly 4,10 m với 100 năng lượng. Mỗi lượt chỉ dựng tình huống cần so, sau đó cho simulation tự xử lý đòn.

Mỗi bản có 460 frame AVI, 459 tick ghi dữ liệu và 72 ảnh. Ba `trace.csv` trước, thử và sau giống nhau từng byte, SHA-256 `63cac9425286573f91f40254277c58033140b08de34364f53c4e8059fad1907e`. Lượt sau tự tiếp tục một lần khi mất focus. Tất cả 24 PNG ở Low và 24 PNG ở F1 khớp từng byte với bản trước. Cấu hình mặc định có bụi nền động nên cần xem cả chuỗi.

| Cảnh ở mặc định | Draw call trước → sau tại ảnh minh họa | Tăng nhiều nhất trong các ảnh đã lấy | Primitive tăng nhiều nhất |
|---|---:|---:|---:|
| Vỡ giáp | 137 → 137 | 0 | 0 |
| Q | 130 → 131 | 1 | 2 |
| Đổi pha | 135 → 147 | 15 | 320 |

Không tăng draw call hoặc primitive ở các ảnh Low và F1. Bóng đổ của đá ở bản sau tốn thêm chi phí so với bản nháp, vốn chỉ tăng tối đa ba draw call trong cảnh đổi pha. Kiểm lại bóng và chi phí shader khi đo release M06.8. Số đếm của các khung chụp và tốc độ Movie Maker chưa đủ để kết luận về FPS.

## Đường báo và hồi quy

- [A04](outline_review.gd) còn viền ở 144/144 mẫu. Theo ngưỡng màu, mất 12/258.044 điểm mặc định, 0/177.309 ở F1 và 8/276.935 ở Low. Tỷ lệ mất cao nhất ở mặc định góc 5 tick 27, giữ 5.305/5.309. F1 góc 3 tick 27 giữ 3.474/3.474. Đã lưu riêng hai bộ bị bảng tạm dừng che, một bộ chủ động ở mặc định góc 0 tick 17 và một bộ ở Low góc 4 tick 22. Mẫu số có thể đổi theo bụi nền, không suy diễn sự khác biệt nhỏ thành tiến bộ cảm nhận.
- Sáu CSV khớp bản trước từng byte. Có 352 ca marker với 20.720 mẫu, 24 cặp trang bị và kỹ năng, 12 tổ hợp trận, vũ khí và độ khó cùng replay Rồng Lửa, Nữ Hoàng Băng. Lệnh PowerShell gộp đầu tiên dừng trước khi tạo dữ liệu. Đã kiểm lại bằng bốn lệnh tuần tự.
- [Bài góc Low](arena_angles.gd) ban đầu dừng ở 87 cặp. Ảnh Song trảm và Dấu băng có bảng tạm dừng giữa bước chụp và bước tính va chạm. Đã sửa trình chụp để giữ ảnh bị che riêng rồi chụp lại cùng tick, tối đa ba lần. Chủ động tạm dừng lúc cảnh báo Song trảm ở tick 42 để kiểm đường này. Lượt cuối loại hai ảnh ở Song trảm và Tia gương. Ghi đủ 88 cặp với CSV khớp, 174/176 ảnh giống từng byte. Hai ảnh chạm của Vỡ vành nhật và Trảm nguyệt lệch tối đa 1/255 mỗi kênh. Đã xem lại các ảnh của những góc từng bị che.
- Bản làm việc và bản sao sạch cùng đạt 791/791 test, 67 ca chuyển động với 7.744 frame, 45 ca phản hồi và bench smoke. Xem `final.log` và `review.log`. Bộ test có kiểm đổi cấu hình khi tạm dừng, lớp bụi biến mất nếu Q bị ngắt, không phát tia điện cho trụ gương và giới hạn đá ở mép cả ba sân.

## Ba trận liền mạch

![Ba mốc chuyển pha trên cùng bản. Từ trên xuống là Đài Tàn Nhật, Lò Thiên Thạch và Điện Gương.](M06_5_Phase.png)

Ba trận có Kiếm Đơn, độ khó tiêu chuẩn, seed 2088 và input tự động. Lấy ảnh khi đồng hồ chuyển pha còn 45 tick. Đã kiểm cấu trúc từng frame MJPEG 1280 × 720 ở 60 Hz và số khối âm PCM stereo tương ứng. Trace của 14.235 tick chiến đấu khớp từng byte với bản trước. Đoạn sau chiến thắng tiếp tục tới màn thưởng và sảnh.

| Clip | Tick trong ảnh | Tick thắng | HP còn | Frame | Số lần tự tiếp tục |
|---|---:|---:|---:|---:|---:|
| `Ky-Si-2.avi` | 2.247 | 4.266 | 100 | 4.528 | 5 |
| `Rong-Lua.avi` | 2.326 | 4.462 | 64 | 4.724 | 1 |
| `Nu-Hoang.avi` | 2.740 | 5.507 | 82 | 5.769 | 1 |

Lần đầu quay Kỵ Sĩ, Godot báo lỗi cấp phát bộ nhớ ở `alloc_static` và dừng với signal 11. Tệp trace dừng ở tick 239. Giữ riêng `Ky-Si.log`, thư mục và clip dở, không tính vào kết quả. Các lượt sau chạy tuần tự và không lặp lại lỗi. Chưa xác định nguyên nhân gốc, cần theo dõi RAM và bộ nhớ cam kết khi đo M06.8.

Vẫn cần người chơi phân biệt trang trí với vùng nguy hiểm ở ba cấu hình. Còn chờ kiểm loa, tai nghe, tay cầm thật, T11–T12 và so sánh T15. Bước tiếp theo là M06.6 và phần S04 chưa hoàn tất. [Vòng hoàn thiện hình ảnh](../planning/ROADMAP.md) diễn ra sau M06.7 và trước khi chốt hiệu năng của bản release.

## Chạy lại trên máy

Tư liệu tự kiểm gốc nằm tại `%LOCALAPPDATA%/EclipseAscension/review/M06-5-ea5a4c69279a/`. Dùng `before/`, `preview/` và `after/` để so ảnh và hai CSV của từng bản. Clip cùng tên nằm cạnh các thư mục này. Bảng ảnh tổng hợp ở `samples/`. Tham chiếu `outline/` cho A04, `angles-verified/` cho Low và `replays/` cho sáu CSV. Lượt ghi lại cần thư mục mới để tránh ghi đè. Lệnh ghép bảng dùng mốc cũ đã lưu trên máy.

```powershell
$review = Join-Path $env:LOCALAPPDATA 'EclipseAscension/review/M06-5-ea5a4c69279a'
$run = Join-Path $review ("local-" + (Get-Date -Format yyyyMMdd-HHmmss))
New-Item -ItemType Directory -Path $run
$view = @('--resolution','1280x720','--fixed-fps','60')
& $env:GODOT @view --write-movie "$run/after.avi" --script art_source/eclipse_review.gd -- "$run/after"
& $env:GODOT @view --audio-driver Dummy --script art_source/outline_review.gd -- "$run/outline" probe
& $env:GODOT @view --audio-driver Dummy --script art_source/arena_angles.gd -- "$run/angles" probe
& $env:GODOT --headless --script art_source/arena_contact_sheet.gd -- "$run/angles" "$run/sheets"
& $env:GODOT @view --write-movie "$run/Ky-Si.avi" --script art_source/furnace_review.gd -- "$run/Ky-Si" fight knight outro
& $env:GODOT @view --write-movie "$run/Rong-Lua.avi" --script art_source/furnace_review.gd -- "$run/Rong-Lua" fight outro
& $env:GODOT @view --write-movie "$run/Nu-Hoang.avi" --script art_source/mirror_review.gd -- "$run/Nu-Hoang" fight outro
& $env:GODOT --headless --script art_source/eclipse_compare.gd -- "$review/before" "$run/after" "$run/samples" $run
python -B tools/check.py
```
