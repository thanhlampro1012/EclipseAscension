# Báo cáo Mở rộng Đại Đấu Trường 3D Anime — Pha 7 → Pha 11

> **Ghi chú mô hình & trung thực bằng chứng:** Toàn bộ thiết kế, mã nguồn, điêu khắc tài nguyên 3D thủ tục, kiểm thử tự động, chụp bảng đối chiếu 720p và đóng gói `.exe` dưới đây là **Tự kiểm bởi Gemini 4 Carbon (High)** theo sự cho phép trực tiếp của chủ dự án (**Phạm Thành Lâm**). Các phép kiểm tự động không thay thế phản hồi playtest của người chơi thật (T13 / T15). Không chỉnh sửa `docs/adr/*`, `planning/BACKLOG.csv`, `planning/SESSION.md` hay `planning/reports/*`.

---

## 1. Tổng quan 5 Pha Mở rộng (`Pha 7 → Pha 11`)

| Pha | Hạng mục hoàn thiện | Chi tiết kỹ thuật & trải nghiệm thực chiến |
| :--- | :--- | :--- |
| **Pha 7** | **Mở rộng mặt sàn Đại Đấu Trường (`Ø38m – Ø46m`) & 6 Bản đồ 3D** | Mở rộng mặt sàn thực chiến từ `Ø24m` (`R = 12,0 m`) lên mặc định **`Ø38,4m – Ø46,0m` (`R = 19,2 – 23,0 m`)** khi chơi trực tiếp (đổi nhanh `24m / 38m / 46m` bằng **`[F7]`**); mở rộng đồng tâm họa tiết đá thiên văn trên `dial.gdshader`, `furnace.gdshader`, `glass_floor.gdshader`; xây mới 3 đại bản đồ 3D gộp mesh theo phân khu (`<15` draw calls): **Đình Huyết Anh Đào (`Ø40m`)**, **Tháp Tinh Cầu Vô Cực (`Ø42m`)** và **Vực Hắc Lôi Cổ Thành (`Ø46m`)**. |
| **Pha 8** | **4 Hệ Nhân vật 3D Anime (`[P]`) & 5 Vũ khí 3D (`[O]`)** | Bổ sung 4 hệ nhân vật chơi được ngay từ giây 0: **Tinh Vệ**, **Huyết Kiếm** (`+18%` sát thương kiếm & kỹ năng), **Thiên Vũ** (`+14%` tốc chạy, `+25%` phá thế, không chiến `+22%`), **Ảnh Sát** (`-22%` hồi 4 ô chiêu LMHT) kèm ấn chương 3D sau lưng, bảng màu tóc/lụa/thép/mắt và vệt chém riêng. Bổ sung 5 vũ khí 3D gắn trực tiếp vào xương tay `StarPose`: **Kiếm Đơn**, **Song Nhận**, **Đại Kiếm Nhật Thực (`2,26 m`)**, **Trường Thương Tinh Vân (`2,56 m`)**, **Liềm Trăng Hư Không (`1,56 m` cán + `1,46 m` lưỡi cong)** với bảng nhịp đòn và tuyệt kỹ `Giữ F` riêng. |
| **Pha 9** | **3 Boss 3D Anime 2 Pha Mới (Tổng 6 Boss, mở sẵn phím `1`–`6`)** | Bổ sung 3 Boss 2 pha mở khóa sẵn ở Sảnh: **`4 · Kiếm Thánh Huyết Nguyệt`** (mũ sừng trăng khuyết vàng, cờ chiến lưng, Đại Thái Đao đỏ `2,48 m`), **`5 · Cự Tượng Tinh Cầu`** (tượng thần vàng ngà `1,14×`, 3 vòng hỗn thiên nghi xoay quanh lưng, tia lăng kính xuyên gương `44 m`), **`6 · Lôi Đế Hắc Long`** (rồng lôi tím than `1,14×`, 6 sừng lôi quang, hơi thở sét plasma 4 lớp `storm_mode` và trường lôi trên sàn `46 m`). |
| **Pha 10** | **12 Chiêu thức Ô vuông LMHT (`[N]`) & Lực đánh Hit-stop** | Nâng kho chiêu từ 8 lên **12 chiêu thức 3D Anime** (bảng chọn nhanh `2 hàng × 6 ô vuông` bằng **`[N]`** ngay trong trận hoặc sảnh): thêm **`9 · Vạn Kiếm`** (9 thanh kiếm ánh sáng 3D phóng vút từ vòm lưng), **`10 · Thiên Thạch`** (bật không trung giáng cầu thiên thạch 3D + nứt vỡ đá sàn 3D), **`11 · Thời Không`** (vòm hỗn thiên nghi ngưng đọng làm chậm đòn Boss đang báo `+0,5 giây`), **`12 · Long Hồn`** (song long xoắn kép 3D xuyên sân). Bổ sung rung chấn vi mô (kinetic hit-stop shudder) trên thân vũ khí và thân Boss khi trúng đòn nặng. |
| **Pha 11** | **Kiểm thử tự động, Bảng Showcase 720p & Đóng gói `.exe`** | Viết `tests/expansion.gd` (`26/26 PASS`), vượt qua toàn bộ cổng hồi quy gốc (`846/846`), đóng gói `build/EclipseAscension-win64-4bf9cfb301c4.zip`, kiểm chứng `5/5` mã băm SHA-256 và đo hiệu năng trực tiếp trên `.exe`. |

---

