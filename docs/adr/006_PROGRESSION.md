# ADR 006 · Hồ sơ v2, mở khóa và thứ tự trả ấn

Ngày 17/12/2026. Lâm cho phép sửa dự án và tiếp tục M04. Codex (GPT-6) triển khai và tự kiểm.

## Lý do

V1 lưu năm cài đặt và hai kỷ lục Kỵ Sĩ. [M03](005_LOADOUT.md) cho chỉnh một bộ trong phiên. M04 cần giữ cả hai bộ và mở trận tiếp theo dù người chơi dùng kỹ năng hoặc Trợ lực. Tải lại nhiều lần phải cho cùng quyền lợi. Bản cũ vẫn cần đọc được dữ liệu gốc.

## Quyết định và tác động

- [Profile](../../game/core/profile.gd) giữ các trường v1 trong mục `profile`, nâng `version` lên 2. `normal` và `guide` dành cho Kỵ Sĩ với Kiếm Đơn, bốn ô trống và ấn mới nhất trước. `progress.times` có sáu số tick, lần lượt cho Kỵ Sĩ tùy chọn, Rồng Lửa và Nữ Hoàng Băng. Mỗi cặp xếp Tiêu chuẩn trước Trợ lực. Số 0 là chưa thắng. Mỗi nhóm lấy thời gian ngắn nhất.
- Suy ra tiến trình từ các trận đã có kỷ lục theo đúng thứ tự. Một lần thắng ở bất kỳ độ khó nào mở phần thưởng của trận đó. Trận thua và tập không ghi kỷ lục. Hồ sơ thiếu trận trước, sai kiểu hoặc gắn kỹ năng chưa mở bị loại toàn bộ. Sảnh cho xem trước sân. Cả đấu và tập đều kiểm tra mở khóa lúc vào trận.
- `gear.kits` có hai mảng theo [ADR 005](005_LOADOUT.md). `gear.selected` là 0 hoặc 1. Hai giá trị bool `gear.oldest` chọn thứ tự trả ấn riêng cho từng bộ. Khi mở menu, sao chép sâu hai bản nháp. Áp dụng lưu cả hai, hủy bỏ mọi sửa đổi trong menu.
- Sau lần thắng đầu, có thể chọn ấn cũ nhất trước ở kết quả thắng hoặc trong Trang bị. Duel lấy lựa chọn trước tick đầu. E và Xé màn tiêu cùng ấn HUD đánh dấu. Lệch pha hoán đổi hai ấn sắp trả. Ấn mới luôn thêm vào cuối, đầy thì mất ấn cũ nhất. Logic boss, camera, AttackSpec và EncounterSpec giữ nguyên.

## Ghi và khôi phục

Đọc `user://eclipse-v2.cfg`, bản `.bak`, sau đó tới `eclipse-v1.cfg` và bản `.bak` tương ứng. Nạp v1 vào bộ nhớ với hai bộ mặc định. Lần lưu tiếp theo tạo v2 riêng. Phím và vùng chết vẫn ở `eclipse-v1.cfg.controls.cfg`. Các phiên thử dùng đường dẫn độc lập.

Kiểm phiên bản khi nạp và kiểm lại hai đích v2 khi lưu. Phiên bản cao hơn 2 khóa ghi hồ sơ kể cả khi nạp được bản dự phòng. Khi lưu, đọc lại và kiểm schema file `.tmp`. Sao bản chính hợp lệ qua `.bak.tmp`, kiểm tra rồi đổi tên thành `.bak`. Nếu bản chính hỏng, giữ backup tốt. Nếu chưa có bản nào tốt, dùng dữ liệu mới đã kiểm để khởi tạo backup. Cuối cùng đổi tên `.tmp` thành file chính. Lỗi ghi giữ thay đổi trong phiên và hiện cảnh báo. Chưa kiểm mất điện giữa các bước hoặc hai tiến trình cùng ghi.

## Hoàn tác

Đóng game, giữ nguyên v2 và các backup. Khôi phục phần thay đổi của M04 trong Profile, Arena, Duel, SkillSpec, HUD, Trang bị và suite theo mốc M03 `f1fced7`. M03 đọc lại v1 và phím cũ. Tiến độ chỉ có ở v2 vẫn nằm trong file riêng và cần bản tương thích để dùng lại. Đối chiếu [bằng chứng M04](../../art_source/M04.md) rồi chạy lại suite, smoke và replay.
