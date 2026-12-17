# Tiến độ GPT-6.3 Astra · 0.1.1

**16/12/2026 · [Lâm đã duyệt P](reports/P05-0.1.1.md) · S02 đang làm.** Bản được duyệt có mã game `532d8fe197ac`. Ứng viên AttackSpec có mã `96b29ac76215`. A01d, P03b, P01a, P01b, P05, S01 và S02 chưa commit trên nền `541ab42`. Xem [bằng chứng](VERIFICATION.md).

## Đã tự kiểm

- [S02 · AttackSpec](reports/S02-0.1.1.md) · Codex (GPT-6) chuyển sáu chiêu sang Resource và giữ nhát nối 9 tick. Đạt 267/267. Cả tám CSV đều khớp với `8836580d1127`, gồm 352 ca marker và 20.720 tick. Đã thử 11 ca dữ liệu sai. Bằng chứng tại `%LOCALAPPDATA%/EclipseAscension/review/S02-spec-8836580d1127/`.
- [S02 · Xuyên nhật](reports/S02-0.1.1.md) · Codex (GPT-6) tự kiểm đạt 248/248. Ở 15 m, boss lao tám bước 1,625 m, vẫn phản được ở tick 50 và né ngang từ tick 47. Q hủy đòn khi chuyển pha. Clip và 55 tệp nguồn ở `%LOCALAPPDATA%/EclipseAscension/review/S02-89ab85e39eb2/`. Cần theo dõi lỗi khởi động Vulkan và cảm giác khi đi ngang sát rìa.
- [S01](reports/S01-0.1.1.md) · Nhấn C hoặc X ở sảnh hoặc khi tạm dừng để đổi nút và vùng chết từng cần. Đạt 228/228, 30 lần đấu lại, kiểm mất focus, ngắt và thay tay cầm giả lập, nạp cấu hình ở tiến trình mới. Khớp 31.584 tick với P05. Clip `%LOCALAPPDATA%/EclipseAscension/review/S01-532d8fe197ac/clip/S01.avi` và bản sao `release/` gồm 55 tệp. Còn thiếu tay cầm thật.
- [P01b](reports/P01-0.1.1.md) · Nhấn F6 hoặc nhấn cần trái (L3) lúc chơi hoặc tạm dừng để đánh dấu. Sau khi đóng game, `phieu.md` có số trận, tick, chiêu đang báo và đòn gần nhất. 18 mốc giả lập trong sáu trận khớp giữa headless và cửa sổ 1280×720. Đạt 203/203 và playtest smoke. Bản sao 49 file ở `%LOCALAPPDATA%/EclipseAscension/review/P01-marks-532d8fe197ac/release/`.
- [P01a](reports/P01-0.1.1.md) · Log thử ghi riêng lúc bấm phòng thủ và lúc bắt đầu phản. Đạt 40 tình huống, khớp 130 dòng sự kiện và kết quả với bản trước. Đối chiếu 10 tình huống trả ấn, chỉ thứ tự tiêu đề trận 9 và lần bấm RB ở tick 0 thay đổi. `python tools/check.py` đạt 203/203, playtest smoke đạt. Bằng chứng ở `%LOCALAPPDATA%/EclipseAscension/review/P01-defense-532d8fe197ac/`.
- [P03b](reports/P03b-0.1.1.md) · Sửa dáng Xuyên nhật, Hồi kiếm và vệt kiếm khi khựng hoặc ngắt đòn. Trong 1.392 lần ra đòn, số ca lệch trục giảm từ 576 xuống 0, số vệt bị bỏ lại từ 304 xuống 0. Đạt 240 ca ngắt hoặc trùng đòn, 672 ca Xuyên nhật ở rìa và 203/203 test. Xem `Contact-before-after.png` và `clip/after.avi` ở `%LOCALAPPDATA%/EclipseAscension/review/P03b-1ad8709a2239/`. Cú lao xa vẫn đưa boss tới đích trong một tick. Cảnh báo 11 object ở một lượt suite riêng chưa rõ nguyên nhân.
- [A01d](reports/A01d-0.1.1.md) · HUD boss sang góc trên trái. Khi dùng Q, số tư thế có HUD che mũ giảm từ 360/480 xuống 0/480. Thanh đếm đúng ở 333 mẫu. `python tools/check.py` đạt 193/193, `python tools/playtest.py --smoke` đạt. Xem `Q-before-after.png` và `clip/Eclipse-HUD.avi` trong `%LOCALAPPDATA%/EclipseAscension/review/A01d-541ab42/`. Một cảnh báo ObjectDB trên bản cũ chưa tái hiện khi chạy riêng.
- [A01c](reports/A01c-0.1.1.md) · `python tools/check.py` đạt 189/189 và `python tools/playtest.py --smoke` đạt. Chém, lao, phản, ba loại Dư Ảnh và Tận nhật có nét riêng. Vệt lấy đà tắt khi chạm hoặc bị ngắt. Kiểm 6.144 ca contact, 9.780 điểm biên, 33 ca chuyển trạng thái và 183 cặp ảnh. Trong 24 mẫu Q ở tick 22, số pixel viền báo rơi khỏi ngưỡng màu giảm từ 2.672 xuống 19. Xem clip tại `%LOCALAPPDATA%/EclipseAscension/review/A01c-37d23c49c7a4/verified/showcase/Eclipse-FX.avi`.
- [A01b](reports/A01b-0.1.1.md) · `37d23c49c7a4` đạt 179/179 và playtest smoke. Đã làm lại Đài Tàn Nhật, giáp, áo choàng và cánh pha II. Sáu dáng lấy đà khác nhau. Đo 432 tư thế nhảy chém, mũ vẫn bị che một phần khi đánh nhát hai. Bản sao và clip trong `A01b-40d962bf3670/`.
- [P03a](reports/P03a-0.1.1.md) · Thay vòng chồng lấn bằng một viền bám vùng trúng và cắt tại mép sân. Đạt 9.780 điểm biên trên ba cấu hình. Cả 6.144 ca contact trùng bản trước. HUD hướng dẫn phản, vượt sóng và giải thích E/RB khi thiếu ấn. Đạt 33 ca chuyển trạng thái, gồm J rồi E khi nút sáng ở cả hai chế độ.
- [P04a](reports/P04-0.1.1.md) · Trước sửa, chỉ K thắng sau 20,98 giây ở chế độ tiêu chuẩn. Đã chỉnh sát thương và thế, rút ngắn thời gian tiếp cận, thay đổi thứ tự đòn theo seed và thưởng E sau phản. Trong 520 trận, nhóm chỉ K, chỉ J và J + né có 0/120 trận thắng dưới 90 giây. Bot phản và trả ấn thắng 20/20 ở mỗi chế độ. Chưa có trung vị thời gian thắng đầu của người chơi.
- [A01](reports/A01-0.1.1.md) · Nhãn xanh ngọc “Dư Ảnh · Trảm nguyệt” tách khỏi chiêu boss. Gợi ý J/X giải thích phản kích không tốn ấn. Hai bảng góc cao 96 px ở 720p. Khi boss lấy đà, cả 12 cặp ảnh bật/tắt HUD đều giữ vùng giữa đáy màn hình thông thoáng.
- [P02](reports/P02-0.1.1.md) · Chỉnh góc vai và tách vệt hai nhát chém. Ở 1,60 m, tỷ lệ nhìn thấy thân và vai tăng trong 432/432 cặp tư thế, mũ cũng tăng trong 432/432 cặp. Mặt boss vẫn bị che một phần khi chém. Đạt 960 ca camera mở rộng. Khi khóa ngược, điểm đo trên boss ra ngoài vùng theo dõi tối đa 14 tick.
- [P01](reports/P01-0.1.1.md) · Cùng mã game `6eb351713f83`. Trên `47cb9b1`, vượt sóng ở tick 262 và phản kích giữ ấn ở tick 274, tạm dừng ở tick 2.533. Trên `4ecb2c6`, seed `2578540292`, bấm E sau tick 286 và 301 đều khi kho trống. Tạm dừng ở tick 2.600. Cả hai lượt đều ghi phím và chuột, `pads=0`. Mỗi phiếu T01–T06 còn 12 ô `NOT RUN`.
- [Q01](reports/Q01-0.1.1.md) · Tách số lần đánh trúng và nhận đòn, lưu chiêu đầu tiên cần giữ mạng. Ghi đúng đòn khi hai bên trúng cùng tick và lượng HP thực mất hoặc hồi. `python tools/check.py` đạt 140/140, stress 60.000 tick và bench smoke. Đối chiếu riêng 60.000 tick với A01 cho hai trace trùng hash. Đã kiểm đấu lại, 30 ảnh HUD và hai clip tự động 60 FPS.

