# Eclipse Ascension

Mặt trời đã đứng yên rất lâu. Mười lăm kẻ giữ mười lăm giờ của một ngày. Bạn đánh từng kẻ một, lấy lại từng giờ, cho tới khi trời được tối.

![Sảnh chính: nhân vật đứng trước Kỵ Sĩ Sa Ngã, dưới là cung mười lăm giờ](docs/anh/sanh.jpg)

Game đánh boss 3D góc nhìn thứ ba, chơi một mình, không cần mạng, chạy trên Windows 64-bit. Phiên bản hiện tại là 0.3.0, còn đang làm.

## Đánh thế nào

Đối thủ luôn báo trước khi ra đòn: một vòng khép dần quanh nó, một vùng màu trên sàn và một thanh ở cuối màn hình. Nhấn **F** lúc vòng gần khép, bạn chặn được đòn đó và giữ luôn nó trong tay. Nhấn **E** để ném trả.

![Phản đòn của Rồng Lửa](docs/anh/tran.jpg)

- Vạch đỏ thì phản hoặc né. Vòng vàng sát đất thì nhảy qua.
- Đánh trúng nhiều, đối thủ mất thế và đứng yên một lúc. Đó là lúc đánh mạnh nhất.
- Mang theo ba người và đổi giữa trận. Mỗi người có một nguyên tố, hai nguyên tố khác nhau gặp nhau thì nổ.
- Tám nhân vật, bảy vũ khí, 32 chiêu. Mỗi trận mang bốn chiêu.
- Leo tháp: năm tầng, năm đối thủ, máu không hồi hẳn.

## Phím

| Việc | Bàn phím và chuột | Tay cầm |
|---|---|---|
| Đi, nhìn | WASD, chuột | Cần trái, cần phải |
| Chém, đánh mạnh | J, K hoặc chuột trái, phải | X, Y |
| Nhảy, né | Space, Shift | A, B |
| Phản, giữ để đỡ | F | LB |
| Trả lại đòn đang giữ | E | RB |
| Bốn chiêu | 1 2 3 4 | |
| Chiêu cuối | Q khi thanh vàng đầy | D-pad lên |
| Đổi người, cả ba cùng đánh | C, V, G | |
| Khóa mục tiêu | Tab | Nhấn cần phải |
| Tạm dừng | Esc | Start |

Mọi nút đánh đều đổi được trong **Cài đặt, Phím và tay cầm**. Ở đó còn có trợ lực (đỡ đau hơn, có thêm thời gian để phản), giảm hiệu ứng, tắt rung và chế độ nhẹ máy.

Bí đòn nào thì vào **Tập**, hoặc nhấn **V** ở sảnh để chọn đúng đòn đó. Trong lúc tập bạn không gục được.

![Chọn đối thủ](docs/anh/doi-thu.jpg)

## Chạy từ mã nguồn

1. Tải [Godot 4.7.2 Standard cho Windows](https://godotengine.org/download/archive/4.7.2-stable/).
2. Mở Godot, chọn Import, chọn `project.godot`, bấm F5. Lần đầu mất ít phút để nhập mô hình.

Kiểm tra và đóng gói bằng PowerShell, cần Python 3.10 trở lên và export templates đúng bản 4.7.2:

```powershell
$env:GODOT = 'C:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe'
python tools/check.py
.\tools\windows.ps1 export
```

Bản đóng gói nằm ở `build/windows`. Giữ nguyên cả thư mục, vì mô hình và âm thanh nằm trong `custom_assets` cạnh file EXE.

Muốn dùng nhân vật của riêng bạn thì thả file `.vrm` vào `custom_assets/heroes`. Cách làm từng bước ở [hướng dẫn nhập mô hình](HUONG_DAN_NHAP_ANIME_3D.md).

## Nơi lưu

Tiến trình ở `%APPDATA%\Godot\app_userdata\Eclipse Ascension`, có bản dự phòng `.bak`. Game không gửi gì ra mạng.

## Đọc thêm

- [Chiến đấu](docs/03_COMBAT.md), [đối thủ](docs/04_BOSSES.md), [thiết kế game](docs/01_GDD.md)
- [Kiến trúc](docs/02_TDD.md), [kiểm thử](docs/08_TEST_PLAN.md), [phát hành trên Windows](docs/09_WINDOWS.md)
- [Lịch sử thay đổi](CHANGELOG.md), [tiến độ](planning/SESSION.md), [đóng góp](CONTRIBUTING.md)
- [Giấy phép](LICENSE), [nguồn tài nguyên](docs/NOTICES.md), [mô hình và âm thanh](custom_assets/LICENSES.md)
