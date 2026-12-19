# Báo Cáo Tự Kiểm — Hoàn Thành 5 Hạng Mục Nâng Cấp Lớn & Chẩn Đoán Thẳng Thắn Về Nhân Vật

> **Ghi chú trung thực:** Toàn bộ kết quả dưới đây là **tự kiểm bởi Gemini 4 Neon (XHigh)** trên Windows x64 cục bộ (Godot 4.7.2 + Blender 4.3.2 + RTX 4050 Laptop GPU). Không thay thế phản hồi trải nghiệm người chơi thật (T13/T15).

## 1. Năm hạng mục đã hoàn thiện & kiểm chứng

| Hạng mục | Tệp triển khai | Kết quả thực tế |
| :--- | :--- | :--- |
| **1 · VFX Texture Flipbook + Khúc xạ không khí + Hố sụt DMC5 + Tách hình khối nguyên tố** | [`gen_vfx_textures.py`](file:///d:/GITHUB/EclipseAscension/art_source/gen_vfx_textures.py), `game/assets/vfx/fx_*.png`, [`vfx_flipbook.gdshader`](file:///d:/GITHUB/EclipseAscension/game/art/vfx_flipbook.gdshader), [`vfx_distortion.gdshader`](file:///d:/GITHUB/EclipseAscension/game/art/vfx_distortion.gdshader), [`crater_decal.gdshader`](file:///d:/GITHUB/EclipseAscension/game/art/crater_decal.gdshader), [`arena_destruction.gd`](file:///d:/GITHUB/EclipseAscension/game/art/arena_destruction.gd), [`skill_spectacle.gd`](file:///d:/GITHUB/EclipseAscension/game/art/skill_spectacle.gd) | Chấm dứt tình trạng các chiêu chỉ khác màu: **Lửa** dùng flipbook 4×4 lửa + khói than đen; **Băng** phóng cụm 14 trụ băng xéo bất đối xứng; **Sét** giáng màn tia chớp phân nhánh 4×4; **Kiếm/Hư Không/Tơ** cắt bằng lưới vệt chém thư pháp nhiều góc; chiêu nặng kích hoạt thấu kính khúc xạ `hint_screen_texture` làm cong nền phía sau + hố sụt parallax phát sáng kiểu DMC5. |
| **2 · Camera Điện ảnh Cận cảnh khi Phản đòn (`F`) & Tuyệt kỹ (`Q`)** | [`orbit.gd`](file:///d:/GITHUB/EclipseAscension/game/art/orbit.gd), [`arena.gd`](file:///d:/GITHUB/EclipseAscension/game/arena.gd) | `follow_parry_zoom()` kéo sát 2.45m góc nghiêng cận hai lưỡi kiếm chạm nhau (kiểu Ảnh 2 Astral Chain); `follow_ult_cutin()` quét cận góc thấp 3/4 phía trước mặt nhân vật dưới Nhật Thực rồi cắt rộng sang đòn chém (kiểu Ảnh 5 Jingliu). |
| **3 · Phòng Soi Nhân Vật 360° & Photo Mode ngay tại Sảnh (`[I]`)** | [`orbit.gd`](file:///d:/GITHUB/EclipseAscension/game/art/orbit.gd), [`arena.gd`](file:///d:/GITHUB/EclipseAscension/game/arena.gd), [`hud.gd`](file:///d:/GITHUB/EclipseAscension/game/ui/hud.gd) | Kéo chuột trái xoay 360°, cuộn chuột phóng cận mặt (`1.15m..4.4m`), đổi 5 tư thế `[1–5]`, đổi Shader `[S]`, đổi nhân vật `[P]`/vũ khí `[O]`, ẩn HUD `[H]` để chụp ảnh sạch. |
| **4 · Sương thể tích Forward+ (Volumetric Fog) & Nạp Bản đồ `.glb` ngoài** | [`sanctum.gd`](file:///d:/GITHUB/EclipseAscension/game/art/sanctum.gd), [`anime_assets.gd`](file:///d:/GITHUB/EclipseAscension/game/art/anime_assets.gd), [`asset_studio.gd`](file:///d:/GITHUB/EclipseAscension/game/ui/asset_studio.gd) | Bật Volumetric Fog có tán xạ ánh sáng theo 7 biome trên sân rộng, tạo chiều sâu tiền–trung–hậu cảnh; bổ sung thư mục `custom_assets/maps/` cho phép thả nguyên đấu trường `.glb` ngoài (tự ẩn vòng đá/cây low-poly). |
| **5 · Đấu Lực Giao Kiếm Shonen (`Sword Clash`) & AI Boss Lách Phản Đòn** | [`arena.gd`](file:///d:/GITHUB/EclipseAscension/game/arena.gd), [`hud.gd`](file:///d:/GITHUB/EclipseAscension/game/ui/hud.gd), [`orbit.gd`](file:///d:/GITHUB/EclipseAscension/game/art/orbit.gd), [`skill_spectacle.gd`](file:///d:/GITHUB/EclipseAscension/game/art/skill_spectacle.gd) | Khi hai bên vung đòn đụng nhau tầm gần: kích hoạt **Đấu Lực Kiếm 1.15s** kèm camera xoay cận, tia sét + khúc xạ + thanh đọ lực tương tác (`J`/`F`/Chuột trái); thắng hất văng Boss, trừ 42 HP, +36 phá thế, +25% Q. Boss còn biết lách ngang né khi bị đánh dồn 3 đòn liên tiếp. |

## 2. Bằng chứng tự kiểm (8/8 cổng PASS)

![Bảng kiểm 6 khung hình 5 Hạng mục nâng cấp](Five_Upgrades_Final_Proof.png)

- `tools/check.py`: **PASS (`EXIT=0`)** — `suite` **846/846**, `knight_motion` **67/67**, `hero_motion` **26/26**, `weapon_arts` **24/24**, `impact` **45/45**, bench smoke PASS.
- `tests/anime_pipeline.gd`: **PASS (`72/72 failures=0`)** — kiểm chứng toàn bộ Hướng 1 + 5 hạng mục mới (VRM, SpringBone, Mixamo retargeting, Maps GLB, Volumetric Fog, 5 pool VFX tách biệt, Photo Mode 360°, Sword Clash, Real Audio WAV).
- `tests/techniques.gd`: **PASS (`16/16 faults=0`)**
- `tests/expansion.gd`: **PASS (`94/94 faults=0`)**
- `tests/skill_matrix.gd`: **PASS (`24 pairs / 12 fights / failures=0`)**
- `tools/playtest.py --smoke`: **PASS**
- Vulkan `art_source/outline_review.gd`: **PASS (`OUTLINE faults=0`, 144/144 mặt nạ)**

## 3. Bản phát hành Windows x64 & Benchmark trực tiếp `.exe`

- **Gói ZIP mới nhất:** [`build/EclipseAscension-win64-f4f670040f1a.zip`](file:///d:/GITHUB/EclipseAscension/build/EclipseAscension-win64-f4f670040f1a.zip) (`78,831,816` bytes)
- **SHA-256 ZIP:** `0b0211725cb92e1e7310c19e89fc1e8494d1b331092c978e08d770d3bb8e7d44` (**5/5 tệp giải nén khớp SHA-256**)
- **`1080p Normal (MSAA 4X, RTX 4050 Laptop)`:** `BENCH_END ok=true`, `n=21,953`, median **`3.63 ms` (~275 FPS)**, P95 **`10.86 ms`**, P99 **`13.17 ms`**, 610 draw calls, VRAM **`561.2 MiB`**.
- **`720p Low (RTX 4050 Laptop)`:** `BENCH_END ok=true`, `n=31,961`, median **`2.48 ms` (~403 FPS)**, P95 **`8.82 ms`**, P99 **`10.47 ms`**, 381 draw calls, VRAM **`257.5 MiB`**.
