# Báo cáo kiểm tra bản nguồn 0.1.1

## Windows · 16/12/2026 · P HOLD

### Ứng viên A01c · `4ab69d5b1e61`

GPT-6.3 Astra tự kiểm [A01c](reports/A01c-0.1.1.md) trên nền A01b. Mã game đầy đủ `4ab69d5b1e61e51bf90d15f3511eee404492843161046f6337a64d4020a43df2`. Bản sao trong `%LOCALAPPDATA%/EclipseAscension/review/A01c-37d23c49c7a4/verified/release/` khớp 49 file. SHA-256 của `verified/release.sha256` là `aaa5af8bde4378f97b902dcdd7cda1081019e7739b01d8efa235c821b36aa836`.

- `python tools/check.py` đạt **189/189**, stress 60.000 tick và bench smoke. `python tools/playtest.py --smoke` đạt với input giả lập, `pads=0`.
- `contact.gd` đạt **6.144/6.144**, `probe.gd` đạt **9.780/9.780** điểm biên; `interior=0`, `offstage=0`. `transitions.gd` đạt **33/33**. Hash contact và mask khớp P03a.
- Đã chụp 150 cặp ảnh 1280×720 và 33 cặp ảnh 1920×1080 ở ba preset, cùng trace CSV từng tick. Trong 144 mẫu chồng FX có 96 mẫu Tận nhật ở tick 22, 27, 34 và 42. Tỷ lệ pixel viền báo rơi khỏi ngưỡng màu khi dùng Q giảm từ 4,14% xuống 0,064%. Clip tự kiểm có 734 frame ở 60 FPS.
- Đo chồng FX: đỉnh draw 594 ở thường, 591 ở giảm FX và 222 ở preset thấp. Đây là mẫu đo cục bộ, chưa phải benchmark chính thức T11.

**P HOLD, P01 blocked.** A01c đạt tự kiểm đồ họa; còn chờ T01–T06 trực tiếp, tay cầm vật lý, cảm giác camera, âm thanh và người chơi thật.

## Windows · 15/12/2026 · P HOLD

### Ứng viên A01b · `37d23c49c7a4`

GPT-6.3 Astra tự kiểm [Đài Tàn Nhật và dáng báo đòn](reports/A01b-0.1.1.md) trên nền P03a. `python tools/check.py` đạt 179/179, stress 60.000 tick và bench smoke. `python tools/playtest.py --smoke` đạt. Khớp bản sao 47 file, mã game `37d23c49c7a4fdaea13d59fa78777365ae7611573d61692faebf96bbe169c582`.

Đã so 144 cặp ảnh ở ba preset, kiểm 11.568 mẫu chuyển động, đo 432 tư thế nhảy chém và kiểm lại 6.144 ca contact cùng 9.780 điểm biên. Cảnh stress pha II đạt đỉnh 610 draw. Clip dựng, ảnh 720p và 1080p trong `%LOCALAPPDATA%/EclipseAscension/review/A01b-40d962bf3670/`. Còn che một phần mũ ở nhát hai.

### Ứng viên P03a · `40d962bf3670`

GPT-6.3 Astra tự kiểm [P03a](reports/P03a-0.1.1.md) trên nền `4ecb2c6`. Mã game `40d962bf3670da79b49642b6c769cb446ef82c184eb0d0eb189aef64a1432e7a`. Thư mục `%LOCALAPPDATA%/EclipseAscension/review/P03a-4ecb2c6/` chứa bản sao và log. SHA-256 của `release.sha256` là `c4b679c7c6bd0f6102139f8288ced93edf34297643336e7885925bfd4eee2b7a`. Khớp 45 file sau kiểm.

