# Lộ trình ECLIPSE · Ascension

**Đích của MVP là vượt cả sáu ảnh về mặt hình ảnh tương ứng, vượt video ở từng mặt so được và ở cảm nhận chung của từng trận.** Cảnh dùng để so phải xuất hiện trong lúc chơi. Người chơi phải thấy đòn sắp tới, cảm được sức nặng khi hai lưỡi kiếm chạm nhau và nhận ra cơ hội đoạt ấn để trả đòn. Nhân vật theo hướng anime fantasy 3D, đặt trong tàn tích thiên văn với vật liệu chân thực và ánh ngược từ nhật thực.

**Đo thành ba kết quả riêng** theo [phiếu T15](MVP_COMPARISON.md). So từng cặp ảnh cùng tình huống, so từng trận với video, rồi kiểm trực tiếp khả năng điều khiển, độ mượt và ý muốn đấu lại. Mục tiêu vòng cuối là ≥80% chọn ECLIPSE trên từng dòng hình ảnh và video so được, ≥85% ở tổng thể từng trận so với video, tối thiểu 20 phiếu hợp lệ mỗi dòng. Đây là đích đề xuất. Chưa có kết quả so sánh.

**Điểm xuất phát ngày 17/12/2026.** Lâm đã mở M. [Ứng viên sau M05](../art_source/MVP_ART.md) `8500c8b933ca` có ba trận, hai vũ khí và 12 kỹ năng. Tự kiểm 513/513 và sáu CSV khớp M05. Tạo hình còn lộ khối ở cự ly gần, động tác đổi hướng và nối đòn cần hoàn thiện. Có góc phản sáng trùng vòng phản. Số primitive lúc mở trận tăng từ 75.480 lên 150.638. Chưa có số đo release hoặc kết quả so sánh từ người chơi.

**[M06.7](../art_source/M06_7.md) đã tự kiểm bài học, HUD, cài đặt, mở khóa và ma trận chiến đấu. [Vòng hình ảnh và dàn cảnh](../art_source/M06_Cinematic.md) đã tự kiểm ba trận hai pha. Tiếp theo đo release M06.8 và theo dõi các điểm yếu còn lại.** [M06.6](../art_source/M06_6.md) đã tự kiểm bản phối và âm từng nhóm. [M06.1](../art_source/M06_1.md) lưu cảnh đối chứng 24 giây và ba lượt thử riêng. [M06.2](../art_source/M06_2.md) đã đưa Warden cao hơn và Kỵ Sĩ lớn hơn theo hướng anime fantasy vào game. [M06.3](../art_source/M06_3.md) đã xử lý chân trụ, kiểm Song Nhận trên không và 67 tình huống với sáu chiêu Kỵ Sĩ. [M06.4](../art_source/M06_4.md) đã tự kiểm 45 ca phản hồi, đường ấn qua tay Warden và 144 mẫu viền. [Đài Tàn Nhật](../art_source/M06_5.md) đã giảm độ chói sàn, tách mây và lá đồng, thêm nứt đá theo Vỡ vành nhật. Tự kiểm trên `1fe4838480e5` giữ viền ở 144 mẫu. [Lò Thiên Thạch](../art_source/M06_5_Furnace.md) đã chỉnh cánh, cổ, Hỏa tức và dung nham trên `a40e5ab4470f`. Tự kiểm đúng 24 điểm ở hai mép lối nguội và ghi trận Rồng Lửa qua hai pha. [Điện Gương](../art_source/M06_5_Mirror.md) đã tách hướng tia, ba trạng thái trụ và Tro lạnh trên `fd3e2cfbe35c`. Đã ghi đủ ba trận tới tick thắng và 88 cặp ảnh của 12 chiêu ở Low. [Chiến thắng và về sảnh](../art_source/M06_5_Victory.md) đã tự kiểm trên `ea5a4c69279a` với ba trận đến sảnh, tải lại hồ sơ và đấu lại. [Vỡ giáp, bụi Q và đá chuyển pha](../art_source/M06_5_Eclipse.md) đã có bản thử `477cccb15a2d`. Còn chờ đánh giá trực tiếp về hướng né, nhận biết hiệu ứng phụ và âm thanh trên thiết bị thật. Dùng [phiếu so sánh](MVP_COMPARISON.md) từ lần dựng đầu đến lần nghiệm thu. M06.1–M06.9 là các bước của M06 trong [backlog](BACKLOG.csv), thực hiện tuần tự. M07 dành cho quyết định của Lâm.

