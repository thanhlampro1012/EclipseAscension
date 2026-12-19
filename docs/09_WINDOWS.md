# 09 · Windows local build

Chọn Godot Standard 4.7.2 x64 bản console để nhìn thấy lỗi, kiểm phiên bản bằng --version. Import root một lần. Để export, cài đúng bộ Export Templates qua menu Editor, mở Project → Export, kiểm preset Windows Desktop, x86_64, tách PCK. Không cần plugin hoặc đăng ký dịch vụ. Đã xuất và chạy preset này trên Windows 11 trong [M06.8](../art_source/M06_8.md). Còn cần kiểm T12 trên Windows sạch.

Từ PowerShell, đặt biến GODOT như README. Chạy python tools/check.py. Nếu không dùng script PowerShell, thực hiện các lệnh sau lần lượt, dừng nếu bước trước lỗi.

```powershell
New-Item -ItemType Directory -Force build/windows
& $env:GODOT --headless --export-release 'Windows Desktop' build/windows/EclipseAscension.exe
& $env:GODOT --headless --script tools/notices.gd
Copy-Item LICENSE,docs/NOTICES.md build/windows/
Get-FileHash build/windows/* -Algorithm SHA256
```

Thư mục build/windows cần chứa .exe, .pck, file DLL nếu exporter tạo, tài liệu và notice. Dùng bản sạch ở mỗi lần đóng gói để tránh gửi thừa. Không gộp editor, cache, save hay tài liệu nội bộ. Cấu hình không ký số. Không yêu cầu người khác tắt phần mềm bảo vệ để chạy bản thử. Xác minh nguồn và hash. Trước khi chia sẻ ngoài máy cần quyền của Lâm và checklist phát hành.

Nếu không khởi động, đọc console và log ở user://logs. Kiểm tra đúng bản Standard, đường dẫn shell, thiết bị GPU và driver. Chạy đối chứng với --rendering-method gl_compatibility để phân loại lỗi shader/driver. Ghi rõ đó là phép chẩn đoán, chưa phải renderer phát hành. Nếu thiếu âm, kiểm tra F3, thiết bị mặc định và audio driver. Nếu chữ bị cắt, chụp kích thước viewport, phiên bản hệ điều hành và tỉ lệ DPI.

Web chỉ mở nghiên cứu sau M khi PC không còn nợ cổng chất lượng. Tách preset riêng, một boss, dùng chung logic, đo WebGL 2, thời gian tải, âm sau tương tác, mất focus và save trình duyệt. Không đổi đồ họa PC để khớp Web.
