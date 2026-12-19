# Báo Cáo Tự Kiểm Hướng A + Hướng D — ECLIPSE: Ascension

- **Mô hình thực hiện & tự kiểm:** Gemini 4 Neon (XHigh) *(theo chỉ dẫn trực tiếp của Phạm Thành Lâm; đây là kết quả tự kiểm, không thay thế phản hồi playtest của người chơi thật cho T13/T15).*
- **Ảnh bằng chứng Vulkan (6 khung hình cận cảnh & thực chiến):** [Direction_AD_Visual_Audit.png](file:///d:/GITHUB/EclipseAscension/art_source/Direction_AD_Visual_Audit.png)
- **Bảng giấy phép, nguồn & SHA-256 tài sản ngoài:** [custom_assets/LICENSES.md](file:///d:/GITHUB/EclipseAscension/custom_assets/LICENSES.md)

## 1. Hướng A — Nhân Vật 3D Anime VRoid Thật + Animation Kiếm Pháp + Âm Thanh Thu Âm Thật (100% CC0)

- **5 nhân vật VRoid Studio `.vrm` chính thức (CC0 1.0 Public Domain)** nạp tự động ở chế độ chơi thật cho cả 8 ô nhân vật:
  - `hero_0_vita.vrm` (*Vita*), `hero_1_darkness_shibu.vrm` (*Darkness Shibu*), `hero_2_victoria_rubin.vrm` (*Victoria Rubin*), `hero_3_sendagaya_shino.vrm` (*Sendagaya Shino*), `hero_5_sakurada_fumiriya.vrm` (*Sakurada Fumiriya*).
- **24 animation xương khung thực thụ (`.glb`)**:
  - `quaternius_ual1_cc0.glb`: 14 clip CC0 từ *Quaternius Universal Animation Library* (`Sword_Idle`, `Sprint_Loop`, `Roll`, `Jump_*`, `Hit_Chest`, `Spell_Simple_Shoot`, `Dance_Loop`, ...).
  - `eclipse_sword_combos.glb`: 10 đòn kiếm pháp Anime biên đạo cục bộ trong Blender 4.3.2 (`attack_1`, `attack_2`, `attack_3`, `heavy`, `parry`, `guard`, `skill`, `ultimate`, `clash`, `finisher`).
- **9 hiệu ứng âm thanh va chạm & UI thu âm thật (Kenney CC0)** (`parry.ogg`, `block.ogg`, `hit.ogg`, `break.ogg`, `glass.ogg`, `hurt.ogg`, `pillar_crack.ogg`, `pillar_break.ogg`, `ui.ogg`).
- **Nâng cấp lõi `AnimeAvatar` & Shader:**
  - Shader chuyên biệt [anime_vrm_overlay.gdshader](file:///d:/GITHUB/EclipseAscension/game/art/anime_vrm_overlay.gdshader) giữ nguyên độ trong, sắc nét của lông mi, chân mày và ánh sao trong mắt VRoid.
  - Tự phát hiện hướng nhìn giải phẫu của bộ xương (`_detect_faces_neg_z`) + quy đổi trục `FLIP_Y` khi retarget giữa skeleton hướng `+Z` (UAL1/Mixamo) và `-Z` (VRoid trong Godot).
  - Tự uốn 15 xương ngón tay nắm chặt chuôi kiếm (`_apply_sword_grip_fingers`) và căn tâm lòng bàn tay cho từng vũ khí.
  - Sắp xếp chuỗi Verlet SpringBone theo thứ tự cha → con kèm giới hạn góc xoay tối đa để tóc dài & tà váy VRoid bay mượt không gãy khớp.

## 2. Hướng D — Đại Tu Cảm Giác Đánh (Combat Weight) & Cấu Trúc Boss

- **Asymmetric Hitstop + Directional Camera Punch + Body Hit-Reaction:** đóng băng lực đánh theo độ nặng đòn (`30 ms` nhẹ → `68 ms` nặng → `82 ms` phản đòn → `105 ms` vỡ giáp), rung camera đúng hướng nhát kiếm (`cam.punch`), giật thân/vai lò xo (`apply_impact_recoil`) trên cả nhân vật VRM lẫn Boss, cộng thêm **Root-Motion Lunge Forward** tự trượt bước dậm chân tiến sát mục tiêu khi chém.
- **6 Trụ Đá Cổ Đại Tương Tác Phá Hủy Thật (`arena_destruction.gd`):** dựng bằng chất liệu đá tàn tích tối màu (Ref #4 Bleak Faith) trên các đấu trường rộng (`Ø48m` / `Ø70m`). Khi trúng đòn lớn trụ sẽ nứt phát sáng cam → vỡ đổ rạp có gia tốc trọng lực + văng 18 mảnh đá; đặc biệt **dụ Boss lao húc đổ trụ sẽ gây -35 HP, +30 Stagger và làm Boss choáng hở sườn!**
- **Chuyển Pha Boss II Set-Piece (`follow_phase_shift`):** khi Boss thức tỉnh Pha II, camera lao cận cảnh kèm Letterbox, sóng xung kích đẩy lùi người chơi, nứt hố địa chấn dưới chân Boss, phá sập trụ lân cận và mở khóa chiêu **Áp Sát Pha II** khi người chơi lùi xa quá `11.5 m`.
- **Đòn Kết Liễu Điện Ảnh `[E]` (`Execution Finisher`):** khi Boss vỡ giáp (`break`/`stun`, `stagger ≥ 95`) hoặc gần cạn máu ở trạng thái sơ hở, hiện vòng khóa vàng `[E] KẾT LIỄU!` trên đầu Boss; nhấn `[E]` (hoặc `Y` tay cầm) kích hoạt chuỗi 3 góc cắt điện ảnh `1.05 s` (lướt xuyên → Impact Frame đen trắng & X-Slash → tra kiếm kích nổ `-115 HP` & hồi `+30 Energy`).

## 3. Kết Quả 8/8 Cổng Tự Kiểm & Benchmark `.exe` (Tự Kiểm bởi Gemini 4 Neon XHigh)

| Cổng kiểm thử | Kết quả | Chi tiết |
| :--- | :--- | :--- |
| Gate 1 — `tools/check.py` | **PASS** (`EXIT=0`) | `suite 846/846`, `knight_motion 67/67`, `hero_motion 26/26`, `weapon_arts 24/24`, `impact 45/45`, bench smoke PASS |
| Gate 2 — `tests/anime_pipeline.gd` | **PASS** (`EXIT=0`) | **104/104** checks (`failures=0`), kiểm cả `Vita.vrm` thật, 15 animation states, 6 trụ đá, Execution Finisher |
| Gate 3 — `tests/techniques.gd` | **PASS** (`EXIT=0`) | **16/16** (`faults=0`) |
| Gate 4 — `tests/expansion.gd` | **PASS** (`EXIT=0`) | **94/94** (`faults=0`) |
| Gate 5 — `tests/skill_matrix.gd` | **PASS** (`EXIT=0`) | **24 pairs / 12 fights** (`failures=0`) |
| Gate 6 — `tools/playtest.py --smoke` | **PASS** (`EXIT=0`) | P01 smoke hoàn tất sạch |
| Gate 7 — Vulkan `outline_review.gd` | **PASS** (`EXIT=0`) | `OUTLINE faults=0` (144/144 masks trên RTX 4050) |
| Gate 8 — Windows x64 ZIP & SHA-256 | **PASS** | `build/EclipseAscension-win64-692b3d72695e.zip` (`147,446,678 B`), **29/29 file giải nén khớp SHA-256** |
| Live `.exe` Bench `1080p Normal` | **PASS** | `BENCH_END ok=true`, `n=21,106`, median **3.99 ms (~251 FPS)**, P95 **10.49 ms**, P99 **12.65 ms**, `draws=459`, VRAM **561.5 MiB** |
| Live `.exe` Bench `720p Low` | **PASS** | `BENCH_END ok=true`, `n=24,256`, median **3.16 ms (~317 FPS)**, P95 **10.50 ms**, P99 **11.75 ms**, `draws=313`, VRAM **258.4 MiB** |