| Thứ tự | Câu hỏi phải trả lời | Bằng chứng |
|---|---|---|
| M06.1–3 | Nhìn gần có thuyết phục và khi chạy, xoay, đánh có tự nhiên không? | Đoạn chơi đối chứng, ảnh tám hướng, số đo chân và kiếm |
| M06.4–5 | Có thấy và cảm được từng cú đánh giữa khung cảnh riêng của ba boss không? | Ba lượt đấu liền mạch, cảnh chồng chiêu ở Low và giảm FX |
| M06.6–7 | Người chơi có nghe rõ, hiểu cách dùng ấn, tự đổi chiến thuật và muốn thử lại không? | Bản thu, hành vi chơi thật, thử cả hai vũ khí và 12 kỹ năng |
| M06.8–9 | Khi hiệu ứng chồng nhau, game còn mượt và hình ảnh còn vượt mốc tham khảo không? | Release L/M, sáu cặp ảnh, ba cặp video, phiếu chơi và các điểm còn thua |

## Sáu cảnh phải làm được ngay trong trận

Số ảnh theo thứ tự Lâm gửi. Dùng góc chơi, HUD và tài sản gốc của ECLIPSE. Cột giữa là việc phải làm, cột cuối là dấu hiệu cần sửa kể cả khi người xem thích ảnh. [T15](MVP_COMPARISON.md) cố định tệp nguồn, cách lấy khung và chấm riêng từng cặp.

| Ảnh và bước | Cảnh đích trong MVP | Phải sửa nếu |
|---|---|---|
| 1 · Đá vỡ và ánh sáng · M06.5 | Khi Rồng dùng Chấn địa, sóng hất bật mảng đá theo bán kính, lộ khe than nóng. Ánh hắt lướt trên vảy và đá, bụi thấp tan sau mặt sóng. Chụp ngay khi sóng xuất hiện | Mảnh đá lơ lửng sau va chạm, vết cháy dễ bị nhầm với vùng gây bỏng, bụi che độ cao cần nhảy hoặc khe nứt còn sau retry |
| 2 · Giao kiếm · M06.2–4, 6 | Phản Trảm nguyệt ở cự ly gần. Hai cạnh kiếm gặp nhau, cổ tay chịu lực, hông ghì lại, tia thép văng theo hướng trượt. Chụp ở contact thành công, giữ cả lượt hụt | Tâm sáng che tay hoặc lưỡi kiếm, âm đến sai nhịp, phản hụt cũng có vòng vàng hay không thấy đường ấn về tay |
| 3 · Phép nguyên tố · M06.4–5 | So riêng vệt chém của Warden, Dấu băng và Hỏa tức. Tạo nét cắt mỏng, băng mọc từ tâm dấu chân và lưỡi lửa cuộn theo hơi thở. Chụp từng hiệu ứng ở tick chạm | Ba chiêu chỉ khác màu, hạt lấp mất vùng báo, hoặc băng còn nổ theo giờ cũ sau Tro lạnh |
| 4 · Quy mô đấu trường · M06.5 | Tại khung đầu có quyền điều khiển ở Đài Tàn Nhật, vòm gãy dẫn mắt từ kiếm qua Kỵ Sĩ tới vành nhật thực. Tách lớp tiền cảnh, võ đài và biển mây bằng ánh sáng, sương và thị sai | Trụ chắn đường chạy, chân boss chìm trong bóng hoặc chỉ góc intro mới thấy chiều sâu |
| 5 · Tuyệt kỹ dưới thiên thể · M06.2, 4, 6 | Tận nhật kéo vành sáng về ấn trong tay. Giữ dáng vung kiếm và năm tà áo tách nền ở tick 17. Một nhát cắt xé vành ở tick 18, âm trầm theo sau điểm chạm | Cần cắt sang máy khác để thấy dáng, cháy trắng khung hình, mất hướng điều khiển hoặc che đòn nối |
| 6 · Boss áp đảo · M06.3–6 | Rồng Lửa pha II ghì cánh, dồn lực và lao qua tro ngược gió. Chụp tick đầu Long kích lao tới. Khi đáp, quán tính kéo đuôi và hất bụi dọc đường lướt | Thân lớn nhưng chân trôi, cánh che hướng lao, tia trang trí giống đòn mới hoặc người chơi không thấy lối thoát |

