# Báo cáo Đại Tu Điện Ảnh 3D Anime, Lực Đánh, Cơ Động 2 Bên, 12 Boss Đa Cỡ & Lời Thoại Chiến Đấu — Pha 24 → Pha 29

> **Ghi chú mô hình & trung thực bằng chứng:** Toàn bộ thiết kế phản hồi trực tiếp đánh giá của chủ dự án (**Phạm Thành Lâm**), điêu khắc 3D thủ tục, tinh chỉnh tỷ lệ nhân vật thanh thoát, hoạt ảnh vũ khí, AI cơ động, hệ thống góc quay & lời thoại xuất chiêu, kiểm thử tự động và đóng gói `.exe` dưới đây là **Tự kiểm bởi Gemini 4 Carbon (High)**. Các phép kiểm tự động không thay thế phiếu chấm trải nghiệm T13 / T15 của người chơi thật. Không chỉnh sửa `docs/adr/*`, `planning/BACKLOG.csv`, `planning/SESSION.md`, `planning/reports/*` và không đưa ảnh trích xuất từ video vào Git.

---

## 1. Đối chiếu Trực tiếp từng Điểm Phê bình của Chủ dự án & Giải pháp Triệt để

| Điểm chưa ổn Lâm chỉ ra | Nguyên nhân gốc ở bản trước | Giải pháp cải tổ triệt để trong **Pha 24 → Pha 29** |
| :--- | :--- | :--- |
| **1. Nhân vật còn hơi cứng và đơ, cần 3D Anime thanh thoát hơn** | Tay chân nhân vật dày, đứng thẳng cứng khi nghỉ/chạy, thiếu chuyển động phụ của tóc & lụa dài | **Pha 24:** Thu gọn tỷ lệ chi & vai (`limb_slim = 0.89`, `girth = 0.91`) sang dáng **3D Anime thanh thoát**; bổ sung **4 Dải Tóc Đôi & Dải Lụa Vai 3 Khớp Động (`build_anime_streamers`)** uốn lượn theo vận tốc chạy, bay, lướt và nhịp quất kiếm; thêm thế đứng *contrapposto* tự nhiên, nhịp thở, nghiêng thân (*banking*) khi chạy và **đầu ngoái nhìn khóa mục tiêu Boss** theo thời gian thực. |
| **2. Đòn đánh nhìn hơi nhẹ và không nhất quán** | 7 vũ khí dùng chung dáng chém 1 tay; sự kiện `"hit"` không có lóe chém 3D trên thân Boss; thiếu độ giật lùi vật lý của Boss | **Pha 25:** Thiết kế **Động tác Toàn thân Chuyên biệt cho từng Hệ Vũ khí 3D** (tay trái vòng sang ghì chuôi 2 tay cho *Đại Kiếm / Trường Thương / Thiết Bổng*, xoay côn 360° kiểu *Ngộ Không* cho *Thiết Bổng*, phạt vòng cung *Liềm Trăng*, vũ điệu nghiêng người *Nguyệt Luân*); bổ sung **Lóe Chém Chữ Thập 3D + Vòng Xung Kích (`hit_cross_rig`)** và **Giật Lùi Vật Lý Thân Boss (`boss_flash` torso flinch)** trên MỌI đòn đánh trúng! |
| **3. Boss còn quá dễ và đơ, thiếu sự linh hoạt của hai bên & thiếu đa dạng kích cỡ từ lớn đến nhỏ** | Boss đi thẳng chậm, đứng yên `1–1,5 s` lúc hồi chiêu; các Boss mới đều cỡ lớn (`1,35×–1,88×`) | **Pha 26:**<br>• **Linh hoạt Người chơi:** Mở **Hủy chiêu sớm (`Dash-Cancel / Jump-Cancel`)**, thêm **Lướt Không Trung (`Mid-Air Dash`)** để lại tàn ảnh 3D và **Né Hoàn Hảo Bùng Nổ Năng Lượng**.<br>• **AI Boss Khốc Liệt (`[Y]`):** Boss biết **lượn vòng ngang (`strafe`), thở/nghiêng thân săn mồi liên tục** và **Lướt Ảo Ảnh Bộ (`boss_step`)** vòng ra sườn khi bị ép sát lúc hồi chiêu!<br>• **12 Boss Đa dạng Kích cỡ (`0,86× → 2,22×`):** Thêm **`10 · Ảnh Vũ Linh Hồ` (`0,86×` Cỡ Nhỏ Siêu Tốc — Cửu Vĩ Hồ Thích Khách)**, **`11 · Song Tuyệt Kiếm Cơ` (`0,94×` Nữ Kiếm Khách Song Nhận Thanh Thoát)** và **`12 · Thái Cổ Thần Vương` (`2,22×` Đại Thần Khổng Lồ cao `~4,5 m`, `2.150 HP`)**! |
| **4. Cần nhiều scene đẹp mắt mỗi khi dùng chiêu kèm lời thoại nặng đô** | Tung chiêu `1..20` chỉ giữ góc camera xa mặc định, không có thoại xuất chiêu hay phụ đề điện ảnh | **Pha 27:**<br>• **Skill Action-Cam (`orbit.gd`):** Góc quay điện ảnh riêng cho từng nhóm chiêu `1..20` (nghiêng *Dutch-tilt* khi trảm hư không/ám sát, góc thấp ngước trời khi triệu hồi *Thiên Phạt / Vạn Kiếm*, zoom cận tay rồi bung góc đại cảnh khi nổ *Hố Đen / Thiên Thạch / Băng Hà*) kèm **Dải Đen Điện Ảnh Letterbox + Thẻ Cut-In Kỹ Năng**!<br>• **Lời Thoại Chiến Đấu Nặng Đô (`battle_lines.gd` + `hud.gd` + `chime.gd`):** Đầy đủ lời thoại xuất chiêu cực ngầu cho **20 Tuyệt kỹ**, **8 Chiêu cuối `Q`**, **Phản đòn / Né chuẩn** và **12 Boss Khai trận & Thức tỉnh Pha II**, hiển thị trên **Thanh Phụ Đề Anime Kính Tối** kèm chân dung, sóng âm thanh 7 cột sống động và âm cộng hưởng giọng chiến đấu offline! |
| **5. Đồ họa tổng thể cần đạt chuẩn điện ảnh Cinematic hơn nữa** | Map ban ngày (*Thánh Địa Phong Đỏ*) và map tuyết (*Đỉnh Tuyết Lôi*) hơi dư sáng trắng, thiếu tương phản khi nổ chiêu | **Pha 28:** Hiệu chỉnh **ACES Cinematic Grading & Bóng đổ Sân `Ø50m`** (`directional_shadow_max_distance` mở rộng tới `59,5 m`, cân bằng phơi sáng chiều hoàng hôn đỏ & bão tuyết lam thẫm, dứt điểm 100% hiện tượng cháy sáng trắng) kết hợp **Hạ Sáng Sân Khấu Điện Ảnh (`cinema_dim` giảm `40–44%` ánh sáng nền + tăng tương phản)** mỗi khi tung Tuyệt kỹ hoặc Chiêu cuối! |

