# Báo cáo kiểm tra bản nguồn 0.1.1

## Windows · 17/12/2026 · Lâm duyệt S và mở M

Codex (GPT-6) tự kiểm [M06.1](../art_source/M06_1.md) trên cùng game `8500c8b933ca`. Hai bản đạt **513/513** và bench smoke. Bốn lượt ghi hình khớp 2.607 tick với replay headless. Đo riêng phát hiện 22/34 mẫu cổ chân sát sàn vượt 5 cm, cao nhất 48,01 cm khi đảo chiều. Viền còn ở 144/144 ca Q chồng Xuyên nhật. Có frame Low lên 212,257 ms trong lượt mất focus, nguyên nhân chưa xác định. Số đo editor 720p chưa đủ chứng nhận T11. Chưa chấm T15.

Codex (GPT-6) tự kiểm [bản nâng hình ảnh MVP](../art_source/MVP_ART.md) trên `8500c8b933ca` sau M05. Workspace và bản sao sạch đạt **513/513**, bench smoke và P01 smoke. Sáu CSV khớp M05, Xuyên nhật giữ tick 50 ở chế độ thường. Hai GLB bake lại trùng hash. Có clip đối chiếu 720p và ba đoạn đấu tự động trong một clip 1080p. Chi phí hình học tăng. Còn đo FPS thực, rà ngược sáng và lấy ý kiến người chơi. Chưa duyệt M.

Codex (GPT-6) tự kiểm [M05 · Luyện từng chiêu và đấu lại](../art_source/M05.md) trên `243c9c87b528`. Workspace và bản sao sạch đạt **507/507**, bench và P01 smoke. Kiểm 12 chiêu ở hai độ khó, 30 lần đấu lại, 35 ảnh và sáu trận tự động. Sáu CSV khớp M04. Clip cuối có 956 tick chơi. Một lần P01 báo lỗi dù log đủ mốc. Ba lượt chẩn đoán và hai lượt kiểm đầy đủ kế tiếp đạt. Chưa rõ nguyên nhân. Chưa có tay cầm thật hay nghiệm thu M.

Codex (GPT-6) tự kiểm [M04 · Mở khóa và lưu hai bộ trang bị](../art_source/M04.md) trên `0afcc80c71fe`. Workspace và bản sao sạch đạt **445/445**, bench và playtest smoke. Sáu CSV trùng M03. Đạt 34 kiểm tra qua năm tiến trình Godot, gồm thắng ba trận liên tiếp, nạp lại hai bộ, migration v1, file chỉ đọc và chặn ghi lên phiên bản mới. Đã thử thư mục chỉ đọc với locale Godot vi và en. T08 còn đổi ngôn ngữ Windows. Chưa thử tay cầm thật, chưa nghiệm thu M.

Codex (GPT-6) tự kiểm [M03 · Song Nhận và 12 kỹ năng](../art_source/M03.md) trên `21ff9ea9cb0d`. Workspace và bản sao sạch cùng đạt **397/397**, bench và playtest smoke. Đạt 24 cặp tác dụng và giới hạn. Cả 12 trận nền thắng và phát lại khớp 56.432 tick. Sáu trận Kiếm Đơn khớp M02. Đã kiểm menu và HUD với input giả lập. T14 còn mở khóa và migration, chưa có dữ liệu tay cầm thật hay nghiệm thu M.

Codex (GPT-6) tự kiểm [M02 · Nữ Hoàng Băng](../art_source/M02.md) trên `d8b544c50f3d`. Workspace và bản sao sạch đạt **347/347**, bench và playtest smoke. Kiểm 4.096 đường tia, 40.960 điểm so vùng trúng và sáu trận thắng phát lại khớp 33.299 tick. Clip `film/M02-game.avi` đối chiếu đủ 1.093 tick báo tia trong trận 03. Hai CSV hồi quy trận 01 và 02 trùng M01. T14 còn thiếu Song Nhận, các cặp kỹ năng và migration. Chưa có đánh giá người chơi cho trận 03.

