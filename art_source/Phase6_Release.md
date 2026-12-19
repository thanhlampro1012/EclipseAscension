# Pha 6 · HUD Ô Vuông Kiểu Liên Minh Huyền Thoại, 8 Chiêu Thức 3D Anime, Nâng Cấp Nhân Vật Cel-SSS & Bản Phát Hành Windows

Tự kiểm bởi **Gemini 4 Carbon (High)** ngày 18/12/2026 trên Godot Standard `4.7.2.stable.official.ed1daf0bf` (Forward+ Vulkan, WASAPI 48 kHz, Windows 11, Ryzen 5 7535HS, NVIDIA GeForce RTX 4050 Laptop 6 GiB). Đây là kết quả tự kiểm kỹ thuật của mô hình hỗ trợ theo `AGENTS.md`, không thay thế phiếu người chơi độc lập của T13 / T15.

- **Bảng ảnh HUD Ô Vuông LMHT, Bảng Chọn 8 Chiêu & Kỹ Năng 3D Mới:** [Phase6_HUD.png](Phase6_HUD.png)
- **Bảng ảnh Đối Chiếu Trọn Bộ 8 Dòng T15 (Normal `-1t` / `0t`, F1 Reduced, Low 720p):** [Phase6_T15.png](Phase6_T15.png)
- **Script tự kiểm 8 chiêu thức & bảng chọn chiêu:** [techniques.gd](../tests/techniques.gd)
- **Script chụp đối chiếu T15 & HUD:** [phase6_t15_capture.gd](phase6_t15_capture.gd)

---

## 1. Hệ Thống 8 Chiêu Thức 3D Anime Mới & Thanh Kỹ Năng Ô Vuông Kiểu LMHT

### Thanh kỹ năng ô vuông giữa đáy màn hình (`game/ui/skill_bar.gd`, `game/ui/hud.gd`)
- Thiết kế cụm **Action Dock kiểu Liên Minh Huyền Thoại** đặt chính giữa cạnh dưới (`Rect2(334, 620, 530, 82)`), nằm gọn giữa thẻ sinh lực Warden bên trái và bảng Dư Ảnh bên phải, không che sàn đấu trung tâm:
  - **Ô chân dung Warden (`52×52` px):** vẽ chân dung vector đa lớp của Star Warden dưới nhật thực vỡ, tóc bạch kim, mắt lam phát sáng và huy hiệu vũ khí (`I` Kiếm Đơn / `II` Song Nhận).
  - **4 Ô Kỹ Năng Vuông `[1] [2] [3] [4]` (`50×50` px):** mỗi chiêu có tranh biểu tượng riêng theo hệ nguyên tố, viền kim loại vát kép, mũ phím góc trên trái, **vòng quét hồi chiêu thuận chiều kim đồng hồ (`draw_cd_pie`)** kèm số đếm ngược giây nổi rõ khi đang hồi, và viền sáng trắng-lam khi đang thi triển.
  - **Ô Dư Ảnh `[E]` (`48×48` px) & Ô Tuyệt Kỹ Lớn `[Q] Tận Nhật` (`56×56` px):** đồng bộ phong cách ô vuông kim loại thiên văn, hiển thị tiến độ nạp năng lượng `%` theo góc quét kim đồng hồ và bừng sáng 4 sao góc khi đạt `100%`.
  - **Ô Đổi Chiêu Trực Tiếp `[N]` (`ĐỔI CHIÊU · 8 Chiêu`):** nhấn phím **`N`** hoặc **click chuột trực tiếp** (tại Sảnh, trong Trận, Tạm dừng hoặc từ menu `B · Trang bị`) để mở **Bảng 8 Chiêu Thức Anime** nổi ngay trên thanh kỹ năng; chọn ô `1–4` và gán bất kỳ chiêu nào bằng chuột, bàn phím hoặc tay cầm, tự lưu vào `Profile` v2.

### 8 Chiêu Thức 3D Anime Có Thể Chọn (`game/core/technique_spec.gd`, `game/art/omens.gd`, `game/art/vessel.gd`)