- `python tools/check.py` đạt **172/172**, stress 60.000 tick và bench smoke. Trận kịch bản thắng sau 4.574 tick, còn 100 HP, 18 lần phản và 24 lần trả ấn. `python tools/playtest.py --smoke` đạt trong `../P01-smoke-20261215-224123-798978/game.log` với input giả lập.
- T02 đối chiếu 6.144 mẫu biên và độ cao, hai bản có `contact.csv` trùng hash. Hình báo đủ 9.780 điểm biên ở ba cấu hình. Không còn pixel sáng thừa theo ngưỡng trong `after/mask.csv`.
- T04 và T05 kiểm 33 ca chuyển trạng thái, gồm J → E khi nút sáng cho sáu chiêu ở cả hai chế độ. Lượt [P01](reports/P01-0.1.1.md) trên bản trước ghi hai lần E lúc kho trống. Ứng viên mới có lời nhắc theo vị trí, thời điểm và thiết bị.

**P HOLD, P01 blocked.** Chờ T01–T06 và tay cầm thật trên bản mới. P03 chờ đối chiếu vệt với contact sau P01. P04 chờ ba người chơi thử. Chưa đo trung vị thời gian thắng đầu của người chơi.

### Ứng viên P04a, A01 và P02 · `6eb351713f83`

Mã game đầy đủ `6eb351713f83a3439125219dcfda41e85915ead1a51e4f1ba22ce4d87f8069cc`. Bản sao `release/` trong `%LOCALAPPDATA%/EclipseAscension/review/P04-a6ec626/` khớp 45 file nguồn tại thời điểm kiểm `47cb9b1`. SHA-256 của `release.sha256` là `02a156ae96f35304d8918e98193934dd7153e17925702d85c34940d355550ada`.

- `python tools/check.py` đạt **155/155**, stress 60.000 tick và bench smoke. Trận kịch bản thắng ở 4.574 tick, còn 100 HP, 18 lần phản và 24 lần trả ấn. Xem `release-check.log` và `release-verify.log`.
- `python tools/playtest.py --smoke` đạt trên cùng mã game cho bản `47cb9b1` với seed `1186568725` và `3022938078`. Godot báo `pads=0`. Xem `../P01-smoke-20261215-183816-586874/game.log`.
- [P01](reports/P01-0.1.1.md) ghi nhận một lượt luyện tập với phím và chuột dừng ở tick 2.533. Sau đó đã bổ sung hai mốc bấm và bắt đầu trả ấn cho `tools/playtest.gd`, cập nhật phiếu và smoke trong `tools/playtest.py`. Tự kiểm trong `../P01-echo-47cb9b1/` đạt 10 ca, khớp 97 dòng log gốc và đạt 155/155. Smoke mới đạt trong `../P01-smoke-20261215-213154-267664/game.log` bằng input giả lập.
- P04a chạy 13 chiến thuật × 2 chế độ × 20 seed trên bản cuối. CSV trận là `release-duels.csv`, SHA-256 `e1601718970026dd6ef7aedf5eeb2e9bed395ecc77b18230a3804159823a8139`. Kết quả lặp lại trùng `reward.csv` và `replay.csv`. K, J và J + né có **0/120** chiến thắng trước 5.400 tick. Chi tiết ở [P04a](reports/P04-0.1.1.md).
- [P02](reports/P02-0.1.1.md) đạt 960 ca camera. Khi nhảy chém ở 1,60 m, phần thân và vai nhìn thấy tăng ở 432/432 cặp tư thế. Kết quả đo riêng mũ cũng tăng ở 432/432 cặp. [A01](reports/A01-0.1.1.md) kiểm nhãn trả ấn cùng lúc boss báo đòn và 12 cặp ảnh bật/tắt HUD ở 720p.

### Các ứng viên trước

Ứng viên [P02](reports/P02-0.1.1.md) có mã game `de8578e3f95a` và hash danh sách nguồn `bb2edf5309e3`. Tự kiểm 142/142, stress 60.000 tick, bench smoke và playtest smoke đều đạt. Đã đối chiếu 560 mẫu khi nhảy, 960 ca camera thường và giảm FX, cùng 720 tick của hai clip có input giả lập.

Ứng viên [Q01](reports/Q01-0.1.1.md) có mã game `c9b7995ba8f2` và hash danh sách nguồn `e3eebcc9f821`. Đã kiểm log [trận tập trực tiếp](reports/P01-0.1.1.md) trên A01 kéo dài 38,13 giây. Tự kiểm bản sửa số liệu đạt 140/140, stress 60.000 tick, bench smoke và playtest smoke. Đối chiếu thêm 60.000 tick với A01 cho cùng hash trạng thái. Hai lượt giả lập có hình cùng kết thúc ở tick 1.562 và đấu lại thành công. Chờ thử trực tiếp trên ứng viên mới.