## 2. Kết quả Kiểm định Tự động (Tự kiểm bởi Gemini 4 Carbon (High))

- `tools/check.py`: **PASS** (`tests/suite.gd`: **`846/846`**, `failed=0`; `KNIGHT_SKIN`: `67/67`, `min_y=0.00150 m`, `faults=0`; `HERO_MOTION`: `26/26`, `faults=0`; `WEAPON_ARTS`: `24/24`, `faults=0`; `IMPACT`: `45/45`, `faults=0`; `bench --smoke`: `OK`).
- `tests/techniques.gd`: **PASS** (`16/16`, `faults=0`).
- `tests/expansion.gd`: **PASS** (`26/26`, `faults=0`).
- `tests/skill_matrix.gd`: **PASS** (`24/24` cặp kỹ năng + `12/12` trận tự đấu hoàn chỉnh, `failures=0`, giữ nguyên 100% số tick tất định `4266 / 4462 / 5507`).
- `art_source/outline_review.gd` (A04): **PASS** (`144/144` mặt nạ viền nhân vật, `faults=0`).
- `art_source/furnace_review.gd`: **PASS** (`24/24` điểm mép làn nguội, `resumes=0`, `faults=0`).
- `tools/playtest.py --smoke` (P01): **PASS** (`Tự kiểm P01 hoàn tất`).
- Kiểm rò rỉ khi thoát (`--headless --quit-after 2`): **PASS** (`0` ObjectDB leaks, `0` RID leaks).
- Bảng đối chiếu trực quan 6 khung cảnh 720p: `art_source/Phase7_11_Expansion.png` (`2608 × 2332`).

---

## 3. Gói Phát hành Windows & Hiệu năng Thực tế trên `.exe`

- **Gói ZIP sạch:** `build/EclipseAscension-win64-4bf9cfb301c4.zip` (mã nguồn `source_hash()[:12] = 4bf9cfb301c4`).
- **Đối chiếu 5/5 SHA-256 sau giải nén sạch:**
  - `EclipseAscension.exe`: `D34D36F3BE1A6C49C56525AE86469B92E4F417DDF0B43CF00DD80C385C4B0562`
  - `EclipseAscension.pck`: `1D253CA2928C982C2C29513F102AA20B8D7995A9B4DE1AF79934595A440BBA38`
  - `GODOT-NOTICES.txt`: `B8C0EA0C369F2DF7DED98E475D4CF1AADDAECE861BD47CB694C6B5216220FA11`
  - `LICENSE`: `0348EF5C2E4C5EECEF9609C195DA6054273B7BEFD1327C7A5B9322067270D349`
  - `NOTICES.md`: `B8C4116D831C0E25AC9F788C2A8A0B48326A3BDC7B89054EA2774AFA9F9CC420`
- **Đo hiệu năng thực tế trên bản xuất `.exe` (`NVIDIA GeForce RTX 4050 Laptop GPU`, WASAPI 48 kHz, VSync Off):**
  - **`720p Low` (các lượt ấm `pass 1–3`):** `p50 = 2,88 – 4,03 ms`, `p95 = 8,86 – 10,96 ms`, `p99 = 9,38 – 12,50 ms`, **`0` khung hình > 50 ms trên cả 3 lượt ấm**, VRAM chuyên dụng tối đa `350,53 MiB`, `BENCH_END ok=true`.
  - **`1080p Normal` (các lượt ấm `pass 1–3`):** `p50 = 3,40 – 4,04 ms`, `p95 = 8,55 – 11,41 ms`, `p99 = 9,99 – 13,54 ms`, VRAM chuyên dụng tối đa `643,38 MiB`, `BENCH_END ok=true`.
  - *Lưu ý môi trường máy chủ:* Khi chạy `--verbose`, Vulkan Loader của Windows ghi 1 dòng cảnh báo Registry của Epic Online Services (`EOSOverlayVkLayer-Win64.json` đã gỡ trên ổ C:); bản thân Godot không phát sinh bất kỳ lỗi script, shader, âm thanh hay rò rỉ bộ nhớ nào.

---

## 4. Phím tắt Nhanh Mới dành cho Người chơi

- **`1` – `6` (tại Sảnh):** Chọn trực tiếp **6 Boss** trên **6 Bản đồ 3D** (mở sẵn toàn bộ 3 Boss mới `4 · Kiếm Thánh`, `5 · Cự Tượng`, `6 · Lôi Đế`).
- **`P` (hoặc click ô Avatar LMHT):** Đổi trực tiếp **4 Hệ Nhân vật 3D Anime** (*Tinh Vệ, Huyết Kiếm, Thiên Vũ, Ảnh Sát*).
- **`O` (hoặc click huy hiệu Vũ khí trên Avatar):** Đổi trực tiếp **5 Vũ khí 3D** (*Kiếm Đơn, Song Nhận, Đại Kiếm Nhật Thực, Trường Thương Tinh Vân, Liềm Trăng Hư Không*).
- **`F7`:** Đổi trực tiếp kích thước mặt sàn đấu trường (*Sân 24m / Đại Đấu Trường 38–42m / Vô Cực 46–48m*).
- **`N` (hoặc click nút `KHO CHIÊU`):** Mở bảng **12 Chiêu thức Ô vuông LMHT** (`2×6`) kèm thanh đổi nhanh Hệ / Vũ khí / Cỡ sân ngay trong trận hoặc ngoài sảnh, bấm **`1`–`4`** để xuất chiêu.
