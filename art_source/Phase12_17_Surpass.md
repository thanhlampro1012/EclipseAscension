# Báo cáo Vượt Chuẩn 6 Ảnh Tham chiếu & Video — Pha 12 → Pha 17

> **Ghi chú mô hình & trung thực bằng chứng:** Toàn bộ phân tích đối chiếu 6 ảnh + 150 khung hình video `(1)_Facebook.mp4`, thiết kế sáng tạo, điêu khắc 3D thủ tục, shader, hoạt ảnh, UI, kiểm thử tự động và đóng gói `.exe` dưới đây là **Tự kiểm bởi Gemini 4 Carbon (High)** dưới sự cho phép trực tiếp của chủ dự án (**Phạm Thành Lâm**). Các phép kiểm tự động không thay thế phiếu chấm T13 / T15 của người chơi độc lập. Không chỉnh sửa `docs/adr/*`, `planning/BACKLOG.csv`, `planning/SESSION.md`, `planning/reports/*` và không đưa ảnh trích xuất từ video vào Git.

---

## 1. Ma trận Đối chiếu & Vượt Chuẩn Toàn diện (6 Ảnh + Video 150 Frame)

| Nguồn mục tiêu | Đặc trưng cốt lõi trong nguồn | Giải pháp sáng tạo & vượt mặt trong **ECLIPSE: Ascension (`Pha 12 → 17`)** |
| :--- | :--- | :--- |
| **Video `(1)_Facebook.mp4`** *(150 frame AV1)* | Sân đền cây phong đỏ ban ngày; cơ giáp vàng *Tacet Construct*; vòng phản đòn vàng đồng tâm (`PARRY` / `RIPOSTE`); số sát thương nổi `558..5120`; vết nứt đỏ đen trên sàn; chớp sáng thân Boss khi trúng đòn; thanh máu nổi trên đầu Boss | Xây mới **Map 7 `Thánh Địa Phong Đỏ` (`Ø44m` ban ngày nắng vàng, cây phong đỏ 3D, cổng đá treo dây Shimenawa & giấy Shide)**; điêu khắc **Boss 7 `Kim Giáp Thần Cơ` (`1.88×`, `1.450 HP`, cánh phản lực vàng & song trảo cơ giáp)**; đưa trọn vẹn **Vòng Phản Vàng Đồng Tâm Kép** (hội tụ trước nhịp chạm & bùng nổ khi `PARRY`), **Vết nứt không gian đỏ-đen trên sàn** khi `RIPOSTE`, **Chớp sáng thân Boss 5 tick**, **Thanh máu + thanh thế nổi 3D trên đầu Boss** và **Số sát thương nổi Anime (`1112`, `3553!`, `PARRY`, `RIPOSTE`)**! |
| **Ảnh 1** *(Hố vỡ đá bazan & ánh hắt tâm vực)* | Mặt đá bazan ướt nứt gãy nhiều tầng cùng các tảng đá bay lơ lửng quanh lõi sáng | Kết hợp `fracture.gd` 28 mảnh đá vát 3D bật tung + ánh đèn nảy sàn với kỹ năng `10 · Thiên Thạch`, `15 · Viêm Quyển` và đá lơ lửng 3D trên `Phế Tích Hành Tinh Vỡ`. |
| **Ảnh 2** *(Giao kiếm tóe lửa & hào quang tím)* | Tia lửa kim loại văng theo mặt phẳng lưỡi chạm, thế ghì gối 2-bone IK và tàn ảnh tím quanh vai/tóc | Giữ thế ghì phản đòn 2-bone IK (`star_pose.gd`), bổ sung **Tàn Ảnh 3D (`phantom_clone`)** lưu dáng tại điểm xuất phát khi biến ảnh/lướt sao cùng vòng chấn động vàng và mảnh tia lửa bất đối xứng. |
| **Ảnh 3 (`3a, 3b, 3c` & 8 ô nguyên tố)** | Vệt chém lửa, **bạo băng gai nhọn 360° (`3b`)**, **lồng điện sét**, **cột bão lửa xoắn (`3c`)**, **đôi cánh chòm sao tinh vân** | Mở rộng kho kỹ năng từ 12 lên **16 Tuyệt kỹ Ô vuông LMHT**, bổ sung 4 rig 3D nguyên bản: **`13 · Băng Hà`** (16 gai băng tinh thể 3D 2 vòng đồng tâm + đóng băng đà Boss), **`14 · Lôi Ngục`** (lồng sét lục giác 3D giật 3 nhịp), **`15 · Viêm Quyển`** (cột bão lửa xoắn ốc 3D cao `5,4 m` + nứt sàn), **`16 · Tinh Đồ`** (đôi cánh chòm sao nối tia sáng 3D sau lưng + hồi máu & nạp Q). |
| **Ảnh 4** *(Hành tinh xanh nứt đôi khổng lồ sau hàng cột cổ)* | Thiên thể xanh ngọc nứt toác lộ lõi sáng khổng lồ chiếm trọn chân trời phía sau phế tích cột đá và tia sét trời | Xây mới **Map 8 `Phế Tích Hành Tinh Vỡ` (`Ø48m`)** kết hợp **Siêu cấu trúc 3D Hành Tinh Xanh Nứt Đôi** (hai bán cầu tách rời quanh lõi cyan phát sáng + vành mảnh thiên thạch 3D có thị sai thật + sét chân trời) và **Boss 8 `Tinh Không Cổ Thần` (`1.38×`, `1.550 HP`, 6 khiên bia đá cổ xoay quanh thân)**. |
| **Ảnh 5** *(Kiếm tiên dưới trăng tròn & kiếm băng tinh thể)* | Nhân vật tóc bạc ánh băng, tà áo xanh đêm, thanh kiếm băng phát sáng dưới trăng tròn và dải mây lụa | Bổ sung **Hệ Nhân vật 5: `Băng Nguyệt`** (*Kiếm Tiên Tuyết Nguyệt* — tóc bạc ánh băng, lụa lam sẫm, hào quang bông tuyết 6 cánh 3D sau lưng, vệt chém băng `#52f6ff`, nội tại `+22%` sát thương Phản kích & Tuyệt kỹ) và **Vũ khí 7: `Nguyệt Luân Tinh Không`** (vòng luân đao 8 răng sao xoay sống trên tay). |
| **Ảnh 6** *(Thần thú sừng hươu khổng lồ giữa bão tuyết lôi & Thiết Bổng hai đầu lửa)* | Boss quái thú khổng lồ mang bộ sừng hươu vàng phân nhánh, bờm giáp đỏ rực phóng sét trắng trên nền tuyết; người chơi cầm trường côn hai đầu rực nham thạch | Xây mới **Map 9 `Đỉnh Tuyết Lôi Cổ Thần` (`Ø50m` — sàn tuyết trắng & vách núi tuyết Himalaya phóng sét)**; điêu khắc **Boss 9 `Lôi Lộc Tuyết Vương` (`1.35×`, `1.700 HP`, cặp đại lộc giác vàng 10 nhánh + bờm chiến đỏ + hơi thở bão tuyết cửu lôi)**; bổ sung **Hệ Nhân vật 6: `Viêm Vương`** và **Vũ khí 6: `Thiết Bổng Hỏa Lưu` (`2,46 m`, hai đầu bọc nham thạch rực cháy)**! |

