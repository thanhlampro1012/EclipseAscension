# Báo cáo tự kiểm Pha 30 → Pha 35 — Nhân vật 3D Anime Blender, Chiến đấu Linh hoạt, 3 Siêu Quái Boss (15 Boss) & Âm thanh Chiến đấu AAA

**Tự kiểm bởi:** Gemini 4 Neon (XHigh)  
**Mã nguồn (`source_hash`):** `87dbaeb5df1bba89ec6f6f7c9c2921a834776768522974541ceace0076e4fd0f` (`87dbaeb5df1b`)  
**Ảnh minh họa tổng hợp (6 cảnh, 2608×2224):** `art_source/Phase30_35_Anime_Monsters_Audio.png`  
**Gói phát hành Windows x64:** `build/EclipseAscension-win64-87dbaeb5df1b.zip` (`68.59 MiB`, SHA-256: `DE8291AFE4F2708C6D7FB0C22A91537E450EEFF08F557983B149C8E087295BAA`)

> **Lưu ý trung thực bằng chứng:** Toàn bộ kết quả dưới đây là **tự kiểm tự động và kiểm tra trực quan bởi Gemini 4 Neon (XHigh)** trên máy cục bộ Windows x64 (`NVIDIA GeForce RTX 4050 Laptop GPU`, Godot 4.7.2, Blender 4.3.2). Các phép tự kiểm này **không thay thế** đánh giá cảm nhận thực tế (T13/T15) từ người chơi thật.

---

## 1. Tóm tắt thay đổi theo từng pha (Pha 30 → Pha 35)

