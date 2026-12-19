# T15 · Đối chiếu MVP với sáu ảnh và video

**NOT RUN.** Ngày 17/12/2026, Codex (GPT-6) cập nhật các tiêu chí đề xuất của [M06](ROADMAP.md). Ghi ba kết quả độc lập cho ảnh tĩnh, video và chơi trực tiếp. [M06.1](../art_source/M06_1.md) là mốc tự kiểm. Chưa có phiếu người chơi cho ứng viên `8500c8b933ca`. Lâm quyết định nghiệm thu.

## Mốc so sánh

Trước khi chốt bản release, dùng [vòng hoàn thiện hình ảnh và dàn cảnh của M06](ROADMAP.md) để tìm điểm yếu ở nhân vật, chuyển động, vật liệu, hiệu ứng, giao chiến, môi trường và từng boss. Với mỗi mục, ghi cảnh, tick, cặp ảnh trước và sau, chi phí và quyết định sửa. Tách phần tự kiểm này khỏi phiếu chấm độc lập. Khi thử với người chơi, giữ nguyên câu hỏi, thứ tự đảo A/B và ngưỡng cho từng dòng bên dưới.

- Video Lâm cung cấp là `(1) Facebook.mp4`, SHA-256 `12a630204117087e7da93dfbb2fa0d8c7e3241a0180fbb2bca9808fea6376fd8`. Đoạn hình có nhân vật tóc sáng, áo tối trên nền cây đỏ, đối thủ trên không, vệt chém đỏ và vòng phản vàng. So độ rõ dáng, nhịp chuyển động và điểm nhìn lúc giao đòn. Giữ thiết kế, model, âm thanh và chiêu thức nguyên bản của ECLIPSE.
- Bản cục bộ có 3.606.459 byte. Bảng `trun` khai báo 150 mẫu, tổng kích thước khớp phần dữ liệu trong `mdat`. Không thấy phần khởi tạo `moov` hoặc thang thời gian `mdhd`. Số mẫu chưa cho biết FPS, số frame hiển thị hay thời lượng gốc. Giữ nguyên file. Ghi frame đầu/cuối giải mã được, nguồn xác định thời gian và mọi đoạn lỗi. Khi chưa xác minh tốc độ, chỉ so hình và trình tự khung. Để nhịp trận và tổng thể video ở HOLD. Ghi hash riêng nếu có bản đầy đủ, đối chiếu đúng cảnh rồi mới chấm lại. Không suy FPS máy chơi, input lag hoặc âm gốc từ file nén.
- Ngày 18/12/2026, Codex (GPT-6) đã giải mã cục bộ đủ 150 khung AV1, từ 1 đến 150 ở 1280×720. Số thứ tự do bộ đọc cấp chỉ dùng để đối chiếu cảnh. Chưa có thang thời gian để so nhịp hoặc tổng thể. [Ghi chú M06.9](../art_source/M06_9.md) lưu các mốc đã xem, giới hạn của clip tự động và những điểm cần sửa trước khi lấy phiếu.
- [Bản sau M05](../art_source/MVP_ART.md) dùng để đo tiến bộ nội bộ. Giữ hai kết quả riêng cho so bản cũ với bản mới và so bản mới với video. Ảnh tám góc, combat log, clip tự động và số test giúp tìm lỗi. Phiếu người xem và người chơi ghi riêng.

## Phiếu ảnh tĩnh

Đối chiếu theo [sáu cảnh trong lộ trình](ROADMAP.md). Sáu tệp JPG do Lâm cung cấp chỉ dùng để so hình cục bộ. Kiểm SHA-256 trước buổi chấm. Không đưa ảnh vào game hoặc Git. Bảng mô tả bốn nhóm hiệu ứng đi kèm là yêu cầu kiểm tra, không tính là ảnh thứ bảy.

