# M06.5 · Từ đòn kết liễu đến sảnh

Codex (GPT-6) tự kiểm ngày 17/12/2026. Mốc gốc [Điện Gương](M06_5_Mirror.md) `fd3e2cfbe35c0c0a24282292ad989fa7a86aa7674bcfc8a8202ec1c2e907aaa2`. Bản tích hợp `ea5a4c69279ae3d9747502cacfbe9629f63c8531cc0aed356c46c49a8d533cea`. Windows, Godot 4.7.2, Vulkan Forward+, RTX 4050 Laptop, Ryzen 5 7535HS, 1280 × 720. Tất cả các lượt dùng hồ sơ thử riêng.

![Kết quả và sảnh theo từng chiến thắng trong ba trận tự động. Từ trên xuống là Kỵ Sĩ, Rồng Lửa và Nữ Hoàng Băng.](M06_5_Victory.png)

## Mạch chiến thắng

- Khoảng kết liễu vẫn dài 0,85 giây, tính cả tick thắng. HUD chiến đấu ẩn, Warden thả lỏng tay kiếm. Kỵ Sĩ khép cánh, Rồng Lửa hạ ngực, Nữ Hoàng cúi đầu và thu hào quang. Mặt trời dần hiện khỏi bóng nhật thực. Khi vào lại trận, bầu trời trở về trạng thái chiến đấu.
- Màn kết quả để trống vùng giữa cho nhân vật. Đã tách tên boss vừa mở khỏi danh sách trang bị sau khi phát hiện phần thưởng Rồng Lửa chồng số liệu và tràn khung sảnh ở bản nháp. Đã đo độ rộng chữ bằng font trong game cho cả gợi ý bàn phím và tay cầm. Các nút đấu lại, ưu tiên trả ấn và về sảnh giữ chức năng cũ.
- Sảnh giữ sân vừa chọn, nêu lý do đi tiếp và phím chọn trận hoặc mở Trang bị. Chỉ sân đã thắng có ánh sáng mới. Lần thắng đầu hiện **Vừa mở**. Tải lại lấy **Đã mở** từ kỷ lục theo ADR 006. Trận tập và trận thua không cấp thưởng. Không đổi schema, luật, camera hay input.

## Hai phép so riêng

![Cột trái là mốc cũ, cột phải là bản tích hợp. Ba hàng lần lượt là kết liễu Kỵ Sĩ, thưởng Rồng Lửa và sảnh sau Nữ Hoàng.](M06_5_Afterglow.png)

**Cảnh kiểm soát.** Để so trước và sau, [bài chụp](victory_review.gd) đặt boss ở pha II còn 1 HP và Warden đầy Q. Con số 0,30 giây trong ảnh đối chứng chỉ là 18 tick đến khi Q chạm. Mỗi clip có 1.345 frame, 93 ảnh và 1.302 dòng dữ liệu, không resume. Ba preset gồm mặc định, F1 với gợi ý tay cầm và Low tắt âm. Hai tệp `trace.csv` khớp từng byte, SHA-256 `c9858ef3b427e95bef9d99f36cf92b95f7291a346de0fc93414eeaa3ee294465`.

**Âm thanh.** Nhạc và gió hạ dần trong khoảng kết liễu. Giữ một tiếng va khi Q kết thúc trận. Khi hiện kết quả thắng thật, phát hợp âm ba nốt cách nhau 125 ms. Trận tập và thua dùng tiếng giao diện cũ. Đo PCM stereo 48 kHz, 16 bit trong hai AVI đối chứng. Mỗi cửa sổ gồm tám khối âm 800 mẫu mỗi kênh ngay trước tiếng giao diện đầu tiên của mỗi kết quả mặc định. Đánh số từ 0, bắt đầu ở 63, 203 và 343.

| Trận | RMS trước (dBFS) | RMS sau (dBFS) | Ba nốt kết (Hz) |
|---|---:|---:|---|
| Kỵ Sĩ | −32,37 | −44,19 | 294, 440, 587 |
| Rồng Lửa | −32,37 | −43,95 | 220, 330, 494 |
| Nữ Hoàng Băng | −32,40 | −43,75 | 392, 587, 988 |

