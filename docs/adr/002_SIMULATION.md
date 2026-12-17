# ADR 002 · Gameplay 60 Hz độc lập với presentation

**Đã triển khai ở mức prototype.** Đặt simulation trong RefCounted, vùng đánh giải tích, script điều phối input một lần mỗi tick. Dùng chung dữ liệu để vẽ cảnh báo và tính trúng. Chi phí là mô hình đơn giản hóa thân người, sàn phẳng và chưa có sweep theo blade. Duy trì test biên khi đưa rig vào. Nếu chuyển collision, chạy song song hai detector ở chế độ debug, log sai lệch và chỉ đổi sau đánh giá. Rollback bằng adapter cũ. Không trộn animation callback với damage.

## Sự kiện trong một tick · 15/12/2026

Trong [lượt thử P01](../../planning/reports/P01-0.1.1.md), hai bên trúng cùng tick khiến log gắn `hurt` cho cả nhát đánh của người chơi. `Duel.effect()` lưu thêm `action` tại lúc phát. Tách `heal` khỏi `perfect` để đếm đúng né chuẩn. HUD, FX, âm và log đọc cùng sự kiện. Số HP hiện ra tính sau giới hạn máu. Hit stop vẫn dựa trên sức đòn trước giới hạn. Thay đổi chỉ áp dụng trong RAM và log thử, không cần chuyển đổi profile. Nếu cần hoàn tác, khôi phục đồng bộ bên phát và bên đọc theo ứng viên A01 `3747c0380066`, rồi đối chiếu lại [trace Q01](../../planning/reports/Q01-0.1.1.md).

## Nhịp trận, trả ấn và seed · 15/12/2026

Tự kiểm [P04a](../../planning/reports/P04-0.1.1.md) trên `a6ec626` xác nhận K lặp thắng trong 1.259 tick với bốn lần phá thế. J kèm né lấy cả phản kích miễn phí và năng lượng như khi phản. Cùng kịch bản cho cùng thứ tự chiêu qua 20 trận. Lâm yêu cầu xử lý sớm phần kỹ thuật. P04 vẫn cần P03 và người chơi thật.

Giữ 1.150 HP, ngưỡng chuyển pha, hình học, nhịp báo và cửa sổ phòng thủ. Điều chỉnh [sát thương, thế và năng lượng](../03_COMBAT.md) để tránh vòng lặp phá thế bằng đòn thường. Giảm thời gian tiếp cận sau đòn. Khi phản thành công, `parry_open` mở trong trạng thái hồi và được xóa ở lần `begin` tiếp theo. Kiểm thưởng E vào tick trúng. Phản rồi J vẫn có thời gian nối E. Trận đấu dùng cùng quy tắc ở mọi thời điểm, kể cả trước 90 giây.

Mỗi `Duel` sở hữu một bộ rút chiêu và RNG riêng. Trận mới lấy seed lúc tạo, `tools/playtest.gd` ghi seed theo trận. `Duel.new(seed)` cho phép lặp lại với cùng input và cùng phiên bản engine. Stress và bench chỉ định seed. Bộ rút giới hạn chuỗi giống nhau khi áp sát và giữ chiêu mở pha dễ học. [Quy tắc chọn chiêu](../04_BOSSES.md) chạy trước khi báo. Nhát nối giữ báo riêng. Bản lưu cũ vẫn đọc được nhưng thời gian kỷ lục hai bản khác cân bằng, cần so trên cùng mã game.

Để hoàn tác, khôi phục `game/core/duel.gd`, `game/core/knight.gd`, seed ở `Arena.launch`, `tools/playtest.gd`, `tests/bench.gd` và các con số liên quan trong suite theo `a6ec626`. Đồng bộ gợi ý HUD với quy tắc cũ. Chạy lại kịch bản trước/sau và ghi các test thắng sớm trượt. Không đổi schema profile.

## Xuyên nhật · 16/12/2026