Ứng viên [A01](reports/A01-0.1.1.md) trên nền `05ddb5d` có mã game `3747c0380066`. Bản sao sạch với hash danh sách nguồn `317138e69eec` đạt 126/126, stress 60.000 tick và bench smoke. Kiểm HUD trên ba kích thước cửa sổ, vạch báo đòn qua 144 cặp ảnh và chuỗi phản rồi trả ấn qua clip 60 FPS bằng sự kiện giả lập. `python tools/playtest.py --smoke` đạt. Còn chờ nhận xét T01–T06 và tay cầm thật.

Sau commit đầu `0638437`, [P01](reports/P01-0.1.1.md) đã sửa hai lỗi khi chuyển tay cầm. SHA-256 của `P01-pad.sha256` là `4b5d10b4b4b0f72d445a3e401d3df59cdfabbaf8defc816fcc8a8d244c3e1dc4`. Tự kiểm trên bản sao sạch đạt 115/115. Editor và game chạy có hình. Bàn phím và tay cầm giả lập trùng bốn tick trúng đòn. Log luyện tập trước A01 có phím, chuột và một lần đoạt ấn. Phiếu còn trống.

### Lịch sử trước khi tạo Git

Ứng viên từ ZIP 0.1.1, chưa có Git SHA. SHA-256 của `candidate.sha256` là `e1252f88ab82048100cbd36f7b2d313b4c82c39eee50ebe586c94091d368dfb7`. Danh sách 41 file nguồn, bản sao, log, ảnh và clip nằm ở `%LOCALAPPDATA%/EclipseAscension/review/0.1.1-p-20261215/`. Tự kiểm bằng Godot 4.7.2.stable.official.ed1daf0bf trên Windows 11 x64, RTX 4050 Laptop, Vulkan 1.4.357, driver 32.0.16.2147.

| Báo cáo | Kết quả kỹ thuật | Còn chờ |
|---|---|---|
| [P01](reports/P01-0.1.1.md) | Editor mở bản sao sạch. Main scene chạy có hình. Combo qua với input giả lập. | Bàn phím, chuột và tay cầm thật |
| [P02](reports/P02-0.1.1.md) | Đạt 120 ca camera tĩnh, 72 ca động trong suite và 480 ca riêng. Khóa ngược mất tối đa 14 tick. | Cảm giác xoay và che khuất khi chơi |
| [A01](reports/A01-0.1.1.md) | So 144 cặp ảnh trước và sau sửa HUD. Kiểm chữ có dấu ở 720p, 1080p và cửa sổ 16:10. | Độ rõ của tia mảnh và thời điểm contact |
| [Q01](reports/Q01-0.1.1.md) | `python tools/check.py` đạt 110/110, stress 60.000 tick và bench smoke. Kiểm riêng lỗi ghi và phục hồi backup. | Đổi ngôn ngữ Windows, thiết bị thật và kiểm dài hạn |

PowerShell chặn `tools/windows.ps1 check` vì file chưa ký. Đã chạy trực tiếp bằng Python 3.13.17. Chưa kiểm EXE, benchmark chính thức, âm thanh trực tiếp hoặc playtest. Xem [tiêu chí P](ACCEPTANCE.md) và [bước tiếp theo](SESSION.md).

## Lịch sử bản ZIP trên Linux · 14/12/2026

**Ngày 14/12/2026 · P đang mở · S và M chưa đạt.** Bản 0.1.1 cập nhật quy trình làm việc cho GPT-6.3 Astra High/XHigh. Mã game, bộ kiểm thử Godot và GLB giữ nguyên từ 0.1.0. Đã chạy lại kiểm tra headless từ gói 0.1.1 giải nén sạch. Các quan sát hình học và lỗi đã sửa bên dưới thuộc lần phát triển prototype 0.1.0.

### Đã thực thi