**Thứ tự sản xuất.** Hoàn thiện một chuỗi vào sân → Trảm nguyệt → phản và trả ấn → tích đủ 100 năng lượng → Q → đòn nối trên Kỵ Sĩ trước. Dùng lại input M06.1 cho các đoạn đã có, bổ sung riêng ca chuyển pha và kết liễu. So ảnh 2, 4, 5 và clip đầu tiên ngay khi M06.4 có thể chơi, sửa điểm yếu trước khi nhân rộng. M06.5 hoàn tất cả sáu cảnh, kiểm lại khi đổi vũ khí và mang cùng chuẩn hình, âm, nhịp sang ba trận. Sau phần âm thanh M06.6 và điều khiển M06.7, thực hiện vòng hoàn thiện bảy hạng mục trên cùng bản tích hợp. M06.8 đo hiệu năng bản release trước lượt chấm cuối M06.9.

## M06 · Nâng chất lượng và kiểm hồi quy toàn MVP

**Đích mỹ thuật của MVP là High-end Cinematic Anime Fantasy 3D.** Giữ dáng cao, thanh thoát của Warden và sự áp đảo của boss. Khi nhìn lại một pha phản, người xem thấy bên nào lấy đà, điểm hai lưỡi gặp nhau và ai mất thế. Khi chơi, người cầm kiếm vẫn thấy đường thoát và điều khiển được nhịp tiếp theo. Dùng bảy mục dưới đây ngay từ khi làm từng cảnh và rà lại cả chuỗi trước khi đo bản release. Các mục đã tự kiểm ở M06.2–5 vẫn cần sửa nếu cảnh ghép bộc lộ điểm yếu.

### M06.1 · Chốt cảnh đối chứng và đo trước khi sửa

- Lưu hash ứng viên, seed, input, preset và cấu hình. Dùng lại `before-view/`, `final-view/` và `hd/` trong [hồ sơ hình ảnh](../art_source/MVP_ART.md). Mốc chính để đo tiến bộ từ đây là `8500c8b933ca`. M05 `243c9c87b528` dùng để truy lỗi hồi quy.
- Ghi một lượt chơi liên tục 20–30 giây với camera mặc định và HUD thật. Chạy ngang rồi đảo hướng, áp sát, phản Trảm nguyệt, chọn J hoặc E, lướt qua tâm, khóa lại. Ghi riêng lượt phản hụt, Xuyên nhật ngược sáng và Q chồng báo đòn. Đánh dấu tick bắt đầu, chạm và hồi.
- Đo frame time trước sửa tại cùng cảnh, tách lần đầu biên dịch shader. Ghi lỗi và đường dẫn bằng chứng cho từng dòng [T15](MVP_COMPARISON.md). Chọn góc xấu nhất làm ca hồi quy. Có thể tiếp tục kiểm hình trên máy hiện có khi thiếu cấu hình L hoặc M.

### M06.2 · Nhân vật và vũ khí ở cự ly gần

- Làm ba phương án dáng cho Warden và Kỵ Sĩ. Chọn tỉ lệ vai, hông, chiều dài chi, dáng cầm kiếm và khoảng trống quanh tay. Lâm duyệt hướng trước retopo theo [quy trình mỹ thuật](../docs/05_ART.md).
- Dựng model gốc trong Blender, retopo vùng khớp, UV, bake normal và AO. Tách độ nhám PBR của thép, đồng, sứ, da và vải. Tạo nếp áo năm tà, ngón ôm chuôi và cạnh kiếm có bề dày. Kiểm cả Kiếm Đơn và Song Nhận. Xuất GLB, rig, socket, LOD và cập nhật [sổ tài sản](ASSET_REGISTER.csv). Ở cận cảnh phải thấy lực nắm truyền qua ngón, cổ tay và vai. Ở 12 m phải đọc được bên tay sắp đánh ngay cả khi giáp và nền cùng tối.
- **Đầu ra** gồm ảnh quay tám hướng ở 2/5/12 m, cả hai pha, ảnh xám 720p và cận cảnh 1080p. Phải phân biệt vũ khí, hướng lưỡi và vai báo đòn khi tắt glow. So ngân sách tam giác, vật liệu và VRAM trước khi nhân rộng.

