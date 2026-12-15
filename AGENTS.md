# Quy ước phát triển ECLIPSE: Ascension

**GPT-6.3 Astra (High hoặc XHigh) chủ trì luồng chính của dự án.** Một phiên xử lý tuần tự từ thiết kế đến tự kiểm tra và tích hợp. Astra không tự tạo subagent hay ủy quyền cho dịch vụ khác. Godot, Blender, Python và Git là công cụ cục bộ.

## Mô hình hỗ trợ

Lâm có thể mời mô hình khác (Claude, Gemini…) làm việc cụ thể dưới sự hướng dẫn trực tiếp của mình: rà soát, phân tích, chạy kiểm tra, sửa lỗi nhỏ, viết công cụ hay tài liệu phụ. Mô hình hỗ trợ phải:

- Chỉ làm việc Lâm giao, trong phạm vi Lâm nêu. Không tự nhận việc từ BACKLOG.csv, không đổi `status`, `owner` hay chuyển cổng.
- Không sửa luồng chính khi chưa được Lâm cho phép rõ: quy tắc simulation trong `game/core/`, camera cốt lõi, schema dữ liệu, ADR, SESSION.md và báo cáo trong `planning/reports/`.
- Tuân theo mọi quy tắc còn lại của file này: phạm vi, giấy phép tài sản, trung thực bằng chứng, không thao tác từ xa, không dịch vụ mất phí, không tạo agent khi Lâm chưa yêu cầu.
- Ghi tên mô hình khi để lại kết quả hoặc ghi chú, ví dụ "tự kiểm bởi Claude". Kết quả của mô hình hỗ trợ cũng là tự kiểm, không thay phản hồi người chơi.
- Giữ nguyên thay đổi chưa commit của người khác. Báo lại cho Lâm những gì đã đổi để Astra đọc ở phiên sau.

## Trước khi sửa

Đọc START_HERE.md, README.md, codex.md, planning/SESSION.md, ROADMAP.md, BACKLOG.csv, ACCEPTANCE.md và VERIFICATION.md trong planning, cùng ADR và tài liệu thiết kế liên quan. Kiểm tra trạng thái nguồn, giữ nguyên công việc chưa commit của người dùng. Dùng tiếng Việt có dấu cho UI và tài liệu, tiếng Anh cho tên mã.

## Trách nhiệm từ đầu đến cuối

1. Tự nhận việc từ planning/BACKLOG.csv. Một dòng đang làm tại một thời điểm. Cột effort là khuyến nghị, không yêu cầu tự thay đổi cấu hình. Nếu một phép kiểm cần thiết bị chưa có, ghi blocked và làm phần đủ điều kiện tiếp theo.
2. Tự triển khai game và sản xuất tài nguyên. Giữ dấu hiệu boss rõ ở cả hình ảnh thấp và giảm FX. Kiểm giấy phép, lưu nguồn, phiên bản và hash của tài sản ngoài. Dùng mô hình và hiệu ứng nguyên bản.
3. Tự kiểm thử và tự rà soát trong lượt riêng sau thay đổi. Chụp trạng thái ứng viên, thử phá giả định, đo trên cùng cấu hình, tái hiện lỗi, sửa nguyên nhân và kiểm lại bản cuối. Ghi rõ đây là tự kiểm. Không bịa xác nhận bên ngoài, playtest, video, benchmark hay SHA.
4. Cập nhật trạng thái và bằng chứng. Tự làm tiếp khi còn việc khả thi trong cổng hiện tại. Không yêu cầu Lâm làm thay phần kỹ thuật có thể tự thực hiện. Hướng dẫn Git và quy trình lưu tiến độ ở CONTRIBUTING.md.

## Phạm vi và quyền quyết định

- Full 3D, góc nhìn thứ ba, Windows x64, offline, một người chơi. Không thế giới mở, multiplayer, tài khoản, server gameplay, API AI, chi phí bắt buộc hoặc telemetry.
- Phạm Thành Lâm là chủ dự án. Giữ nguyên yêu cầu duyệt trải nghiệm, thay đổi kiến trúc lớn và mở rộng phạm vi. Khi đề xuất đổi engine, schema dữ liệu, quy tắc simulation hoặc camera cốt lõi, ghi lý do, tác động và phương án hoàn tác trong ADR.
- Không sản xuất boss 02, boss 03 hay vũ khí thứ hai trước cổng S. Người chơi thật cung cấp bằng chứng trải nghiệm. Phép thử tự động và tự rà soát không thay thế phản hồi này.
- Không tạo hoặc sửa repository từ xa, đẩy mã, công khai, chia sẻ bản thử hay đăng dữ liệu ra ngoài khi chưa được Lâm cho phép. Không sử dụng dịch vụ mất phí.
