# ADR 007 · Chọn chiêu trong luyện tập

Ngày 17/12/2026. Lâm cho phép sửa dự án và tiếp tục M05. Codex (GPT-6) triển khai và tự kiểm.

## Lý do

Ở [M04](006_PROGRESSION.md), T hoặc Y vào tập với bộ chọn đòn của trận thường. Muốn tập Xuyên nhật liên tục, người chơi phải chờ tới lần boss chọn đúng đòn. Cần lặp lại một đòn mà vẫn giữ thời gian báo, hình học và điều kiện ngắt chuỗi.

## Quyết định và tác động

- T hoặc Y giữ cách tập cả trận. V hoặc LB mở [menu chọn chiêu](../../game/ui/practice_menu.gd) của boss đã mở ở sảnh, khi tạm dừng tập hoặc xem kết quả tập. Menu dùng danh sách `moves` và thời gian báo từ AttackSpec. Hủy giữ nguyên màn hình và tick. Xác nhận tạo trận tập mới. Trong lúc chiến đấu, V và LB vẫn theo bảng nút của người chơi.
- [Duel](../../game/core/duel.gd) nhận `drill` trước tick đầu. Từ chối ID ngoài danh sách của boss hoặc yêu cầu chọn đòn cho trận tính thành tích. ID trống dùng bộ rút cũ. Khi tập một đòn, cuối bước tiếp cận gọi `telegraph` trực tiếp với ID đó. Giữ nguyên xử lý va chạm, hai pha, phá thế, sàn lửa và gương.
- Song trảm vẫn có thể bị phản để cắt Hồi kiếm. Trong chuỗi này, Tàn âm chỉ hoạt động một lần. Nếu chọn riêng Hồi kiếm, mỗi lần mở đòn có một lượt Tàn âm mới và không tính là né trọn chuỗi để nhận Chứng nhật.
- Đấu lại khởi tạo Duel mới, giữ boss, chế độ, bài tập, Trợ lực và bộ trang bị. Xóa input đợi xử lý và trạng thái trận cũ. Trận tập vẫn giữ 1 HP, không có thưởng hoặc kỷ lục. Về sảnh bỏ lựa chọn chiêu. Schema hồ sơ, EncounterSpec và camera giữ nguyên. [Trace](../../tools/playtest.gd) ghi ID chiêu cùng số trận và boss khi có chọn chiêu.

## Hoàn tác

Đối chiếu manifest `before.sha256` và `final.sha256` trong [hồ sơ M05](../../art_source/M05.md). Khôi phục các đoạn M05 của Duel, SkillSpec, Arena, HUD, Trace và suite theo bản M04 `0afcc80c71fe`. Bỏ tham chiếu PracticeMenu. M04 chưa có commit riêng, cần giữ các thay đổi về hồ sơ và trang bị của bản này. Kiểm lại 445 phép thử M04 và sáu CSV.
