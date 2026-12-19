# 05 · Mỹ thuật và sản xuất asset 3D

## Hình ảnh chủ đạo

Từ M06.2, Lâm chọn hướng **anime fantasy 3D** cho nhân vật. Ưu tiên dáng Warden thanh thoát khi chạy, lướt và nhảy. Ở góc nhìn sau lưng, tóc, tà áo và lưỡi kiếm phải tách được khỏi nhau. Kỵ Sĩ giữ uy lực nhờ tỷ lệ, tư thế và hướng mũi kiếm. Kiểm cả lúc bỏ màu và tắt vệt sáng. [E+ · Tinh Vũ](../art_source/M06_2.md) đã được [tích hợp](../art_source/M06_3.md) theo yêu cầu tăng chiều cao. Kích thước bind trong Blender giữ hệ trục của rig gốc. Dùng tư thế trong game để duyệt tỷ lệ cuối.

Lâm muốn nâng chất lượng hình ảnh ngay trong MVP. [Bản dựng thử sau M05](../art_source/MVP_ART.md) chọn fantasy cách điệu, ánh sáng ngược từ nhật thực và lớp kim loại có độ nhám riêng. Dùng lá đồng làm khung phía ngoài võ đài. Tách màu của ba sàn bằng men chàm, đá núi lửa và băng nứt. Khi so với video tham khảo, xem chuyển động trong trận ở tốc độ thật trước khi xét ảnh cận cảnh. Cần Lâm đánh giá độ đẹp và người chơi đánh giá cảm giác chiến đấu.

Vòm thiên văn đổ nát trên biển mây. Đồng bị oxy hóa, sứ chàm, ánh hổ phách. Vòng tròn là thời gian bị giam, nét cắt chéo là thời điểm thoát ra. Nhân vật có áo choàng năm tà ngắn, lưng mang dấu thoi. Boss cao xấp xỉ 1,58 lần, có vành gai và cánh kim loại ở pha II. Giữ hình tam giác mở quanh tay cầm kiếm để nhìn chéo từ sau vẫn đọc được quỹ đạo. Không thêm cánh cho người chơi trong trận đầu.

| Vai trò | Màu xuất phát | Hình dạng, giá trị sáng |
|---|---|---|
| Người chơi | #254163, #DBE4EA, #3DECFF | Tà áo gom vào tâm, viền ngà sáng rõ trên sàn |
| Kỵ sĩ | #362941, #971739, #FF4E28 | Vai rộng, kiếm dài, gai hướng ra ngoài |
| Nguy hiểm | #FF562D, #FFB332 | Một viền đỏ cho chiêu phản được, viền hổ phách cho sóng. Thanh trên HUD báo thời điểm |
| Đấu trường | #232B43, #A87C50 | Vạch mảnh ít tương phản, tách khỏi sáng của vùng đánh |

[A01b](../planning/reports/A01b-0.1.1.md) dùng mesh low-poly tạo bằng GDScript. Sàn đá chàm có mặt số đồng và bóng tiếp xúc. Nhật thực nằm trong khoảng trống giữa các trụ ở góc mở trận. Mặt nạ, giáp vai, áo năm tà và cánh pha II có màu viền riêng. Sáu dáng báo đòn dùng góc thân, tay và lưỡi kiếm, kể cả khi tắt vệt. Bản S cần rig, chuyển động có trọng lượng, tóc và vải thứ cấp giới hạn. Kiểm lại bảng 8 góc, ảnh xám và 3 khoảng cách 2/5/12 m tại hai pha. Một chi tiết nhỏ biến mất ở 720p nên gộp vào texture hoặc bỏ.

## Pipeline

