extends RefCounted

# Heavy Dark-Fantasy 3D Anime Battle Voice-Lines & Incantations (100% offline Vietnamese).
const TECH_LINES := {
	1: "Trăng tàn xé toạc màn đêm — Nguyệt Trảm!",
	2: "Thân ảnh vô tung... Đoạt mệnh sau lưng!",
	3: "Ngôi sao phán xét — Thiên Ấn Giáng Lâm!",
	4: "Nhật quang bất diệt, hộ thuẫn thiên thu!",
	5: "Cuồng phong kiếm vũ — Xé nát vạn quân!",
	6: "Đạp toái thương khung — Phá Không Trảm!",
	7: "Máu nhuộm tàn dương — Huyết Nhật Xuyên Tâm!",
	8: "Ngân hà nghịch chuyển, quy tụ tinh nguyên!",
	9: "Vạn kiếm quy tông — Trút xuống trần gian!",
	10: "Thiên thạch diệt thế — Nghiền nát càn khôn!",
	11: "Thời không ngưng đọng... Vạn vật quy hàng!",
	12: "Chân long xuất thế — Quét sạch cửu thiên!",
	13: "Vĩnh đông phong ấn — Băng Hà Tuyệt Địa!",
	14: "Lôi ngục giam cầm — Chịu hình phạt của sấm!",
	15: "Lửa giận phẫn thiên — Viêm Quyển Thiêu Hồn!",
	16: "Tinh đồ khai mở — Ánh sao dẫn lối!",
	17: "Đôi cánh thương khung — Ngự Không Tung Hoành!",
	18: "Không gian đoạn tuyệt... Tan thành hư vô!",
	19: "Kỳ điểm nuốt trọn ánh sáng — Hố Đen Tinh Cầu!",
	20: "Kho báu thần giới khai môn — Thiên Phạt Thần Thương!",
	21: "Thủy long cuốn trào — Đắm chìm trong Thủy Long Toàn!",
	22: "Nhật thực khai hỏa — Siêu Tân Tinh Bạo Phá!",
	23: "Cửu thiên giáng phạt — Thánh Quang Thần Lôi!",
	24: "Ngàn cánh hoa ảnh nguyệt — Năm nhát trảm đoạt hồn!",
	25: "Đại địa vỡ toang — Địa Chấn Nham Thạch!",
	26: "Cuồng phong gào thét — Liệt Nhận Lục Bảo!",
	27: "Thần thụ hồi sinh — Huyền Mộc Hoa Vũ!",
	28: "Băng hỏa tương giao — Lưỡng Nghi Diệt Thế!",
	29: "Tốc độ siêu thanh — Liên Hoàn Bộc Phá!!",
	30: "BÁ VƯƠNG SẮC!! Quỳ xuống trước cơn thịnh nộ!",
	31: "Thiên Tuyến Đoạn Không — Cắt nát vạn vật!",
	32: "Từ chín tầng mây giáng xuống — ĐẠI ĐỊA PHÁ TOÁI!!"
}

const HERO_ULT_LINES := [
	"Nhật thực toàn phần... Chứng kiến Tận Nhật Thiên Phạt!",
	"Một nhát kiếm định sinh tử — Huyết Nguyệt Nhất Đao Trảm!",
	"Đôi cánh thánh quang rực cháy — Quang Dực Phán Quyết!",
	"Giữa muôn mảnh kính vỡ... Vĩnh biệt trong hư không!",
	"Đóng băng cả vĩnh hằng — Nở rộ đi, Vĩnh Đông Liên Hoa!",
	"Ngọn lửa bá vương thiêu rụi thần linh — Phần Thiên Trụ!",
	"Sáu cánh cửu thiên khai phán — Cửu Thiên Thánh Quang!",
	"Mặt trời đen nuốt chửng vạn kiếp — Quỳ xuống trước Ma Hoàng!"
]

const ART_LINES := {
	"comet": "Lưu tinh phá trận — Xuyên thủng phòng tuyến!",
	"tide": "Thủy triều ánh sao — Nghiền nát thế thủ!",
	"parry": "Quá chậm! Ấn ký này thuộc về ta!",
	"perfect": "Bắt bài rồi — Tàn ảnh phản sát!"
}

