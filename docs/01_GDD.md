# 01 · Game Design Document

**ECLIPSE: Ascension** là tên làm việc. Fantasy cách điệu 3D, hành động góc nhìn thứ ba, mỗi màn là một trận trùm khép kín. Người chơi thích những trận thắng do hiểu quy luật, có thể chơi một lượt ngắn và tự cải thiện. PC Windows là nền tảng chính. Chơi offline, không tài khoản, không thế giới mở, PvP hoặc multiplayer.

## Ý tưởng trung tâm

Các thần đóng băng mặt trời để trì hoãn hoàng hôn cuối cùng. Người giữ giờ cuối có thể giữ lại vài khoảnh khắc đã qua. Trước cây kiếm của kỵ sĩ, người chơi chọn rời khỏi đường chém để an toàn hoặc ở lại thêm một nhịp để lấy đòn ấy. Chiến thắng giải phóng một phần bầu trời, đồng thời để lại một mảnh quyền năng cho trận kế tiếp.

**Dư Ảnh** là bộ nhớ ba ấn, mặc định dùng ấn mới nhất trước. Ấn thứ tư đẩy ấn cũ nhất ra. Phản đúng, né hoàn hảo trong vùng hoặc nhảy qua sóng tạo ấn. J phản kích ngay không tiêu ấn. E trả đòn theo loại. Câu hỏi cần kiểm chứng là liệu người chơi có chủ động chờ đợt tấn công kế để tăng sát thương hoặc cố trộm sóng lúc boss sắp vào chuỗi đôi. [M06.7](../art_source/M06_7.md) hiển thị loại từng ấn, ấn sắp trả và ấn sắp mất. Vành mỏng chỉ còn hai ô. Đổi thứ tự trả ấn không đổi quy tắc đẩy ấn đầu tiên ra khi đầy.

## Một lượt

1. Chọn trợ lực hoặc tiêu chuẩn, thử luyện tập không chết. Slice có hướng dẫn ngắn tùy bỏ qua. MVP thêm chuẩn bị vũ khí, hai kỹ năng chủ động và hai nội tại.
2. Vào Đài Tàn Nhật, thấy vị trí đối thủ, khoảng cách và lối đi vòng. Mặc định khóa. Người chơi tự xoay camera để tìm góc tiếp cận. Không có kẻ địch phụ tấn công từ ngoài khung.
3. Học trảm và lao, thử phản. Ở pha II, cú chém thứ hai buộc quyết định giữ thế hay tấn công. Giữ ấn sóng để phá thế hoặc trả ấn kiếm trong lúc lấy đà. Lên không để vượt làn sóng, chọn bổ sớm hoặc kéo combo.
4. Kết quả ghi thời gian, phản, né hoặc vượt sóng, số lần trúng và gợi ý khi thua. R đấu lại. Bản MVP dùng chiến thắng lần đầu mở màn và lựa chọn mới, rematch không chặn tài nguyên.
5. Tập luyện không tăng kỷ lục. Trợ lực giảm sát thương nhận và kéo dài cửa sổ, kỷ lục được tách. Không có vật phẩm trả tiền, năng lượng theo ngày hay màn hình bắt đăng nhập.

## Luyện tập M05

T hoặc Y vào tập cả trận. V hoặc LB mở danh sách chiêu của boss đã mở. Chọn một chiêu để tập lặp lại ở cả hai pha. Song trảm vẫn nối Hồi kiếm nếu chưa bị ngắt. Có thể tập riêng Hồi kiếm để làm quen nhịp ngắn của nhát thứ hai. Menu cho xem thời gian báo theo độ khó và gợi ý tránh đòn. Mỗi lần đấu lại giữ bộ trang bị, ưu tiên trả ấn và bài tập. Về sảnh kết thúc bài tập. Xem [tự kiểm M05](../art_source/M05.md).

## Phân tầng sản phẩm

| Mốc | Những gì cần đạt |
|---|---|
| Prototype hiện tại | Một nhân vật, một kiếm, đấu trường 3D, một boss hai pha, 6 mẫu đánh gồm nhát nối, Dư Ảnh, né, đỡ, nhảy, combo, Q, lưu cài đặt và thời gian |
| Vertical slice S | Cùng trận đó có rig và animation hoàn chỉnh, chuyển pha được dàn dựng, nhạc nhiều lớp, hiệu ứng và dấu báo chuẩn, hướng dẫn, tùy chỉnh, Windows build, chứng cứ người chơi và hiệu năng |
| MVP M | Ba trận hoàn chỉnh, hai vũ khí, 12 kỹ năng lựa chọn, tiến trình có backup, nâng cấp đổi phong cách, luyện tập chọn chiêu, rematch, cài đặt hoàn chỉnh |
| Sau M | Thử thách không trúng, tính giờ, boss 4–6 sau đánh giá. Sau đó mới xem 7–10, replay, photo mode, Web nếu phù hợp. Không cam kết ra mắt đồng thời |