Không mẫu nào chạm hai cực 16 bit. 420 khối cuối ở Low tắt âm đều bằng 0. Đây là số đo bản phối ghi trong game. Còn chờ kiểm loa laptop, tai nghe và mono ở M06.6.

**Trận thật trong game với input tự động.** Dùng Kiếm Đơn, tiêu chuẩn, seed 2088 và chuỗi lệnh của replay. Mỗi trận chạy từ tick đầu tới khi thắng, giữ thêm 240 frame tới sảnh. M ở frame 171 sau tick thắng. Đối chiếu riêng phần chiến đấu với ba CSV của bản gốc. `resumes` đếm số lần trình chạy tự thoát tạm dừng khi mất focus.


| Clip | Tick thắng | HP còn | Đòn cuối | Frame AVI | Resumes |
|---|---:|---:|---|---:|---:|
| `Ky-Si.avi` | 4.266 | 100 | heavy | 4.528 | 4 |
| `Rong-Lua.avi` | 4.462 | 64 | echo | 4.724 | 1 |
| `Nu-Hoang-2.avi` | 5.507 | 82 | counter | 5.769 | 0 |

Cả ba tệp `trace.csv` khớp từng byte với mốc Điện Gương trong 14.235 tick. Mỗi trận có 50 frame kết liễu tính cả tick thắng, 121 frame kết quả và 70 frame sảnh. Đã kiểm cấu trúc từng frame MJPEG 1280 × 720, 60 Hz và số khối PCM tương ứng. Cả ba có đủ ba tần số kết trận, không mẫu nào chạm hai cực 16 bit.

Lượt `Nu-Hoang.avi` đầu tiên cũng thắng ở tick 5.507 và còn 82 HP nhưng có hai lần resume. Vị trí Warden đã lệch 0,124 m ở tick 3. Trình quay đặt W trước khi thoát tạm dừng nên game xóa phím giữ. Đã chuyển bước đặt W xuống sau khi tiếp tục trong [trình quay](furnace_review.gd). Giữ bản lệch trong thư mục gốc. Dùng lần quay thứ hai cho bảng và ảnh. Lượt riêng `resume-check/` chủ động tạm dừng trước tick 3. Sau khi tiếp tục, W vẫn được giữ, tọa độ Z là 3,628 m và cả ba dòng đầu khớp với bản gốc.

**Tải lại và đấu lại.** Hai trận sau dùng hồ sơ thử đã có kỷ lục mở khóa trận tương ứng. Nạp bản sao từng hồ sơ sau khi thắng, kiểm sảnh ở mốc một, hai và ba trận. Chọn sân mới chưa thắng thì ánh sáng trở về trạng thái đầu và gợi ý đổi sang phím vào trận. Dàn lại Q với boss 1 HP để thử thắng trùng, không cấp thưởng lần hai. Bấm R để đấu lại, kiểm ánh sáng, tư thế và mức hạ âm đều được đặt lại. Lượt này có 256 frame kiểm, không resume, không lỗi. Hồ sơ quay gốc được giữ nguyên.

## Hồi quy và giới hạn