[Quyết định S](ACCEPTANCE.md) được ghi sau A04 `f1249b015242`. Codex (GPT-6) tự kiểm [M01](../art_source/M01.md) trên `948fa02e562c` đạt **317/317** trên workspace và bản sao sạch. Có 6.000 lượt chạy thoát, sáu trận thắng phát lại khớp từng tick và 352 ca marker trận 01 giữ nguyên. Đây là phần T14 của Rồng Lửa với vũ khí đầu tiên. S04 còn dang dở. Các hạng mục máy thật và chơi mù còn thiếu vẫn mở.

## Windows · 16/12/2026 · Lâm duyệt P và mở S

[P05](reports/P05-0.1.1.md) ghi quyết định trên `532d8fe197ac`. Lượt P01 dùng phím và chuột tới tick 1.368. Chưa có nhận xét cho từng mục T01–T06, tay cầm thật hay ba người thử P04. Các kết luận HOLD ở những lượt trước phản ánh thời điểm tự kiểm.

### AttackSpec S02 · `96b29ac76215`

Codex (GPT-6) [tự kiểm sáu chiêu](reports/S02-0.1.1.md) đạt **267/267**, stress 60.000 tick, bench và playtest smoke. Tám CSV khớp từng byte với bản Xuyên nhật, gồm 352 ca marker và 152.832 mẫu timing. Dữ liệu thử có contact tick 50 trong clip 49 tick bị từ chối. Hai lượt chạy có hình đạt đủ 296 mẫu mỗi lượt. Bản sao 63 tệp, log và clip nằm ở `%LOCALAPPDATA%/EclipseAscension/review/S02-spec-8836580d1127/`. Chưa kiểm rig GLB mới hay người chơi thật.

### Xuyên nhật S02 · `8836580d1127`

Codex (GPT-6) [tự kiểm cú lao](reports/S02-0.1.1.md) đạt **248/248**, stress 60.000 tick, bench và playtest smoke. Ở 15 m, bước lớn nhất giảm từ 13 m xuống 1,625 m. Phản ở tick 50, né ngang từ tick 47 và Q hủy đòn khi chuyển pha đều đạt. Đã đối chiếu 152.832 mẫu, 6.144 ca contact và 672 ca sát rìa. Xem `%LOCALAPPDATA%/EclipseAscension/review/S02-89ab85e39eb2/after/S02.avi`. Hai lượt mở cửa sổ đầu không ghi được mẫu, một lượt có `signal 11` trong `nvoglv64.dll`. Đã quay được từ workspace sau khi kiểm bản sao sạch. Chưa rõ nguyên nhân.

### Điều khiển S01 · `89ab85e39eb2`

GPT-6.3 Astra [tự kiểm S01](reports/S01-0.1.1.md) đạt **228/228**, stress 60.000 tick và playtest smoke. Đạt 30 lần đấu lại, đổi tay cầm giả lập giữa combo, khôi phục sau mất focus và nạp lại cấu hình ở tiến trình mới. Đã sửa tự đi và xoay khi cần còn lệch trên tay cầm cũ và ngay biên vùng chết. Đối chiếu 31.584 tick mặc định với P05 khớp từng byte. Clip dàn dựng 668 khung hình ở 60 FPS và bản sao nguồn tại `%LOCALAPPDATA%/EclipseAscension/review/S01-532d8fe197ac/`. Chưa thử tay cầm vật lý.

### Công cụ P01b · `532d8fe197ac`

GPT-6.3 Astra tự kiểm [đánh dấu bằng F6 hoặc L3](reports/P01-0.1.1.md). Trước sửa, F6 làm đổi gợi ý thiết bị hai lần. Bản cuối ghi 18 mốc trong sáu trận với 0 thay đổi trạng thái khi đánh dấu. Khớp 38 dòng mốc, sự kiện và kết quả giữa headless và cửa sổ 1280×720. Phiếu giữ ghi chú có sẵn và 12 ô đánh giá trống. Log 40 ca phòng thủ và 10 ca trả ấn khớp P01a. `python tools/check.py` đạt **203/203**, stress 60.000 tick và bench smoke. `python tools/playtest.py --smoke` đạt. Bản sao và phiếu giả lập nằm trong `%LOCALAPPDATA%/EclipseAscension/review/P01-marks-532d8fe197ac/`. Chờ người chơi đánh giá T01–T06.