### M06.3 · Chuyển động có trọng lượng

- Hoàn thiện vòng chạy tám hướng, tăng tốc, phanh, đổi hướng 90°/180°, lướt, nhảy, rơi và đáp. Cho hông và vai dẫn động tác, chân chịu lực bám sàn, tay phụ giữ thăng bằng. Tà áo và chi tiết giáp theo sau chuyển động, dừng đúng lúc khựng.
- Dựng trọn nhịp lấy đà, chạm, vung qua và thu tay cho Trảm nguyệt, phản trúng, phản hụt và phản kích. Mở rộng sang combo hai vũ khí, không chiến, bổ, trúng đòn, vỡ thế, chuyển pha, gục và sáu chiêu Kỵ Sĩ. Kiểm lúc ngắt giữa chừng và đổi tư thế từ GLB sang khớp thủ tục. Giữ ca D → A tick 11 từng lệch cổ chân 48,01 cm. Đo suốt pha trụ và kiểm thêm đế giày. Thử Song Nhận trên không, đổi sườn rồi bổ để so trực tiếp nhịp di chuyển với đoạn trên không trong video.
- **Đầu ra** gồm clip tốc độ thường và 0,25×, đồ thị vị trí chân và đầu kiếm. Trượt chân trụ <5 cm, lệch contact ≤2 tick, không xuyên sàn, xuyên thân tối đa hai frame liên tiếp. Đo cả chạy vòng và đảo hướng. Xuyên nhật lao tối đa 13 m trong tám tick cuối, chạm tick 50 hoặc 62 khi trợ lực. T01–T04, T10.

### M06.4 · Cảm giác đòn, camera, VFX và dàn cảnh

- Tách rõ đánh hụt, đỡ, phản đúng, phá thế và kết liễu bằng tư thế, nhịp dừng, vệt kiếm, âm và phản ứng của đối thủ. Khi đoạt ấn, người xem phải theo được đường đi từ vũ khí boss về tay Warden và nhận ra lựa chọn phản kích J hoặc trả ấn E.
- Thử khóa, bỏ khóa, nhảy gần, dash xuyên, sát mép sân và lúc cánh mở. Dàn cảnh vào trận có thể bỏ qua, chuyển pha, [Tận nhật](../docs/06_PRESENTATION.md) chạm tick 18 và kết liễu ngay trong trận. Giữ quyền điều khiển, bỏ qua intro khi retry.
- **Phản đòn và tuyệt kỹ.** Dựng bộ bốn lượt cùng cự ly gồm hụt, trúng, phản đúng và vỡ thế. Đối chiếu pose, điểm va, tia lửa, hit stop, rung và âm trong cùng tick sự kiện. Trước khi Tận nhật chạm đích, thu hẹp vành sáng và hạ nhạc để người chơi nghe rõ tiếng kiếm. Sau nhịp khựng, để tiếng kim loại ngân theo đường cắt. Thử cảm giác quay chậm bằng cách cho vệt sáng, bụi và mảnh đồng trôi chậm qua nhịp khựng. Giữ tốc độ simulation, thời gian nhận lệnh và đường camera hiện hành. F1 bỏ chuyển động máy Q và rung, vẫn thấy điểm chạm và hướng nguy hiểm.
- **Ca khó bắt buộc.** Chạy lại phản trúng và hụt ở tick 104, Q chồng Xuyên nhật ở tick 819 của [M06.1](../art_source/M06_1.md). So cả 144 mẫu viền của bài A04, đặc biệt F1 góc 3 tick 27. Lưu ảnh trước và sau, số điểm viền mất và kết quả người chơi xác định hướng né. Sửa nếu viền biến mất, chói che tay hoặc người chơi nhầm đòn.
- **Đầu ra** gồm T02–T06, T09–T10 ở mặc định, F1, F4, tắt âm và giảm rung. Không mất mục tiêu quá 0,35 giây trong nhịp báo. Không để tia sáng hoặc HUD che đòn nối. So lại đoạn M06.1 và sửa các mục yếu trước khi làm hàng loạt.

