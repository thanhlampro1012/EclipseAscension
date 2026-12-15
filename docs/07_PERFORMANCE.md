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