1. GPT-6.3 Astra viết mục đích, silhouette, ba thumbnail và palette cho một asset. Lâm chốt hướng trước khi retopo. Không lấy mô hình, concept hoặc texture trích xuất từ game tham khảo.
2. Blender, hệ mét. Lưu nguồn tại art_source/ có .gdignore, texture nguồn và file license cạnh asset. Origin tại giữa hai bàn chân, scale 1, trục lên sau nhập Y, forward −Z. Dùng thước kiểm tra chiều cao người khoảng 1,9 m, boss khoảng 3 m chưa tính cánh. Freeze transform trước bind. Không scale âm trên skeleton.
3. Model, retopo, UV không tràn, bake normal/AO nếu cần. Mục tiêu LOD0 người ≤35k tam giác, boss ≤65k, mỗi vũ khí ≤5k, tối đa 4 vật liệu mỗi thân. LOD1 khoảng 50%, LOD2 20%. Dùng màu đỉnh cho phân vùng kim loại, vải, sứ. Base color sRGB, mask/normal tuyến tính. Atlas 2K cho boss, 1K–2K nhân vật, đạo cụ 512–1K. Đo VRAM thực.
4. Rig có root, pelvis, spine, hai tay, chân và socket grip_R, fx_tip, fx_base, chest_lock, foot_L/R. Khóa tối đa 4 weight/vertex làm mốc thử. Bản đầu dùng in-place, chuyển động do simulation quản. Kiểm tra grip không trượt khi retarget.
5. Mỗi clip có anticipation, contact, follow-through và recover. Xuất animation theo 60 fps mẫu để khớp tick, nén track sau đối chiếu. Kiểm điểm tiếp xúc trên từng frame và xem ở 0,25×. Marker contact chỉ dùng làm thước kiểm, không tự gây damage.
6. Xuất GLB có armature và clip đã bake vào game/assets/<actor>/, tránh import .blend tự động. Tạo inherited scene hoặc scene bọc, không sửa nội dung cache .godot. Kiểm kích thước, mặt bị đảo, normal, đường dẫn texture, tên bone và route từ AnimationTree. Thêm giấy phép, nguồn, phiên bản và hash vào register trước merge.
7. Capture A/B cùng pose, exposure, camera, preset, cấu hình. Định lượng lỗi trượt chân mục tiêu <5 cm khi plant, lệch contact ≤2 tick, xuyên thân kéo dài ≤2 frame tại camera hợp lệ. Nếu không đạt, quay lại rig hoặc sửa curve.

## Bộ animation tối thiểu trước S

[Mẫu A02](../art_source/A02.md) dùng hai GLB có xương trong `game/assets/`. [S03](../art_source/S03.md) đã đưa cả sáu chiêu Kỵ sĩ và clip phản mẫu qua AnimationTree. Khi rời clip, game chuyển dần tư thế thân và tay về các khớp thủ tục. Dùng `art_source/bake_pair.gd` để xuất lại. Sau khi thay đổi timing, chạy `python -B tools/check.py` để đối chiếu độ dài cả sáu clip với AttackSpec.

Người chơi cần idle, start, stop, chạy 8 hướng hoặc blend tương đương, pivot, cất nhảy, đỉnh, rơi, đáp, 4 lướt, guard, phản hụt/trúng, counter, J1–3, K, không J1–2, bổ, E ba biến thể, Q, hurt, defeat. Boss cần idle, bước, xoay, 6 chiêu có đầu–thân–hồi phân biệt, break, shift, recover, defeat. Ưu tiên một cặp trảm / phản đạt chuẩn hoàn chỉnh để làm mẫu, đo thời gian thực rồi mới chia phần còn lại.

[A03](../art_source/A03.md) dùng sứ chàm và đồng ở ba vành mặt đài. Trụ và đảo xa dùng màu đỉnh theo cụm. Khe hổ phách tách riêng để giữ hình khi tắt glow. Khi chỉnh độ bóng hoặc nét khảm, so Trảm nguyệt và Vỡ vành nhật trên ảnh màu và xám ở tám hướng.

[M06.5](../art_source/M06_5.md) dùng lớp men nhám hơn trên Đài Tàn Nhật. Khi Vỡ vành nhật chạm đất, giữ mép đá tối và ánh đồng ở mặt vát để phân biệt vết nứt với vòng báo. F1 và Low bỏ mảnh đá bay và ẩn bụi ngay cả khi đổi preset trong lúc tạm dừng.

## Vật liệu đích

Thử ramp khuếch tán ba bậc với smoothstep quanh ngưỡng, rim theo hướng nguồn sáng và mask sứ. Chỉ áp viền hình học lên nhân vật chính nếu không tạo viền kép hoặc che đầu kiếm. Tránh outline toàn màn khi chưa đo. Tách vật liệu phát sáng khỏi bloom để preset thấp giữ hình. Tắt lần lượt rim, glow, fog, shadows và chụp lại. Bóng tiếp xúc chân quan trọng hơn các đèn phụ.

## Tham chiếu 3D đính kèm trong art_source

Mở Blender → File → Import → glTF 2.0, chọn Warden.glb, Fallen_Knight_II.glb hoặc Sunfall_Arena.glb. Cả hai nhân vật đặt ở gốc nên dịch một người ra khi so chiều cao. Đây là snapshot mesh tĩnh từ Godot. Chưa có xương, UV sản xuất, animation, gameplay, sky shader hay post-processing trong GLB. Thư mục có .gdignore để tránh đóng gói lại. Chỉnh bản sao riêng để tránh ghi đè. Tái tạo từ mã bằng godot --headless --script tools/export_reference.gd sẽ thay cả ba file tham chiếu và kiểm tra đọc ngược. Trước khi chạy lại, giữ lại thay đổi thủ công ở đường dẫn khác.