- Godot 4.7.2.stable.official.ed1daf0bf trên Linux x86_64, display headless, renderer dummy. Import và chạy main scene. Bộ tests/suite.gd gồm 50 kiểm tra, trong đó có các ca biên phản/né, nhảy, bổ, phản kích, phase, tập luyện, thắng/thua, save backup, camera và tích hợp trạng thái.
- 60.000 tick stress có seed cố định, kiểm bất biến vị trí, năng lượng và số ấn. Đạt đủ sáu ID đòn trong lần chạy. Kiểm tọa độ chiếu tâm người và boss ở 5 khoảng cách × 3 pitch × 8 yaw. Đây là 120 tình huống khóa tĩnh trong một phép kiểm tra, chưa đánh giá chuyển động hay vật cản.
- Script chọn lệnh dựa trên trạng thái thắng ở 1.285 tick, xấp xỉ 21,4 giây đồng hồ mô phỏng với 100 HP và 3 lần phản. Đây là cảnh báo về chiến thuật mạnh và độ dài trận. Script biết thông tin người thật không có. Không lấy làm thời gian thắng trung bình hoặc điểm chất lượng.
- tools/check.py chạy import, boot, suite và benchmark --smoke. Chế độ smoke không tạo kết quả FPS. tools/notices.gd đã sinh văn bản trên bản Godot cục bộ.
- Đã xuất vị trí mesh cùng camera và xem ảnh dựng hình học bằng Blender 4.3.2 CPU ở đầu trận và cận chiến pha II. Điều chỉnh camera lệch vai và góc kiếm, dựng thử lại. Đây là kiểm tra bố cục của hình học với ánh sáng thay thế. Không có shader Godot, HUD, chuyển động hoặc frame timing trong ảnh này. Không dùng làm ảnh quảng bá.

### Lỗi đã phát hiện và xử lý

- Lần đầu 44/49 kiểm tra đạt. Bản sao dự phòng dùng đường dẫn tương đối sai. Sửa bằng đường dẫn user://, kiểm schema trước khi sao và thử ghi hai lần rồi khôi phục.
- Kỳ vọng thời điểm nhát nối quên 4 tick hit stop. Hai ca không chiến kiểm tên action sau khi action đã kết thúc. Sửa mốc thời gian và dùng số hit cùng mức HP làm bằng chứng. Bổ sung kiểm tra framing sau lần chạy đạt 49.
- Dummy audio còn playback chờ giải phóng khi chạy hàng nghìn tick trong một frame. Cho scene thoát và audio xử lý trước khi đóng test, kiểm lại log. Chưa thể kết luận trò chơi không rò bộ nhớ dài hạn.

### Chưa xác minh và rủi ro tại thời điểm đóng gói

Không có phiên đồ họa Godot hoạt động hoặc Windows export templates ở môi trường tạo gói. Chưa biên dịch shader trên GPU thật, nghe âm, đánh giá tay cầm, thử script PowerShell, EXE, chỉ số CPU/GPU/VRAM/FPS, độ ổn định dài hạn hoặc người chơi. Cần đặc biệt kiểm camera qua tâm, vùng đánh trên không, controller mất kết nối, bàn phím gõ tiếng Việt, cắt chữ, boot shader và 30 rematch. Chưa có rig sản xuất, nhạc hoàn chỉnh, hai boss còn lại, vũ khí thứ hai, 12 skill, nâng cấp hoặc save tiến trình campaign. Không có remote hoặc bản phát hành.

### Quyết định sau khi có bằng chứng

Lâm chọn hướng tạo hình sau turntable có ánh sáng thật, chốt ngưỡng máy tối thiểu và duyệt S. Giữ LICENSE ở trạng thái nội bộ đến khi có quyết định phát hành. Không cần dịch vụ hoặc API trả phí để chạy prototype.

### Kiểm tra tài sản tham chiếu

Đã xuất và đọc lại 3 GLB bằng GLTFDocument của Godot, sau đó import riêng từng file vào Blender 4.3.2 ở chế độ background. Số mesh khớp giữa hai bên. Warden 54, Fallen_Knight_II 86, Sunfall_Arena 317. Đây là số khối hình trong bản mẫu, chưa phải số draw call thực.