Ở khoảng cách 15 m, S01 đưa kỵ sĩ đi 13 m trong một tick. Theo yêu cầu của Lâm, [S02](../../planning/reports/S02-0.1.1.md) chia chuyển động vào tám tick cuối của nhịp lấy đà, cùng lúc dáng kiếm chuyển sang đâm. `travel_ticks` tính cả tick chạm, mặc định là 1. Mỗi bước lấy vị trí từ hai mốc cố định `origin` và `destination` theo `left`. Hit stop giữ nguyên tiến độ. Khi bị ngắt, kỵ sĩ dừng tại vị trí hiện tại.

Trong lúc lao, hai thân có thể đi qua nhau. Giới hạn rìa sân vẫn áp dụng. Khi chạm, `strike()` xét một lần toàn bộ capsule đã báo và khôi phục khoảng cách giữa hai thân. Nhờ vậy người chơi đứng giữa đường lao vẫn phản được ở tick 50, hoặc 62 khi có trợ lực. Đây là vùng quét trên sàn, chưa xét từng đoạn lưỡi kiếm của rig. Camera khóa và đòn của người chơi thấy vị trí mới của boss từ lúc lao. Đường đi ngang sát biên có thể đổi nhẹ.

Để hoàn tác riêng phần chuyển động, đặt `travel_ticks` của Xuyên nhật về 1 rồi chạy lại phép đo 15 m. Hai test giới hạn bước sẽ báo lỗi như trên S01. Không đổi schema bản lưu.

## AttackSpec cho trận 01 · 16/12/2026

Thời gian báo và hồi từng nằm trong bảng chiêu, còn nhịp nối nằm trong `Duel.strike()`. Song trảm ghi hồi 40 tick nhưng code thay ngay bằng 9 tick chờ Hồi kiếm. Để đối chiếu nhịp khi đổi rig, mỗi chiêu nay có một [Resource](../../game/core/attack_spec.gd) trong `game/core/attacks/`. Giữ ID và thứ tự trong `Knight.MOVES` để HUD, Dư Ảnh, bộ rút theo seed và log vẫn dùng chung dữ liệu.

- `contact_tick` là tick cuối của cảnh báo. Trợ lực cộng 12 tick chờ. `travel_ticks` tính cả tick chạm. `recover` là thời gian hồi hoặc thời gian chờ nếu có `follow_up`. Song trảm nối sau 9 tick hoạt động. Phản vẫn cắt chuỗi.
- `kind`, `step`, `reach` và `width` xác định vùng báo và vùng trúng theo mét. `animation` chọn dáng thủ tục. `warning_cue` phát `warn`, còn `contact_cue()` chọn `strike` hoặc `quake` cho hình và âm. Simulation giữ quyền xét sát thương.
- Sáu chiêu đều khóa từ lúc báo, chỉ có một tick trúng, không tốn năng lượng. Quy tắc ngắt khi phá thế, chuyển pha và kết liễu vẫn thuộc Duel. Chưa tách active, tracking_cutoff, costs và cancel thành tùy chọn trên từng Resource.
- `Knight.validate_moves()` kiểm khi nạp danh mục. ID phải trùng với khóa duy nhất trong bảng. Thiếu cue, dáng, mốc hợp lệ hoặc nhát nối sẽ báo lỗi và chặn báo đòn. `clip_ticks` lấy theo thời gian báo cộng thời gian hồi hoặc chờ nối của bản thủ tục. Cần so với độ dài animation thật khi tích hợp A02.

Để hoàn tác phần dữ liệu, dùng lại `game/core/knight.gd`, `game/core/duel.gd`, `game/art/vessel.gd` và `tests/suite.gd` từ bản `8836580d1127` trong [báo cáo S02](../../planning/reports/S02-0.1.1.md). Bản đó đã có cú lao tám bước. Chạy lại suite và đối chiếu 352 ca marker. Profile và cấu hình điều khiển giữ nguyên.
