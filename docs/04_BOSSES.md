# 04 · Kỵ Sĩ Sa Ngã và các cổng kế tiếp

## Trận 01 · Đài Tàn Nhật

[M05](../art_source/M05.md) cho tập từng chiêu trong các bảng dưới đây sau khi mở boss tương ứng. Tập riêng Hồi kiếm là ngoại lệ dành cho luyện tập. Khi đấu thường hoặc tập cả trận, Hồi kiếm chỉ xuất hiện sau Song trảm.

Kỵ sĩ mang một vành đồng ghim vào gáy. Lần đầu chỉ có một vầng. Khi giáp nứt, các mảnh kim loại bung thành đôi cánh đỏ. Phá thế đúng lúc làm rơi nhịp thứ hai. Địa hình phẳng cho phép quan sát rõ lỗi timing và xoay 360°. Rìa đấu trường chặn rơi. Đá treo có thể ẩn để không che camera.

| ID | Báo / hồi tick | Phạm vi từ tâm, chưa cộng 0,35 m | HP | Cách trả lời |
|---|---:|---|---:|---|
| cleave | 54 / 52 | Bước ≤1,1 m, đoạn tiếp 2,65 m, bán kính 1,6 m | 17 | Sang bên, F gần impact hoặc lướt qua |
| lance | 50 / 48 | Lao ≤13 m, thêm 2,2 m, bán kính 0,94 m | 20 | Rời trục sau khi khóa. Sát rìa thử né chéo |
| fall | 68 / 59 | Đĩa bán kính 2,55 m tại chân lúc báo | 24 | Chạy ra hoặc phản để dành ấn hồi |
| ring | 61 / 54 | Đĩa thấp bán kính 6,4 m quanh boss | 23 | Nhảy cao hơn 0,72 m, né hoặc chạy xa |
| twin | 43 / nối sau 9 | Bước ≤1,25 m, thêm 2,6 m, bán kính 1,45 m | 13 | Phản để cắt nhát nối, né chuẩn nếu muốn giữ áp lực |
| return | 34 / 68 | Bước ≤1,1 m, thêm 2,7 m, bán kính 1,65 m | 15 | Khóa hướng lại khi báo nhát 2, đọc lần hai |

Bắt đầu với 1.150 HP. Tiếp cận 50 tick lần đầu, sau đó 25 ở pha I hoặc 15 ở pha II. Còn tối đa 575 HP, chuyển pha 88 tick. Ở cự ly tối đa 5 m, pha I mở bằng Trảm nguyệt, pha II mở bằng Song trảm. Mỗi vòng rút lần lượt các chiêu theo seed của trận, mỗi chiêu một lần. Pha I có Trảm nguyệt, Xuyên nhật, Thiên thạch và Vỡ vành nhật. Pha II thêm Song trảm. Hồi kiếm chỉ là nhát nối. Khi giữ khoảng cách trên 5 m, boss luân phiên Xuyên nhật và Thiên thạch. Mỗi lần đổi cự ly có thể làm thay đổi bộ chiêu thực tế trong vòng.

Không đổi tâm sau tín hiệu. Phản thành công khiến boss sơ hở 67 tick, trả ấn lúc này được cộng sát thương. Hết gián đoạn quay lại tiếp cận.

[Xuyên nhật](adr/002_SIMULATION.md) lao trong tám tick cuối, từ 43 đến 50 hoặc 55 đến 62 khi bật trợ lực. Vùng báo giữ nguyên từ điểm xuất phát đến hết tầm đâm. Đòn chỉ xét trúng một lần khi đến đích, kể cả khi kỵ sĩ đã đi qua vị trí người chơi. Chuyển pha, phá thế hoặc hạ boss trước lúc chạm sẽ hủy phần lao còn lại.

## Dàn dựng đích cho S

| Khoảnh khắc | Điều phải thấy | Điều kiện cần sửa |
|---|---|---|
| Bước vào | Tiếng chuông, bóng kỵ sĩ và vành nắng, cho bỏ qua intro | Tới lệnh đầu >5 s hoặc lần retry phải xem lại |
| Nhát đầu | Trọng tâm hạ, kiếm rời vai, tia lóe bám đúng lưỡi | Tắt HUD mà không phân biệt được chém và lao |
| Đoạt ấn | Vệt phản kéo một mảnh đỏ thành xanh về tay trái | Người mới thấy VFX nhưng không hiểu có thể bấm E |
| Chuyển pha | Vành tách thành cánh, nền âm rút một phách, đường nguy hiểm cũ tắt | Còn damage trong nhịp chuyển hoặc mất khóa |
| Hồi kiếm | Cánh gập ngược báo đổi hướng, còn thời gian reposition | Lần thứ hai đánh ngay không có dấu mới |
| Kết liễu | Màu bầu trời đổi, boss hạ gối, cho rematch nhanh | FX che kết quả hoặc buộc xem lại quá lâu |

