# 07 · Ngân sách hiệu năng

**Tất cả số sau là mục tiêu thử nghiệm. Chưa có kết quả GPU hoặc cấu hình tối thiểu công bố.** Dùng máy thật, ghi CPU, GPU, RAM, VRAM, driver, phiên bản Windows, nguồn điện, SHA, build, độ phân giải, render scale, preset, VSync và trạng thái cache.

| Máy thử đề xuất | Cấu hình ví dụ | Mức thử |
|---|---|---|
| L | i5-8400, GTX 1050 Ti 4 GB, 8 GB RAM | 720p Low, ưu tiên 60, ngưỡng tạm 45 FPS để tiếp tục tối ưu |
| M | Ryzen 5 3600, GTX 1660 6 GB, 16 GB RAM | 1080p tiêu chuẩn, 60 FPS |
| H | i5-12400, RTX 3060, 16 GB RAM | 1080p High và thử 1440p sau khi M đạt |
| I | Laptop iGPU dùng chung RAM | Khảo sát riêng, chưa cam kết hỗ trợ |

## Ngưỡng S

- M đo 3 lượt nóng sau khi biên dịch shader. Mỗi lượt trung vị ≤16,67 ms, p95 ≤18,5 ms, p99 ≤25 ms. Không có frame >50 ms lặp lại tại một chiêu. Báo riêng cold start và spike lần đầu. L cần p95 ≤22,2 ms và không mất tín hiệu đòn. Lâm duyệt lại cấu hình công bố dựa trên đo.
- Đích M cho luồng chính ≤6 ms, render thread ≤5 ms, GPU ≤13,5 ms. Chúng chạy chồng lấp, không cộng thẳng. Giới hạn thử 750 draw call và 650k tam giác nhìn thấy ở cao điểm. Điều tra trước khi bỏ chi tiết.
- Working set tiến trình ≤2,5 GiB, VRAM riêng ≤3 GiB trên M. Sau 30 rematch, chạy thêm 60 giây ở sảnh và so với sảnh sau warmup. Chênh <5% và không tăng đều theo lượt. Kiểm cả Object count, orphan node, texture và audio stream. Giá trị 0 từ profiler không phải bằng chứng mức dùng bằng 0.
- Vào trận từ sảnh ≤5 s trên SSD máy M, retry từ nút bấm tới quyền điều khiển ≤2 s. Nén Windows prototype kỳ vọng ≤80 MB, slice ≤150 MB, M ≤250 MB, V1 ≤800 MB. Dung lượng ZIP nguồn không phải dung lượng tải game. Tách texture, animation, âm thanh, shader, executable và PCK trong báo cáo. Không hạ chất lượng chỉ để đạt định mức khi chưa có A/B.

## Đo

Từ PowerShell dùng tools/windows.ps1 bench hoặc low. Công cụ chạy 70 giây, bỏ 10 giây đầu, lặp kịch bản chiến đấu, tắt VSync và âm thanh. Mỗi lượt tạo frames.csv và results.json trong thư mục bench-* của user://. Đây là phép so sánh cảnh chạy bằng executable editor, chưa đủ đại diện release. UI dùng canvas_items theo kích thước thiết kế 1280×720. Kiểm độ phân giải cửa sổ, viewport và render scale thực. Ghi rõ nếu hình bị phóng lên 1080p. Khi đo native, bảo đảm 3D render scale 1,0.

Xác nhận lại bằng export release thực với âm bật. Trên cùng cấu hình, chơi ít nhất ba lượt, gồm một Q khi có particle và cánh, một lần xoay 360° sát biên và một lần chuyển phase. Đối chiếu Godot profiler, monitor hệ điều hành và frame capture. Tách kết quả không quay và đang quay. Nếu p99 tăng, tắt lần lượt bóng, particle trong suốt, glow và đèn điểm. Nếu draw tăng, gom cột/vạch lặp bằng MultiMesh theo sector. Nếu CPU tăng, đo allocation của trail và HUD. Nếu VRAM tăng, kiểm texture, mipmaps và resource chưa release.

Ghi vào planning/BENCHMARK.csv. Không dùng kết quả headless hoặc hình proxy để đánh dấu đạt.

## Tự đo M06.8 trên bản Windows release

Sau khi [export](09_WINDOWS.md), chạy từng lệnh từ gốc repo trên Windows có WASAPI và bộ đếm GPU. Đặt màn hình 1920×1080 cho Normal, giữ cửa sổ có focus, đóng ứng dụng ghi hình. Mỗi lượt cần thư mục mới. Không dùng Movie Maker hoặc giới hạn tốc độ giả lập.