### M06.5 · Ánh sáng, môi trường và bản sắc ba trận

| Trận | Khoảnh khắc cần nhớ | Điều phải thấy trong lúc chơi |
|---|---|---|
| Đài Tàn Nhật | Cánh kim loại bung dưới vành nhật thực, đoạt Trảm nguyệt rồi trả ấn | Hạ chói sàn, phân lớp mây và lá đồng. Đường lao, tay kiếm, nhịp Hồi kiếm vẫn rõ khi ngược nắng |
| Lò Thiên Thạch | Lồng ngực hút khí, cánh ghì lại, lửa tràn và đường nguội mở sau E | Vảy, màng cánh, tro đổi hướng và mép dung nham tách nhau. Nhìn được lối thoát cả khi hai múi cùng nóng |
| Điện Gương | Ánh mắt và bàn tay dẫn tia, gương nứt rồi mất đường phản | Tóc, vải, băng và kính phản sáng khác nhau. Đọc được hai chiều tia, dấu chân, gương đóng và gương vỡ khi xoay quanh trụ |

**Môi trường phản ứng theo luật thật.** Thử từng cảnh trước, trong và sau va chạm, lúc bị ngắt và sau rematch. Đối chiếu [luật đấu trường](../docs/04_BOSSES.md) với log trúng đòn.

- Đá nứt dưới sóng, mảnh bay theo lực rồi rơi lại, vết cháy và dấu băng phai theo trạng thái sàn. Tách vết trang trí khỏi đường nguy hiểm. Giữ mặt đi lại và collision hiện hành. Phá trụ gương là thay đổi chiến thuật thật, phải mất đúng tia phản và vẫn thấy tia đi.
- Kiểm lối nguội rộng 2,10 m cho tâm nhân vật sau khi trả ấn Hỏa tức. Với [Tro lạnh](../docs/adr/005_LOADOUT.md), so hai lượt Dấu băng có và không trả ấn lửa. Hơi nước bốc ở rìa, mốc nổ lùi đúng 24 tick hoạt động. Giữ thời gian phản và tia gương.
- Thử thêm tia điện ngắn dọc kim loại lúc phá giáp, bóng nhật thực hút bụi vào Q và đá lơ lửng rồi rơi lúc đổi pha. Chỉ giữ hiệu ứng mà người chơi phân biệt được với cảnh báo thật ở Low và F1. Sét, bóng tối và trọng lực là hiệu ứng hình ảnh trong MVP. Hệ tương tác nguyên tố tổng quát vẫn thuộc Alpha.

Áp dụng cùng chuẩn model, rig, vật liệu và chuyển động cho Rồng Lửa và Nữ Hoàng Băng. Kể chuyện bằng tư thế, âm thanh và biến đổi bầu trời sau chiến thắng. Khi về sảnh, người chơi thấy ngay thứ vừa mở và lý do bước vào trận tiếp theo. Kiểm đủ 12 chiêu, hai pha, hai vũ khí và hai độ khó. Ghi một lượt liền mạch cho từng trận cùng ảnh góc khó ở Low. Kiểm T02, T06, T09–T11, T14 và đối chiếu [luật từng boss](../docs/04_BOSSES.md).

### M06.6 · Âm thanh và nhịp cảm xúc

Hoàn tất S04. Phân biệt tiếng lướt gió, thép va giáp, phản đúng, vỡ gương và mở đường nguội. Mỗi boss có nhạc và khoảng lặng riêng lúc chuyển pha. Hạ nhạc khi báo nguy, giữ rõ tín hiệu khi nhiều âm trùng. Kiểm cue theo tick, không vỡ tiếng, không đứt vòng lặp khi pause hoặc rematch. Đo trên loa laptop, tai nghe, mono, F3 và sau khi mở lại các mức âm lượng. Nộp bản thu từng nhóm âm và bản phối trong trận cho T07–T10.