## Trận 02 · Lò Thiên Thạch

[Rồng Lửa M01](../art_source/M01.md) có hai pha. Ở sảnh, chọn bằng 2 hoặc D-pad phải. Sau khi thắng Kỵ Sĩ, dùng Enter để đấu hoặc T để tập. Phím 1 hoặc D-pad trái quay lại Kỵ Sĩ. R giữ nguyên trận đang chọn. Thắng Rồng Lửa mở Song Nhận, Điện Gương và kỹ năng 05, 10, 11.

| Chiêu | Báo / hồi, tick | Vùng trúng trước khi cộng bán kính người chơi | HP | Cách trả lời |
|---|---:|---|---:|---|
| Hỏa tức | 98 / 72 | Nón dài 8 m, nửa dây cung 3,76 m | 23 | Phản hoặc né để lấy ấn. Rời vùng kẻ vạch trước khi lửa tràn |
| Long kích | 62 / 50 | Lao tối đa 17 m trong 12 tick cuối, quét thêm 2,6 m, bán kính 1,1 m | 21 | Chạy ngang, phản hoặc né |
| Chấn địa | 74 / 56 | Sóng thấp bán kính 5,1 m | 18 | Nhảy cao hơn 0,72 m hoặc né |

Trợ lực cộng 12 tick báo. Hỏa tức đánh dấu một trong sáu múi. Khi Rồng còn nửa máu, tro đổi hướng và đợt đổ tiếp theo phủ hai múi kề nhau. Sàn nóng trong 66 tick hoạt động. Đứng trên dung nham lúc tick 30 hoặc 60 sau va chạm mất 9 HP trước trợ lực. Trả ấn Hỏa tức mở lối xanh. Bề rộng cho tâm nhân vật là 2,10 m sau khi trừ bán kính hai bên. Phá giáp, chuyển pha và thắng trận dập lửa.

## Trận 03 · Điện Gương

[Nữ Hoàng Băng M02](../art_source/M02.md) có hai pha. Chọn **3** hoặc **D-pad lên** ở sảnh. Sau khi thắng Rồng Lửa, dùng Enter hoặc Start để đấu, T hoặc Y để tập. Đấu lại sẽ khôi phục cả sáu trụ. Kỷ lục tách theo độ khó ở cả ba trận.

| Chiêu | Báo / hồi, tick | Vùng trúng trước khi cộng bán kính người chơi | HP | Cách đối phó |
|---|---:|---|---:|---|
| Tia gương | 84 / 55 | Một đường đi tới gương và tối đa một đường phản tới mép sân, bán kính mỗi đoạn 0,65 m | 22 | Rời cả hai vạch, phản hoặc né |
| Dấu băng | 66 / 53 | Vòng bán kính 2,35 m tại dấu chân đầu đòn | 19 | Rời dấu chân, phản hoặc né |
| Sóng tuyết | 68 / 52 | Vòng thấp bán kính 5,4 m quanh Nữ Hoàng | 18 | Nhảy cao hơn 0,72 m hoặc né |

Trợ lực cộng 12 tick báo. Tia mở đầu mỗi pha. Pha I xen hai chiêu giữa các lần bắn. Khi còn nửa máu, Nữ Hoàng chuyển pha và chỉ xen một chiêu. Vết khắc nghiêng theo chiều lệch 18° của tia phản. Mũi tên trên sàn chỉ hướng cả hai đoạn từ đầu nhịp báo. Tia chỉ xét trúng một lần, kể cả ở điểm nối và khi hai đoạn trùng nhau.

Trả ấn Tia gương hoặc Dấu băng để đóng gương đang được nhắm tới hoặc gương của lần bắn kế. Dấu X báo gương đã đóng. Tia đi vẫn gây sát thương. Tia phản biến mất và Nữ Hoàng hồi lâu hơn 30 tick sau lần bắn đó. Trả ấn Sóng tuyết để đánh vào giáp.

Đánh mạnh gần trụ trong tầm 2,8 m hoặc bổ xuống trong tầm 3,05 m sẽ phá trụ đến hết trận. Trụ vỡ ngay tick tia chạm vẫn chặn được đoạn phản. Khi hết trụ, tia đi thẳng tới mép sân. Có thể thắng bằng Kiếm Đơn mà chưa cần kỹ năng 06. Chiến thắng đầu tiên mở 06 và 12.

## Các trận tiếp theo

- **04–10** để ở mức ý tưởng. Thunder Sovereign kiểm nhịp, Abyss Guardian kiểm vị trí, Chronos thay lịch đòn, Celestial Titan thay trọng lực, Doppelganger nhại thói quen, Eclipse Dragon ghép hai luật đã học, Creator đảo một luật có báo trước. Chỉ chọn tiếp sau dữ liệu M. Không xây asset các trận này ở sprint hiện tại.
