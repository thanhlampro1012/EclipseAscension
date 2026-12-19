# Báo cáo tự kiểm Pha 36 → Pha 41 — Siêu Hiệu Ứng 24 Chiêu Thức 3D Anime, Chuyển Động Mượt Như Người Thật, Quái Vật Cel-Anime, Vết Chém Spline & Giao Diện Sảnh/HUD Gọn Đẹp

**Tự kiểm bởi:** Gemini 4 Neon (XHigh)  
**Mã nguồn (`source_hash`):** `a5cf1b5b0e4fd77bd7a0e61c5961f4feb44a9f4585a4f821a35f9625937ef776` (`a5cf1b5b0e4f`)  
**Ảnh minh họa tổng hợp (6 cảnh, 2608×2224):** `art_source/Phase36_41_Ultimate_Anime_VFX_UI.png`  
**Gói phát hành Windows x64:** `build/EclipseAscension-win64-a5cf1b5b0e4f.zip` (`68.64 MiB`, SHA-256: `9BE915653489BF8DF3459CC9B47320DE6ED2ACC8C79CB717916DDC18BE110626`)

> **Lưu ý trung thực bằng chứng:** Toàn bộ kết quả dưới đây là **tự kiểm tự động và kiểm tra trực quan bởi Gemini 4 Neon (XHigh)** trên máy cục bộ Windows x64 (`NVIDIA GeForce RTX 4050 Laptop GPU`, Godot 4.7.2). Các phép tự kiểm này **không thay thế** đánh giá cảm nhận thực tế (T13/T15) từ người chơi thật.

---

## 1. Tóm tắt thay đổi theo từng pha (Pha 36 → Pha 41)

