# 00 · Nghiên cứu và phản biện

Ngày rà soát 14/12/2026. Nguồn chính thức và kho kỹ thuật dưới đây dùng để định hướng. Chưa phỏng vấn khách hàng, kiểm chứng nhu cầu thị trường, chơi đối chứng có đo thời gian hoặc kiểm toán từng dòng mã của các dự án tham khảo. Các cột cuối là giả thuyết thiết kế của Eclipse.

## Trải nghiệm đáng học

| Tham chiếu | Điều muốn học | Thử nghiệm nguyên bản trong Eclipse |
|---|---|---|
| [Furi](https://www.thegamebakers.com/page/13/?page_id=153) | Một bộ điều khiển gọn cho các trận có nhịp riêng | Cho người mới chơi 90 giây với di chuyển, chém, né, phản. Dạy lấy ấn sau lần phản đầu |
| [Nine Sols](https://store.steampowered.com/app/1809540/) và [Sekiro](https://www.sekirothegame.com/) | Biến thời điểm phòng ngự thành quyết định tấn công | Đo người chơi chọn phản tức thời hay giữ ấn cho lần lấy đà sau |
| [Granblue Fantasy: Relink](https://store.steampowered.com/app/881020/), Genshin Impact, Wuthering Waves | Tách đường viền nhân vật, thời điểm bùng sáng và khung hồi chiêu | Cho xem clip không tiếng, dừng trước impact 300 ms, hỏi vùng an toàn. Cắt lớp FX nếu trả lời sai |
| Devil May Cry 5 | Nhịp chuyển đất – không – đất | Đo tỷ lệ người thử tự làm được nhảy, hai nhát trên không và bổ đáp sau một lần hướng dẫn |
| Black Myth: Wukong, Cuphead | Boss đổi dáng, âm sắc và luật đòn khi biến hình | Người xem có chỉ được đòn thứ hai trong pha cánh mà không cần đọc chữ không |
| [Hades II](https://store.steampowered.com/app/1145350/) | Kỹ năng kết hợp để đổi cách tiếp cận | Thử 2 build cùng tổng sức mạnh, so hành vi giữ khoảng cách và thứ tự tiêu ấn |

Các tên trên chỉ là mốc đối chiếu. Không trích xuất tài nguyên, tái tạo cảnh, tạo bản sao nhân vật, sao chép combo, nhạc hay HUD. Chưa có căn cứ kết luận cơ chế độc nhất trên thị trường. Định vị thử nghiệm là **mỗi đòn boss có thể trở thành tài nguyên do người chơi tự giành được**.

## Đánh giá tính khả thi

- Một đấu trường trống giúp giới hạn camera và ánh sáng, nhưng 3D tạo nhiều góc chết hơn. Dùng góc khóa qua vai, khóa hướng đòn trước impact và thước đo vùng che. Rủi ro cao nhất là người chơi thấy kiếm đã trượt nhưng vẫn mất máu.
- GPT-6.3 Astra thực hiện tuần tự cả mô phỏng, công cụ, rig, hoạt hình, bố cục, âm thanh và tự kiểm. Đo công sức theo từng đòn hoàn chỉnh, tính cả thời gian triển khai và sửa lỗi. Dùng thử nghiệm người chơi để phát hiện điểm mù khi cùng một mô hình vừa làm vừa tự kiểm.
- Bản thử một boss khả thi về mã và logic. Chưa chứng minh khả năng sản xuất ba boss với chất lượng tương đương. Đo giờ thực từ concept đến clip hoàn chỉnh của một đòn, gồm cả sửa lỗi, rồi nhân theo số đòn còn thiếu. Dự trù thêm 30% cho tích hợp và QA, cập nhật sau hai đòn. Không lấy thời gian sinh mã làm thời gian làm game.
- Lối chơi có nguy cơ chỉ cần bấm J hoặc lặp phản. Đo số lần chủ động đổi khoảng cách, tần suất dùng E và tỷ lệ bỏ qua pha. Nếu chiến thuật lặp thắng dễ, thay khoảng trống hồi chiêu, góc tấn công và cơ hội trộm ấn trước khi đổi HP.
- Một clip đẹp chưa chứng tỏ người chơi sẽ trở lại. Sau lần thua đầu, tránh đẩy họ về menu. Cho rematch tức thì, một gợi ý theo nguyên nhân chết, kỷ lục tách độ khó. Dùng cohort thử bên ngoài và câu hỏi mở ở docs/08.

## Công nghệ và mẫu nguồn mở

| Nguồn | Kết luận sử dụng |
|---|---|
| [Godot 4.7.2 Standard](https://godotengine.org/download/archive/4.7.2-stable/) · [MIT](https://godotengine.org/license/) | Phiên bản khóa trùng máy đã chạy. GDScript cho vòng lặp ngắn. Chỉ chuyển mã nóng sau đo profiler |
| [Renderer](https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html) · [tối ưu 3D](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html) | Chọn Forward+ cho PC, hạ chi tiết và shader theo profile. Đo trước khi đổi renderer |
| [Demo chính thức](https://github.com/godotengine/godot-demo-projects) · [TPS MIT](https://godotengine.org/asset-library/asset/2710) · [GDQuest TPS](https://github.com/gdquest-demos/godot-4-3d-third-person-controller) | Đối chiếu pivot camera, controller, tách demo tối thiểu để tìm lỗi. Không import mã hay asset. Kiểm tra license từng file nếu tái sử dụng sau này |
| [SpringArm3D](https://docs.godotengine.org/en/stable/tutorials/3d/spring_arm.html) · [định dạng 3D](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html) | Camera cần tránh vật thể khi thêm địa hình. GLB là đầu ra cho rig và animation, tách khỏi nguồn DCC |
| [Windows](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_windows.html) · [Web](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html) | Chọn Windows x64. Web dùng Compatibility/WebGL 2.0 và WebAssembly, single thread có đánh đổi. Không vận hành hai pipeline trước khi PC đạt chất lượng |
| [Blender](https://www.blender.org/about/license/) · [Poly Haven](https://polyhaven.com/license) · [Kenney Impact Sounds](https://kenney.nl/assets/impact-sounds) | Blender là công cụ nguồn mở. Hai nguồn CC0 là ứng viên cho bề mặt và foley, chưa lấy file. Phải lưu bằng chứng từng tài sản và kiểm mỹ thuật |

Đường lui kỹ thuật nếu Forward+ hụt ngân sách là giảm đèn đổ bóng, batch vật tĩnh, tối giản overdraw và giảm độ phân giải nội bộ. So sánh một cảnh thử Mobile renderer riêng nếu cần. Đổi engine chỉ sau khi có hai bản profile cùng cảnh cho thấy nghẽn không xử lý được và có ADR tính chi phí chuyển. Chi phí vận hành bắt buộc mục tiêu bằng 0 nhờ offline. Giới hạn băng thông, điều khoản itch.io và tên thương mại phải kiểm lại trước bất kỳ lần phân phối nào.