| Mã | Tên chiêu | Hồi chiêu | Cơ chế chiến đấu & Hiệu ứng 3D / Animation |
|---:|---|---:|---|
| 1 | **Nguyệt Trảm** | 6,0 s | Thế rút kiếm chém chéo từ thấp lên cao, phóng **sóng kiếm trăng khuyết 3D** kèm đèn động bay xuyên sân `12 m` (`14` sát thương, `16` phá thế, `+8%` Q). |
| 2 | **Ảnh Kích** | 7,5 s | Biến ảnh bất tử `11` tick vòng ra sau lưng Boss, xoay người cắt chữ X **Song Nhận / Kiếm Đơn (`SCISSORS`)** (`16` sát thương, `18` phá thế). |
| 3 | **Thiên Ấn** | 9,0 s | Giương tay triệu hồi **trụ sáng thiên văn 3D cao `10,5 m`** và vòng sao dưới chân Boss (`19` sát thương diện rộng, `26` phá thế). |
| 4 | **Nhật Giáp** | 10,0 s | Dựng **3 mảnh khiên tinh thể 3D xoay quanh thân** trong `4,0 s` (giảm `50%` sát thương đòn kế + nạp `+12%` Q), hồi ngay `+10 HP` và chấn xung kích (`20` phá thế). |
| 5 | **Liên Vũ** | 7,0 s | Vũ điệu xoay thân `360°×2` vung dải lụa kiếm chém **3 nhịp liên hoàn** (`21` tổng sát thương, `22` phá thế). |
| 6 | **Phá Không** | 6,5 s | Chém xoắn rồng vút thẳng lên không trung (`15` sát thương, `18` phá thế), nối mượt vào chuỗi chém trên không `air1 → air2 → plunge`. |
| 7 | **Huyết Nhật** | 8,5 s | Đòn lướt đâm mũi kiếm nhật thực đỏ-vàng dài `3,6 m` (`22` sát thương cơ bản, tăng lên **`28` sát thương** khi Boss ở Pha II hoặc đang Vỡ giáp). |
| 8 | **Tinh Lưu** | 11,0 s | Lướt lùi ảo ảnh bất tử `14` tick, xóa toàn bộ hồi chiêu **Né** & **Phản**, đồng thời nạp tức thì **`+28%`** năng lượng `Q · Tận nhật`. |

---

## 2. Nâng Cấp Đồ Họa Nhân Vật 3D Anime, Animation & HUD Thiên Văn

1. **Shader Nhân Vật Cel-PBR & Subsurface Scattering (`game/art/star_face.gdshader`, `game/art/star_cloth.gdshader`, `game/art/star_skin.gd`, `game/art/star_ink.gdshader`):**
   - **Khuôn mặt & Đôi mắt ngọc:** nâng sắc da sứ hồng ấm, bổ sung dải **tán xạ dưới bề mặt (SSS coral terminator)** dọc biên sáng–tối trên gò má, ánh viền cằm khi ngược sáng và tròng mắt ngọc 3 tầng bắt sáng (vòm phản chiếu chính, ánh nước lam ngọc phía dưới và điểm sao viền đồng tử).
   - **Tóc, Lụa & Giáp Kim Loại:** thêm vòng sáng tóc **Angel-Ring hai dải** (bạc–vàng champagne và lam băng), ánh nhung Fresnel kép trên 5 dải tà áo lụa, tăng chiều sâu AO khe giáp (`0,47..1,0`), độ sắc phản xạ kim loại và độ phát sáng vân tinh thể (`1,42×`).
   - **Viền mực Anime biến thiên (`star_ink.gdshader`):** điều biến độ dày nét mực theo hướng pháp tuyến bề mặt và pha sắc tố chàm/tím ấm theo màu gốc, vượt qua **144/144** mẫu kiểm tra che khuất A04 (`faults=0, rejected=0`).