const BOSS_INTRO_LINES := {
	"knight": ["KỴ SĨ NHẬT THỰC", "Kẻ phàm trần... dám bước lên Đài Nhật Thực sao?"],
	"dragon": ["RỒNG LÒ THIÊN ĐỈNH", "Lò lửa thiên đỉnh sẽ thiêu rụi xương cốt ngươi!"],
	"empress": ["NỮ HOÀNG BĂNG HÀ", "Mọi lưỡi kiếm đều đóng băng trước gương thiên văn."],
	"shogun": ["KIẾM THÁNH HUYẾT NGUYỆT", "Dưới mưa anh đào máu, chỉ một kẻ được sống!"],
	"archon": ["CỰ TƯỢNG TINH CẦU", "Quỹ đạo các vì sao đã định sẵn cái chết của ngươi."],
	"storm": ["LÔI ĐẾ HẮC LONG", "Cửu thiên cuồng lôi — Nghiền nát kẻ nghịch thiên!"],
	"construct": ["KIM GIÁP THẦN CƠ", "Phát hiện kẻ xâm nhập... Khởi động giao thức hủy diệt!"],
	"behemoth": ["TINH KHÔNG CỔ THẦN", "Từ vết nứt hành tinh vỡ, vực thẳm đang nhìn ngươi."],
	"kirin": ["LÔI LỘC TUYẾT VƯƠNG", "Bão tuyết đỉnh trời không dung thứ bước chân phàm tục!"],
	"fox": ["ẢNH VŨ LINH HỒ", "Chín đuôi hư ảnh... Ngươi bắt nổi cái bóng của ta không?"],
	"duelist": ["SONG TUYỆT KIẾM CƠ", "Hãy xem kiếm của ngươi nhanh hơn, hay song kiếm của ta sắc hơn!"],
	"titan": ["THÁI CỔ THẦN VƯƠNG", "Con sâu cái kiến... Hãy ngước nhìn thần uy Thái Cổ Nhật Thực!"],
	"sky_wyvern": ["THIÊN LONG BÃO TỐ", "GRAAAOOH!! Bầu trời vạn dặm là lãnh địa của Thiên Long!"],
	"arachnid": ["HẮC NHỆN VỰC THẲM", "KZZZ-SKRAAK!! Con mồi sa lưới rồi... Bát trảo sẽ xé nát ngươi!"],
	"eldritch": ["HƯ KHÔNG ĐA NHÃN QUÁI", "Tất cả ánh mắt vực thẳm đang nhìn thấu linh hồn nhỏ bé của ngươi..."]
}

const BOSS_SHIFT_LINES := {
	"knight": "Nhật thực thức tỉnh — Đón nhận cơn thịnh nộ thật sự!",
	"dragon": "Nham thạch sôi trào — Lò thiên đỉnh bùng nổ!",
	"empress": "Gương băng phản chiếu tuyệt vọng — Đóng băng vạn dặm!",
	"shogun": "Huyết nguyệt khai nhãn — Tuyệt kỹ vô song!",
	"archon": "Tinh cầu cộng hưởng — Ánh sáng hủy diệt!",
	"storm": "Bão sét đen nuốt chửng bầu trời!",
	"construct": "Gỡ bỏ giới hạn lõi vàng — Tốc độ cực đại!",
	"behemoth": "Thiên thể phân liệt — Thế giới sụp đổ!",
	"kirin": "Cửu thiên tuyết lôi — Vạn dặm băng phong!",
	"fox": "Huyễn ảnh cửu vĩ — Mười phương sát trận!",
	"duelist": "Khá lắm! Giờ hãy đỡ trọn Song Tuyệt Kiếm Vũ của ta!",
	"titan": "Thần nộ giáng thế — Cả thiên địa phải run rẩy!",
	"sky_wyvern": "GẦM VANG CỬU THIÊN — Bão hỏa long tức quét sạch trần gian!",
	"arachnid": "ĐỘC HUYẾT CUỒNG BẠO — Mạng tơ vực thẳm giăng kín trời đất!",
	"eldritch": "VẠN NHÃN KHAI MỞ — Tan biến vào cơn ác mộng hư vô vĩnh hằng!"
}