| Pha | Trọng tâm | Tệp chính đã tạo / cập nhật |
| :--- | :--- | :--- |
| **Pha 30** | Điêu khắc mới hoàn toàn nhân vật nữ kiếm sĩ 3D Anime trong **Blender 4.3.2** (~31.202 tam giác, `body` 24.158 + tay/vũ khí, bake Normal + AO + Roughness `1024×1024`), tách riêng material slot `skin` (da cel-shading ấm không bị ám màu áo giáp), `hair`, `silk`, `steel`, `face` (mắt anime to có điểm nhấn sáng), áo choàng bolero nối vai, corset đồng hồ cát, váy xếp ly, tay áo loe rời, tất *zettai ryouiki* và mái tóc cascade liền mạch phía sau. | `art_source/build_anime_heroine.py`, `game/assets/warden/AnimeHeroine.glb`, `game/assets/warden/AnimeHeroine.png`, `game/art/star_cloth.gdshader`, `game/art/star_face.gdshader`, `game/art/star_skin.gd`, `game/art/star_pose.gd` |
| **Pha 31** | Xóa bỏ cảm giác chiến đấu cứng/tù: **Flash-Step 2 tích trữ** (`dash_charges = 2`, hồi `36` tick), **Magnetic Gap-Closer Lunge** tự lướt bám mục tiêu tới `0.28 m/tick` trong tầm `7.8 m`, hủy hoạt ảnh sớm (`age >= contact + 1`) sang né/nhảy/tuyệt kỹ, tăng `+26%` tốc chạy linh hoạt và nâng trần đánh trên không (`max_alt = 4.3 m`, `reach_pad += 0.62 m`) để không chiến ngang tầm rồng bay. Mọi thay đổi được cô lập qua cờ `agile_combat` để giữ 100% tính xác định của các bài kiểm tra cổ điển. | `game/core/duel.gd`, `game/arena.gd` |
| **Pha 32** | Xây dựng **3 Siêu Quái 3D không dạng người (Boss 13–15, tổng 15 Boss)**:<br>- **Boss 13 — `THIÊN LONG BÃO TỐ` (`sky_wyvern`, `F8`):** Rồng bay sải cánh `14m`, lơ lửng `y = 3.05–4.6 m`, cổ 6 khớp, hàm gầm có khớp + luồng hơi thở thể tích, cánh 2 khớp vỗ liên tục, đuôi roi 8 khớp, lao bổ xuống (`swoop`/`landing`) trên Đỉnh Tuyết `Ø50m` (`2.200 HP`).<br>- **Boss 14 — `HẮC NHỆN VỰC THẲM` (`arachnid`, `F9`):** Nhện khổng lồ `6.8m` gồm **8 chân 3 khớp** chuyển động bò/dựng chồm độc lập, 8 mắt đỏ rực, hàm kìm nọc, bụng độc phát sáng trên Thành Cổ `Ø48m` (`1.950 HP`).<br>- **Boss 15 — `HƯ KHÔNG ĐA NHÃN QUÁI` (`eldritch`, `F10`):** Quái vật vũ trụ cao `6.2m` với đại nhãn Ophanim dõi theo người chơi, **3 vòng gai 18 mắt xoay nghịch chiều** và **8 xúc tu hư không 5 khớp** (40 đốt chuyển động) dưới Hành Tinh Nứt Đôi `Ø50m` (`2.300 HP`). | `game/art/monstrosities.gd`, `game/core/sky_wyvern.{gd,tres}`, `game/core/arachnid.{gd,tres}`, `game/core/eldritch.{gd,tres}` |
| **Pha 33** | Tái thiết kế toàn bộ bộ tổng hợp âm thanh **DSP chiến đấu AAA**: loại bỏ toàn bộ tiếng bíp sine/hộp nhạc trẻ con; thay bằng cú đấm trầm `sub_drop()` + bão hòa `tanh()`, tiếng chém kiếm katana/phản đòn FM kim loại sắc lạnh, trống chiến taiko, hợp âm đồng tối, tiếng bấm nút UI chắc gọn và **tiếng gầm/rít riêng từng quái vật** (`roar_dragon`, `screech_spider`, `drone_eldritch`). | `game/sound/chime.gd` |
| **Pha 34** | Nâng cấp giao diện sảnh chính **2 hàng 15 Boss** (`1–9`, `0`, `-`, `=`, `F8`, `F9`, `F10`, `[` / `]`), lời thoại khai trận/chuyển pha và tiếng gầm cho cả 3 siêu quái, đồng bộ chiều cao thanh máu trên đầu và tâm khóa camera theo `monstrosities.focus_height`. | `game/ui/hud.gd`, `game/arena.gd`, `game/core/profile.gd`, `game/core/battle_lines.gd`, `game/art/omens.gd` |
| **Pha 35** | Kiểm thử toàn diện 7 cổng tự động + kiểm tra trực quan 6/6 khung hình (`phase30_35_capture.gd`, sửa lỗi mất focus bật tạm dừng ở cảnh 4), dọn `_temp`, đóng gói Windows x64, xác minh **5/5 SHA-256**, đo benchmark trực tiếp trên `.exe`. | `art_source/phase30_35_capture.gd`, `art_source/Phase30_35_Anime_Monsters_Audio.png`, `tests/expansion.gd`, `build/EclipseAscension-win64-87dbaeb5df1b.zip` |

---

## 2. Kết quả tự kiểm tự động (7/7 cổng ĐẠT 100%)

| Cổng kiểm tra | Lệnh thực thi | Kết quả thực tế |
| :--- | :--- | :--- |
| Bộ kiểm tra cốt lõi & chuyển động | `python -B tools/check.py` | **ĐẠT:** `suite.gd` `846/846 failed=0`, `KNIGHT_SKIN` `67/67 faults=0` (`min_y=0.002146`, `hero_self=0`, `boss_self=0`), `HERO_MOTION` `26/26 faults=0`, `WEAPON_ARTS` `24/24 faults=0`, `IMPACT` `45/45 faults=0`, `bench --smoke OK` |
| 20 Tuyệt kỹ & Kho chiêu | `tests/techniques.gd` | **ĐẠT:** `TECHNIQUES cases=16 faults=0` |
| Mở rộng 15 Boss / 8 Nhân vật / 7 Vũ khí / 3 Quái vật | `tests/expansion.gd` | **ĐẠT:** `EXPANSION cases=75 faults=0` |
| Ma trận chiến đấu xác định (M03) | `tests/skill_matrix.gd` | **ĐẠT:** `M03 pairs=24 fights=12 failures=0` (giữ nguyên tick `4266 / 4462 / 5507`) |
| Tự kiểm khói P01 | `python -B tools/playtest.py --smoke` | **ĐẠT:** `Tự kiểm P01 hoàn tất.` |
| Kiểm tra đường viền GPU Vulkan A04 (`1280×720`) | `art_source/outline_review.gd` | **ĐẠT:** `OUTLINE faults=0 rejected=0` (`144/144` mặt nạ) |
| Chụp & kiểm tra trực quan 6 cảnh Pha 30–35 | `art_source/phase30_35_capture.gd` | **ĐẠT:** `PHASE30_35_CAPTURE OK`, `2608×2224`, đã duyệt trực quan đủ 6/6 khung hình (nữ kiếm sĩ Blender, Rồng Bay 14m, Nhện 8 chân, Đa Nhãn Quái 8 xúc tu, Chiêu cuối Vĩnh Đông Liên Hoa, Sảnh 2 hàng 15 Boss) |