- Bản làm việc và bản sao sạch đều đạt 776/776 test, 67 ca chuyển động qua 7.744 frame, 45 ca phản hồi và bench smoke. Lần import đầu tiên ở workspace thoát với mã `0xC0000005` trong `gate.log`. Không lặp lại ở `workspace.log`, `review.log` và `last.log`. Chưa xác định nguyên nhân.
- Sáu CSV trong `replays/` khớp từng byte với mốc Điện Gương. Bao gồm 352 ca marker, 24 cặp vũ khí và kỹ năng, 12 trận và các replay. [Bài góc Low](arena_angles.gd) ghi được 88 cặp ảnh của 12 chiêu, kể cả Hồi kiếm. CSV khớp, 175/176 PNG giống từng byte. Ảnh `low-p1-w0-a1-cleave-warn.png` lệch 7 pixel, tối đa 1/255 mỗi kênh.
- [Bài A04](outline_review.gd) đo viền Xuyên nhật dưới Q. So ảnh đủ hiệu ứng với ảnh chỉ giữ đường báo và ảnh tắt đường báo trong cùng khung. Lần đầu ở `outline/` có một mẫu 0/0 khi cả ba ảnh đều hiện bảng tạm dừng, Low góc 4 tick 10. Công cụ mới lưu riêng bộ ảnh bị tạm dừng và dựng lại đúng seed, góc và tick, tối đa ba lần tính cả lần đầu. Nếu 0/0 trong lúc chơi, công cụ báo lỗi ngay.
- Lượt `outline-verified/` chủ động tạm dừng sau ảnh đầu ở mặc định góc 0 tick 17. Công cụ loại đúng một bộ, lưu ảnh có tiền tố `pause-1-` và đo lại được 5.266/5.266. Low góc 4 tick 10 giữ 6.146/6.147. Không còn đủ ảnh đối chứng để kết luận về mẫu 0/0 cũ của Điện Gương.
- Cả 144 mẫu hợp lệ đều còn viền. Theo ngưỡng màu, mất 84/257.894 điểm ở mặc định, 0/177.309 khi giảm FX, 8/276.935 ở Low. Tỷ lệ mất cao nhất ở mặc định góc 1 tick 34, còn 5.335/5.368. F1 góc 3 tick 27 giữ 3.474/3.474.
- Chưa có đánh giá từ người chơi, kiểm thiết bị thật, đo T11 trên release hay điểm so sánh T15. Tốc độ ghi Movie Maker không dùng làm benchmark.

## Dựng lại

Thư mục `%LOCALAPPDATA%/EclipseAscension/review/M06-5-fd3e2cfbe35c/` giữ clip, ảnh và CSV gốc. Dùng `workspace.log`, `clean-review/`, `review.log`, `before/`, `after/`, `restored/`, `samples/`, `angles/`, `sheets/`, `outline/`, `outline-verified/`, `resume-check/` và `replays/`. `draft/` chứa bản nháp bị tràn chữ. Để dựng lại bằng PowerShell từ gốc dự án, đặt GODOT trỏ đến Godot console. Bảng trước sau dùng thư mục đối chứng đã lưu trên máy. Khi chạy mới, clip Nữ Hoàng dùng tên mặc định `Nu-Hoang.avi`.

```powershell
$review = Join-Path $env:LOCALAPPDATA 'EclipseAscension/review/M06-5-fd3e2cfbe35c'
$run = Join-Path $review ("local-" + (Get-Date -Format yyyyMMdd-HHmmss))
New-Item -ItemType Directory -Path $run
$view = @('--resolution','1280x720','--fixed-fps','60')
& $env:GODOT @view --write-movie "$run/after.avi" --script art_source/victory_review.gd -- "$run/after"
& $env:GODOT @view --write-movie "$run/Ky-Si.avi" --script art_source/furnace_review.gd -- "$run/Ky-Si" fight knight outro
& $env:GODOT @view --write-movie "$run/Rong-Lua.avi" --script art_source/furnace_review.gd -- "$run/Rong-Lua" fight outro
& $env:GODOT @view --write-movie "$run/Nu-Hoang.avi" --script art_source/mirror_review.gd -- "$run/Nu-Hoang" fight outro
& $env:GODOT @view --audio-driver Dummy --script art_source/mirror_review.gd -- "$run/resume-check" fight resume-probe
& $env:GODOT @view --audio-driver Dummy --script art_source/victory_review.gd -- "$run/restored" reload $run
& $env:GODOT @view --audio-driver Dummy --script art_source/arena_angles.gd -- "$run/angles"
& $env:GODOT @view --audio-driver Dummy --script art_source/outline_review.gd -- "$run/outline-verified" probe
& $env:GODOT --headless --script art_source/arena_contact_sheet.gd -- "$run/angles" "$run/sheets"
Copy-Item -LiteralPath "$review/before" -Destination "$run/before" -Recurse
& $env:GODOT --headless --script art_source/victory_compare.gd -- $run "$run/samples"
python -B tools/check.py
```
