# Cổng nghiệm thu

Trạng thái hợp lệ gồm NOT RUN, FAIL, PASS, HOLD. Thiếu bằng chứng là HOLD. Cần SHA, cấu hình, ngày, phương thức kiểm, dữ liệu và liên kết bằng chứng. Một lượt headless không thay cho thử trực tiếp. Các ngưỡng sản phẩm dưới đây là đề xuất ban đầu để Lâm duyệt khi có số đo thực.

## P · Lâm đã duyệt ngày 16/12/2026

[P05](reports/P05-0.1.1.md) mở giai đoạn S trên bản `0.1.1` có mã game `532d8fe197ac`. Lượt phím và chuột kết thúc ở màn tạm dừng tại tick 1.368. Các mục chưa đánh dấu dưới đây vẫn thiếu bằng chứng thực tế.

- [x] [Tự kiểm Q01](reports/Q01-0.1.1.md) ngày 15/12/2026 đạt 140/140 trên `e3eebcc9f821`. Gồm thắng và thua bằng kịch bản, hai pha, các chiêu, file backup, gợi ý Dư Ảnh, sát thương thực, giữ mạng và đổi tay cầm giả lập. So 60.000 tick với [A01](reports/A01-0.1.1.md) `317138e69eec` cho cùng chuỗi trạng thái đã ghi.
- [x] [Editor Windows](reports/P01-0.1.1.md) mở bản sao sạch và main scene chạy có hình trên một máy Windows 11 x64 với RTX 4050 Laptop.
- [x] [Tự kiểm camera P02](reports/P02-0.1.1.md) trên `6eb351713f83` đạt 960 ca camera mở rộng. Khi nhảy chém ở 1,60 m, tỷ lệ nhìn thấy thân và vai tăng ở cả 432 tư thế, mũ cũng tăng ở cả 432 tư thế. Còn chờ đánh giá góc vai trong T06 trực tiếp.
- [x] [Tự kiểm vùng báo và hướng dẫn P03a](reports/P03a-0.1.1.md) trên `40d962bf3670` đạt 6.144 ca contact, 9.780 điểm biên và 33 ca chuyển trạng thái. Chờ P03 đối chiếu vệt chiêu với contact khi chơi.
- [x] [Tự kiểm đồ họa A01b](reports/A01b-0.1.1.md) trên `37d23c49c7a4` có sáu dáng báo đòn. Đã so 144 cặp ảnh, đo che khuất ở 432 tư thế và đo GPU cùng cảnh. Còn chờ đánh giá của Lâm.
- [x] [Tự kiểm VFX A01c](reports/A01c-0.1.1.md) trên `4ab69d5b1e61` đạt 189/189, 6.144 ca contact, 9.780 điểm biên, 150 ảnh 720p, 33 ảnh 1080p và 33 ca chuyển trạng thái. Đã phân biệt chém, phản, ba loại Dư Ảnh và Tận nhật ở ba preset. Còn chờ đánh giá của Lâm.
- [x] [Tự kiểm HUD A01d](reports/A01d-0.1.1.md) trên `1ad8709a2239` đạt 193/193. HUD che mũ ở 0/480 tư thế Q đã đo. Thanh báo khớp 333/333 mẫu ở ba preset. Cần đánh giá vị trí mới khi chơi.
- [x] [Tự kiểm dáng và vệt kiếm P03b](reports/P03b-0.1.1.md) trên `532d8fe197ac` đạt 203/203. Cả 1.008 đòn theo đường thẳng đạt ngưỡng lệch 0,35 m, 400/400 vệt bám kiếm lúc chạm. Đã kiểm thêm 672 ca sát mép và 240 ca gián đoạn hoặc đánh cùng lúc. P03 còn chờ chơi trực tiếp.
- [x] [Tự kiểm log phòng thủ P01a](reports/P01-0.1.1.md) trên `532d8fe197ac` phân biệt lúc bấm, lúc thực hiện và kết quả trong 40 tình huống phím và tay cầm giả lập. Đạt 10 ca hồi quy trả ấn.
- [x] [Tự kiểm đánh dấu P01b](reports/P01-0.1.1.md) trên `532d8fe197ac` ghi đủ 18 mốc F6 và L3 giả lập trong sáu trận. Phiếu giữ ghi chú có sẵn và để người chơi đánh giá T01–T06.
- [ ] Người điều khiển hoàn thành T01–T06 bằng bàn phím/chuột và thử tay cầm. Không softlock hoặc camera mất mục tiêu kéo dài sau dash. [P01](reports/P01-0.1.1.md) có hai log luyện tập phím và chuột trên `6eb351713f83`. Còn thiếu đánh giá theo từng ca và tay cầm thật trên ứng viên mới.
- [ ] Ba người chơi thử có thể dùng cả né và phản. Ít nhất hai người tự thực hiện được một lần đoạt rồi trả ấn. Ghi rõ thời lượng, phím và bối rối. Tiếp tục thu phản hồi sau quyết định duyệt sớm.

## S · PASS theo quyết định của Lâm ngày 17/12/2026