### M06.7 · Điều khiển, giao diện, chiều sâu và lý do chơi lại

[Bản tự kiểm `3bcc1f8d3ed9`](../art_source/M06_7.md) đã có bài học tùy chọn và đường tập lại từ kết quả thua. T14 có 12 trận nền và 24 cặp kỹ năng. 180 trận mô phỏng bổ sung cho thấy giữ ấn thường tốn thêm thời gian và đôi khi còn nhiều máu hơn. Còn chờ tay cầm vật lý, đổi ngôn ngữ Windows và người chơi mới T13.

- Hoàn tất S05. Thử từ hồ sơ mới đến chọn trận, học ấn tùy bỏ qua, luyện riêng một chiêu, mở thưởng, lưu hai bộ, thua và đấu lại. HUD chỉ rõ ấn kế tiếp, ấn sắp mất, nút đã đổi và nguyên nhân mất máu. Đọc được tiếng Việt ở 720p và 16:10. Kiểm tay cầm thật, ngắt thiết bị, mất focus và khôi phục save.
- So quyết định khi dùng Kiếm Đơn và Song Nhận. Mỗi kỹ năng cần một tình huống hữu ích và một giới hạn. Thử lặp đòn nặng, lướt liên tục và khóa vỡ thế. Quan sát người chơi có chủ động giữ ấn, đổi cách phản công và thử lại sau khi thua. Nếu một cách thắng lấn át, ghi replay, tách lỗi hướng dẫn khỏi lỗi cân bằng.
- **Đầu ra** gồm T01–T09, T13–T14, chuỗi mở khóa từ đầu đến cuối, 12 tổ hợp nền và 24 cặp kỹ năng/vũ khí. Kết hợp hướng dẫn, biểu tượng, âm thanh và màu để vẫn chơi được khi tắt một kênh.

### Vòng hoàn thiện hình ảnh và dàn cảnh trước M06.8

Thực hiện sau M06.7 trên bản tích hợp có âm thanh và HUD thật. Dùng một lượt đủ cả hai pha cho mỗi boss. Đánh dấu các cảnh trong bảng, ghi cụ thể điểm yếu, sửa tại bước phụ trách rồi quay lại với cùng input, seed, góc chơi và preset. Giữ cả khung trước, đúng lúc và ngay sau điểm chạm. Những mục dưới đây là mục tiêu sản xuất, hiện chưa có kết quả nghiệm thu.