| Ảnh | Nguồn và SHA-256 | Câu hỏi cho từng cặp | Bước sửa |
|---|---|---|---|
| 1 | 1529×860 · `effc37b27ba8c26ec2ca4f0f3720995384b983d00f63d137667a6c3318a46a58` | Mặt đá, mép vỡ và ánh hắt bên nào khiến bạn tin hơn vào lực tác động lên sàn? | M06.5 |
| 2 | 1920×1080 · `bafa4a4add7b66f082257a258aae63536900156b28401e9191783d2771e04493` | Bên nào cho bạn thấy rõ hơn nơi hai vũ khí chạm nhau và tư thế chịu lực của hai người? | M06.2–4 |
| 3 | 720×480 · `71fc9a2e147abce41ec204e34e07affe2b97ca8c05152c26ab86af0c747d3fdf` | Ở từng cặp, bên nào cho thấy hình dạng và hướng phát lực của hiệu ứng rõ và cuốn hút hơn? | M06.4–5 |
| 4 | 1920×1080 · `85beb04b8e0ea90e63756ac67031e706fd70ea4abb8fc516b9332e6ccf300cf4` | Bên nào tạo cảm giác không gian rộng và sâu hơn mà vẫn thấy đối thủ? | M06.5 |
| 5 | 1600×900 · `50b0975af26c235b498ebc84acfd4b5b4eb255ccc4d41ca2ecce2066320d86ec` | Bên nào làm dáng nhân vật và vũ khí nổi bật, đáng nhớ hơn dưới ánh ngược? | M06.2, 4 |
| 6 | 1200×675 · `53b07bd3186934901be4af77a54bef8fd5289ad05f3fc9e60cb9208465074a8a` | Bên nào tạo cảm giác đối thủ áp đảo hơn mà bạn vẫn thấy hướng tấn công? | M06.3–5 |

- Chốt trước boss, pha, vũ khí, góc chơi, seed và mốc sự kiện. Lấy khung đầu tiên hiển thị mốc đó từ lượt hợp lệ đầu tiên. Lưu tick mục tiêu, frame thật và hai khung kề để phát hiện sai contact. Giữ cả cảnh xấu, HUD và clip liên tục. Không dùng ảnh dựng ngoại tuyến, camera debug hoặc chỉnh màu riêng.
- Ảnh 3 gồm hai hàng, bốn cột. Chấm ba dòng riêng theo ô, đếm từ góc trên trái. **3a** hàng 1 cột 1 so vệt chém, **3b** hàng 1 cột 3 so băng, **3c** hàng 2 cột 2 so lửa. Tách đúng ô, giữ bản gốc và ghi vùng lấy. So hình của hiệu ứng, không so nền thử nghiệm với cả đấu trường. Ba dòng đều phải đạt.
- Hiển thị hai khung ở cùng kích thước vùng xem, giữ tỉ lệ, không kéo dãn, không tăng nét. Với ảnh ghép, cho xem thêm cùng một vùng quanh tâm hiệu ứng ở hai bên, ghi tỉ lệ và độ phân giải. Nếu khác biệt về góc hoặc độ phân giải làm mất thông tin cần so, chọn thiếu dữ liệu. Không suy diễn chuyển động, âm thanh hoặc cảm giác điều khiển từ ảnh.
- Dùng cùng quy tắc đảo A/B và lưu phiếu dưới đây. Với mỗi câu hỏi, chọn A, B, ngang nhau hoặc không đủ dữ liệu. Ghi lý do và vị trí chi tiết vừa nhìn. Ghi tám dòng **1, 2, 3a, 3b, 3c, 4, 5, 6** vào bảng tổng hợp. Mỗi dòng ảnh phải đạt riêng.

## Cách lấy mẫu video và tổ chức buổi so