### Công cụ P01a · `532d8fe197ac`

GPT-6.3 Astra tự kiểm [log phòng thủ P01a](reports/P01-0.1.1.md). Trong 49 file đối chiếu với P03b, chỉ `tools/playtest.gd` và `tools/playtest.py` đổi. `python tools/check.py` đạt **203/203**, stress 60.000 tick và bench smoke. `python tools/playtest.py --smoke` đạt với LB giả lập bắt đầu phản rồi bị sóng ngắt ở tick 3.

Trước sửa, bỏ qua phản và bấm sau khi trúng cho cùng log sự kiện. Sau sửa, đạt 40/40 tình huống trên phím và tay cầm giả lập, khớp 90 dòng sự kiện và 40 kết quả. Hồi quy 10 ca trả ấn theo thời gian thực không có cảnh báo. Lượt tăng tốc trên bản trước báo đối tượng âm thanh khi thoát. Xem `%LOCALAPPDATA%/EclipseAscension/review/P01-defense-532d8fe197ac/`. P01 vẫn chờ phiếu T01–T06 và tay cầm vật lý.

### Ứng viên P03b · `532d8fe197ac`

GPT-6.3 Astra tự kiểm [dáng và vệt kiếm boss](reports/P03b-0.1.1.md) trên nền A01d. `python tools/check.py` đạt **203/203** ở thư mục làm việc và bản sao sạch, stress 60.000 tick, bench smoke. `python tools/playtest.py --smoke` đạt với `pads=0`. Một lượt suite riêng báo còn 11 object khi thoát. Cả năm lượt có log chi tiết và hai lượt `check.py` không lặp lại cảnh báo.

- So 152.832 mẫu trước và sau, các cột combat đã chọn trùng nhau. Ở 1.392 lần ra đòn, số ca lệch trục giảm từ 576 xuống 0. Vệt kiếm bị bỏ lại lúc khựng giảm từ 304/400 xuống 0/400. Đạt 240 ca gián đoạn hoặc đánh cùng lúc và 672 ca Xuyên nhật sát rìa.
- Kiểm lại 6.144 ca contact, 9.780 điểm biên và 33 ca chuyển trạng thái. Bàn phím và tay cầm giả lập cho kết quả combat trùng nhau ở 15.792 tick mỗi thiết bị. Đã lưu 190 cặp ảnh, hai clip 841 frame ở 60 FPS và bản sao 49 file trong `%LOCALAPPDATA%/EclipseAscension/review/P03b-1ad8709a2239/`.

P01 chờ T01–T06 trực tiếp. Ưu tiên xem nhịp Xuyên nhật đưa boss tới đích trong một tick, góc nhìn sát rìa và Hồi kiếm sau né ngang.

### Ứng viên A01d · `1ad8709a2239`

GPT-6.3 Astra tự kiểm [HUD khi dùng Tận nhật](reports/A01d-0.1.1.md) trên nền `541ab42`. `python tools/check.py` đạt **193/193**, stress 60.000 tick và bench smoke. `python tools/playtest.py --smoke` đạt, `pads=0`. Cảnh báo 11 object khi thoát ở một lượt trên bản cũ chưa lặp lại khi chạy riêng và trên ứng viên.

Trong 480 cặp tư thế Q, phần mũ bị HUD che giảm từ 745.809/1.705.791 pixel xuống 0. Đã đối chiếu 126 trạng thái với mỗi bộ ảnh 720p, 1080p và cửa sổ 16:10. Cả 333 mẫu đang báo đòn khớp độ dài thanh. Xem ảnh, clip 60 FPS và bản sao 49 file ở `%LOCALAPPDATA%/EclipseAscension/review/A01d-541ab42/`. P01 chờ Lâm đánh giá T01–T06.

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
