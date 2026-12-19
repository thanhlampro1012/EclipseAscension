# ECLIPSE · ASCENSION

**Full 3D Stylized Fantasy · Third-person Arena Boss Rush · Windows x64 · chơi đơn offline**

Một hiệp sĩ đã đóng đinh mặt trời giữa bầu trời. Bạn có một thanh kiếm và khả năng lấy cắp đòn đánh ngay lúc nó chạm tới mình. Hãy thử nhảy qua vòng sóng vàng, cướp ấn rồi dùng chính nó để phá giáp kỵ sĩ.

**0.1.1 · Prototype chiến đấu.** Bản nguồn Godot có ba trận, hai vũ khí, 12 kỹ năng trang bị và [bốn võ kỹ](art_source/M06_Arts.md). Đã xuất và [đo bản Windows x64 cục bộ](art_source/M06_8.md) trên RTX 4050 Laptop. Chưa chốt cấu hình tối thiểu. Cổng M chưa nghiệm thu. Dự án Full 3D do GPT-6.3 Astra (High hoặc XHigh) chủ trì. Xem [các đòn và cách đối phó](docs/04_BOSSES.md).

**Bắt đầu phát triển** bằng [một prompt duy nhất](START_HERE.md). Dùng lại cùng prompt để tiếp tục phiên sau. Chạy `python tools/next_task.py` để xem thứ tự công việc.

## Chạy lần đầu trên Windows