1. **Chọn cảnh trước khi xem kết quả.** Mỗi boss lấy lần đầu đủ ba nhịp trên cùng bản chơi thật, gồm tiếp cận hoặc đổi hướng, báo đòn và va chạm, rồi phản ứng hoặc hồi thế. Với Kỵ Sĩ dùng Trảm nguyệt, với Rồng Lửa dùng Hỏa tức, với Nữ Hoàng Băng dùng Tia gương. Ghi cả ca hụt, trúng đòn và góc khó ở lượt riêng. Lưu clip đầy đủ để kiểm lại đoạn chọn. Đánh dấu riêng cảnh trên không, phản vàng và vệt chém trong nguồn nếu giải mã được. So với chuỗi trên không của Song Nhận, phản Trảm nguyệt và đòn chém tương ứng. Ghi rõ nếu trong nguồn thiếu tình huống tương đương. Không tính các cặp bổ sung thành nhiều phiếu tổng thể của cùng người.
2. **So công bằng.** Dùng góc chơi mặc định, HUD như khi chơi, cùng kích thước hiển thị và độ dài tương đương. Giữ tốc độ thật khi đã biết, không nội suy, thêm hậu kỳ hoặc dùng cảnh quay riêng của camera debug. Tắt tiếng cả hai khi chấm hình. Chỉ chấm âm riêng khi nghe được nguồn gốc của cả hai và đã cân mức âm lượng. Ghi khác biệt nén, góc máy, độ phân giải và yếu tố có thể làm lệch đánh giá.
3. **Hỏi từng người độc lập.** Dùng nhãn A/B, đảo thứ tự hai nguồn cho nửa nhóm và luân phiên thứ tự boss. Không hé lộ mục tiêu ưu tiên ECLIPSE. Ghi nếu người xem đã nhận ra game. Nếu cùng nhóm làm [T13](../docs/08_TEST_PLAN.md), hoàn tất lượt tự khám phá và ghi phản hồi chơi trước khi chiếu clip để tránh dạy cách phản. Cho xem video và ghi lựa chọn tổng thể trước khi chiếu ảnh, tránh gợi ý người xem chú ý riêng tới hiệu ứng.
4. **Lưu phiếu gốc.** Mỗi người có một phiếu cho mỗi cặp. Ghi mã ẩn danh, kinh nghiệm, ngày, mã nguồn và SHA-256 bản chạy, boss, pha, thiết bị, preset, độ phân giải, đoạn A/B, thứ tự xem, lựa chọn và lý do kèm mốc hình. Giữ khóa giải mã A/B riêng. Xin phép trước khi ghi hình người chơi. Giữ clip ngoài Git và trong phạm vi được Lâm cho phép.

## Phiếu xem từng cặp video

Sao chép bảng cho mỗi lượt. Người xem chọn **A**, **B**, **ngang nhau** hoặc **không đủ dữ liệu**. Hỏi cảm nhận chung trước rồi mới hỏi chi tiết. Cột cuối để người tổng hợp dùng sau khi chấm.

| Mặt cần so | Câu hỏi trung tính | Chọn | Chi tiết và mốc hình | Bước sửa |
|---|---|---|---|---|
| Tổng thể | Nếu chỉ xem tiếp một đoạn, bạn chọn đoạn nào và vì sao? | | | M06.9 |
| Tạo hình | Ở khoảng cách chơi, nhân vật và đối thủ bên nào có dáng dễ nhận ra và đáng nhớ hơn? | | | M06.2 |
| Chất liệu | Bên nào cho thấy rõ chất liệu, lớp áo, vũ khí và chi tiết khi xoay người hơn? | | | M06.2 |
| Chuyển động | Ở bên nào việc chuyển trọng tâm, tăng tốc, dừng và thu đòn tự nhiên hơn? | | | M06.3 |
| Sức nặng của đòn | Bên nào cho thấy rõ đòn chạm ở đâu và đối thủ chịu lực thế nào? | | | M06.3–4 |
| Đọc đòn | Bên nào giúp bạn đoán hướng nguy hiểm sớm và dễ phân biệt đánh trúng, hụt, phản hơn? | | | M06.4 |
| VFX | Bên nào có hiệu ứng ấn tượng hơn mà vẫn nhìn rõ hai nhân vật và đòn tiếp theo? | | | M06.4 |
| Camera và dàn cảnh | Bên nào giữ được phương hướng, khoảng cách và điểm nhìn qua lúc áp sát? | | | M06.4 |
| Môi trường và ánh sáng | Bên nào có chiều sâu, ánh sáng và không khí riêng mà nhân vật vẫn nổi bật? | | | M06.5 |
| Nhịp trận | Bên nào có nhịp chờ, bùng nổ và hồi thế hấp dẫn hơn ở tốc độ gốc? | | | M06.3–6 |
| Âm thanh nếu so được | Bên nào giúp nghe rõ báo đòn, điểm chạm và nhạc mà các lớp không lấn nhau? | | | M06.6 |
| HUD nếu so được | Bên nào cho biết tình thế và hành động tiếp theo rõ hơn, ít che mục tiêu hơn? | | | M06.7 |

