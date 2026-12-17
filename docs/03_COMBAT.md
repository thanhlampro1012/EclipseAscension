# 03 · Chiến đấu và cảm giác đòn

Các con số dưới đây là tham số thử trong game/core/duel.gd, 60 tick/giây. Đếm từ tick nhận lệnh là 1. Hit stop đóng băng tuổi đòn, không đóng băng thu lệnh hay đồng hồ kết quả. Mọi cân bằng cần cập nhật cả bảng và test.

| Đòn | Contact / tổng tick | Tầm m | HP / thế |
|---|---:|---:|---:|
| J1 | 5 / 17 | 2,12 | 2 / 2 |
| J2 | 6 / 19 | 2,23 | 3 / 2 |
| J3 | 9 / 28 | 2,70 | 5 / 4 |
| K | 17 / 39 | 2,80 | 7 / 6 |
| Không J1 | 4 / 14 | 2,42 | 3 / 2 |
| Không J2 | 5 / 15 | 2,52 | 4 / 3 |
| K bổ | 8 / 28 | 3,05 | 8 / 6 |
| Phản kích | 3 / 20 | 3,65 | 7 / 6 |
| E | 6 / 28 | Tự tìm boss | Theo ấn |
| Q | 18 / 52 | Toàn đài | 64 / 64 |

## Song Nhận

Đổi ở sảnh bằng B. Các hàng trên áp dụng cho Kiếm Đơn. Song Nhận thay sáu đòn dưới đây, giữ nhịp bổ xuống, phản kích, E và Q. Khi bắt đầu nhát thứ hai trên không, giữ hướng ngang để đi thêm tối đa 1,25 m trong 5 tick. Mỗi lần nhảy chỉ có một nhát thứ hai, không thêm miễn thương và không đổi hồi né. Xem [bảng kỹ năng và điều kiện](../art_source/M03.md).

| Đòn | Contact / tổng tick | Tầm m | HP / thế |
|---|---:|---:|---:|
| J1 | 4 / 13 | 1,87 | 2 / 1 |
| J2 | 4 / 14 | 1,96 | 2 / 2 |
| J3 | 7 / 22 | 2,26 | 4 / 3 |
| K | 14 / 33 | 2,41 | 6 / 5 |
| Không J1 | 3 / 11 | 2,12 | 3 / 2 |
| Không J2 | 5 / 12 | 2,26 | 4 / 3 |

## Cửa sổ và ưu tiên

- Buffer một lệnh mới nhất, tối đa 8 tick hoạt động. Combo J nối trong 44 tick từ lúc bắt đầu nhát trước. Có thể ngắt phần hồi bằng lướt/phản từ contact + 2 tick đã trôi, kiểm trước khi tăng tuổi đòn. Không ngắt E hoặc Q. Tránh spam nút khi chờ đòn.
- Lướt 13 bước × 0,32 m, miễn trúng tuổi 1–14, hoàn hảo 1–6 khi đang nằm trong vùng contact. Hồi 40 tick. F phản 1–9, hồi 29. Giữ F đỡ khi hết khoảng phản trên mặt đất, nhận 25% sát thương làm tròn lên. Vòng vàng xuyên đỡ. Trợ lực tăng né chuẩn lên 9, phản lên 13, cộng 12 tick báo chiêu và nhân sát thương nhận với 0,65.
- Nhảy với vận tốc đầu 9,2 m/s, trọng lực 22 m/s². Hai lần đánh không nâng vận tốc lên ít nhất 3,1 m/s. K trên không kéo xuống đất trong 8 tick. Nhảy cao hơn 0,72 m ở contact sóng tạo ấn. Chiêu khác hiện dùng cột đánh theo mặt sàn kể cả khi ở trên không. Cần hình báo chiều cao trước slice để tránh hiểu sai.
- Hitbox thử nghiệm nhát kiếm là vùng phía trước trong tầm cộng bán kính boss 0,73 m, tới độ cao chân 3,2 m. Bổ đánh mọi hướng. Đòn boss là capsule XZ hoặc đĩa cộng bán kính người chơi 0,35 m. Khóa vị trí/đường trước đòn. Impact trong một tick, chưa va chạm theo đường quét lưỡi. Tách test ngưỡng vào/ra 1 mm và so dấu báo khi quay 8 góc.
- Đạt 100 thế làm gián đoạn đòn trong 86 tick, sát thương nhận ×1,4. Qua nửa máu ưu tiên chuyển pha trước phá thế. Phản nạp 22 năng lượng, né chuẩn hoặc vượt sóng nạp 6. E trúng nạp 4, các đòn trúng khác nạp 1 trừ Q. Q đạt 100 mới dùng được, miễn trúng xuyên hoạt ảnh. Trong pha chuyển 88 tick, boss miễn sát thương, không nhận E/Q mới.
- Hit stop 2 tick cho sát thương dưới 7, 5 tick từ 7 trở lên trước khi giới hạn theo HP còn lại, 6 khi phản, 3 khi né chuẩn và 4 khi người chơi trúng. Đo cảm giác ở 30/60/120 Hz. Không để thay đổi FPS dịch cửa sổ mô phỏng.

## Kinh tế ấn

| Nguồn | Trả bằng E | Rủi ro |
|---|---|---|
| Trảm, Xuyên, Song, Hồi | 9 HP, 24 thế. 17 HP nếu đang lấy đà ở tick E chạm | Có thể bị đánh trong lúc trả |
| Thiên thạch | 9 HP, 24 thế, hồi 14 HP tối đa 100 | Dùng quá sớm lãng phí hồi máu |
| Vỡ vành nhật | 8 HP, 100 thế | Lãng phí nếu đang vỡ giáp hoặc ép chuyển pha |

Sau khi phản thành công, kỵ sĩ sơ hở trong 67 tick hoạt động. Mỗi E chạm trong lúc này gây thêm 16 sát thương, kể cả khi dùng ấn đã giữ từ trước. Cửa sổ kết thúc ngay khi kỵ sĩ đổi trạng thái. Phản kích bằng J vẫn giữ ấn để nối E. Xem [ADR 002](adr/002_SIMULATION.md).

Mỗi lần đoạt mở phản kích J khoảng 0,67 giây. Prototype tự trả ấn vào boss, nên độ khó chính là chọn thời điểm. Bản S thử A/B với E định hướng theo vệt cũ nếu người chơi thấy quá tự động. Tiêu ấn khi bắt đầu E nên có thể mất nếu bị ngắt. Phải thể hiện rõ điều này với animation rạn ấn. Không thêm phản ứng nguyên tố trước khi người chơi phân biệt được ba loại.