Lâm duyệt mở M sau [A04](../art_source/A04.md). Mốc nguồn đang có khi nhận quyết định là `f1249b015242` trên Git `541ab42`. Codex (GPT-6) đã đối chiếu lại bản sao và bằng chứng của A04. Đây là quyết định duyệt sớm. Các ô bên dưới chỉ đánh dấu khi có bằng chứng tương ứng. Vẫn cần hoàn thiện S04–S06, tự kiểm Q02 và tổng hợp dữ liệu người chơi cho S07.

[S01](reports/S01-0.1.1.md) đã tự kiểm T07 bằng sự kiện giả lập trên `89ab85e39eb2`. Đạt 30 lần đấu lại, ngắt và thay tay cầm, lưu nút và vùng chết qua lần mở game mới. Còn thiếu tay cầm vật lý và phép kiểm trên hai cấu hình L, M.

- [ ] Trận 01 có animation hoàn chỉnh, biến hình nhận biết được kể cả tắt âm, cue cho 6 chiêu, E ba loại, Q và kết liễu. Không còn model/âm tạm trong bản ứng viên. T10 đạt. Ghi một clip 3–5 phút từ bản thật có input liên tục, không cắt ghép để che lỗi.
- [ ] T06–T09 qua trên M và L. Không có clip mất lock >0,35 giây trong lúc báo đòn. 20 lần dash xuyên và 20 lần nhảy sát mép mỗi hướng thử. Chuyển động không gây khó chịu nghiêm trọng. Phím remap và volume độc lập có lưu.
- [ ] T11–T12 đạt theo docs/07. Có SHA-256 binary thực, 3 lần lặp trên từng máy, 30 rematch, log crash và cold start. Không còn P0/P1 mở.
- [ ] T13 có ≥8 người độc lập, ≥6/8 tự trả ấn trong 3 phút, ≥6/8 xác định đúng nguyên nhân sát thương và đánh giá công bằng ≥4/5. Ít nhất 60% trong tối thiểu 5 người thua chọn retry tự nguyện. Thiếu mẫu thì tuyển bổ sung. Xem riêng người ít chơi.
- [ ] Thu thời gian thắng đầu, trung vị mục tiêu 90–210 giây giao chiến. Điều tra chiến thuật áp đảo và clip chết khó hiểu. Nếu lệch, cần thử lại hoặc quyết định có bằng chứng từ Lâm. GPT-6.3 Astra có báo cáo tự kiểm Q02 cho đúng bản ứng viên, đã thử lại sau lần sửa cuối. Lâm chấp thuận S trên cùng phiên bản.

## M · Đã mở ngày 17/12/2026, chưa nghiệm thu

- [ ] T14 qua 12 tổ hợp nền, 24 cặp kỹ năng/vũ khí, 3 boss có arena, hình thể, 2+ pha và cơ chế riêng, không có boss chỉ đổi chỉ số.
- [ ] Mỗi kỹ năng thay đổi quyết định, có mô tả, trường hợp hữu dụng và giới hạn. Nâng cấp, lưu 2 bộ trang bị, mở màn, rematch, luyện từng đòn, backup và migration v1 không mất kỷ lục.
- [ ] Hoàn thành [M06.1–M06.5](ROADMAP.md) ở cả ba trận. Giữ chuẩn S khi chuyển pha, chồng hiệu ứng, chạy sát biên, tắt âm, giảm FX và dùng Low. Có ảnh tám hướng, số đo trượt chân, lệch contact và clip liền mạch cho từng boss.
- [ ] Sáu cảnh của [M06](ROADMAP.md) xuất hiện trong gameplay thật. Kiểm phản trúng/hụt, Tận nhật dưới ngược sáng, Chấn địa, Long kích, lối nguội, Dấu băng có Tro lạnh và trụ vỡ. Không lẫn trang trí với vùng gây sát thương. Kiểm hướng né sau Q, đường thoát và tia còn nguy hiểm ở giảm FX và tắt âm theo [T15](MVP_COMPARISON.md).
- [ ] M06.6–M06.8 có bằng chứng âm thanh, hướng dẫn, menu, remap, trợ năng, tay cầm thật và hiệu năng release L/M. Kiểm T01–T14, sổ tài sản, dung lượng và chạy offline. Không còn P0/P1 mở.
- [ ] M06.9 có [phiếu T15](MVP_COMPARISON.md) trên cùng bản release. Vòng thử sớm 6/8 chỉ dùng để tìm điểm yếu. Đích đề xuất vòng cuối là ≥80% trên từng dòng ảnh (1, 2, 3a–c, 4, 5, 6) và từng mặt video so được, ≥85% cho tổng thể **từng boss** so với video. Mỗi dòng cần ≥20 phiếu hợp lệ, ít nhất một nửa từ người ít chơi hành động. Hòa tính vào mẫu. Không bù điểm giữa các dòng.
- [ ] Ghi riêng kết quả ảnh, video và trải nghiệm chơi. Chưa xác minh tốc độ nguồn thì giữ nhịp trận và tổng thể video ở HOLD. M07 ghi rõ các giới hạn khi báo cáo. Quyết định duyệt M của Lâm và kết luận vượt mốc tham khảo là hai kết quả riêng.
- [ ] GPT-6.3 Astra tổng hợp tự kiểm M06, kết quả người chơi và giới hạn của các phép thử. M07 ghi đúng SHA, quyết định nghiệm thu và quyền thử kín của Lâm. Giữ riêng quyền phát hành công khai.
