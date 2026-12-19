# Hướng dẫn nhập Nhân vật 3D Anime (VRoid `.vrm`), Animation Mixamo & Âm thanh thật

**Không cần mở Godot Editor, không cần biên dịch lại code.** Mọi tệp thả vào thư mục `custom_assets/` (nằm cạnh `EclipseAscension.exe` hoặc trong thư mục gốc dự án) sẽ được game nạp trực tiếp bằng **Shader Cel-Toon Anime (Honkai / Genshin)**, **Viền mực theo màu Albedo**, **Vật lý tóc & váy SpringBone** và **Gắn vũ khí thật vào tay nhân vật**.

---

## Bước 1 — Nhân vật 3D Anime chuẩn (hết hẳn chất robot)

1. Tải **VRoid Studio** (miễn phí trên Steam hoặc vroid.com) — hoặc lấy mẫu `.vrm` miễn phí bản quyền từ VRoid Hub / Booth.
2. Trong VRoid Studio chọn **Export as VRM** (VRM 0.0 hoặc VRM 1.0 đều được hỗ trợ tự động).
3. Thả tệp `.vrm` (hoặc `.glb`) vào `custom_assets/heroes/`:
   - Đặt tên bất kỳ (vd: `KiemTien.vrm`) -> tự gắn vào ô Nhân vật 1..8.
   - Đặt tên theo ô: `hero_0.vrm` .. `hero_7.vrm`, hoặc `hero_default.vrm` để áp dụng cho mọi nhân vật.
4. Vào game nhấn **`[U]`** mở **Kho Model 3D Anime** -> bấm **`[F11]`** (Tải lại ngay). Game tự động:
   - Chuẩn hóa chiều cao (`1.72m`), tự xoay đúng hướng mặt về phía Boss.
   - Giữ nguyên toàn bộ **texture vẽ tay** (mắt, mặt, tóc, trang phục) và áp **Shader Cel-Toon Anime + Angel-Ring tóc + Viền mực**.
   - Tự kích hoạt **vật lý Verlet SpringBone** cho tóc, đuôi tóc, váy, áo choàng và biểu cảm chớp mắt tự nhiên.
   - Gắn kiếm/vũ khí thẳng vào khớp tay thật `RightHand` / `LeftHand`.

*(Tương tự với Boss: thả file `.glb`/`.vrm` vào `custom_assets/bosses/` theo tên `knight.glb`, `shogun.glb`, `duelist.glb`, `fox.glb`, `titan.glb`... hoặc `boss_default.glb`. Với Bản đồ Đấu trường: thả bối cảnh `.glb` vào `custom_assets/maps/map_default.glb` — game sẽ tự ẩn vòng đá cây low-poly và hiển thị thế giới 3D của bạn! Ngoài Sảnh bấm **`[I]`** để bật **Chế độ Soi Nhân Vật 360° / Chụp Ảnh**.)*

---

## Bước 2 — Chuyển động mượt như người thật (Animation Mixamo)

1. Vào **mixamo.com** (miễn phí), chọn các đòn kiếm/di chuyển (tải dạng **FBX Binary**, chọn **Without Skin**):
   - Đặt tên file theo hành động: `idle.fbx`, `run.fbx`, `dash.fbx`, `jump.fbx`, `attack_1.fbx`, `attack_2.fbx`, `attack_3.fbx`, `heavy.fbx`, `parry.fbx`, `guard.fbx`, `hurt.fbx`, `skill.fbx`, `ultimate.fbx`, `victory.fbx`.
2. Gom tất cả file `.fbx` vào 1 thư mục rồi chạy 1 lệnh PowerShell để Blender đóng gói thành 1 file `.glb`:
   ```powershell
   python tools/prepare_anime_assets.py anims "D:\Downloads\mixamo_sword"
   ```
3. File `custom_assets/animations/mixamo_pack.glb` sẽ tự được tạo -> nhấn **`[F11]`** trong game để áp dụng ngay (tự động retarget từ khung xương Mixamo sang khung xương VRoid!).

---

## Bước 3 — Âm thanh thu âm thật (Foley kiếm thép, nguyên tố, nhạc nền)

Thả file `.wav`, `.ogg` hoặc `.mp3` miễn phí bản quyền (CC0 từ Freesound / Sonniss / Kenney) vào `custom_assets/audio/` với tên tương ứng:

| Nhóm âm | Tên tệp hỗ trợ (`.wav` / `.ogg` / `.mp3`) |
| :--- | :--- |
| **Kiếm & Va chạm** | `slash`, `sword_light`, `sword_heavy`, `sword_twin`, `parry`, `hit`, `block`, `break`, `dash`, `haki_clash`, `totality`, `finish` |
| **9 Nguyên tố** | `elem_fire`, `elem_water`, `elem_lightning`, `elem_ice`, `elem_wind`, `elem_earth`, `elem_light`, `elem_void`, `elem_nature` |
| **Quái & Nhạc nền** | `roar_dragon`, `screech_spider`, `drone_eldritch`, `bgm_knight`, `bgm_dragon`, `bgm_empress`, `bgm_default`, `ambient` |

Nhấn **`[F11]`** trong Sảnh hoặc Tạm dừng để tải lại toàn bộ ngay lập tức mà không cần tắt game!
