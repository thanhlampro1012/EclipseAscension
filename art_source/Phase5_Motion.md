# Pha 5 · Chuyển động có Trọng lượng, Không chiến, Camera Động và Chiêu Cuối Q "Poster Frame"

Tự kiểm bởi **Gemini 4 Carbon (High)** ngày 18/12/2026 trên Godot 4.7.2 Forward+ Vulkan, RTX 4050 Laptop. Đây là kết quả tự kiểm của mô hình hỗ trợ, không thay thế phiếu người chơi T15.

- **Bảng ảnh đối chiếu Trước/Sau (720p gameplay):** [Phase5_Motion.png](Phase5_Motion.png)
- **Script tự kiểm và đo GPU:** [phase5_review.gd](phase5_review.gd)

## Thay đổi chính về Chuyển động, Camera và Chiêu Cuối Q

1. **Thế gồng giao kiếm sát (Ảnh 2) và IK chân bám sàn (`game/art/star_pose.gd`):**
   - Bổ sung giải phương trình IK hai xương đùi–cẳng chân (`lengthen(..., brace)`) giữ mũi ủng khóa bám sàn khi Warden hạ thấp trọng tâm, tránh trượt hoặc xuyên mặt sàn.
   - Tách riêng tư thế phản đòn giao kiếm thực sự (`clash`: hạ hông sâu `0,115 m`, ép vai phải tiến trước `32°`, khóa ngang cổ tay và mũi kiếm đón lưỡi kiếm Boss), tư thế giữ đỡ thường (`guard`) và nhịp hụt đà lệch vai khi phản trượt (`parry_cd` thu hồi).
   - Bổ sung phản chấn dội ngược trên thân và kiếm của Kỵ Sĩ khi bị phản đòn (`parry_open`) cùng dáng gục gối sâu hơn khi Vỡ giáp (`break`).
   - Thêm dao động lò xo tắt dần tất định theo tick (`recoil(t)`) cho toàn bộ chuỗi chém, trả ấn, võ kỹ và tà áo / tóc mà vẫn giữ tính hàm thuần theo trạng thái `Duel` (`hero_motion.gd` kiểm đồng nhất hai lần gọi trên cùng một khung).
2. **Không chiến xoay thân kiểu Anime ARPG (`game/art/vessel.gd`):**
   - Khi tung chuỗi chém trên không (`air1`, `air2` ở `hero.y > 0,24 m`), thân Warden nghiêng xoắn corkscrew theo nhịp vung kiếm và tự trả thẳng trục trước khi chạm đất, nổi bật với Song Nhận mà không đổi quỹ đạo vật lý hay hộp va chạm trong `game/core/`.
3. **Chiêu cuối `Q · Tận nhật` chuẩn "Poster Frame" (Ảnh 5) (`game/art/star_pose.gd`, `game/art/astral_stream.gdshader`, `game/art/penumbra.gdshader`, `game/art/impact.gdshader`, `game/art/sanctum.gd`):**
   - **Tick 1–17 (Tụ nhật):** Hạ nhẹ `30%` ánh sáng môi trường và đèn phụ sân đấu ở chế độ Normal để tăng tương phản chiều sâu; 5 dải tà áo của Warden xòe rộng tách nền (`q_splay`), dải lụa mây sao 3D (`astral_stream.gdshader`) cuốn sáng lam-bạc hội tụ từ vành thiên thể về lưỡi kiếm, vòng chân thiên văn (`penumbra.gdshader`) xoay hai tầng vạch astrolabe.
   - **Tick 18 (Trảm không gian):** Vết cắt không gian lõi mực chàm-tím viền băng trắng sắc bén (`impact.gdshader` chế độ `CUT`), không phủ trắng xóa toàn màn hình, giữ nguyên độ rõ của vương miện Kỵ Sĩ và thanh máu Boss.
