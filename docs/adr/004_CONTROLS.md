# ADR 004 · Lưu điều khiển theo hồ sơ

Ngày 16/12/2026, GPT-6.3 Astra triển khai [S01](../../planning/reports/S01-0.1.1.md) cho trận 01. Phạm vi gồm điều khiển trận đấu, gợi ý nút và công cụ thử P01.

## Lý do và lựa chọn

Hồ sơ v1 đã có kỷ lục và các tùy chọn chung. Một lần đổi nút cần ghi được ngay cả lúc trận đang dừng, tách biệt khỏi lần ghi kỷ lục. Mỗi lượt P01 và bộ kiểm có đường dẫn hồ sơ riêng. `Bindings` giữ bảng nút theo Arena thay vì thay đổi `InputMap` toàn cục. Việc này cho phép HUD, log và bộ nhận lệnh dùng chung ánh xạ, đồng thời giữ thứ tự bấm và mã tay cầm khi hai thiết bị cùng gửi lệnh.

## Dữ liệu và tác động

Thêm hậu tố `.controls.cfg` vào đường dẫn hồ sơ. Mục `controls` có `version=1`, ba bảng `keyboard`, `mouse`, `pad` và mảng `zones` gồm hai số nguyên phần trăm theo thứ tự trái, phải. Mỗi bảng dùng tên thao tác và mã nút nguyên. Bàn phím đủ 12 thao tác, tay cầm đủ 8 thao tác. Chuột có thể bỏ từng phím tắt. Nút chỉ được dùng một lần trên cùng loại thiết bị. Bảng tay cầm và hai ngưỡng dùng chung cho mọi tay cầm. Các lối tắt menu cố định để luôn khôi phục được mặc định.

Chỉ ghi khi chỉnh, qua `.tmp`, sao bản hợp lệ trước đó sang `.bak`, ưu tiên bản chính khi nạp. Nếu cả hai tệp đều thiếu hoặc sai cấu trúc, dùng mặc định. Lỗi ghi được báo trong menu và bộ nút mới vẫn dùng được trong phiên. Tệp hồ sơ v1 giữ cấu trúc cũ. `Duel.step` tiếp tục lấy một lệnh cuối mỗi tick.

## Hoàn tác

Khôi phục `game/arena.gd`, `game/ui/hud.gd`, `tools/playtest.gd` và `tests/suite.gd` theo bản P05 `532d8fe197ac`. Bỏ tham chiếu tới `game/input/` và `game/ui/control_menu.gd`. Bản P bỏ qua tệp điều khiển. Giữ tệp này để nạp lại khi trở về S01. Kiểm lại bộ 30 lần đấu lại và hai trace mặc định theo báo cáo S01.