---

## 2. Phổ Kích Cỡ 12 Đại Boss (`0,86× → 2,22×`)

1. **`10 · Ảnh Vũ Linh Hồ` (`0,86×` — Cỡ Nhỏ · Siêu Tốc, `1.420 HP`):** Thích khách Cửu Vĩ Hồ 9 đuôi linh quang hồng-lam nhỏ nhắn hơn nhân vật, ra đòn `34–38 tick` và lướt ảo ảnh liên tục.
2. **`11 · Song Tuyệt Kiếm Cơ` (`0,94×` — Thanh Thoát · Song Kiếm, `1.520 HP`):** Nữ kiếm khách vương miện cánh bạc cầm song kiếm tinh quang cyan-hồng, vòng tránh và phản công tốc độ cao.
3. **`4 · Kiếm Thánh Huyết Nguyệt` (`1,02×` — Đối Kháng Kiếm Khách, `1.150 HP`):** Kiếm sĩ đại thái đao ngang tầm vóc người chơi giữa mưa anh đào đỏ.
4. **`1 · Kỵ Sĩ Nhật Thực` / `2 · Rồng Lò Thiên Đỉnh` / `3 · Nữ Hoàng Băng Hà` / `5 · Cự Tượng Tinh Cầu` / `6 · Lôi Đế Hắc Long` / `8 · Tinh Không Cổ Thần` / `9 · Lôi Lộc Tuyết Vương` (`1,25× – 1,68×` — Chiến Thuật & Thần Thú, `1.150 – 1.700 HP`).**
5. **`7 · Kim Giáp Thần Cơ` (`1,88×` — Cơ Giáp Hoàng Kim, `1.450 HP`).**
6. **`12 · Thái Cổ Thần Vương` (`2,22×` — Đại Thần Khổng Lồ `~4,5 m`, `2.150 HP`, Sân `Ø50m`):** Thần vương đội miện nhật thực 5 sừng, vòng luân xa thái cổ xoay sau lưng và đại kích khổng lồ quét `5,2 m`.