---

## 3. Xác minh đóng gói Windows Release (5/5 SHA-256 khớp)

| Tệp trong `build/EclipseAscension-win64-87dbaeb5df1b.zip` | SHA-256 | Khớp sau giải nén |
| :--- | :--- | :---: |
| `EclipseAscension.exe` | `D34D36F3BE1A6C49C56525AE86469B92E4F417DDF0B43CF00DD80C385C4B0562` | ĐẠT |
| `EclipseAscension.pck` | `6514B11AE85F19A0B7409C2C12788302E9EF2BE5F5E5791A32C05D929764E1E4` | ĐẠT |
| `GODOT-NOTICES.txt` | `B8C0EA0C369F2DF7DED98E475D4CF1AADDAECE861BD47CB694C6B5216220FA11` | ĐẠT |
| `LICENSE` | `0348EF5C2E4C5EECEF9609C195DA6054273B7BEFD1327C7A5B9322067270D349` | ĐẠT |
| `NOTICES.md` | `B8C4116D831C0E25AC9F788C2A8A0B48326A3BDC7B89054EA2774AFA9F9CC420` | ĐẠT |

---

## 4. Benchmark thực đo trên `EclipseAscension.exe`

Môi trường đo: Windows x64, `NVIDIA GeForce RTX 4050 Laptop GPU`, WASAPI 48 kHz, `--disable-vsync`, `release=true`.  
*Ghi chú minh bạch:* Cả 2 lượt đo đều đạt `BENCH_END ok=true pass=3 scene=edge tick=220` với **`0` lỗi Godot** (`RUN_LOG_GODOT_ERRORS=0`). Tệp `errors.log` dưới cờ `--verbose` có duy nhất 1 thông báo `Loader Message` của Vulkan Layer Registry phía máy Windows (`EOSOverlayVkLayer-Win64.json` của Epic Games Launcher), không xuất phát từ game.

| Cấu hình | Phân đoạn (ổn định `match 3`) | Số khung hình | Trung vị `p50` | `p95` | `p99` | Tối đa `max` | Draw calls / Primitives | RAM đỉnh / VRAM đỉnh |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **`1080p Normal`** (`1920×1080`, `scale=1.0`, MSAA 4×) | `match 3` | `5.094` | **`4.084 ms`** (~245 FPS) | `7.450 ms` | `9.404 ms` | `13.152 ms` | `610` / `717.754` | `992.84 MiB` / `645.38 MiB` |
| **`1080p Normal`** | `edge 3` | `874` | **`3.514 ms`** (~285 FPS) | `7.374 ms` | `8.544 ms` | `17.537 ms` | `473` / `665.590` | `992.84 MiB` / `645.38 MiB` |
| **`720p Low`** (`1280×720`, `scale=0.78`, MSAA tắt) | `match 3` | `9.330` | **`1.925 ms`** (~519 FPS) | `6.404 ms` | `8.051 ms` | `10.606 ms` | `377` / `117.861` | `1.022.55 MiB` / `350.77 MiB` |
| **`720p Low`** | `edge 3` | `1.496` | **`1.855 ms`** (~539 FPS) | `6.131 ms` | `8.102 ms` | `9.840 ms` | `315` / `111.990` | `1.022.55 MiB` / `350.77 MiB` |
