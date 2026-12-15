# Quy trình làm việc trong một thư mục

GPT-6.3 Astra làm tuần tự trên cùng thư mục dự án. Mô hình khác chỉ làm việc Lâm giao, theo mục "Mô hình hỗ trợ" trong AGENTS.md, và không chạy các bước 2 và 5 dưới đây trừ khi Lâm yêu cầu. Không bắt buộc có Git để mở, chơi thử hoặc tự kiểm mã nguồn.

1. Kiểm tra `git status --short` và `git rev-parse HEAD` nếu đã có repository. Ghi SHA và trạng thái chưa commit. Với ZIP nguyên bản, kiểm tra MANIFEST.sha256. Sau khi sửa, dùng hash của bản ứng viên mới hoặc ghi rõ diff, không gán SHA của bản cũ.
2. Chạy `python tools/next_task.py` để đọc các việc sẵn sàng. Chuyển một dòng sang `active`, ghi mục tiêu, ca lỗi và điều kiện thành công. Dùng branch cục bộ theo công việc nếu hữu ích. Không cần phân nhánh theo vai trò.
3. Làm một thay đổi gọn. Chạy test liên quan, đọc lại diff và đối chiếu với yêu cầu. Chốt ứng viên rồi tự rà soát theo planning/SELF_REVIEW.md. Nếu sửa thêm, kiểm lại bản mới. Không reset, clean, force push hay ghi đè thay đổi đang có.
4. Chạy `python tools/check.py`, kiểm hình và âm liên quan. Khi có quyền commit, kiểm từng đường dẫn và diff đã stage trước khi commit cục bộ. Ghi phiên bản hoặc hash, lệnh, máy và kết quả. Giữ video lớn ngoài repo. Không lưu dữ liệu cá nhân của người thử.
5. Cập nhật planning/SESSION.md và BACKLOG.csv. Lưu báo cáo tại planning/reports/ theo mã việc và phiên bản. Dùng `done` khi có bằng chứng đạt. Dùng `blocked` nếu còn thiếu điều kiện cụ thể. Chỉ mở việc `held` sau khi thỏa cổng tương ứng.

## Trạng thái và phụ thuộc

`baseline`, `implemented` và `done` thỏa phụ thuộc công việc. `implemented` chỉ nói phần đã lập trình ở P00. Các điều kiện trải nghiệm ở P05, S07 và M07 cần bằng chứng riêng. `next`, `ready`, `planned` chỉ có thể bắt đầu khi các mã phụ thuộc đều thỏa. `active` là việc đang làm. `blocked` cần ghi nguyên nhân trong SESSION.md. Khi đã gỡ vướng, đặt lại `ready`. `held` là phần chưa mở theo roadmap.

Sau khi Lâm duyệt cổng, ghi ngày và phiên bản được duyệt, đánh dấu công việc chốt cổng là `done`, chuyển các dòng `held` thuộc giai đoạn mới sang `planned`. Không tự chuyển cổng dựa trên kết quả tự kiểm. Mọi thao tác từ xa vẫn cần chấp thuận riêng.
