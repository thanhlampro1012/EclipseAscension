# ADR 005 · Trang bị theo trận

Ngày 17/12/2026. Lâm cho phép sửa dự án để tiếp tục M03. Codex (GPT-6) triển khai và tự kiểm.

## Lý do

Kiếm Đơn có một bảng thời gian chung cho simulation và animation. Song Nhận cần tầm đánh và thời điểm chạm riêng. Một lựa chọn trang bị phải giữ nguyên trong trận, kể cả khi đổi phím, tạm dừng và đấu lại. Cần so Kỵ Sĩ, Rồng Lửa và Nữ Hoàng Băng với M02 trước khi thêm lưu trang bị ở M04.

## Quyết định và tác động

- [WeaponSpec](../../game/core/weapon_spec.gd) giữ bảng Kiếm Đơn và sáu đòn khác của Song Nhận. Duel và tư thế đọc cùng `attack_data()`. Nhát thứ hai trên không dùng hướng ngang tại lúc bắt đầu, tối đa 5 bước × 0,25 m. Không cấp miễn thương hay sửa hồi né.
- [SkillSpec](../../game/core/skill_spec.gd) giữ ID và điều kiện của kỹ năng. Năm số nguyên theo thứ tự vũ khí, hai chủ động, hai nội tại. Vũ khí 0 là Kiếm Đơn, 1 là Song Nhận. ID 1–6 là chủ động, 7–12 là nội tại, 0 là ô trống. Duel từ chối số ô sai, ID sai nhóm, lặp kỹ năng hoặc đổi sau tick đầu. Mỗi trận giữ bản sao riêng. Thứ tự xử lý nhân vật trước boss không đổi.
- Tro lạnh cấp một ấn Hỏa tức đầu trận Điện Gương vì không mang kho ấn giữa hai trận độc lập. Nếu trả lúc Dấu băng đang báo, tăng cả thời lượng và thời gian còn lại 24 tick. Chỉ thay lịch nổ. Hit stop của E vẫn như cũ. Shader nhận trạng thái sương từ Duel.
- Bấm B ở sảnh để chỉnh trang bị. Hai phím chủ động lấy từ các nút còn trống sau khi nạp remap v1. HUD và input dùng cùng phép chọn. Camera, EncounterSpec, AttackSpec, file điều khiển và cấu trúc lưu v1 giữ nguyên. Chỉ ghi kỷ lục cũ ở trận Kỵ Sĩ tiêu chuẩn hoặc trợ lực với Kiếm Đơn, không kỹ năng và ngoài luyện tập. Trang bị giữ trong bộ nhớ của phiên. Chưa có mở khóa hay migration.
- [Ma trận M03](../../art_source/M03.md) tách hai phép thử. Kiểm từng kỹ năng trong tình huống xác định và chạy đủ trận bằng từng vũ khí với ô trống. Các phép thử tự động chưa xác nhận cân bằng hay trải nghiệm trên tay cầm thật.

## Hoàn tác

Dùng manifest `before.sha256` và `candidate.sha256` trong hồ sơ M03 để đối chiếu những tệp thay đổi với mốc M02 `d8b544c50f3d`. Khôi phục bảng đòn, Duel, HUD, input, phần dựng hình và các test tương ứng của M02, giữ các chỉnh sửa độc lập. Không chuyển đổi file lưu. Chạy lại `tools/check.py` và đối chiếu sáu trận Kiếm Đơn với `baseline/single.csv`.
