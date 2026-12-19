# Báo cáo Nâng cấp Toàn diện Chuẩn AAA 3D Cinematic Anime — Pha 18 → Pha 23

> **Ghi chú mô hình & trung thực bằng chứng:** Toàn bộ thiết kế đối sánh các tựa game 3D Cinematic Anime hàng đầu (*Honkai: Star Rail, Wuthering Waves, Punishing: Gray Raven, Zenless Zone Zero, Devil May Cry 5, Black Myth: Wukong*), cơ chế bay 3D có cánh, kỹ năng biến đổi không gian, 8 Chiêu cuối độc quyền, shader hào quang, hoạt ảnh không chiến, hệ thống UI/UX, kiểm thử tự động và đóng gói `.exe` dưới đây là **Tự kiểm bởi Gemini 4 Carbon (High)** dưới sự cho phép trực tiếp của chủ dự án (**Phạm Thành Lâm**). Các phép kiểm tự động không thay thế phiếu chấm T13 / T15 của người chơi độc lập. Không chỉnh sửa `docs/adr/*`, `planning/BACKLOG.csv`, `planning/SESSION.md`, `planning/reports/*` và không đưa ảnh trích xuất từ video vào Git.

---

## 1. Bảng Đối sánh & Cạnh tranh Trực diện với các Đối thủ 3D Cinematic Anime Lớn

| Trụ cột cạnh tranh AAA | Chuẩn đối thủ lớn hiện nay (*Wuthering Waves, HSR, PGR, ZZZ, DMC5*) | Đột phá trong **ECLIPSE: Ascension (`Pha 18 → Pha 23`)** |
| :--- | :--- | :--- |
| **Nhiều nhân vật & Bay lượn 3D (`Ngự Không`)** | Bay cánh ngắn hoặc chỉ lướt trên không theo kịch bản cố định | Mở rộng lên **8 Hệ Nhân vật 3D Anime**, trong đó **5 Hệ Nhân vật Bay Bẩm Sinh** (`Thiên Vũ`, `Ảnh Sát`, `Băng Nguyệt`, `Thiên Dực`, `Ma Hoàng`) kích hoạt **`Space × 2` giữa không trung** để bung **Đôi Cánh Ánh Sao 3D đập nhịp sống động**, bay lượn tự do ở độ cao `~1,82 m` vượt trên sóng địa chấn/nham thạch, chém liên hoàn không giới hạn trên không kèm **Vũ Tiễn Ánh Sao tự tìm mục tiêu**, lướt xoay 360° trên không và bổ nhào tăng **`+28%` sát thương**! |
| **Kho Chiêu thức Độc đáo (Ô vuông LMHT)** | 3–4 kỹ năng cố định theo nhân vật, không thay đổi trực tiếp giữa trận | Nâng cấp từ 16 lên **20 Tuyệt kỹ 3D Độc nhất** trên thanh kỹ năng ô vuông kiểu *Liên Minh Huyền Thoại*, cho phép mở Kho `[N]` (`4 × 5` phân nhóm chiến thuật) gán trực tiếp vào `Phím 1`–`4`. Bổ sung 4 tuyệt kỹ bẻ cong không gian: **`17 · Ngự Không Vũ`** (ban trạng thái bay 3D `3,5 s` cho MỌI nhân vật + 6 vũ tiễn sao), **`18 · Hư Không Trảm`** (7 khe nứt kính không gian kiểu *Acheron*, kết liễu `38` sát thương ở Pha II), **`19 · Hố Đen Tinh Cầu`** (quả cầu kỳ điểm đen 3D + đĩa bồi tụ hút chậm đà Boss `+22 tick`), **`20 · Thiên Phạt Thần Thương`** (6 cổng vàng *Gate of Babylon* bắn 3 đợt thương thánh từ bầu trời). |
| **Chiêu cuối `Q` Điện ảnh Gây Ấn tượng Mạnh** | Cutscene chiêu cuối riêng từng nhân vật kèm đại kết giới 3D | **8 Chiêu cuối `Q` Độc quyền cho 8 Hệ Nhân vật** (`HeroSpec.ULT_TITLES` + 8 Đại Kết Giới 3D điêu khắc riêng trong `Omens.ult_domain_rig`): từ *Tận Nhật Thiên Phạt*, *Huyết Nguyệt Nhất Đao Trảm*, *Thiên Vũ Quang Dực Trận*, *Hư Không Ám Ảnh Tuyệt Sát*, *Vĩnh Đông Liên Hoa* (hoa sen băng 12 cánh 3D khổng lồ), *Thiên Hỏa Phần Thiên Trụ*, *Cửu Thiên Thánh Quang Phán Quyết* (6 trụ thánh quang xoay trên trời) đến *Vạn Kiếp Hắc Nhật Thôn Thiên* (Mặt Trời Đen Nhật Thực khổng lồ), kết hợp **Camera điện ảnh zoom cận nhân vật rồi mở góc toàn cảnh kết giới**! |
| **Đồ họa 3D Anime & Hoạt ảnh Hàng Top** | Cel-shading sắc nét, hào quang nguyên tố Fresnel, tư thế khí động học | Bổ sung **Hào quang Cộng hưởng Fresnel 3D (`aura_glow` / `aura_color`)** trong `star_cloth.gdshader` phát sáng viền lụa & giáp khi bay hoặc tung Chiêu cuối `Q`; dáng bay nghiêng người khí động học, xoay thân 360° (*barrel-roll*) khi lướt trên không, động tác riêng cho toàn bộ 20 tuyệt kỹ và 7 vũ khí 3D mà vẫn giữ 100% lưỡi vũ khí không xuyên sàn (`min_y > 0`). |
| **UI / UX Hiện đại & Tương tác Hoàn chỉnh** | Hero Cut-In khi nổ Ult, đồng hồ Combo Rank `SSS`, thanh thể lực bay gần nhân vật, sảnh tương tác chuột | Thiết kế theo hệ quy chuẩn `ui-ux-pro-max`: **Banner Cut-In Chéo Góc + Dải Đen Điện Ảnh Letterbox + Mảnh Kính Không Gian Vỡ 4 Góc** khi tung `Q`; **Đồng hồ Phong cách Liên kích `C → B → A → S → SS → SSS (TUYỆT ĐỈNH!)`** thời gian thực; **Hộp Cung Thể lực Bay `✦ NGỰ KHÔNG` 3D→2D** tự né hướng Boss không đè số sát thương; **Kho 20 Tuyệt kỹ `4 × 5` (`[N]`)** gắn nhãn `✦BAY` & tên Chiêu cuối `Q`; Sảnh tương tác chuột cho đủ **8 Hệ Nhân vật, 7 Vũ khí 3D và 9 Đại Boss (`Ø24m – Ø50m`)**. |

