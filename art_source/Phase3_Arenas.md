# Pha 3 · Kiến trúc ba đấu trường, đá vỡ 3D và quy mô thiên thể

Tự kiểm bởi **Gemini 4 Carbon (High)** ngày 18/12/2026 trên Godot 4.7.2 Forward+ Vulkan, RTX 4050 Laptop. Đây là kết quả tự kiểm kỹ thuật và hình ảnh của mô hình hỗ trợ, không thay thế phiếu người chơi T15 hay quyết định nghiệm thu cổng M của Lâm.

- **Mốc xuất phát (sau Pha 2):** `55143bd737567c53e494f11cfdcd8bc055f7582f02a22e3aab60c0d617facfd7`
- **Bảng ảnh đối chiếu Trước/Sau (720p gameplay):** [Phase3_Arenas.png](Phase3_Arenas.png)

## Thay đổi chính trên ba đấu trường

1. **Quy mô thiên thể và bầu trời (`game/art/celestial.gdshader`, `game/art/sunbeam.gdshader`):**
   - Mở rộng bán kính thiên thể Nhật Thực / Nguyệt Thực (`SUN_R = 0.186`), thêm vành astrolabe ngoài, bề mặt khối cầu có địa hình tối và khe nứt địa chất phát sáng ở Đài Tàn Nhật / Lò Thiên Thạch, cùng mặt trăng băng ánh bạc-lam và dải mây lụa đối xứng ở Điện Gương (hướng bố cục Ảnh 4 và Ảnh 5).
   - Bổ sung hệ tia nắng xiên khí quyển (`sunbeam.gdshader`) và hạt lá phong đỏ-vàng / tinh thể băng bay xoáy ở ngoại vi sân (`build_sunbeams()`, `build_petals()` trong `game/art/sanctum.gd`), tự động tắt ở F1 và Low.
2. **Đài Tàn Nhật (`game/art/sanctum.gd`, `game/art/dial.gdshader`, `game/art/grove.gd`):**
   - Dựng cặp vòm gãy dẫn mắt và các mảnh đá khóa vòm lơ lửng ngay trên khe mở Nhật Thực ở khung hình đầu tiên có quyền điều khiển, kết hợp viền đá mẻ gộp 1 draw call ngoài bán kính 12,0 m (`build_curb()`).
   - Bổ sung độ nổi pháp tuyến 3D cho khe gạch sứ chàm, gờ vát và hoa văn đồng khảm trên mặt đài; tăng tán lá phong ba tầng sắc độ ngoài biên.
3. **Lò Thiên Thạch và Đá vỡ Chấn địa 3D (`game/art/fracture.gd`, `game/art/fracture.gdshader`, `game/art/furnace.gdshader`):**
   - Chuyển vết nứt phẳng sang hố nứt 3D có parallax theo tia nhìn, vách khe đá và lõi dung nham phát sáng, kết hợp 12 mảng đá vát cạnh bật nghiêng quanh tâm chấn, 16 mảnh đá văng theo quỹ đạo trọng lực và đèn hắt cam-đỏ cục bộ không bóng (dùng cho cả Vỡ vành nhật và Chấn địa của Rồng Lửa).
   - Tăng độ nổi đá bazan và gân tinh thể băng bên trong lối nguội rộng `2,10 m`, giữ chuẩn màu 24/24 điểm mép ở cả ba preset.
4. **Điện Gương (`game/art/glass_floor.gdshader`, `game/art/looking_glass.gdshader`, `game/art/mirror_hall.gd`):**
   - Nâng sàn băng thành mặt gương tối phản chiếu cực quang, vầng trăng, vòng hào quang dưới chân hai nhân vật và hai tầng vết nứt băng + bụi sao chìm theo chiều sâu parallax; tự hạ độ bóng trên vùng báo Tia gương và Dấu băng để giữ tương phản đọc đòn.
   - Bổ sung mặt cắt pha lê đa diện cho 6 trụ gương (nguyên / đang dẫn tia / đóng băng) và đỉnh astrolabe treo giữa các vòm băng.

## Chi phí GPU (720p gameplay, trung vị 64 khung sau khởi động)

| Cảnh | Preset | Draw p50 (Trước → Sau) | Primitive p50 (Trước → Sau) | GPU p50 ms (Trước → Sau) |
|---|---|---:|---:|---:|
| Đài Tàn Nhật · Mở trận | Normal | 142 → 150 | 393.446 → 445.516 | 1,633 → 2,130 |
| Đài Tàn Nhật · Mở trận | Low | 73 → 74 | 84.396 → 86.828 | 0,323 → 0,392 |
| Đài Tàn Nhật · Vỡ vành nhật | Normal | 185 → 189 | 431.337 → 481.779 | 1,378 → 1,792 |
| Đài Tàn Nhật · Vỡ vành nhật | Low | 98 → 100 | 96.753 → 98.613 | 0,366 → 0,459 |
| Lò Thiên Thạch · Chấn địa | Normal | 150 → 163 | 523.597 → 525.821 | 1,321 → 1,877 |
| Lò Thiên Thạch · Chấn địa | Low | 92 → 94 | 99.279 → 101.189 | 0,395 → 0,447 |
| Lò Thiên Thạch · Lối nguội | Normal | 133 → 135 | 522.788 → 524.732 | 1,361 → 1,639 |
| Lò Thiên Thạch · Lối nguội | Low | 78 → 79 | 98.444 → 100.368 | 0,381 → 0,602 |
| Điện Gương · Tia gương | Normal | 166 → 184 | 471.163 → 506.651 | 1,311 → 1,683 |
| Điện Gương · Tia gương | Low | 78 → 82 | 89.719 → 114.319 | 0,369 → 0,663 |

## Kiểm tra hồi quy

- `python -B tools/check.py`: đạt **846/846**, 67 ca Kỵ Sĩ (7.744 khung), 26 ca Warden, 24 ca võ kỹ, 45 ca impact và bench smoke.
- `art_source/furnace_review.gd`: đạt **24/24** mẫu màu hai mép lối nguội `2,10 m` qua hai pha ở Normal, F1 và Low (`faults=0`).
- Không thay đổi bất kỳ tệp nào trong `game/core/`, collision hoặc bán kính đấu trường.