---

## 2. Tổng quan Quy mô Nội dung Sau Pha 17

- **9 Đại Boss 3D (2 Pha, mở khóa sẵn toàn bộ `Phím 1`–`9` hoặc click trực tiếp tại Sảnh):**
  1. `Kỵ Sĩ Nhật Thực` (*Đài Nhật Thực*, `1.150 HP`)
  2. `Rồng Lò Thiên Đỉnh` (*Lò Thiên Đỉnh*, `1.150 HP`)
  3. `Nữ Hoàng Băng Hà` (*Điện Gương Thiên Văn*, `1.150 HP`)
  4. `Kiếm Thánh Huyết Nguyệt` (*Đình Huyết Anh Đào* `Ø40m`, `1.150 HP`)
  5. `Cự Tượng Tinh Cầu` (*Tháp Tinh Cầu Vô Cực* `Ø42m`, `1.150 HP`)
  6. `Lôi Đế Hắc Long` (*Vực Hắc Lôi Cổ Thành* `Ø46m`, `1.150 HP`)
  7. **`Kim Giáp Thần Cơ`** (*Thánh Địa Phong Đỏ* `Ø44m` ban ngày, **`1.450 HP`**, liên trảo tốc độ cao)
  8. **`Tinh Không Cổ Thần`** (*Phế Tích Hành Tinh Vỡ* `Ø48m`, **`1.550 HP`**, tia phân liệt thiên thể `48 m`)
  9. **`Lôi Lộc Tuyết Vương`** (*Đỉnh Tuyết Lôi Cổ Thần* `Ø50m`, **`1.700 HP`**, bão tuyết cửu lôi & húc sừng vàng `22 m`)