| Hạng mục | Chi tiết cần làm | Cảnh kiểm và điều kiện giữ thay đổi |
|---|---|---|
| Nhân vật · M06.2 | Chia tóc thành lớp lớn và lọn viền. Chỉnh mắt, mí, chân mày và nhịp thở khi lộ mặt. Tách ngón siết chuôi, nếp gấp ở khuỷu và năm tà áo. | So ảnh 2 và 5. Ở 2 m thấy hướng mắt và lực nắm. Từ sau lưng ở 5 và 12 m vẫn tách tóc, vai, tay kiếm và tà áo dưới ngược sáng, kể cả khi tắt glow. |
| Chuyển động · M06.3 | Dồn trọng tâm qua hông, gối và bàn chân. Tóc, vải và dây giáp theo quán tính rồi ổn định. Hướng trúng quyết định vai lùi và chân ghì. | So đảo hướng, chém trên không, phản hụt và trúng, tiếp đất và bị ngắt ở tốc độ thật và 0,25×. Giữ ngưỡng trượt chân, contact và xuyên hình của M06.3. |
| Vật liệu · M06.2 và M06.5 | Dùng độ nhám, normal, mép mòn và xước theo hướng lưỡi để tách thép, đồng, da và sợi vải. Kiểm ánh hắt trên vảy, đá ướt, băng và kính. | Xoay dưới cùng nguồn sáng ở cả ba sân. Kiểm ở 720p đang di chuyển và cận 1080p. Mép giáp bắt sáng vừa đủ, không nhấp nháy hoặc lẫn với đường báo. |
| Mật độ VFX · M06.4–5 | Tách điểm va, vệt có hướng, bụi và mảnh rơi. Thử dư ảnh ngắn, ánh hắt theo lực và biến dạng không khí cục bộ ở rìa Hỏa tức. | So ảnh 1, 2, 3a–c. Tắt từng lớp, kiểm Q chồng Xuyên nhật, lối nguội và tia phản. Loại lớp làm mất tay, chân, điểm chạm hoặc hướng né. Giữ hình chính ở Low và F1. |
| Điện ảnh khi giao chiến · M06.4 và M06.6 | Tận dụng cự ly gần của camera chơi để thấy hai cạnh kiếm chạm nhau. Căn tư thế, hit stop, khoảng lặng, tiếng thép và bụi trôi trong nhịp phản. Q có ba nhịp hút, cắt và ngân. | So liên tục phản đúng, phản hụt, phá thế, Q và đòn nối với video. Không cắt cảnh cưỡng bức, đổi thời điểm nhận input hay kéo dài va chạm. F1 giữ hướng đánh khi bỏ rung và chuyển động máy Q. |
| Môi trường · M06.5 | Tách tiền cảnh, võ đài, chân trời bằng mây trôi, sương và ánh sáng. Thử gió cuốn lá đồng, tro đổi chiều theo cánh và bụi băng lắng trên nền. | So ảnh 1 và 4 tại lúc vào sân, Chấn địa và sau khi hết chiêu. Nhìn rõ mép sàn và đường an toàn. Vết trang trí tan đúng nhịp, không đổi collision. |
| Cá tính boss · M06.2–6 | Kỵ Sĩ ghì kiếm và khép cánh khi vỡ thế. Rồng hút ngực, ghì cánh và quăng đuôi khi đáp. Nữ Hoàng nhìn theo trụ, cổ tay dẫn hướng trước khi tia đổi chiều. | So ảnh 6 và ba trận từ báo đòn đến chuyển pha, kết liễu. Khi tắt âm và bỏ hiệu ứng phụ, người chơi vẫn phân biệt tư thế, hướng tấn công và thời điểm phản. |

Ghi từng mục vào bảng tự kiểm của bản ứng viên, kèm cảnh, tick, hai khung đối chứng, chi phí và quyết định giữ hoặc sửa. Đo cả cảnh nặng nhất ở M06.8. Nếu vượt ngân sách, cắt lớp trang trí ít đóng góp nhất rồi kiểm lại. Chuyển các điểm còn yếu sang [T15](MVP_COMPARISON.md) để người chơi đối chiếu với sáu ảnh và video. Giữ riêng các phần thiếu dữ liệu. Không suy điểm tổng thể từ số test.

### M06.8 · Hiệu năng và độ ổn định trên Windows

Đo ngắn sau mỗi lần tăng chi tiết. Tại S06/Q02, [export release](../docs/09_WINDOWS.md) và đo lại theo [ngân sách hiệu năng](../docs/07_PERFORMANCE.md) với âm bật, ba lượt nóng mỗi máy và 30 rematch. Máy M ở 1080p có mục tiêu trung vị ≤16,67 ms, p95 ≤18,5 ms, p99 ≤25 ms. Máy L ở 720p Low cần p95 ≤22,2 ms. Vào trận ≤5 giây và retry ≤2 giây trên SSD máy M. Đo RAM, VRAM, tải lạnh, spike lần đầu, dung lượng và kiểm offline trên Windows sạch. Nếu quá ngân sách, đo riêng LOD, bóng, ánh sáng và hạt trong suốt. Giữ tín hiệu chiến đấu ở mọi preset. Lưu CSV gốc, hash EXE/PCK và T11–T12. Tái hiện riêng đỉnh 212,257 ms của lượt Low M06.1, ghi focus và cache. Thử cảnh nặng nhất ở mỗi sân. Nếu một chiêu lặp lại frame >50 ms trên M, tách từng lớp FX để sửa trước khi chấm. Hạ số mảnh, bóng và bụi ngoài vùng đánh trước. So lại trên Low và F1 sau mỗi lần cắt.

### M06.9 · Đối chiếu cuối cùng trên cùng ứng viên

