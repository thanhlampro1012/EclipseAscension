# 02 · Technical Design Document

## Nền tảng và ranh giới

Godot Standard 4.7.2, GDScript, Forward+, Windows x86_64. Một đơn vị thế giới là một mét. Trục Y lên, nhân vật nhìn về −Z, yaw quanh Y, camera perspective. Đấu trường phẳng bán kính 12 m. Vị trí, độ cao, hướng, vận tốc đứng và vùng đánh dùng không gian 3D. Không có đường ray di chuyển. Prototype dùng mặt sàn giải tích và giới hạn theo bán kính. Chưa có physics cho cầu thang, tường hay mặt dốc.

| Module đang chạy | Hợp đồng |
|---|---|
| game/arena.tscn và arena.gd | Khởi tạo stage, actor, HUD, định tuyến sự kiện theo màn hình, quản lý title/play/pause/ending/result. Reset bằng Duel mới |
| input/commands.gd và input/bindings.gd | Đọc nút và hai cần, tạo lệnh cho từng tick, lưu cấu hình từng loại thiết bị |
| ui/control_menu.gd | Đổi nút, vùng chết, âm lượng và tùy chọn ở sảnh hoặc pause. Trợ lực chỉ đổi ở sảnh |
| ui/practice_menu.gd | Chiêu của encounter, thời gian báo theo Trợ lực và gợi ý tránh đòn. Sau khi thua chọn sẵn chiêu kết thúc |
| core/duel.gd | RefCounted không đọc thiết bị, gọi step(axis, press, holding) đúng 60 Hz. Nguồn chuẩn về phase, hit, tuổi đòn, năng lượng, trạng thái |
| core/knight.gd | Nạp và kiểm tra sáu chiêu, chọn đòn theo khoảng cách, pha, lượt |
| core/attack_spec.gd và core/attacks/*.tres | Mỗi AttackSpec là một [Resource của Godot](https://docs.godotengine.org/en/stable/tutorials/scripting/resources.html) lưu mốc chạm, hồi hoặc nối, vùng trúng, sát thương, dáng và cue báo |
| core/profile.gd | ConfigFile v2, cài đặt, kỷ lục theo độ khó, mở khóa, hai bộ trang bị và chuyển từ v1 |
| art/forge.gd, sanctum.gd, celestial.gdshader | Mesh và material dùng lại trong từng builder, đấu trường, ánh sáng, shader trời, hạt |
| art/vessel.gd, ribbon.gd | Node3D khớp thủ tục, dáng chiến đấu suy từ state, vệt kiếm từ điểm gốc và ngọn trong world space |
| art/orbit.gd | Chuyển trục input camera sang hướng thế giới, lock, pitch, yaw, hồi tâm và camera Q |
| art/omens.gd, sound/chime.gd, ui/hud.gd | Hiệu ứng pool, âm tổng hợp, HUD đọc state. Không tính sát thương |

Một tick lấy lệnh cuối, xử lý hit stop, giảm cooldown, thử tiêu lệnh, cập nhật nhân vật rồi boss. Mỗi sự kiện lưu `id`, `pos` Vector3, `text`, `dir` Vector3 và `action` của người chơi ngay lúc phát. Consumer đọc ngay trong tick, danh sách bị xóa ở tick kế. Không nối hàm trả sát thương vào animation, SFX, camera hay renderer. Lệnh phòng thủ xử lý trước đòn boss cùng tick. Nếu đòn người chơi kết liễu, phá thế hoặc đổi pha, đòn đang chờ của boss bị hủy. Không hứa deterministic xuyên bản engine.

`tools/playtest.gd` ghi `action` theo từng sự kiện. Các cột `boss`, `phase`, `seals`, `hp` và `bhp` phản ánh cuối tick. `hit` ghi HP thực trừ của boss, `hurt` ghi HP thực trừ của người chơi và `heal` ghi phần máu hồi được. `perfect` chỉ dùng cho né chuẩn hoặc vượt sóng. Mỗi trận kết thúc có một dòng `P01 result` tổng hợp. Xem [ADR 002](adr/002_SIMULATION.md).

### Điều khiển S01

`Commands.input_frame()` đóng gói `tick`, `move_world`, `pressed_edges` theo thứ tự bấm đòn, `press` là đòn cuối, `held` là giữ đỡ và `lock` là trạng thái khóa. Khi F5 bật, giữ tối đa 300 tick trong RAM. Tắt F5 hoặc vào trận mới sẽ xóa lịch sử. `change()` xóa phím giữ, đỡ, lệnh chờ và bộ đệm của Duel. Khi tiếp tục hoặc kết nối lại, từng cần đang lệch phải về vùng chết trước khi nhận tín hiệu. Mỗi tay cầm có trạng thái chờ riêng.

Vùng chết tròn bao gồm biên, từ 5% đến 50% theo bước 5 điểm phần trăm. Cần trái ở ngưỡng tùy chỉnh ánh xạ độ lớn ngoài vùng chết sang khoảng (0,2 đến 1] để khớp ngưỡng đi bộ và chọn hướng né của Duel. Cần phải dùng độ lệch gốc bên ngoài ngưỡng. Xem [ADR 004](adr/004_CONTROLS.md) về bảng nút và tệp cài đặt.

### Đọc log thử P01

Các nút trong bảng là mặc định. `Trace` đọc thao tác từ cùng bảng nút với HUD và Arena. Khi đang mở Điều khiển, bấm nút trong menu không tạo mốc hay lệnh chiến đấu trong log.

Đối chiếu trong cùng `match`. `Trace` ghi số trận khi gặp lệnh cần theo dõi đầu tiên hoặc khi quan sát trận ở bước vật lý, kể cả khi đấu lại trước tick đầu. `after_tick` là tick vừa xử lý xong, bằng 0 nếu chưa chạy bước nào. Chỉ ghi lần bấm khi đang chơi, cửa sổ có focus và phím không tự lặp. Một lệnh có thể hết hạn trong bộ đệm hoặc bị lệnh mới thay thế.

| Thao tác | Lúc bấm | Bắt đầu thực hiện | Kết quả cần đối chiếu |
|---|---|---|---|
| Phản F/LB | `defense_press` với `command=parry` | `parry_start` | `event=parry` khi đoạt ấn. Khi đỡ được, `event=hurt` có chữ Đỡ |
| Lướt Shift/B | `defense_press` với `command=dash` | `event=dash` | `event=perfect` khi né chuẩn |
| Nhảy Space/A | `defense_press` với `command=jump` | `event=jump` | `event=perfect` khi vượt sóng |
| Trả ấn E/RB | `echo_press` | `echo_start` | `event=echo` khi phát hiệu ứng, `event=hit action=echo` khi gây sát thương |

`defense_press` chụp trạng thái lúc bấm. `freeze` là số tick khựng còn lại. `cooldown` là thời gian hồi phản hoặc lướt, bằng 0 với nhảy. `left` đếm số tick hoạt động còn lại của chiêu khi `state=wind`, ngoài lúc đó ghi 0. Khựng hoặc hủy đòn có thể làm thay đổi thời điểm chạm dự kiến. So với `event=strike` hoặc `event=quake` của chiêu đó. Nếu bị đánh ngắt ngay tick đầu, `parry_start` và `echo_start` vẫn được ghi nhờ `action` ở sự kiện `hurt`. Xem [đối chiếu P01](../planning/reports/P01-0.1.1.md).

Trong lượt thử P01, `Trace` nhận riêng F6 và nút nhấn cần trái (L3) trước khi phím đến Arena. `P01 mark` ghi trận, tick vừa xử lý, nút và trạng thái màn hình tại lúc đánh dấu. `wind` là chiêu đang báo. `contact` là tên và tick của `strike` hoặc `quake` gần nhất trong trận, kể cả khi người chơi tránh được. Đối chiếu `hurt` để biết có nhận đòn hay không. Khi game đóng, `tools/playtest.py` thêm các mốc vào cuối `phieu.md` theo thứ tự bấm. Hai mốc cùng tick vẫn có số riêng.

## Camera và chuyển động

Ở tự do, chuột/cần phải quay yaw trọn vòng và pitch có giới hạn, WASD tương đối với yaw, nhân vật quay theo hướng đi. Khi khóa, camera bám boss với tốc độ xoay có giới hạn, giữ yaw lúc dash qua tâm và chỉnh pitch theo khoảng cách. Máy dịch sang vai phải khi nhảy gần để thấy boss. Với F1, độ lệch vai chỉ phụ thuộc khoảng cách trên sàn. Xem [ADR 003](adr/003_CAMERA.md). Tự ẩn đá trang trí sát đoạn camera tới người. Q thay đổi FOV và cung máy, không thay input yaw hay nhịp simulation. Giảm FX tắt cung máy này.

Để đưa vào S, thêm shape cast từ pivot tới camera, bán kính theo near plane, mask chỉ gồm cảnh che, co nhanh và hồi chậm. Không để boss đẩy camera vào ngực nhân vật. Kiểm tra đổi khóa ở sát biên và tăng cao lúc nhảy. Đo đầu và chân nhân vật bằng hình chiếu theo khung hình. Chuyển động 60 Hz hiện chưa có nội suy render tần số cao.

## Hướng phát triển không làm vỡ prototype

1. Tiếp tục kiểm [S01](../planning/reports/S01-0.1.1.md) với tay cầm thật, đặc biệt lúc đổi thiết bị giữa combo và đưa từng cần về giữa.
2. [S02](../planning/reports/S02-0.1.1.md) dùng một AttackSpec Resource cho mỗi chiêu. `contact_tick` đếm từ 1. [S03](../art_source/S03.md) đối chiếu `clip_ticks` với độ dài clip GLB ở 60 Hz. Sáu chiêu hiện khóa hướng ngay lúc báo, xét trúng đúng một tick, không tốn tài nguyên và cùng quy tắc hủy đòn của Duel. Nếu cần thay đổi riêng theo chiêu, xem lại các trường active, tracking_cutoff, costs và cancel trong [ADR 002](adr/002_SIMULATION.md).
3. Giữ positional model hiện tại cho sàn phẳng. Thêm sweep giữa vị trí cũ và mới của capsule khi mở rộng hurtbox. Với dốc, chỉ một adapter CharacterBody3D phụ trách chuyển động và phản hồi ground normal. Không để cả root motion và script cùng dịch nhân vật.
4. Authoring đích là GLB → Skeleton3D → AnimationPlayer → AnimationTree với locomotion blend, lớp phần thân trên và transition theo phase. Socket lưỡi, tay và chân đối chiếu tick. Resource animation có thể gọi FX, không đổi health.
5. [M01](../art_source/M01.md) tách EncounterSpec. Mỗi Resource trỏ đến bộ chọn chiêu có cùng hàm `choose(phase,gap)`. Mỗi Duel giữ RNG và trạng thái sàn riêng. Gọi `Duel.new(seed)` cho Kỵ Sĩ, `Duel.new(seed,Duel.DRAGON)` cho Rồng Lửa và `Duel.new(seed,Duel.EMPRESS)` cho [Nữ Hoàng Băng](../art_source/M02.md). M02 dùng lại schema hiện có. `Duel.origin`, `Duel.end`, `mirrors.tip` và `mirrors.reflected` xác định cả vùng trúng lẫn hình tia.
6. [M03](adr/005_LOADOUT.md) dùng WeaponSpec cho thông số đòn và SkillSpec cho hai chủ động, hai nội tại. Duel nhận bản sao lựa chọn trước tick đầu. [M04](adr/006_PROGRESSION.md) thêm thứ tự trả ấn theo bộ và chặn vào trận khi chưa mở khóa.
7. [M05](adr/007_PRACTICE.md) cho phép đặt `drill` trước tick đầu khi luyện tập. Chiêu đã chọn thay lần rút ở cuối bước tiếp cận. `link` vẫn đọc `follow_up`. Đấu lại tạo Duel mới. Trace ghi thêm `P01 drill=` cho từng bài tập có chọn chiêu.

## Lưu và lỗi

Đọc lần lượt v2, backup v2, v1 và backup v1. Khi thiếu dữ liệu hợp lệ, dùng mặc định. Kiểm phiên bản lúc nạp và trước khi ghi. Hồ sơ mới hơn chuyển sang chỉ đọc. Lưu khi đổi cài đặt, áp dụng trang bị, đổi thứ tự trả ấn hoặc lập kỷ lục ngoài luyện tập. Kiểm lại file tạm và bản dự phòng trước khi đổi tên. Khi ghi lỗi, hiện cảnh báo và chơi tiếp trong phiên. Chưa có đảm bảo atomic khi mất điện trên mọi hệ tệp.
