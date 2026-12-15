# 02 · Technical Design Document

## Nền tảng và ranh giới

Godot Standard 4.7.2, GDScript, Forward+, Windows x86_64. Một đơn vị thế giới là một mét. Trục Y lên, nhân vật nhìn về −Z, yaw quanh Y, camera perspective. Đấu trường phẳng bán kính 12 m. Vị trí, độ cao, hướng, vận tốc đứng và vùng đánh dùng không gian 3D. Không có đường ray di chuyển. Prototype dùng mặt sàn giải tích và giới hạn theo bán kính. Chưa có physics cho cầu thang, tường hay mặt dốc.

| Module đang chạy | Hợp đồng |
|---|---|
| game/arena.tscn và arena.gd | Khởi tạo stage, actor, HUD, nhận input, trạng thái title/play/pause/ending/result. Reset bằng Duel mới |
| core/duel.gd | RefCounted không đọc thiết bị, gọi step(axis, press, holding) đúng 60 Hz. Nguồn chuẩn về phase, hit, tuổi đòn, năng lượng, trạng thái |
| core/knight.gd | Bảng chiêu và chọn đòn theo khoảng cách, pha, lượt. Không mạng hoặc LLM |
| core/profile.gd | ConfigFile phiên bản 1, bool cài đặt và số tick kỷ lục cho hai độ khó |
| art/forge.gd, sanctum.gd, celestial.gdshader | Mesh và material dùng lại trong từng builder, đấu trường, ánh sáng, shader trời, hạt |
| art/vessel.gd, ribbon.gd | Node3D khớp thủ tục, dáng chiến đấu suy từ state, vệt kiếm từ điểm gốc và ngọn trong world space |
| art/orbit.gd | Chuyển trục input camera sang hướng thế giới, lock, pitch, yaw, hồi tâm và camera Q |
| art/omens.gd, sound/chime.gd, ui/hud.gd | Hiệu ứng pool, âm tổng hợp, HUD đọc state. Không tính sát thương |

Một tick lấy lệnh cuối, xử lý hit stop, giảm cooldown, thử tiêu lệnh, cập nhật nhân vật rồi boss. Mỗi sự kiện lưu `id`, `pos` Vector3, `text`, `dir` Vector3 và `action` của người chơi ngay lúc phát. Consumer đọc ngay trong tick, danh sách bị xóa ở tick kế. Không nối hàm trả sát thương vào animation, SFX, camera hay renderer. Lệnh phòng thủ xử lý trước đòn boss cùng tick. Nếu đòn người chơi kết liễu, phá thế hoặc đổi pha, đòn đang chờ của boss bị hủy. Không hứa deterministic xuyên bản engine.

`tools/playtest.gd` ghi `action` theo từng sự kiện. Các cột `boss`, `phase`, `seals`, `hp` và `bhp` phản ánh cuối tick. `hit` ghi HP thực trừ của boss, `hurt` ghi HP thực trừ của người chơi và `heal` ghi phần máu hồi được. `perfect` chỉ dùng cho né chuẩn hoặc vượt sóng. Mỗi trận kết thúc có một dòng `P01 result` tổng hợp. Xem [ADR 002](adr/002_SIMULATION.md).

Trong log P01, `echo_press` ghi lần bấm E/RB khi game đang nhận điều khiển. `after_tick` là tick vừa xử lý xong, có thể bằng 0 ở trận mới. `echo_start` ghi tick bắt đầu dùng ấn, kể cả khi bị ngắt ngay tick đó. `event=echo` ghi thời điểm phát hiệu ứng trả ấn. Đối chiếu `event=hit action=echo` để xác nhận sát thương. Một lệnh có thể hết hạn trong buffer hoặc bị lệnh mới thay thế. Xem [đối chiếu P01](../planning/reports/P01-0.1.1.md).

## Camera và chuyển động

Ở tự do, chuột/cần phải quay yaw trọn vòng và pitch có giới hạn, WASD tương đối với yaw, nhân vật quay theo hướng đi. Khi khóa, camera bám boss với tốc độ xoay có giới hạn, giữ yaw lúc dash qua tâm và chỉnh pitch theo khoảng cách. Máy dịch sang vai phải khi nhảy gần để thấy boss. Với F1, độ lệch vai chỉ phụ thuộc khoảng cách trên sàn. Xem [ADR 003](adr/003_CAMERA.md). Tự ẩn đá trang trí sát đoạn camera tới người. Q thay đổi FOV và cung máy, không thay input yaw hay nhịp simulation. Giảm FX tắt cung máy này.

Để đưa vào S, thêm shape cast từ pivot tới camera, bán kính theo near plane, mask chỉ gồm cảnh che, co nhanh và hồi chậm. Không để boss đẩy camera vào ngực nhân vật. Kiểm tra đổi khóa ở sát biên và tăng cao lúc nhảy. Đo đầu và chân nhân vật bằng hình chiếu theo khung hình. Chuyển động 60 Hz hiện chưa có nội suy render tần số cao.

## Hướng phát triển không làm vỡ prototype

1. Tách adapter InputMap hỗ trợ remap và deadzone. Chuyển raw input thành InputFrame gồm tick, move_world, pressed_edges, held, lock. Lưu 300 tick gần nhất trong RAM cho debug tùy chọn. Không thu dữ liệu cá nhân.
2. Khi hoàn tất timing trận 1, chuyển từng dòng chiêu thành AttackSpec Resource có id, startup, active, recovery, shape, tracking_cutoff, costs, cancel, telegraph, animation và audio cue. Validator từ chối ID trùng, sát thương không có tín hiệu hoặc contact vượt độ dài clip. Giữ test cũ cho đến khi replay hai phiên bản tương đương.
3. Giữ positional model hiện tại cho sàn phẳng. Thêm sweep giữa vị trí cũ và mới của capsule khi mở rộng hurtbox. Với dốc, chỉ một adapter CharacterBody3D phụ trách chuyển động và phản hồi ground normal. Không để cả root motion và script cùng dịch nhân vật.
4. Authoring đích là GLB → Skeleton3D → AnimationPlayer → AnimationTree với locomotion blend, lớp phần thân trên và transition theo phase. Socket lưỡi, tay và chân đối chiếu tick. Resource animation có thể gọi FX, không đổi health.
5. Sau S, tách EncounterSpec, WeaponSpec, SkillSpec và ArenaSpec bằng composition. Boss thứ hai triển khai bộ chọn đòn riêng cùng contract. Thêm save v2 với ID ổn định, migration giữ kỷ lục v1 và rollback khi file không hợp lệ. Không dựng ECS, plugin bắt buộc hay hệ máy chủ.

## Lưu và lỗi

Ghi vào .tmp, kiểm tra schema bản hiện có, sao bản tốt ra .bak rồi đổi tên file mới. Nếu cả hai bản đọc lỗi, dùng mặc định. Khi ghi lỗi hiển thị cảnh báo, chơi tiếp. Chưa có đảm bảo atomic khi mất điện trên mọi hệ tệp. Chỉ lưu kết quả thắng ngoài training và cài đặt. Không ghi theo frame. Khi chuyển v2, phát hiện schema mới hơn phải giữ file gốc và chuyển read-only cho tới khi tương thích. Bản hiện tại chưa có hàng rào downgrade đó.
