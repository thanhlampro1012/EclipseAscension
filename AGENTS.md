# Quy ước phát triển ECLIPSE: Ascension

**GPT-6.3 Astra (High hoặc XHigh) là mô hình duy nhất thực hiện toàn bộ dự án.** Một phiên xử lý tuần tự từ thiết kế đến tự kiểm tra và tích hợp. Không tạo subagent, không ủy quyền cho mô hình hay dịch vụ khác, không yêu cầu người dùng điều phối nhiều phiên. Godot, Blender, Python và Git là công cụ cục bộ.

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