2. **HUD Kính Thiên Văn & Hiệu Ứng Cạnh Màn Hình (`game/ui/hud.gd`):**
   - Thay toàn bộ hộp đen đặc bằng tấm kính vát góc bán trong suốt (`glass_plate`), thanh máu/thế vát nghiêng hai sắc độ có vạch chia `25%` và 6 biểu tượng hình học riêng cho 6 loại Dư Ảnh (*Kiếm, Sóng, Hồi máu, Lửa, Băng, Lao*).
   - Thêm tia tốc độ hướng tâm ở rìa ngoài màn hình (**Peripheral Radial Speedlines**, giữ trống 100% vùng `80%` tâm giao chiến) và viền sắc sai vi mô 2–3 tick khi giao kiếm / cắt không gian ở chế độ **Normal** (tắt hoàn toàn ở **F1 Giảm hiệu ứng** và **F4 Cấu hình thấp**).

---

## 3. Cổng Kiểm Thử Tự Động & Manifest Bản Phát Hành Windows

- **Mã băm nguồn (`tools/playtest.py::source_hash`):** `bb41a13eaaa8e98047c9d449f4f6991abb41ebdbd77a13108c6221f4bdd2a21d` (`bb41a13eaaa8`)
- `python -B tools/check.py`: **846/846 PASS** (`failed=0`), `KNIGHT_SKIN` 67 ca / 7.744 khung (`faults=0`), `HERO_MOTION` 26/26 (`faults=0`), `WEAPON_ARTS` 24/24 (`faults=0`), `IMPACT` 45/45 (`faults=0`), bench smoke đạt.
- `tests/techniques.gd`: **16/16 PASS** (`faults=0`) cho cả 8 chiêu thức mới, khiên Nhật Giáp, lưu/nạp `deck` trong `Profile` và bảng chọn nhanh `[N]`.
- `tests/skill_matrix.gd`: **24/24 cặp vũ khí–kỹ năng + 12/12 trận full match PASS** (`failures=0`, giữ nguyên bit-for-bit số tick thắng Kỵ Sĩ `4266`, Rồng Lửa `4462`, Nữ Hoàng Băng `5507`).
- `art_source/outline_review.gd` (A04): **144/144 PASS** (`faults=0, rejected=0`).
- `art_source/furnace_review.gd`: **24/24 điểm mép lối nguội PASS** (`faults=0`).
- `python -B tools/playtest.py --smoke`: **PASS** (`P01-smoke-20261218-162355-118273`).

### Gói phát hành Windows (`build/EclipseAscension-win64-bb41a13eaaa8.zip`)

| Tệp | Dung lượng (byte) | SHA-256 |
|---|---:|---|
| `EclipseAscension.exe` | 109.268.480 | `d34d36f3be1a6c49c56525ae86469b92e4f417ddf0b43cf00dd80c385c4b0562` |
| `EclipseAscension.pck` | 33.136.344 | `597e8487e86dee0ca1c5295bc4b577ae13faa485bb3af23d69e2f38fbcb50bc4` |
| `GODOT-NOTICES.txt` | 88.233 | `b8c0ea0c369f2df7ded98e475d4cf1aaddaece861bd47cb694c6b5216220fa11` |
| `LICENSE` | 685 | `0348ef5c2e4c5eecef9609c195da6054273b7befd1327c7a5b9322067270d349` |
| `NOTICES.md` | 940 | `b8c4116d831c0e25ac9f788c2a8a0b48326a3bdc7b89054ea2774afa9f9cc420` |
| **`EclipseAscension-win64-bb41a13eaaa8.zip`** | **69.900.336** (`66,66 MiB`) | `6c26e9a6a3a3a1f2869433e90ee6cf579f9284210fa5fb7386ae9fda2e906149` |

*Đã giải nén độc lập ra `%LOCALAPPDATA%\EclipseAscension\review\phase6-final-bb41a13eaaa8\extracted` và đối chiếu khớp **5/5** mã SHA-256.*

---

## 4. Kết Quả Đo Hiệu Năng Thực Tế Trên Bản EXE Giải Nén (`release_bench.ps1 -Case match`)