Chưa kiểm âm thanh trực tiếp, EXE, benchmark chính thức hay độ ổn định dài hạn. M chưa mở.

## Bước tiếp theo

S02 còn kiểm lại khi thay rig. Bước tiếp theo là rig GLB và cặp động tác trảm, phản mẫu của A02. Giữ `96b29ac76215` làm mốc. Đối chiếu contact thực với marker khi có clip mới, kiểm T10 và chạy lại T01, T02, T04. Cổng S vẫn HOLD.

P01 vẫn `blocked`. Lượt `P01-20261216-170020-195790/` đã đóng ở tick 1.368, phím và chuột, `pads=0`. Còn thiếu nhận xét [T01–T06](../docs/08_TEST_PLAN.md) và tay cầm thật. Ưu tiên T02 khi bước ra vào mép đòn, T04 khi né ngang rồi phản, T05 khi đoạt ấn rồi dùng J → E lúc nút sáng, T06 ở sát biên với F1.

P03 chờ P01 để đối chiếu contact của đòn lao và vùng trúng trên không. P04 chờ P03 và ba người chơi thử. Cần đánh giá sức đòn thường, khả năng tự đoạt và trả ấn.

## Cập nhật khi kết thúc phiên

Ghi ngày, mã việc, phiên bản nguồn, thay đổi và lý do. Nêu lệnh thật, kết quả trước/sau và nơi có bằng chứng. Liệt kê lỗi còn mở, phần chưa chạy và quyết định còn chờ. Chốt một bước tiếp theo có thể thực thi. Ghi chi tiết kiểm tra theo SELF_REVIEW.md.