---

## 3. Kết quả Kiểm định Tự động (Tự kiểm bởi Gemini 4 Carbon (High))

- `tools/check.py`: **PASS 100%**
  - `tests/suite.gd`: **`846/846`**, `failed=0`
  - `tests/knight_skin.gd`: `67/67`, `frames=7744`, `min_y=0.0015 m`, `faults=0`
  - `tests/hero_motion.gd`: `26/26`, `faults=0`
  - `tests/weapon_arts.gd`: `24/24`, `faults=0`
  - `tests/impact.gd`: `45/45`, `faults=0`
  - `bench.gd --smoke`: `OK`, `0` rò rỉ.
- `tests/techniques.gd`: **PASS** (`16/16`, `faults=0`).
- `tests/expansion.gd`: **PASS** (**`64/64`**, `faults=0` — kiểm chứng đầy đủ 12 Boss từ `0,86×` đến `2,22×`, AI Khốc Liệt lướt *Ảo ảnh bộ*, người chơi *Lướt Không Trung* tạo tàn ảnh 3D, thư viện `BattleLines` 20 chiêu + 8 Ult + 12 Boss, phím tắt `0 / - / = / Y` & lưu trữ `Profile v2`).
- `tests/skill_matrix.gd`: **PASS** (`24/24` cặp kỹ năng + `12/12` trận tự đấu hoàn chỉnh, `failures=0`).
- `art_source/outline_review.gd` (A04): **PASS** (`144/144` mặt nạ viền nhân vật ở `1280×720` Vulkan Forward+, `faults=0`, `rejected=0`).
- `tools/playtest.py --smoke` (P01): **PASS** (`Tự kiểm P01 hoàn tất`).
- Bảng showcase trực quan 6 khung cảnh 720p mới: `art_source/Phase24_29_Cinematic_Overhaul.png` (`2608 × 2224`, `0` cảnh báo render).

---

## 4. Gói Phát hành Windows & Hiệu năng Thực tế trên `.exe`

- **Gói ZIP sạch:** `build/EclipseAscension-win64-d250eff37e1e.zip` (`source_hash() = d250eff37e1e802720969b2101eee8414afd96338be1e1678da029c3956a9d23`).
- **Đối chiếu 5/5 mã SHA-256 sau giải nén sạch:**
  - `EclipseAscension.exe`: `D34D36F3BE1A6C49C56525AE86469B92E4F417DDF0B43CF00DD80C385C4B0562`
  - `EclipseAscension.pck`: `60866094CEE978AB21008E73C43B68A9DFF45DD510CAE556E6C5305E9205A7C4`
  - `GODOT-NOTICES.txt`: `B8C0EA0C369F2DF7DED98E475D4CF1AADDAECE861BD47CB694C6B5216220FA11`
  - `LICENSE`: `0348EF5C2E4C5EECEF9609C195DA6054273B7BEFD1327C7A5B9322067270D349`
  - `NOTICES.md`: `B8C4116D831C0E25AC9F788C2A8A0B48326A3BDC7B89054EA2774AFA9F9CC420`
- **Đo hiệu năng thực tế trên bản xuất `.exe` (`NVIDIA GeForce RTX 4050 Laptop GPU`, WASAPI 48 kHz, VSync Off):**
  - **`1080p Normal` (`1920×1080` Fullscreen, MSAA 4×):** `p50 = 3,31 – 4,00 ms` (**~250 – 302 FPS**), `p95 = 5,14 – 8,96 ms`, `p99 = 7,24 – 10,24 ms` (`start 0 max = 18,57 ms`), **`0` khung hình > 50 ms trên toàn bộ 9 phân đoạn**, VRAM tối đa `643,39 MiB`, `TITLE_US = 4,36 s`, `BENCH_END ok=true`.
  - **`720p Low` (`1280×720`, scale 0,78):** `p50 = 1,88 – 2,80 ms` (**~357 – 533 FPS**), `p95 = 4,98 – 9,61 ms`, `p99 = 6,62 – 10,88 ms`, **`0` khung hình > 50 ms trên toàn bộ 9 phân đoạn (`resumes=0`)**, VRAM tối đa `350,79 MiB`, `TITLE_US = 3,78 s`, `BENCH_END ok=true`.