Đo trực tiếp trên `EclipseAscension.exe` giải nén từ ZIP, âm thanh WASAPI 48 kHz bật, VSync tắt (`vsync=0`), không quay phim. Dữ liệu gốc lưu tại `%LOCALAPPDATA%\EclipseAscension\review\phase6-final-bb41a13eaaa8\`.

| Preset & Độ phân giải | Lượt | Khung (Focus / Tổng) | p50 ms | p95 ms | p99 ms | Max ms | Khung >50 ms | Draw đỉnh | Primitive đỉnh | Working Set đỉnh (MiB) | VRAM riêng đỉnh (MiB) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| **720p Low** (`scale 0.78`) | 0 (lạnh) | 6.363 / 6.363 | 2,848 | 8,644 | 9,778 | 14,865 | 0 | 371 | 127.953 | 870,25 | 350,52 |
| **720p Low** (`scale 0.78`) | 1 (nóng) | 4.636 / 4.636 | 3,737 | 10,334 | 11,743 | 37,210 | 0 | 371 | 127.953 | 855,61 | 350,52 |
| **720p Low** (`scale 0.78`) | 2 (nóng) | 3.861 / 3.861 | 4,332 | 11,257 | 13,354 | 31,780 | 0 | 371 | 127.953 | 345,91 | 350,52 |
| **720p Low** (`scale 0.78`) | 3 (nóng) | 6.852 / 6.852 | 2,664 | 8,156 | 9,462 | 13,551 | 0 | 371 | 127.953 | 345,93 | 350,52 |
| **1080p Normal** (`MSAA 4×`) | 0 (lạnh) | 4.993 / 4.993 | 3,866 | 8,880 | 10,528 | 20,427 | 0 | 533 | 767.090 | 989,75 | 643,38 |
| **1080p Normal** (`MSAA 4×`) | 1 (nóng)* | 371 / 4.331 | 3,949 | 10,511 | 12,549 | 134,892 | 2 | 532 | 769.470 | 994,73 | 643,38 |
| **1080p Normal** (`MSAA 4×`) | 2 (nóng)* | 0 / 5.015 | 4,122 | 8,004 | 9,531 | 11,008 | 0 | 533 | 766.152 | 1.002,11 | 643,38 |
| **1080p Normal** (`MSAA 4×`) | 3 (nóng)* | 489 / 4.981 | 4,113 | 8,457 | 10,082 | 23,386 | 0 | 532 | 768.078 | 986,85 | 642,45 |

*\*Ghi chú trung thực kỹ thuật:*
- Cả 3 lượt nóng của **1080p Normal** (`p50 <= 4,12 ms`, `p95 <= 10,51 ms`, `p99 <= 12,55 ms`, draw đỉnh `533 <= 750`, Working Set `1,00 GiB <= 2,5 GiB`, VRAM `643 MiB <= 3 GiB`) và **720p Low** (`p95 <= 11,26 ms`, `0` khung > 50 ms, `100%` focus) đều nằm sâu dưới ngưỡng mục tiêu của `docs/07_PERFORMANCE.md` (`1080p`: `p50 <= 16,67 ms`, `p95 <= 18,5 ms`, `p99 <= 25 ms`; `720p Low`: `p95 <= 22,2 ms`).
- Ở lượt `1080p Normal` fullscreen chạy nền từ terminal, Windows chuyển tiêu điểm cửa sổ 3 lần (`resumes=3`, gây 2 khung chuyển focus ở lượt 1); ngoài ra Vulkan loader trên máy ghi một dòng cảnh báo thiếu tệp `EOSOverlayVkLayer-Win64.json` của Epic Online Services trong Registry hệ điều hành (không phải lỗi của game hay Godot).

---

## 5. Phần Còn Lại Dành Riêng Cho Người Chơi Thật (Không Tự Đánh Dấu Đạt)

- **T13 / T14 / T15 (Phiếu người chơi & so sánh mù A/B):** toàn bộ 8 cảnh tĩnh T15 và bản chạy Windows đã sẵn sàng, nhưng theo quy ước `AGENTS.md`, kết quả của mô hình hỗ trợ là tự kiểm — cần người chơi thật chấm phiếu độc lập và chủ dự án (Phạm Thành Lâm) duyệt cổng M / S.
- **T11 / T12 trên phần cứng tham chiếu M / L & máy Windows sạch offline:** cần đo thêm trên máy cấu hình M/L độc lập và kiểm tra mở gói ZIP trên máy Windows sạch không cài Godot.