## Những mặt phải trực tiếp chơi và đo

| Cần biết | Cách kiểm trong ECLIPSE | Bằng chứng cần giữ |
|---|---|---|
| Bấm có đúng ý, phản có thỏa mãn | Đo từ input đến pose bằng camera tốc độ cao khi có. Thử phản sớm, đúng, muộn, nhảy chém và ngắt đòn trên phím/chuột và tay cầm | T01–T07, T10, tick bấm và tick thực thi, nhận xét về độ đáp ứng và sức nặng từng vũ khí |
| Học được và muốn thử lại | Giữ T13 theo [ngưỡng S](ACCEPTANCE.md). Quan sát tự đoạt rồi trả ấn, giải thích nguyên nhân mất máu và tự chọn rematch sau thua | [Phiếu chơi](PLAYTEST.csv), thời gian, lý do, công bằng, retry và số mẫu thực. Tách người mới |
| Chiều sâu và bản sắc | Sau lượt mù, thử cả ba trận và đổi vũ khí. Hỏi lúc nào nên giữ hoặc dùng ấn, khi nào cần đổi cách đánh. Thử cả chiến thuật lặp | T05, T13–T14, replay 12 tổ hợp, 24 cặp, lý do đổi chiến thuật ở từng boss |
| Âm thanh, trợ năng và trải nghiệm ngoài trận | Thử không âm, giảm FX, giảm rung, remap, loa và tai nghe. Mở khóa, chọn chiêu luyện, đổi bộ, tải lại, phục hồi backup và đổi thiết bị | T07–T10, T14, ảnh HUD, bản thu, thao tác bị vướng và save thử |
| Độ mượt và độ tin cậy | Chạy bản release offline trên máy L/M, kiểm lúc chuyển pha, dùng Q, sát biên và sau 30 lần rematch | T11–T12, [ngân sách](../docs/07_PERFORMANCE.md), log, frame time, RAM/VRAM và hash |

Trong buổi chơi sau T13, hỏi riêng từng mục về độ đáp ứng, cảm giác đánh, sự khác nhau giữa các lựa chọn, mức dễ dùng của giao diện, âm thanh và mức muốn chơi tiếp. Chấm 1–5, từ rất kém đến rất tốt, kèm tình huống cụ thể. Đề xuất ≥75% người đã thử cho từng mục từ 4/5 trở lên, tối thiểu tám người cho mỗi mục. Giữ riêng hành vi thực tế và ý định tự khai.

**Đọc đòn trong lúc chơi.** Sau T13, bật giảm FX và tắt tiếng. Chấm riêng ba tình huống dưới đây bằng hành động đầu tiên của mỗi người trước khi giải thích. Đích đề xuất là ≥80% xử lý đúng ở từng tình huống, ít nhất 20 người độc lập cho mỗi tình huống. Mỗi người chỉ tính lần gặp đầu. Giữ lần thử lại để kiểm khả năng học. Ghi mã replay, tick và kết quả riêng với phiếu xem.

| Tình huống | Cách xác nhận |
|---|---|
| Q chồng báo Xuyên nhật | Người chơi chỉ đúng hướng lao trước khi đòn chạm. Nếu Q cho miễn trúng, việc không mất máu chưa đủ chứng minh đã hiểu đòn |
| Hai múi nóng khi có lối nguội | Người chơi chọn đúng dải đã nguội sau E và đi qua mà không trúng nhịp bỏng |
| Phá trụ khi Tia gương đang báo | Người chơi nhận ra đoạn phản đã mất và tránh được đoạn tia đi còn gây sát thương |

Thử thêm Dấu băng có Tro lạnh để kiểm người chơi có nhận ra nhịp nổ thay đổi. Ghi riêng nhận xét này với ba tỉ lệ trên.

## Bảng tổng hợp cho một bản chạy

Ghi SHA, ngày, vòng thử và mã cặp ở đầu bản sao. Với ảnh, ghi số ảnh và câu hỏi. Với video, lặp bảng cho từng tiêu chí, giữ dòng tổng thể độc lập. Ghi cả người thiếu dữ liệu và số người ít chơi trong nhóm hợp lệ.