1. Giải nén toàn bộ. Tải [Godot 4.7.2 Standard x86_64](https://godotengine.org/download/archive/4.7.2-stable/). Chơi trong editor chưa cần Export Templates hoặc Python. Ưu tiên driver hỗ trợ Forward+.
2. Mở Godot → Import → chọn `project.godot` ở cùng thư mục README → Edit → F5. Bấm vào cửa sổ trò chơi. Nếu báo lỗi, giữ lại log của tab Output và Debugger.
3. Nhấn **T** luyện tập. Di chuyển tới gần bằng W. Bấm J ba lần theo nhịp. Khi thanh báo đòn đỏ sắp đầy, bấm F rồi J. Thử E khi boss chuẩn bị ra chiêu kế tiếp. Thử Space → J → J → K. Esc xem lại phím. M ở màn tạm dừng về sảnh, Enter vào trận có tính thành tích.
4. Để tiếp tục phát triển, mở [START_HERE.md](START_HERE.md). Trạng thái và giới hạn ở [báo cáo kiểm tra](planning/VERIFICATION.md).

| Hành động | Phím / chuột mặc định | Tay cầm mặc định, cần thử máy thật |
|---|---|---|
| Chọn Kỵ Sĩ / Rồng Lửa / Nữ Hoàng Băng ở sảnh | 1 / 2 / 3 | D-pad trái / phải / lên |
| Trang bị ở sảnh | B | B |
| Đổi bộ / đổi thứ tự trả ấn trong Trang bị | Tab / F | RB / Y |
| Ưu tiên ấn mới / cũ sau khi thắng | ← / → | D-pad trái / phải |
| Kỹ năng chủ động I / II | Z / X | D-pad trái / phải |
| Đấu / tập cả trận | Enter / T | Start / Y ở sảnh |
| Học đoạt ấn tại sảnh Kỵ Sĩ | H | RB |
| Chọn chiêu ở sảnh, khi tạm dừng tập hoặc có kết quả tập | V | LB |
| Tập chiêu vừa khiến bạn thua | V rồi Enter | LB rồi A |
| Mở Cài đặt ở sảnh hoặc lúc tạm dừng | C | X |
| Chỉnh nhạc, giao chiến, môi trường và giao diện | C rồi Tab, ↑ ↓ chọn nhóm, ← → chỉnh 10% | X rồi RB, dùng D-pad |
| Di chuyển / nhìn | WASD / chuột | Cần trái / phải |
| Khóa hoặc tự do 360° | Tab | Nhấn cần phải |
| Chém / nặng | J / K hoặc chuột trái / phải | X / Y |
| Nhảy / lướt | Space / Shift + hướng | A / B |
| Phản, giữ để đỡ | F | LB |
| Võ kỹ nhanh / mạnh khi đang đỡ | Giữ F rồi J / K | Giữ LB rồi X / Y |
| Dùng ấn / Tận nhật | E / Q | RB / D-pad lên |
| Tạm dừng / về sảnh | Esc / M khi tạm dừng hoặc có kết quả | Start / Back |
| Đấu lại | R | A khi tạm dừng hoặc có kết quả |
| Trợ lực | G ở sảnh | X rồi LB, chọn Trợ lực và nhấn A ở sảnh |
| Giảm FX / rung / âm / cấu hình thấp | F1 / F2 / F3 / F4 hoặc C rồi F6 | X rồi LB, dùng D-pad và A |
| Thống kê nhanh | F5 trong cửa sổ game | Dùng bàn phím |

**Thử võ kỹ** khi đứng trên đất. Giữ F đến khi thấy tên chiêu, tiếp tục giữ rồi bấm J hoặc K. Kiếm Đơn có Lưu Tinh lao tới và Triều Nguyệt phá thế. Song Nhận có Ảnh Bộ lách sang bên (chọn hướng bằng A hoặc D) và Song Thực chém chéo. J dùng 20 năng lượng, K dùng 45. Khi còn cơ hội phản kích, J ưu tiên phản kích miễn phí. Đánh hụt vẫn tốn năng lượng. Có thể giữ đủ 100 cho Q Tận nhật. Để tắt lia máy khi dùng chiêu, tắt rung bằng F2 hoặc bật Giảm FX bằng F1.

**Trang bị** bằng **B** ở sảnh. Dùng ↑ ↓ chọn ô, ← → đổi vũ khí hoặc kỹ năng, Enter / A áp dụng. Thử Song Nhận bằng cách nhảy, chém hai lần và giữ hướng ngang khi chém nhát thứ hai. Hai ô chủ động và hai ô nội tại có thể để trống. Dấu vàng báo kỹ năng cần trận khác. Nếu đã đổi nút, xem phím kỹ năng thực tế trên HUD. [Bảng kỹ năng](art_source/M03.md) có ví dụ cho cả hai vũ khí.

**Mở khóa** bằng cách thắng ở Tiêu chuẩn hoặc Trợ lực. Thắng Kỵ Sĩ để mở Rồng Lửa. Thắng Rồng Lửa để mở Song Nhận và Nữ Hoàng Băng. Thắng Nữ Hoàng để có đủ 12 kỹ năng. Có thể xem trước sân bị khóa. Trận tập không mở thưởng.

**Lưu hai bộ** bằng Enter hoặc A trong Trang bị. Tab hoặc RB chuyển bộ đang chỉnh. Khi áp dụng, cả hai bộ được lưu và bộ đang xem sẽ được dùng khi đấu. Esc hoặc B trên tay cầm hủy cả hai bản nháp. Sau khi thắng Kỵ Sĩ, mỗi bộ được chọn trả ấn mới nhất hoặc cũ nhất trước. Dùng F hoặc Y để đổi miễn phí. Kỷ lục gốc của Kỵ Sĩ dùng Kiếm Đơn, bốn ô trống và ấn mới nhất trước. Bộ khác tính vào kỷ lục tùy chọn.

**Đổi nút** bằng **C** hoặc **X** ở sảnh hoặc khi tạm dừng. Chọn dòng bằng ↑ ↓ hoặc D-pad, nhấn **Enter / A** rồi bấm nút mới trên thiết bị muốn đổi. Cũng có thể nhấp vào dòng. Nút đã dùng sẽ đổi chỗ với nút cũ. **Delete** bỏ phím tắt chuột. **Esc / Back** hủy thao tác hoặc quay lại. Lối tắt của menu luôn cố định.

**Vùng chết** là khoảng lệch nhỏ quanh tâm cần mà game bỏ qua. Dùng ← → trên hai dòng cuối trước mục khôi phục để chỉnh từng cần từ 5% đến 50%. Mặc định là 20%. Nếu cần đang nghiêng lúc tiếp tục hoặc kết nối lại, thả về giữa rồi đẩy lại. Game tự lưu nút và hai vùng chết vào `user://eclipse-v1.cfg.controls.cfg` cùng bản dự phòng `.bak`. Lượt thử P01 dùng thư mục riêng.

Khi khóa, chuột chỉ ngẩng/cúi. Tắt khóa để xoay tự do. Kiếm chém theo hướng nhân vật. Tận nhật cần 100 năng lượng. Mỗi lần bấm là một lệnh, không tự đánh khi giữ. Tập luyện giữ tối thiểu 1 HP, không tính kỷ lục.

**Hồ sơ** ở `user://eclipse-v2.cfg` và `.bak`. Trên Windows thường là `%APPDATA%\Godot\app_userdata\Eclipse Ascension`. Khi chưa có v2 hợp lệ, game đọc v1 và tạo v2 ở lần lưu tiếp theo. Bản v1 và file điều khiển được giữ nguyên khi chuyển. Nếu gặp phiên bản mới hơn, game cảnh báo và chỉ giữ thay đổi hồ sơ trong phiên. Xem [chi tiết khôi phục](docs/adr/006_PROGRESSION.md).

**Học đoạt ấn** tại sảnh Kỵ Sĩ bằng **H / RB**. Đợi thanh báo Trảm nguyệt vào ô cuối rồi nhấn **F / LB**. Nhấn **J / X** để phản kích mà vẫn giữ ấn. Khi nút **E / RB** sáng, bạn có thể trả ấn. Nếu Kỵ Sĩ còn sơ hở sau khi phản, trả ấn gây thêm 16 sát thương. Bài học dùng nút bạn đã gán và không tính kỷ lục. Rời bài bằng **Esc rồi M** hoặc **Start rồi Back**. Có thể vào thẳng trận bằng **Enter / Start** ở sảnh.

**Dư Ảnh** hiện loại từng ấn ở góc dưới phải. **Kế tiếp** là ấn sẽ dùng. Khi đầy, **Sắp mất** đánh dấu ấn đầu tiên sẽ bị đẩy ra nếu đoạt thêm. Nếu ưu tiên trả ấn cũ, cả hai dấu có thể nằm cùng một ô. Xem [ảnh bài học và HUD](art_source/M06_7.md).

**Tập từng chiêu** bằng **V / LB** sau khi chọn boss đã mở. Dùng ↑ ↓ hoặc D-pad, đọc thời gian báo và gợi ý, rồi nhấn **Enter / A**. Có thể nhấp vào dòng và nút bắt đầu. Muốn tập Xuyên nhật, chọn Kỵ Sĩ rồi bấm **V → ↓ → ↓ → Enter**. Khi tạm dừng tập hoặc xem kết quả tập, dùng **V / LB** để chọn lại. Xác nhận sẽ bắt đầu trận mới. **Esc / B** quay lại. Đấu lại giữ chiêu đã chọn. Chọn **Cả trận** để boss ra đòn như bình thường.

**Kết quả luyện tập** tách số lần đánh trúng và số lần nhận đòn. Nếu một đòn đủ làm bạn hết máu, game giữ lại 1 HP. Cuối trận, bạn sẽ thấy tên chiêu đầu tiên khiến game phải giữ mạng, thời điểm và cách tránh. Với Vỡ vành nhật, thử nhấn **Space / A** khi thanh báo đầy một nửa để nhảy qua sóng và đoạt ấn.

## Kiểm thử và build nội bộ

Để thử điều khiển [P01](planning/reports/P01-0.1.1.md), chạy `python tools/playtest.py` ở thư mục gốc. Nhấn **T** hoặc **Y** ở sảnh để luyện tập. Thử T01–T06 theo `phieu.md` trong thư mục mà lệnh in ra. Mỗi lượt có save riêng và `game.log` trong `%LOCALAPPDATA%\EclipseAscension\review\P01-…`. Nếu thiếu tay cầm, có thể thử ngay phần phím và chuột.

Trong lượt thử, nhấn **F6** hoặc **nhấn cần trái (L3)** để đánh dấu một tình huống cần xem lại. Có thể tạm dừng rồi đánh dấu. Sau khi đóng game, xem bảng cuối `phieu.md` để biết số trận, tick, chiêu đang báo và đòn gần nhất boss đã ra. Ghi điều bạn thấy vào dòng tương ứng và đánh giá các mục đã thử. `python tools/playtest.py --smoke` tự kiểm công cụ và không tạo phiếu.

Trong PowerShell ở thư mục gốc, đặt đường dẫn thật tới bản console của Godot. Có thể dùng trực tiếp Godot nếu máy không cho chạy script PowerShell.

```powershell
$env:GODOT = 'C:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe'
& $env:GODOT --headless --script tests/suite.gd
python tools/check.py
.\tools\windows.ps1 bench
.\tools\windows.ps1 low
.\tools\windows.ps1 export
```

Python 3.10+ cho kiểm tra tổng hợp, chỉ dùng thư viện chuẩn. Export cần template Standard **đúng 4.7.2** qua Editor → Manage Export Templates. Preset Windows x64 có sẵn. Giữ EXE, PCK và các notice cạnh nhau. Bản build cục bộ không tự upload. Đọc [hướng dẫn Windows](docs/09_WINDOWS.md) trước khi thử phát hành.

## Đọc theo mục tiêu

Ba mô hình tĩnh 3D ở `art_source/` mở được bằng Blender. Đọc phần cuối docs/05_ART.md trước khi thay đổi.

- [Lý do chọn hướng đi](docs/00_RESEARCH.md) · [Thiết kế game](docs/01_GDD.md) · [Thiết kế kỹ thuật](docs/02_TDD.md)
- [Chiến đấu](docs/03_COMBAT.md) · [Kịch bản boss](docs/04_BOSSES.md) · [Art và quy trình asset](docs/05_ART.md)
- [VFX, camera và âm thanh](docs/06_PRESENTATION.md) · [Hiệu năng](docs/07_PERFORMANCE.md) · [Kiểm thử](docs/08_TEST_PLAN.md)
- [Roadmap](planning/ROADMAP.md) · [Backlog](planning/BACKLOG.csv) · [Nghiệm thu](planning/ACCEPTANCE.md) · [Giấy phép](planning/ASSET_REGISTER.csv)
- [Quy ước](AGENTS.md) · [Tiến độ](planning/SESSION.md) · [Tự rà soát](planning/SELF_REVIEW.md) · [Quyết định](docs/adr/000_DIRECTION.md) · [Lịch sử](CHANGELOG.md)
