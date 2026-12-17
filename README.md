# ECLIPSE · ASCENSION

**Full 3D Stylized Fantasy · Third-person Arena Boss Rush · Windows x64 · chơi đơn offline**

Một hiệp sĩ đã đóng đinh mặt trời giữa bầu trời. Bạn có một thanh kiếm và khả năng lấy cắp đòn đánh ngay lúc nó chạm tới mình. Hãy thử nhảy qua vòng sóng vàng, cướp ấn rồi dùng chính nó để phá giáp kỵ sĩ.

**0.1.1 · Prototype chiến đấu.** Bản nguồn Godot có ba trận, hai vũ khí và 12 kỹ năng để thử. Chưa có bản EXE hay chứng nhận GPU. Cổng M chưa nghiệm thu. Dự án Full 3D do GPT-6.3 Astra (High hoặc XHigh) chủ trì. Xem [các đòn và cách đối phó](docs/04_BOSSES.md).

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
| Kỹ năng chủ động I / II | Z / X | D-pad trái / phải |
| Đấu / luyện tập | Enter / T | Start / Y ở sảnh |
| Mở Điều khiển ở sảnh hoặc lúc tạm dừng | C | X |
| Di chuyển / nhìn | WASD / chuột | Cần trái / phải |
| Khóa hoặc tự do 360° | Tab | Nhấn cần phải |
| Chém / nặng | J / K hoặc chuột trái / phải | X / Y |
| Nhảy / lướt | Space / Shift + hướng | A / B |
| Phản, giữ để đỡ | F | LB |
| Dùng ấn / Tận nhật | E / Q | RB / D-pad lên |
| Tạm dừng / về sảnh | Esc / M khi tạm dừng hoặc có kết quả | Start / Back |
| Đấu lại | R | A ở kết quả |
| Trợ lực | G ở sảnh | Dùng bàn phím |
| Giảm FX / rung / âm / cấu hình thấp | F1 / F2 / F3 / F4 tại sảnh hoặc tạm dừng | Dùng bàn phím |
| Thống kê nhanh | F5 trong cửa sổ game | Dùng bàn phím |

**Trang bị** bằng **B** ở sảnh. Dùng ↑ ↓ chọn ô, ← → đổi vũ khí hoặc kỹ năng, Enter / A áp dụng. Thử Song Nhận bằng cách nhảy, chém hai lần và giữ hướng ngang khi chém nhát thứ hai. Hai ô chủ động và hai ô nội tại có thể để trống. Dấu vàng báo kỹ năng cần trận khác. Nếu đã đổi nút, xem phím kỹ năng thực tế trên HUD. [Bảng kỹ năng](art_source/M03.md) có ví dụ cho cả hai vũ khí.

Trang bị giữ trong phiên và khi đấu lại. V1 chỉ lưu kỷ lục trận Kỵ Sĩ với Kiếm Đơn và bốn ô trống. Mở khóa và lưu hai bộ trang bị thuộc M04.

**Đổi nút** bằng **C** hoặc **X** ở sảnh hoặc khi tạm dừng. Chọn dòng bằng ↑ ↓ hoặc D-pad, nhấn **Enter / A** rồi bấm nút mới trên thiết bị muốn đổi. Cũng có thể nhấp vào dòng. Nút đã dùng sẽ đổi chỗ với nút cũ. **Delete** bỏ phím tắt chuột. **Esc / Back** hủy thao tác hoặc quay lại. Lối tắt của menu luôn cố định.

**Vùng chết** là khoảng lệch nhỏ quanh tâm cần mà game bỏ qua. Dùng ← → trên hai dòng cuối trước mục khôi phục để chỉnh từng cần từ 5% đến 50%. Mặc định là 20%. Nếu cần đang nghiêng lúc tiếp tục hoặc kết nối lại, thả về giữa rồi đẩy lại. Game tự lưu nút và hai vùng chết vào `user://eclipse-v1.cfg.controls.cfg` cùng bản dự phòng `.bak`. Lượt thử P01 dùng thư mục riêng.

Khi khóa, chuột chỉ ngẩng/cúi. Tắt khóa để xoay tự do. Kiếm chém theo hướng nhân vật. Tận nhật cần 100 năng lượng. Mỗi lần bấm là một lệnh, không tự đánh khi giữ. Tập luyện giữ tối thiểu 1 HP, không tính kỷ lục. Bản lưu ở `user://eclipse-v1.cfg` và `.bak`. Trên Windows thường là `%APPDATA%\Godot\app_userdata\Eclipse Ascension`. Sao lưu cả hai trước khi thử dữ liệu hỏng.

**Dư Ảnh** đánh dấu ấn mới nhất bằng hình thoi viền đôi. Sau khi đoạt ấn, dùng **J / X** để phản kích mà vẫn giữ ấn. Khi nút **E / RB** sáng, bạn có thể trả ấn. Nếu vừa phản đúng nhịp bằng **F / LB**, hãy trả ấn khi kỵ sĩ còn sơ hở để gây thêm 16 sát thương. Trong luyện tập, góc dưới bên phải giải thích tác dụng của từng loại ấn.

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
