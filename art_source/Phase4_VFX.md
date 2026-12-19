# Pha 4 · Hệ thống VFX 3D Anime đa lớp (Ink-Core Slash, Giao kiếm và Nguyên tố 3D)

Tự kiểm bởi **Gemini 4 Carbon (High)** ngày 18/12/2026 trên Godot 4.7.2 Forward+ Vulkan, RTX 4050 Laptop. Đây là kết quả tự kiểm của mô hình hỗ trợ, không thay thế phiếu người chơi T15.

- **Bảng ảnh đối chiếu Trước/Sau (720p gameplay):** [Phase4_VFX.png](Phase4_VFX.png)

## Thay đổi chính về VFX

1. **Vệt chém Anime Ink-Core + Neon Rim (`game/art/blade_trail.gdshader`, `game/art/ribbon.gd`, `game/art/impact.gdshader`):**
   - Chuyển `blade_trail.gdshader` và `impact.gdshader` từ `blend_add` đơn lớp sang `blend_mix` HDR có lõi mực tối (chàm đậm / tím hoàng gia cho Warden, đỏ mực cho chiêu đối địch), bao ngoài bằng cạnh neon HDR rực, vệt gió kép và đuôi xé mép bằng nhiễu UV (`glaze_noise`).
   - Toàn bộ vùng trống của quad giữ `ALPHA = 0.0` nên không phủ tối lên nhân vật hay sàn đấu.
2. **Giao kiếm, vòng phản thiên văn và tia lửa văng dài (`game/art/parry.gdshader`, `game/art/sparks.gdshader`):**
   - Mở thoáng tâm giao điểm kiếm (`r < 0.23`) trong `parry.gdshader` để lộ rõ cổ tay và hai cạnh kiếm khóa chéo; bổ sung vòng astrolabe vàng kép 12 vạch độ cùng tia chéo có viền mực tối nổi trên nền đá sáng.
   - Kéo dài vệt tia lửa thép theo vector vận tốc (`sparks.gdshader`) với đầu sáng trắng-vàng / lam ngọc và đuôi tàn lửa, kèm vòng xung kích và tia hồ quang phân nhánh sắc hơn khi Vỡ giáp (`ARMOR`).
3. **Nguyên tố 3D thật (`game/art/ice_crystal.gdshader`, `game/art/breath.gdshader`, `game/art/prism_beam.gdshader`, `game/art/drake.gd`, `game/art/mirror_hall.gd`):**
   - **Dấu băng (`frost`):** Thêm 14 mũi tinh thể băng đa diện 3D mọc dần từ tâm dấu chân theo tiến độ lấy đà (đổi sang sắc lam-hổ phách khi kích hoạt Tro lạnh) và 24 gai băng 3D bung tỏa tức thì ngay tick phát nổ, tự dọn sạch khi hết nhịp hồi, bị ngắt hoặc giảm FX.
   - **Hỏa tức (`breath`):** Nâng mesh lửa lên 4 lớp vòm thể tích 3D trong cùng 1 draw call (lõi plasma trắng-vàng, lưỡi lửa xoáy cam-đỏ, lớp khói tro núi lửa viền ngoài và tàn lửa bay nhanh), vẫn rẽ đôi sạch quanh đường nhìn tới Warden khi phản đòn.
   - **Tia gương (`prism`):** Bọc vỏ tia xoắn kép (`prism_beam.gdshader`) quanh trục tia đi và tia phản mà không thay đổi biến đổi hình học gốc của hai đoạn tia.
   - Toàn bộ shader mới được nạp sớm RID tại `Omens._ready()` để tránh khựng khung hình lần đầu.

## Chi phí GPU (720p gameplay, trung vị 32 khung)

| Cảnh VFX | Preset | Draw p50 (Trước → Sau) | Primitive p50 (Trước → Sau) | GPU p50 ms (Trước → Sau) |
|---|---|---:|---:|---:|
| Chém nặng Song Nhận | Normal | 155 → 155 | 625.569 → 625.569 | 2,449 → 1,807 |
| Chém nặng Song Nhận | Low | 78 → 78 | 99.653 → 99.653 | 0,418 → 0,516 |
| Phản Trảm nguyệt | Normal | 178 → 178 | 618.113 → 618.113 | 2,055 → 1,992 |
| Phản Trảm nguyệt | Low | 98 → 98 | 97.713 → 97.713 | 0,568 → 0,584 |
| Dấu băng 3D nổ | Normal | 187 → 189 | 507.954 → 508.098 | 1,454 → 2,277 |
| Dấu băng 3D nổ | Low | 86 → 86 | 115.542 → 115.542 | 0,589 → 0,607 |
| Hỏa tức 3D phản đòn | Normal | 160 → 160 | 529.800 → 531.080 | 1,653 → 1,857 |
| Hỏa tức 3D phản đòn | Low | 99 → 99 | 104.462 → 105.742 | 0,683 → 0,706 |
| Tia gương xoắn kép | Normal | 187 → 189 | 508.798 → 508.806 | 1,730 → 1,470 |
| Tia gương xoắn kép | Low | 82 → 84 | 115.498 → 115.506 | 0,766 → 0,726 |

## Kiểm tra hồi quy

- `python -B tools/check.py`: đạt **846/846**, 67 ca Kỵ Sĩ, 26 ca Warden, 24 ca võ kỹ, 45 ca impact và bench smoke.
- `art_source/outline_review.gd` (A04 Q chồng Xuyên nhật): đạt **144/144** mẫu (`faults=0`), tổng số pixel viền mất chỉ `326 / 721.498` (`0,0452%`), mẫu cao nhất `44 / 5.247` (`0,839%`).