| Pha | Trọng tâm | Tệp chính đã tạo / cập nhật |
| :--- | :--- | :--- |
| **Pha 36** | **Kiến trúc siêu hiệu ứng chiêu thức 3D Anime đa tầng + mở rộng lên 24 tuyệt kỹ:**<br>- Xây mới 3 shader chuyên dụng: `magic_circle.gdshader` (7 phong cách pháp trận ma pháp xoay 3D dưới chân người thi triển & mục tiêu), `vortex_shell.gdshader` (lốc xoáy, cột thánh quang, vòm thủy, đĩa bồi tụ, lồng điện xuyên thấu giữ màu bão hòa không chói trắng), `element_burst.gdshader` (bùng nổ 64 hạt nguyên tố 1 draw-call theo 4 chế độ quỹ đạo).<br>- Tạo bộ điều phối `skill_spectacle.gd` gắn vào `omens.gd` (bể 4 pháp trận, 4 cụm hạt, 3 vòm sóng chấn động, 6 tia sét gãy khúc 3D, dư âm pháp trận 2,4s trên sàn và ánh sáng chớp nguyên tố), đồng thời bọc shader thể tích lên toàn bộ 20 chiêu cũ và 8 chiêu cuối.<br>- Thêm **4 tuyệt kỹ mới (21–24)**: **21 · Thủy Long Toàn** (vòm cầu thủy xoáy trong suốt + hồi 8 HP + làm chậm Boss), **22 · Nhật Thực Bạo Phá** (siêu tân tinh 8 cánh hỏa diễm + nứt sàn), **23 · Cửu Thiên Thần Lôi** (trụ thánh quang 14m + 6 tia thiên lôi), **24 · Ảnh Nguyệt Liên Trảm** (4 tàn ảnh vây chém 5 nhát 360°), kèm lời thoại & góc máy động riêng. | `game/art/magic_circle.gdshader`, `game/art/vortex_shell.gdshader`, `game/art/element_burst.gdshader`, `game/art/skill_spectacle.gd`, `game/art/omens.gd`, `game/core/technique_spec.gd`, `game/core/battle_lines.gd`, `game/art/orbit.gd`, `game/arena.gd` |
| **Pha 37** | **Vết chém cong Catmull-Rom & cầm vũ khí thực chiến:**<br>- Nâng cấp `ribbon.gd` dùng nội suy **Catmull-Rom 4 bước phụ/đoạn** (`13` mẫu cho đòn mở rộng, giữ chuẩn `7` mẫu & điểm đầu/cuối vật lý chính xác cho kiểm thử cổ điển), mở rộng vầng kiếm năng lượng tới `1,24×–1,62×` vượt đầu kiếm với đuôi vuốt nhọn.<br>- Nâng cấp `blade_trail.gdshader` với nhiễu plasma cuộn theo `TIME`, lõi mực tối tương phản cao, 2 gân năng lượng phụ và tia lửa bay tiếp tuyến; tăng cường `hit_cross_rig` (chữ thập lóe sáng + vệt anamorphic + vòng chấn động kép) và dáng vung vũ khí cho 4 tuyệt kỹ mới. | `game/art/ribbon.gd`, `game/art/blade_trail.gdshader`, `game/art/vessel.gd`, `game/art/omens.gd` |
| **Pha 38** | **Chuyển động mượt tự nhiên như người thật & tinh chỉnh 3D Anime:**<br>- Thêm bộ làm mượt chuyển trạng thái có chỉ mục tick (`smooth_cache`) lên xương thân trên/đầu/tay tự do/áo/tóc để xóa hoàn toàn hiện tượng khựng 1 khung hình mà vẫn giữ 100% tính xác định khi giữ khung (`hold`) và điểm khóa vũ khí/bàn chân.<br>- Mô phỏng **lò xo bậc 2 có quán tính vận tốc & góc xoay** (`hair_disp`, `hair_vel`) cho toàn bộ tóc dài, mái, khăn, nơ và vạt váy.<br>- Thêm **IK tay trái cầm cán vũ khí 2 tay** cho Đại Kiếm, Thương, Lưỡi Hái, Thiết Bổng; dáng đứng chuẩn bị *contrapposto* tự nhiên có nhịp thở & chớp mắt cả ngoài sảnh lẫn khi đứng nghỉ; gối nhún giảm chấn khi tiếp đất (`land_squash`); tinh chỉnh shader da sứ cel-shading và viền sáng anime ở `star_cloth.gdshader` & `star_face.gdshader`. | `game/art/star_pose.gd`, `game/art/vessel.gd`, `game/art/star_cloth.gdshader`, `game/art/star_face.gdshader` |
| **Pha 39** | **Cel-Anime hóa toàn diện 3 siêu quái 3D & mượt hóa động học:**<br>- Tạo shader `anime_monster.gdshader` (cel-shading 3 tầng bóng màu sâu, vân năng lượng nguyên tố phát sáng nhịp đập, viền Fresnel rực nét, chớp trắng-vàng khi trúng đòn, chế độ màng cánh rồng phát quang xuyên sáng & đồng tử vũ trụ đa vòng co giãn không méo UV, kết hợp viền mực `star_ink.gdshader`).<br>- Áp dụng lọc mượt hàm mũ cho độ cao/nghiêng/lật cánh **Thiên Long** (nhịp vỗ số 8 kèm nâng thân tự nhiên), nhịp bò 8 chân theo tốc độ thật cho **Hắc Nhện** (hết quay chân loạn khi đứng yên), và dõi mắt/xoay vòng mượt cho **Đa Nhãn Quái** kèm tia `prism_beam` & hơi thở `vortex_shell`. | `game/art/anime_monster.gdshader`, `game/art/monstrosities.gd` |
| **Pha 40** | **Thiết kế lại toàn diện giao diện Ngoài Sảnh & Trong Game gọn đẹp chuẩn AAA Anime:**<br>- **Ngoài Sảnh (`title`):** Chỉnh góc camera để cả nữ kiếm sĩ và Boss đứng thoáng hoàn toàn bên phải (`~72%` màn hình trống sạch); thu gọn tiêu đề, nút **Khiêu chiến** và thẻ trang bị tương tác bấm chuột trực tiếp (`Hệ`, `Vũ khí`, `Kho 24 Chiêu`, `Sân đấu`) về cột trái mảnh `296 px`; thanh cài đặt nhanh 1 dòng gọn góc trên phải; dải chọn 15 Boss 2 hàng siêu mảnh căn giữa sát mép dưới.<br>- **Trong Game (`play`):** Thu nhỏ ~40–50% diện tích chiếm chỗ của thanh máu Boss góc trên trái, bảng sinh lực + 2 hạt tích trữ **Né** (`NÉ ◆◆`) góc dưới trái, cụm 4 ô chiêu `40×40` + `[E]` + `[Q]` + `[N]` đối xứng chính giữa (`448×64`), thu gọn bảng **Dư Ảnh** xuống thẻ mảnh góc dưới phải khi chưa có ấn, dải thoại điện ảnh không chồng lấn và bảng **Kho 24 Chiêu 4×6** gọn chữ không cắt từ. | `game/ui/hud.gd`, `game/ui/skill_bar.gd`, `game/art/orbit.gd`, `game/arena.gd` |
| **Pha 41** | Kiểm thử toàn diện 7 cổng tự động + chụp & rà soát trực quan 6 khung hình (đã chỉnh lại bloom/độ trong suốt hiệu ứng, góc máy sảnh và nhãn bảng 24 chiêu ở lượt 2), dọn `_temp`, đóng gói Windows x64, xác minh **5/5 SHA-256**, đo benchmark trực tiếp trên `.exe`. | `tests/expansion.gd`, `art_source/phase36_41_capture.gd`, `art_source/Phase36_41_Ultimate_Anime_VFX_UI.png`, `build/EclipseAscension-win64-a5cf1b5b0e4f.zip` |

---

## 2. Kết quả tự kiểm tự động (7/7 cổng ĐẠT 100%)