- **6 Hệ Nhân vật 3D Anime (`[P]` / Click Avatar):** *Tinh Vệ, Huyết Kiếm, Thiên Vũ, Ảnh Sát, Băng Nguyệt, Viêm Vương*.
- **7 Vũ khí 3D Điêu khắc Riêng (`[O]` / Click Huy hiệu Vũ khí):** *Kiếm Đơn, Song Nhận, Đại Kiếm Nhật Thực, Trường Thương Tinh Vân, Liềm Trăng Hư Không, Thiết Bổng Hỏa Lưu, Nguyệt Luân Tinh Không*.
- **16 Tuyệt kỹ Ô vuông LMHT (`[N]` — lưới `2×8` ô vuông, gán trực tiếp vào `1`–`4` ngay trong trận):** *Nguyệt Trảm, Ảnh Kích, Thiên Ấn, Nhật Giáp, Liên Vũ, Phá Không, Huyết Nhật, Tinh Lưu, Vạn Kiếm, Thiên Thạch, Thời Không, Long Hồn, Băng Hà, Lôi Ngục, Viêm Quyển, Tinh Đồ*.

---

## 3. Kết quả Kiểm định Tự động (Tự kiểm bởi Gemini 4 Carbon (High))

- `tools/check.py`: **PASS** (`tests/suite.gd`: **`846/846`**, `failed=0`; `KNIGHT_SKIN`: `67/67`, `faults=0`; `HERO_MOTION`: `26/26`, `faults=0`; `WEAPON_ARTS`: `24/24`, `faults=0`; `IMPACT`: `45/45`, `faults=0`; `bench --smoke`: `OK`, `0` rò rỉ ObjectDB/RID).
- `tests/techniques.gd`: **PASS** (`16/16`, `faults=0`).
- `tests/expansion.gd`: **PASS** (**`41/41`**, `faults=0` — kiểm chứng đủ 9 Boss, 9 Bản đồ `Ø24m–Ø50m`, 6 Hệ nhân vật, 7 Vũ khí 3D, 16 Tuyệt kỹ, thanh chọn 9 Boss tương tác chuột và số sát thương nổi).
- `tests/skill_matrix.gd`: **PASS** (`24/24` cặp kỹ năng + `12/12` trận tự đấu hoàn chỉnh, `failures=0`, giữ nguyên 100% số tick tất định `4266 / 4462 / 5507`).
- `art_source/outline_review.gd` (A04): **PASS** (`144/144` mặt nạ viền nhân vật, `faults=0`, `rejected=0`).
- `tools/playtest.py --smoke` (P01): **PASS** (`Tự kiểm P01 hoàn tất`).
- Bảng đối chiếu trực quan 6 khung cảnh 720p: `art_source/Phase12_17_Surpass.png` (`2608 × 2332`).

---

## 4. Gói Phát hành Windows & Hiệu năng Thực tế trên `.exe`

- **Gói ZIP sạch:** `build/EclipseAscension-win64-f021fb2cb5e7.zip` (mã nguồn `source_hash()[:12] = f021fb2cb5e7`).
- **Đối chiếu 5/5 SHA-256 sau giải nén sạch:**
  - `EclipseAscension.exe`: `D34D36F3BE1A6C49C56525AE86469B92E4F417DDF0B43CF00DD80C385C4B0562`
  - `EclipseAscension.pck`: `F6657BC79F5F86C76E6A13AF79DC3CAAB893C1D6DABCBC22BC782B36A2CE66A4`
  - `GODOT-NOTICES.txt`: `B8C0EA0C369F2DF7DED98E475D4CF1AADDAECE861BD47CB694C6B5216220FA11`
  - `LICENSE`: `0348EF5C2E4C5EECEF9609C195DA6054273B7BEFD1327C7A5B9322067270D349`
  - `NOTICES.md`: `B8C4116D831C0E25AC9F788C2A8A0B48326A3BDC7B89054EA2774AFA9F9CC420`
- **Đo hiệu năng thực tế trên bản xuất `.exe` (`NVIDIA GeForce RTX 4050 Laptop GPU`, WASAPI 48 kHz, VSync Off):**
  - **`1080p Normal` (`1920×1080` Fullscreen, MSAA 4×):** `p50 = 3,30 – 3,98 ms` (~251–303 FPS), `p95 = 7,65 – 11,48 ms`, `p99 = 9,13 – 13,66 ms`, **`0` khung hình > 50 ms trên toàn bộ 9 phân đoạn (`start 0`, `match 0..3`, `edge 0..3`)**, VRAM tối đa `643,38 MiB`, `TITLE_US = 4,19 s`, `BENCH_END ok=true`.
  - **`720p Low` (`1280×720`, scale 0,78):** `p50 = 2,37 – 4,00 ms` (~250–422 FPS), `p95 = 7,64 – 10,66 ms`, `p99 = 8,61 – 13,96 ms` (`match 3 max = 13,53 ms`, `edge 3 max = 9,16 ms`), VRAM tối đa `350,79 MiB`, `BENCH_END ok=true`.