| Boss hoặc ảnh | Tiêu chí | ECLIPSE | Tham khảo | Hòa | Thiếu dữ liệu | Tỉ lệ chọn ECLIPSE | Kết quả | Mốc hình, lý do và bước sửa |
|---|---|---:|---:|---:|---:|---:|---|---|
| Ảnh 1 | Đá và ánh hắt | | | | | | NOT RUN | |
| Ảnh 2 | Giao kiếm | | | | | | NOT RUN | |
| Ảnh 3a | Vệt chém | | | | | | NOT RUN | |
| Ảnh 3b | Băng | | | | | | NOT RUN | |
| Ảnh 3c | Lửa | | | | | | NOT RUN | |
| Ảnh 4 | Chiều sâu | | | | | | NOT RUN | |
| Ảnh 5 | Dáng tuyệt kỹ | | | | | | NOT RUN | |
| Ảnh 6 | Sức ép từ boss | | | | | | NOT RUN | |
| Kỵ Sĩ | Tổng thể | | | | | | NOT RUN | |
| Rồng Lửa | Tổng thể | | | | | | NOT RUN | |
| Nữ Hoàng Băng | Tổng thể | | | | | | NOT RUN | |

## Cách kết luận

- **Vòng thử sớm M06.4–5.** Mỗi dòng đã có cảnh cần ít nhất tám phiếu hợp lệ, gồm ít nhất bốn người ít chơi hành động. Dùng mốc ≥75% (6/8) để quyết định ưu tiên sửa. Tách phiếu thử sớm khỏi kết quả cuối.
- **Vòng đối chiếu M06.9.** Dùng nhóm mới, cùng bản release, tối thiểu 20 người độc lập có phiếu hợp lệ trên mỗi dòng, ít nhất một nửa ít chơi hành động. Chốt số người, tiêu chí phân nhóm và các cặp trước buổi thử. Mục tiêu **≥80%** cho từng dòng ảnh và từng mặt video so được (16/20), **≥85%** cho tổng thể từng boss so với video (17/20). Không gộp ba boss, không bù điểm giữa các dòng. Đây là ngưỡng ra quyết định cho nhóm đã thử, không phải xác suất thắng với mọi người.
- **Cách tính.** Số chọn ECLIPSE chia cho tổng số chọn ECLIPSE, chọn tham khảo và hòa. Hòa vẫn tính vào mẫu. Mỗi người chỉ có một phiếu cho mỗi dòng và mỗi cặp trong một vòng. So tỉ lệ trước khi làm tròn. Chỉ bổ sung người để bù phiếu thiếu theo kế hoạch đã chốt. Nếu có 16 chọn ECLIPSE, 2 chọn nguồn, 2 hòa thì đạt dòng chi tiết, trượt dòng tổng thể video.
- **Thiếu dữ liệu.** NOT RUN khi chưa thử. Ghi trước các mặt không có trong nguồn, chẳng hạn HUD hoặc âm thanh, và loại chúng khỏi phạm vi tuyên bố. HOLD khi thiếu mẫu, thiếu khung tương ứng hoặc chưa xác minh được điều kiện bắt buộc. FAIL khi đủ dữ liệu nhưng dưới ngưỡng. PASS khi đủ mẫu, đủ điều kiện và đạt ngưỡng. Một dòng bắt buộc còn HOLD hoặc NOT RUN thì chưa thể công bố đã vượt trọn nhóm đó. Khi FAIL, lưu đoạn thua, sửa một nguyên nhân, đo lại và giữ cả hai kết quả.
- **Khi báo cáo**, ghi tách biệt kết quả từng ảnh, từng cặp video và đánh giá trực tiếp MVP, kèm số đo kỹ thuật. Chỉ kết luận vượt trong phạm vi đã so trực tiếp. Muốn kết luận hơn trò chơi gốc về cảm giác điều khiển, chiều sâu hay hiệu năng, cần có bản chơi đối chứng hợp lệ và thử cùng nhiệm vụ, thiết bị, điều kiện. Khi chỉ có video, ghi “chưa thể đối chiếu” cho các mặt đó. Lâm có thể nghiệm thu M dựa trên chất lượng độc lập của MVP và phạm vi bằng chứng hiện có.