**Mục tiêu nhịp của S** là video gameplay thực 3–5 phút có học đòn, phản, đổi pha và một lượt đấu lại nếu cần. Hướng tới lượt thắng đầu 90–210 giây giao chiến ở nhóm mới đã qua hướng dẫn. Không cưỡng chế thời lượng tối thiểu cho cao thủ. Hiện một script thắng khoảng 21 giây, cần kiểm chứng trước khi cân bằng.

## Trang bị và mở khóa

[M03](../art_source/M03.md) có hai vũ khí và 12 kỹ năng. [M04](../art_source/M04.md) lưu hai bộ trang bị. Người chơi bắt đầu với Kiếm Đơn, các ô trống và có thể đổi miễn phí. Thắng ở một trong hai độ khó sẽ mở trận tiếp theo. Có thể xem trước sân bị khóa. Mỗi chiến thắng ngoài luyện tập cho chọn trả ấn mới nhất hoặc cũ nhất trước. Có thể đổi lại trong Trang bị. Thứ tự này áp dụng cho E, Lệch pha và Xé màn. Khi đầy vẫn mất ấn cũ nhất.

Kiếm Đơn cho phép giữ ấn và phản nhanh. Song Nhận dùng nhịp đổi bên để nối trên không, mỗi chuỗi có một lần chuyển sườn giới hạn và không xóa cooldown né. Chỉ đổi ở sảnh đến khi thử xong ảnh hưởng readability. Mỗi bộ trang bị mang hai chủ động và hai nội tại. E, Q và phản là nền chung, không tính trùng trong 12 kỹ năng.

| ID | Loại | Quyết định mới và điều kiện chống lạm dụng |
|---|---|---|
| 01 Hồi tuyến | Chủ động | Quay lại điểm cất nhảy trong 2 giây, kiểm tra mặt đất và biên |
| 02 Lệch pha | Chủ động | Hoán đổi hai ấn sắp trả, mất một nhịp tấn công |
| 03 Neo trời | Chủ động | Treo 0,35 giây một lần mỗi lần nhảy, vẫn bị trúng chiêu cao |
| 04 Xé màn | Chủ động | Tiêu ấn để lướt sang sườn, không cấp miễn thương mới |
| 05 Tro ngược | Chủ động | Đổi vùng lửa dưới chân thành đường tiến, không tác dụng với băng |
| 06 Phá kính | Chủ động | Bổ vỡ một trụ băng để mở góc, không làm choáng trùm trực tiếp |
| 07 Vành mỏng | Nội tại | Tăng thời gian phản kích nhưng chỉ giữ hai ấn |
| 08 Tàn âm | Nội tại | Ấn bị tràn chuyển thành năng lượng một lần mỗi chuỗi |
| 09 Ngân tuyến | Nội tại | Bổ trúng sau hai nhát không chiến rút hồi né, tối thiểu vẫn 12 tick |
| 10 Nhật tâm | Nội tại | Q ở cự ly gần tăng phá thế, phải ở sát lúc impact |
| 11 Tro lạnh | Nội tại | Trả ấn lửa lên băng tạo sương làm chậm vùng nguy hiểm, không dừng đồng hồ phản |
| 12 Chứng nhật | Nội tại | Không bị trúng một chuỗi đôi cấp hồi phục nhỏ khi trả ấn kế, tối đa một lần mỗi pha |

Mở 01, 02, 07, 08 từ đầu. Boss 1 mở 03, 04, 09. Boss 2 mở 05, 10, 11 và Song Nhận. Boss 3 mở 06, 12. Kỹ năng môi trường có preview và cảnh báo khi trận không hỗ trợ. Tại mỗi chiến thắng chọn một biến thể thay đổi cách dùng ấn, cho đặt lại miễn phí. Không cộng dồn sức mạnh vô hạn. Với mỗi kỹ năng, GPT-6.3 Astra tự kiểm và ghi một tình huống hữu ích, một tình huống không hiệu quả và test tương tác với cả hai vũ khí.