| Cổng kiểm tra | Lệnh thực thi | Kết quả thực tế |
| :--- | :--- | :--- |
| Bộ kiểm tra cốt lõi & chuyển động | `python -B tools/check.py` | **ĐẠT:** `suite.gd` `846/846 failed=0`, `KNIGHT_SKIN` `67/67 faults=0` (`min_y=0.002146`, `hero_self=0`, `boss_self=0`), `HERO_MOTION` `26/26 faults=0`, `WEAPON_ARTS` `24/24 faults=0`, `IMPACT` `45/45 faults=0`, `bench --smoke OK` |
| Tuyệt kỹ & Kho chiêu cơ sở | `tests/techniques.gd` | **ĐẠT:** `TECHNIQUES cases=16 faults=0` |
| Mở rộng 15 Boss / 8 Hệ / 7 Vũ khí / 24 Chiêu / Quái Cel-Anime | `tests/expansion.gd` | **ĐẠT:** `EXPANSION cases=80 faults=0` |
| Ma trận chiến đấu xác định (M03) | `tests/skill_matrix.gd` | **ĐẠT:** `M03 pairs=24 fights=12 failures=0` (giữ nguyên tick `4266 / 4462 / 5507`) |
| Tự kiểm khói P01 | `python -B tools/playtest.py --smoke` | **ĐẠT:** `Tự kiểm P01 hoàn tất.` |
| Kiểm tra đường viền GPU Vulkan A04 (`1280×720`) | `art_source/outline_review.gd` | **ĐẠT:** `OUTLINE faults=0` (`144/144` mặt nạ) |
| Chụp & duyệt trực quan 6 cảnh Pha 36–41 | `art_source/phase36_41_capture.gd` | **ĐẠT:** `STITCHED_P41 OK 2608x2224`, đã duyệt trực quan đủ 6/6 khung hình sau lượt tinh chỉnh bloom, góc sảnh & nhãn kho 24 chiêu |

---

## 3. Xác minh đóng gói Windows Release (5/5 SHA-256 khớp)

| Tệp trong `build/EclipseAscension-win64-a5cf1b5b0e4f.zip` | SHA-256 | Khớp sau giải nén |
| :--- | :--- | :---: |
| `EclipseAscension.exe` | `D34D36F3BE1A6C49C56525AE86469B92E4F417DDF0B43CF00DD80C385C4B0562` | ĐẠT |
| `EclipseAscension.pck` | `4A5FFC8BFEEC0F544EE3598114140158D438039121729008DAA99AA3C8ACDFD2` | ĐẠT |
| `GODOT-NOTICES.txt` | `B8C0EA0C369F2DF7DED98E475D4CF1AADDAECE861BD47CB694C6B5216220FA11` | ĐẠT |
| `LICENSE` | `0348EF5C2E4C5EECEF9609C195DA6054273B7BEFD1327C7A5B9322067270D349` | ĐẠT |
| `NOTICES.md` | `B8C4116D831C0E25AC9F788C2A8A0B48326A3BDC7B89054EA2774AFA9F9CC420` | ĐẠT |

---

## 4. Benchmark thực đo trên `EclipseAscension.exe`

Môi trường đo: Windows x64, `NVIDIA GeForce RTX 4050 Laptop GPU`, WASAPI 48 kHz, `--disable-vsync`, `release=true`.  
*Ghi chú minh bạch:* Cả 2 lượt đo đều đạt `BENCH_END ok=true pass=3 scene=edge tick=220` với **`0` lỗi Godot** (`RUN1_GODOT_ERRORS=0`, `RUN2_GODOT_ERRORS=0`). Tệp `errors.log` dưới cờ `--verbose` có duy nhất cảnh báo `Loader Message` của Vulkan Layer Registry phía máy Windows (`EOSOverlayVkLayer-Win64.json` từ Epic Games Launcher), không phát sinh từ game.

| Cấu hình | Phân đoạn (ổn định `pass 3`) | Số khung hình | Trung vị `p50` | `p95` | `p99` | Tối đa `max` | Draw calls / Primitives | RAM đỉnh / VRAM đỉnh |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **`1080p Normal`** (`1920×1080`, `scale=1.0`, MSAA 4×) | `match 3` | `3.434` | **`4.237 ms`** (~236 FPS) | `13.783 ms` | `16.408 ms` | `21.046 ms` | `609` / `718.436` | `1.060,82 MiB` / `645,39 MiB` |
| **`1080p Normal`** | `edge 3` | `837` | **`3.544 ms`** (~282 FPS) | `8.422 ms` | `9.918 ms` | `11.788 ms` | `473` / `665.382` | `1.060,82 MiB` / `645,39 MiB` |
| **`720p Low`** (`1280×720`, `scale=0.78`, MSAA tắt) | `match 3` | `7.617` | **`2.276 ms`** (~439 FPS) | `7.624 ms` | `9.004 ms` | `11.594 ms` | `380` / `118.831` | `1.042,32 MiB` / `350,79 MiB` |
| **`720p Low`** | `edge 3` | `1.319` | **`2.044 ms`** (~489 FPS) | `6.938 ms` | `8.534 ms` | `9.519 ms` | `315` / `111.748` | `1.042,32 MiB` / `350,79 MiB` |