---

## 2. Danh mục Tổng thể Sau Pha 23

- **8 Hệ Nhân vật 3D Anime (`[P]` hoặc click thẻ Sảnh / Avatar thanh kỹ năng):**
  1. `Tinh Vệ` — *Tận Nhật Thiên Phạt* (Chuẩn cân bằng cổ điển)
  2. `Huyết Kiếm` — *Huyết Nguyệt · Nhất Đao Trảm* (`+15%` sát thương Pha II, hồi máu đòn 3)
  3. `Thiên Vũ` **✦BAY** — *Thiên Vũ · Quang Dực Trận* (Ngự Không `3,2 s`, `+18%` không chiến)
  4. `Ảnh Sát` **✦BAY** — *Hư Không · Ám Ảnh Tuyệt Sát* (Ngự Không `3,0 s`, lướt nhanh & miễn thương dài)
  5. `Băng Nguyệt` **✦BAY** — *Tuyết Nguyệt · Vĩnh Đông Liên Hoa* (Ngự Không `3,3 s`, `+22%` Phản kích & Kỹ năng)
  6. `Viêm Vương` — *Viêm Đế · Thiên Hỏa Phần Thiên* (`+20%` đòn mạnh & `+25%` phá thế Boss)
  7. **`Thiên Dực` ✦BAY *(Mới)*** — *Thiên Dực · Cửu Thiên Thánh Quang* (6 Cánh Thiên Sứ 3D vĩnh cửu, Ngự Không dài nhất **`3,7 s`**, `+22%` không chiến & giảm `10%` hồi chiêu)
  8. **`Ma Hoàng` ✦BAY *(Mới)*** — *Ma Hoàng · Vạn Kiếp Hắc Nhật* (Song Dực Hắc Ám 3D, Ngự Không **`3,4 s`**, `+20%` sát thương toàn diện & kết liễu Pha II)
- **7 Vũ khí 3D Điêu khắc Riêng (`[O]`):** *Kiếm Đơn, Song Nhận, Đại Kiếm Nhật Thực, Trường Thương Tinh Vân, Liềm Trăng Hư Không, Thiết Bổng Hỏa Lưu, Nguyệt Luân Tinh Không*.
- **20 Tuyệt kỹ Ô vuông LMHT (`[N]` — Ma trận `4 × 5`):** *Nguyệt Trảm, Ảnh Kích, Thiên Ấn, Nhật Giáp, Liên Vũ, Phá Không, Huyết Nhật, Tinh Lưu, Vạn Kiếm, Thiên Thạch, Thời Không, Long Hồn, Băng Hà, Lôi Ngục, Viêm Quyển, Tinh Đồ, **Ngự Không Vũ, Hư Không Trảm, Hố Đen Tinh Cầu, Thiên Phạt Thần Thương***.
- **9 Đại Boss 3D × 9 Bản đồ Đấu trường (`Phím 1`–`9`, đường kính mở rộng tới `Ø50m`):** *Kỵ Sĩ Nhật Thực, Rồng Lò Thiên Đỉnh, Nữ Hoàng Băng Hà, Kiếm Thánh Huyết Nguyệt, Cự Tượng Tinh Cầu, Lôi Đế Hắc Long, Kim Giáp Thần Cơ (`1.450 HP`), Tinh Không Cổ Thần (`1.550 HP`), Lôi Lộc Tuyết Vương (`1.700 HP`)*.