1. Chốt mã nguồn và hash bản chạy. Rà lại T01–T14, cả các phần còn thiếu từ P và S, lỗi P01, giấy phép và P0/P1. Tách log tự kiểm, thiết bị thật và phản hồi người chơi. Giữ clip gameplay 3–5 phút có input liên tục, gồm cả lỗi và lần đấu lại.
2. Chạy [T15](MVP_COMPARISON.md) theo hai vòng, từ thử sớm tới so độc lập trên bản cuối. Báo riêng sáu ảnh, ba trận so video và trải nghiệm chơi. Ghi dòng yếu nhất, cảnh gây lỗi, bước sửa và kết quả đo lại. Nếu đổi ứng viên, kiểm lại các phần bị ảnh hưởng và lấy kết quả cuối trên cùng bản.
3. M07 tổng hợp [tiêu chí M](ACCEPTANCE.md), [checklist](RELEASE_CHECKLIST.md), bảng so sánh và các mục chưa đủ bằng chứng. Lâm quyết định nghiệm thu và cho phép thử kín. Phạm vi vẫn là Windows x64, offline, ba boss, hai vũ khí và 12 kỹ năng.

## Các cổng của dự án

| Cổng | Đầu ra | Phạm vi mở sau duyệt |
|---|---|---|
| R · Khả thi | Brief 3D, spike chạy bằng Godot và rủi ro | Kiểm tra prototype cục bộ |
| P · Combat prototype | Movement, lock, combo, boss, ấn dùng được và có đánh giá trực tiếp | Hoàn thiện duy nhất trận 01 |
| S · Vertical slice | Một trận đã duyệt trên Windows, clip thật và báo cáo chơi mù | Cho phép bắt đầu sản xuất boss 02 |
| M · MVP | Ba trận hoàn chỉnh, hai vũ khí, 12 kỹ năng, tiến trình, Windows release và kết quả T01–T15 | Lâm quyết định thử kín và hướng sau M |
| A · Alpha | Đến 6 boss, skill tree và phản ứng nguyên tố sau đánh giá M | Thử thách và tối ưu |
| B · Beta | Tối đa 10 boss sau khi đánh giá năng lực sản xuất, regression, khảo sát Web | Chuẩn bị release |
| V1 · Phát hành | Build, license, trailer từ gameplay, hỗ trợ và kênh phát hành được duyệt | Cập nhật, photo, replay và thử nghiệm nội dung |

GPT-6.3 Astra thực hiện toàn bộ các giai đoạn. Mỗi việc trong BACKLOG.csv có một mức suy luận gợi ý. High và XHigh dùng chung nguồn, tiến độ và tiêu chí chất lượng. GPT-6.3 Astra tự tổng hợp bằng chứng cho P05, S07, M07. Lâm giữ quyền phê duyệt các mốc sản phẩm.

Lâm [duyệt P](reports/P05-0.1.1.md) ngày 16/12/2026 trên `532d8fe197ac` và [duyệt S](ACCEPTANCE.md) ngày 17/12/2026 sau [A04](../art_source/A04.md) trên `f1249b015242`. Phần còn thiếu S04–S07 và Q02 được đối chiếu trong M06. Thay đổi lớn về engine, simulation, camera cốt lõi hay schema cần ADR ghi tác động và cách hoàn tác theo quy ước dự án.

## Quy tắc dừng và thử lại

- Nếu người chơi không hiểu Dư Ảnh, thử đổi icon, chuyển SFX về tay và một bài tập bắt buộc trả ấn trong luyện tập. Chỉ thay luật sau khi đo lại cách trình bày.
- Nếu cận chiến khiến buồn nôn, tạm bỏ orbit Q và rung, thử pitch ổn định, vùng chết khi qua tâm. Không làm thêm môi trường khi camera chưa ổn.
- Nếu boss có thể bị khóa thế liên tục, thử thời gian kháng phá thế ngắn có dấu rõ sau break. Không tăng HP để kéo phút.
- Khi thiếu dữ liệu thiết bị hoặc người chơi, ghi HOLD cho phép kiểm đó và tiếp tục phần có thể làm. Giữ cả kết quả trượt và lần đo lại. Chỉ mở rộng phạm vi sau quyết định của Lâm trên bản cụ thể.
