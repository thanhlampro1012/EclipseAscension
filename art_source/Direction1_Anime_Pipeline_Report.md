# Báo Cáo Tự Kiểm — Chuyển Đổi Toàn Bộ Sang Hướng 1 (3D Anime VRM / GLB / Mixamo / Real Audio Pipeline)

> **Ghi chú trung thực:** Toàn bộ kết quả dưới đây là **tự kiểm bởi Gemini 4 Neon (XHigh)** trên Windows x64 cục bộ (Godot 4.7.2 + Blender 4.3.2 + RTX 4050 Laptop GPU). Tự kiểm tự động và ảnh chụp không thay thế đánh giá trải nghiệm người chơi thật (T13/T15).

## 1. Kiến trúc Hướng 1 đã hoàn thiện

| Thành phần | Tệp triển khai | Tính năng cốt lõi |
| :--- | :--- | :--- |
| **Shader Cel-Toon Anime & Viền mực** | [`anime_cel.gdshader`](file:///d:/GITHUB/EclipseAscension/game/art/anime_cel.gdshader), [`anime_outline.gdshader`](file:///d:/GITHUB/EclipseAscension/game/art/anime_outline.gdshader) | Giữ nguyên texture vẽ tay Albedo/Normal/Emission/Alpha-Scissor của model `.vrm`/`.glb`; tách tự động Da mặt (SSS ấm, hết bóng mũi gắt), Tóc (Angel-Ring kép), Mắt (giữ sáng), Vải/Giáp (2-tone Cel + Backlit Rim); viền mực tự pha theo màu Albedo và co giãn theo khoảng cách. |
| **Bộ nạp Runtime VRM / GLB & Khung xương** | [`anime_assets.gd`](file:///d:/GITHUB/EclipseAscension/game/art/anime_assets.gd), [`anime_avatar.gd`](file:///d:/GITHUB/EclipseAscension/game/art/anime_avatar.gd) | Nạp trực tiếp `.vrm` (VRM 0.x & 1.0) và `.glb` ngay khi chạy `EclipseAscension.exe` (không cần mở Godot); tự nhận diện 20 khớp Humanoid (VRoid `J_Bip_*`, Mixamo `mixamorig:*`, Unity, Blender); **Global-Space Retargeting** bất biến trục xương từ Mixamo sang VRoid; **Verlet SpringBone** vật lý tóc/váy/ruy-băng theo thời gian thực; **VRM BlendShapes** (chớp mắt/biểu cảm); gắn vũ khí vào xương tay thật (`BoneAttachment3D`) nối thẳng với vệt chém kiếm. |
| **Nạp Âm thanh thật ngoài (WAV / OGG / MP3)** | [`chime.gd`](file:///d:/GITHUB/EclipseAscension/game/sound/chime.gd) | Quét `custom_assets/audio/` và ghi đè trực tiếp tiếng kiếm, 9 nguyên tố, quái gầm và nhạc nền BGM bằng file thu âm thật; tự khôi phục về mặc định khi xóa file. |
| **Giao diện Kho Model `[U]` & Nạp nóng `[F11]`** | [`asset_studio.gd`](file:///d:/GITHUB/EclipseAscension/game/ui/asset_studio.gd), [`hud.gd`](file:///d:/GITHUB/EclipseAscension/game/ui/hud.gd), [`arena.gd`](file:///d:/GITHUB/EclipseAscension/game/arena.gd) | Mở thư mục `custom_assets/` thẳng bằng Windows Explorer, tải lại nóng `[F11]`, đổi live 3 preset Shader Anime, độ dày viền nét, bật/tắt SpringBone, ẩn phụ kiện robot, và bật xem thử khung xương Humanoid mượt Demo (`demo_anime_rig.glb` + `demo_combat_anims.glb`). |
| **Chữa cháy trắng VFX & Độ tương phản Tuyết** | [`vortex_shell.gdshader`](file:///d:/GITHUB/EclipseAscension/game/art/vortex_shell.gdshader), [`element_burst.gdshader`](file:///d:/GITHUB/EclipseAscension/game/art/element_burst.gdshader), [`blade_trail.gdshader`](file:///d:/GITHUB/EclipseAscension/game/art/blade_trail.gdshader), [`sanctum.gd`](file:///d:/GITHUB/EclipseAscension/game/art/sanctum.gd), [`dial.gdshader`](file:///d:/GITHUB/EclipseAscension/game/art/dial.gdshader), [`furnace.gdshader`](file:///d:/GITHUB/EclipseAscension/game/art/furnace.gdshader) | Giảm bloom tràn (`glow_bloom=0.025`, `glow_hdr_threshold=1.22`), khoét trong tâm dome VFX để Hero/Boss luôn sắc nét không bị cháy trắng bệch, chỉnh lại sàn tuyết sang hệ màu tuyến tính (linear) có tương phản. |
| **Công cụ đóng gói Mixamo & Hướng dẫn** | [`prepare_anime_assets.py`](file:///d:/GITHUB/EclipseAscension/tools/prepare_anime_assets.py), [`HUONG_DAN_NHAP_ANIME_3D.md`](file:///d:/GITHUB/EclipseAscension/HUONG_DAN_NHAP_ANIME_3D.md) | 1 lệnh Python + Blender đóng gói cả thư mục `.fbx` từ Mixamo thành 1 file `mixamo_pack.glb` sẵn dùng. |

## 2. Bằng chứng tự kiểm (8/8 cổng PASS)

![Bảng kiểm 6 khung hình Hướng 1](Direction1_Anime_Pipeline_Proof.png)

- `tools/check.py`: **PASS (`EXIT=0`)** — `suite` **846/846**, `knight_motion` **67/67**, `hero_motion` **26/26**, `weapon_arts` **24/24**, `impact` **45/45**, bench smoke PASS.
- `tests/anime_pipeline.gd`: **PASS (`55/55 failures=0`, 0 leak)** — kiểm chứng nạp `.vrm` thực tế, map 19/20 khớp VRoid `J_Bip_*`, 8 chuỗi SpringBone tóc/váy, chuyển Shader Cel-Toon giữ texture, retarget 6 clip Mixamo `mixamorig:*` → VRoid, gắn kiếm `BoneAttachment3D`, UI `[U]`, và ghi đè âm `.wav` thật.
- `tests/techniques.gd`: **PASS (`16/16 faults=0`)**
- `tests/expansion.gd`: **PASS (`94/94 faults=0`)**
- `tests/skill_matrix.gd`: **PASS (`24 pairs / 12 fights / failures=0`)**
- `tools/playtest.py --smoke`: **PASS**
- Vulkan `art_source/outline_review.gd`: **PASS (`OUTLINE faults=0`, 144/144 mặt nạ)**

## 3. Bản phát hành Windows x64 & Benchmark trực tiếp `.exe`

- **Gói ZIP mới nhất:** [`build/EclipseAscension-win64-c768773020fa.zip`](file:///d:/GITHUB/EclipseAscension/build/EclipseAscension-win64-c768773020fa.zip) (`77,322,499` bytes)
- **SHA-256 ZIP:** `13e76728200aa6e5ae5a69582bca12afa195df13ff52cee970de38b74de519fa` (**5/5 tệp giải nén khớp SHA-256**)
- **`1080p Normal (MSAA 4X, RTX 4050 Laptop)`:** `BENCH_END ok=true`, `n=22,075` khung hình, median **`3.94 ms` (~254 FPS)**, P95 **`10.17 ms`**, P99 **`12.39 ms`**, 613 draw calls, VRAM **`557.7 MiB`**.
- **`720p Low (RTX 4050 Laptop)`:** `BENCH_END ok=true`, `n=38,075` khung hình, median **`2.15 ms` (~464 FPS)**, P95 **`7.07 ms`**, P99 **`8.68 ms`**, 395 draw calls, VRAM **`244.5 MiB`**.