```powershell
$out = Join-Path $env:LOCALAPPDATA ("EclipseAscension/review/" + [guid]::NewGuid().ToString("N"))
foreach ($preset in "normal","low") {
    foreach ($case in "match","tour","soak") {
        $dir = Join-Path $out "$case-$preset"
        powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\release_bench.ps1 -Case $case -Preset $preset -Output $dir
        if ($LASTEXITCODE) { throw "Kiểm log tại $dir" }
        python -B tools/summarize_bench.py $dir
        if ($LASTEXITCODE) { throw "Kiểm CSV tại $dir" }
    }
}
```

Chế độ `-- --release-bench` tạo save riêng trong `user://release-…`, bật âm, tắt VSync và điều khiển qua input 60 Hz. Mở EXE bình thường sẽ không bật bài đo. Mỗi thư mục có hash, log, thời gian từng khung, bộ nhớ theo PID và bảng phân vị làm tròn lên. Xem riêng lượt 0, ba lượt nóng 1–3 và tỷ lệ focus. Không tính lần đầu mở tiến trình là cache trống nếu chưa cô lập cache.

- `match` lặp chuỗi M06.1 và xoay một vòng sát biên. Đối chiếu riêng tick 476 và 552 ở Low.
- `tour` chơi trọn ba trận theo input M06 Cinematic, ghi cả chuyển pha, kết liễu và mở khóa.
- `soak` khởi động trận thử, chờ 60 giây ở sảnh, vào trận rồi bấm R 30 lần, mỗi lần chơi 180 tick. So 10 giây cuối ở sảnh trước và sau 60 giây chờ. Ghi riêng lúc hệ điều hành thu hồi RAM.

`frame_us` là thời gian giữa hai lần Godot báo vẽ xong. `update_us` cộng thời gian chạy cập nhật Arena trong khung, có thể bằng 0 giữa hai tick. Dùng profiler riêng để quy chi phí cho CPU, render thread và GPU. `control_ms` tính đến khung đã xử lý tick điều khiển đầu tiên. Frame đầu sau khi đổi cảnh được đo ở phần tải. Kiểm số đo bộ nhớ với bộ đếm Windows vì một số monitor của engine có thể trả 0.

## Điều tra khung chậm trên Low

Khi cần đối chiếu khung với CPU, bộ nhớ và hoạt động GPU của tiến trình game, thêm `-SampleSystem` ở bài `tour`. Dùng Python 3.10+ có sẵn trên Windows, không cần cài thư viện. Công cụ mở bộ đếm với quyền tài khoản hiện tại. Giữ riêng lượt có lấy mẫu để đánh giá chi phí của công cụ.

```powershell
$dir = Join-Path $env:LOCALAPPDATA ("EclipseAscension/review/profile-" + [guid]::NewGuid().ToString("N"))
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\release_bench.ps1 -Case tour -Preset low -Output $dir -SampleSystem
if ($LASTEXITCODE) { throw "Kiểm log và system.err tại $dir" }
python -B tools/summarize_bench.py $dir
if ($LASTEXITCODE) { throw "Kiểm frames.csv tại $dir" }
python -B tools/summarize_profile.py $dir
if ($LASTEXITCODE) { throw "Kiểm system.csv và các mốc trận tại $dir" }
```

`system.csv` ghi bộ đếm tích lũy theo PID. `windows.csv` lấy khung chậm nhất trong ±8 tick quanh ba mốc đã chọn trước của [M06.8](../art_source/M06_8.md), thêm từng khung trên 50 ms. Một khung có thể xuất hiện ở cả hai nhóm. Mỗi dòng ghi `span_us` từ mẫu gần nhất trước khung tới mẫu gần nhất sau khung. Xét khoảng này khi đọc số liệu, vì thường có nhiều khung lọt vào cùng khoảng.

Đồng bộ gần đúng bằng thời điểm dòng hoàn chỉnh cuối cùng của mỗi khối CSV hiện ra trên đĩa. Đồng hồ của game và Windows được ghép theo độ lệch nhỏ nhất quan sát được. Ghi cả độ trễ và khoảng lấy mẫu. CPU cộng thời gian nhiều luồng. Page fault gồm cả lỗi trang mềm. `gpu0_ms`, `gpu1_ms`… là mức tăng bộ đếm Running Time của từng engine 3D trong khoảng đo, thứ tự ở `system.log`. Ô trống hoặc thiếu cột GPU nghĩa là không có số đo hợp lệ. Để kết luận về khung trình chiếu hay nguyên nhân nghẽn cần thêm dữ liệu trình chiếu, lịch CPU và thời gian GPU từng khung.