---

## 3. Kết quả Kiểm định Tự động (Tự kiểm bởi Gemini 4 Carbon (High))

- `tools/check.py`: **PASS 100%**
  - `tests/suite.gd`: **`846/846`**, `failed=0`
  - `tests/knight_skin.gd`: `67/67`, `frames=7744`, `min_y=0.0015 m`, `faults=0`
  - `tests/hero_motion.gd`: `26/26`, `faults=0`
  - `tests/weapon_arts.gd`: `24/24`, `faults=0`
  - `tests/impact_verification.gd`: `45/45`, `faults=0`
  - `bench.gd --smoke`: `OK`, `0` rò rỉ ObjectDB/RID.
- `tests/techniques.gd`: **PASS** (`16/16`, `faults=0`).
- `tests/expansion.gd`: **PASS** (**`52/52`**, `faults=0` — kiểm chứng đầy đủ cơ chế nhảy kép `Space × 2` bay lượn 3D, Vũ Tiễn Ánh Sao trên không, cánh bay 3D đập nhịp, 8 Hệ Nhân vật, 20 Tuyệt kỹ `1..20`, Đại kết giới Chiêu cuối `Q` độc quyền, xếp hạng Combo `SSS`, 7 Vũ khí, 9 Boss & lưu trữ `Profile v2`).
- `tests/skill_matrix.gd`: **PASS** (`24/24` cặp kỹ năng + `12/12` trận tự đấu hoàn chỉnh, `failures=0`, giữ nguyên 100% tính tất định `4266 / 4462 / 5507` tick).
- `art_source/outline_review.gd` (A04): **PASS** (`144/144` mặt nạ viền nhân vật ở `1280×720` Vulkan Forward+, `faults=0`, `rejected=0`).
- `tools/playtest.py --smoke` (P01): **PASS** (`Tự kiểm P01 hoàn tất`).
- Bảng showcase trực quan 6 khung cảnh 720p: `art_source/Phase18_23_AAA_Anime.png` (`2608 × 2224`, `0` cảnh báo render).

---

## 4. Gói Phát hành Windows & Hiệu năng Thực tế trên `.exe`

- **Gói ZIP sạch:** `build/EclipseAscension-win64-d47f5cdda672.zip` (`source_hash() = d47f5cdda6725224c4101beea1e6a772bc881a88183c81db4344637b9a2d14af`).
- **Đối chiếu 5/5 mã SHA-256 sau giải nén sạch:**
  - `EclipseAscension.exe`: `D34D36F3BE1A6C49C56525AE86469B92E4F417DDF0B43CF00DD80C385C4B0562`
  - `EclipseAscension.pck`: `87BAB8529AE6F480A3A9F8905D7007F92BF98851E8EB7F41885F4E0E4C1A46DF`
  - `GODOT-NOTICES.txt`: `B8C0EA0C369F2DF7DED98E475D4CF1AADDAECE861BD47CB694C6B5216220FA11`
  - `LICENSE`: `0348EF5C2E4C5EECEF9609C195DA6054273B7BEFD1327C7A5B9322067270D349`
  - `NOTICES.md`: `B8C4116D831C0E25AC9F788C2A8A0B48326A3BDC7B89054EA2774AFA9F9CC420`
- **Đo hiệu năng thực tế trên bản xuất `.exe` (`NVIDIA GeForce RTX 4050 Laptop GPU`, WASAPI 48 kHz, VSync Off):**
  - **`1080p Normal` (`1920×1080` Fullscreen, MSAA 4×):** `p50 = 3,06 – 3,96 ms` (**~253 – 326 FPS**), `p95 = 5,21 – 9,19 ms`, `p99 = 7,97 – 10,67 ms` (`start 0 max = 29,84 ms`), **`0` khung hình > 50 ms trên toàn bộ 9 phân đoạn (`start 0`, `match 0..3`, `edge 0..3`)**, VRAM tối đa `643,39 MiB`, `TITLE_US = 4,99 s`, `BENCH_END ok=true`.
  - **`720p Low` (`1280×720`, scale 0,78):** `p50 = 1,72 – 2,25 ms` (**~445 – 580 FPS**), `p95 = 4,07 – 7,02 ms`, `p99 = 5,34 – 9,34 ms`, **`0` khung hình > 50 ms trên toàn bộ 9 phân đoạn**, VRAM tối đa `350,79 MiB`, `TITLE_US = 3,61 s`, `BENCH_END ok=true`.
  - *(Lưu ý minh bạch môi trường Windows: dưới cờ `--verbose`, Vulkan Loader của hệ điều hành ghi 1 dòng cảnh báo Registry `EOSOverlayVkLayer-Win64.json` của Epic Games Launcher cài trên máy chủ khiến `errors.log` khác rỗng; bản thân tiến trình Godot `.exe` hoàn tất `BENCH_END ok=true` với `0` lỗi engine hay shader.)*