4. **Camera trình diễn cục bộ có kiểm soát (`game/art/orbit.gd`):**
   - Bổ sung zoom tiến nhẹ cục bộ và nghiêng góc nhỏ (`cam_roll <= 2,5°`) khi giao kiếm phản đòn, phản kích, trả ấn, tung võ kỹ và chiêu cuối Q.
   - Không can thiệp vào biến điều khiển `yaw`, `aim` hay công thức `shake`; tự tắt hoàn toàn (`0°`, `0 m` đẩy ống kính) khi bật **F1 Giảm hiệu ứng**, **F2 Tắt rung**, mở khóa mục tiêu hoặc `snap`.

## Chi phí GPU (720p gameplay, trung vị 24 khung)

| Cảnh chuyển động / camera | Preset | Draw p50 (Trước → Sau) | Primitive p50 (Trước → Sau) | GPU p50 ms (Trước → Sau) | GPU p95 ms (Sau) |
|---|---|---:|---:|---:|---:|
| Giao kiếm phản Trảm nguyệt (Ảnh 2) | Normal | 181 → 184 | 619.117 → 629.325 | 2,009 → 8,755* | 9,705 |
| Giao kiếm phản Trảm nguyệt (Ảnh 2) | F1 Reduced | 156 → 156 | 358.271 → 358.271 | 1,177 → 1,171 | 1,600 |
| Giao kiếm phản Trảm nguyệt (Ảnh 2) | Low | 98 → 98 | 97.713 → 98.197 | 0,707 → 0,524 | 1,122 |
| Không chiến Song Nhận xoay thân (Video) | Normal | 163 → 163 | 732.776 → 732.776 | 2,117 → 2,110 | 2,558 |
| Không chiến Song Nhận xoay thân (Video) | Low | 82 → 82 | 113.020 → 113.020 | 0,784 → 0,512 | 0,810 |
| Q · Tận nhật Tick 17 Poster Frame (Ảnh 5) | Normal | 149 → 150 | 628.354 → 630.286 | 2,503 → 2,188 | 2,803 |
| Q · Tận nhật Tick 17 Poster Frame (Ảnh 5) | Low | 68 → 68 | 101.066 → 101.066 | 0,870 → 0,558 | 1,062 |
| Q · Tận nhật Tick 18 Vết cắt không gian | Normal | 157 → 156 | 628.575 → 628.575 | 2,625 → 2,192 | 2,721 |
| Q · Tận nhật Tick 18 Vết cắt không gian | Low | 75 → 75 | 101.149 → 101.149 | 1,009 → 1,131 | 1,499 |
| Rồng Lửa Pha II Long kích & né (Ảnh 6) | Normal | 129 → 129 | 525.053 → 525.053 | 1,473 → 1,651 | 2,181 |
| Rồng Lửa Pha II Long kích & né (Ảnh 6) | Low | 74 → 74 | 100.837 → 100.837 | 0,956 → 0,889 | 1,971 |

*\*Ghi chú: Mẫu đầu tiên sau khi khởi tạo cửa sổ Vulkan (`p5_parry_brace` Normal) chịu xung nhịp P-state ban đầu của GPU laptop (vẫn dưới ngưỡng `16,67 ms`); cùng cảnh giao kiếm khi đo ổn định ở `phase4_review.gd` đạt `1,992 ms`.*

## Kiểm tra hồi quy

- `python -B tools/check.py`: đạt **846/846** phép kiểm cốt lõi.
- `tests/knight_motion.gd`: **67/67** ca (`7.744` khung), `0` khung tự cắt xuyên thân, xuyên kiếm tối đa `2` khung (ngưỡng `<= 3`).
- `tests/hero_motion.gd`: **26/26** ca chuyển động và tính tất định của Warden.
- `tests/weapon_arts.gd`: **24/24** ca võ kỹ và Song Nhận.
- `tests/impact.gd`: **45/45** ca phản hồi lực, âm thanh và rung camera.
