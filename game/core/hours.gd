extends RefCounted

# Mười lăm đối thủ, mỗi người giữ một giờ của ngày. Thắng thì giờ ấy chạy lại.
const ORDER := ["knight","dragon","empress","shogun","archon","storm","construct","behemoth",
	"kirin","fox","duelist","titan","sky_wyvern","arachnid","eldritch"]
const NAMES := ["5 giờ sáng","6 giờ sáng","7 giờ sáng","8 giờ sáng","9 giờ sáng","10 giờ sáng","11 giờ trưa",
	"12 giờ trưa","1 giờ chiều","2 giờ chiều","3 giờ chiều","4 giờ chiều","5 giờ chiều","6 giờ chiều","7 giờ tối"]
const DIGITS := ["5","6","7","8","9","10","11","12","1","2","3","4","5","6","7"]
# Câu đầu nói trước trận, câu sau hiện khi giờ ấy trở về.
const LINES := {
	"knight":["Người gác cổng. Vẫn đứng đây từ hôm mặt trời dừng lại.","Gà gáy. Lần đầu sau rất lâu."],
	"dragon":["Ngủ trong lò rèn đã nguội. Đừng gõ mạnh.","Nhà ai vừa nhóm bếp."],
	"empress":["Soi gương mãi một buổi sáng không hết.","Nắng lọt qua cửa kính, sáng cả phòng."],
	"shogun":["Ông chờ một trận đánh đã xong từ lâu.","Chợ họp rồi. Nghe tiếng mặc cả từ xa."],
	"archon":["Canh giữ bầu trời, quên mất người ở dưới.","Trống trường. Lũ nhỏ ùa ra sân."],
	"storm":["Cơn giông không ai cho tan.","Mưa tạnh. Mặt đường bốc hơi."],
	"construct":["Cỗ máy vẫn đếm, dù không còn giờ để đếm.","Đồng hồ ở quảng trường chạy lại."],
	"behemoth":["Nặng như cái nóng giữa trưa.","Bóng của bạn nằm gọn dưới chân."],
	"kirin":["Chạy hoài trên tuyết, không để lại dấu chân.","Ai đó ngủ trưa. Quạt quay đều."],
	"fox":["Chín cái đuôi, không cái nào thật.","Ve kêu."],
	"duelist":["Cũng từng đi tìm mặt trời, như bạn.","Cô ấy cất kiếm, ngồi xuống bậc thềm."],
	"titan":["Già hơn cả ban ngày.","Nắng xiên. Tan học."],
	"sky_wyvern":["Chiếm khoảng trời mà chim cần để bay về.","Chim về từng đàn."],
	"arachnid":["Giăng tơ kín cả hoàng hôn.","Hoàng hôn. Đỏ hơn bạn nhớ."],
	"eldritch":["Nhìn thấy mọi thứ, chỉ sợ bóng tối.","Trời tối. Cuối cùng cũng được tối."]
}
const EPILOGUE := ["Mặt trời lặn.","Lần đầu tiên sau rất lâu, có một buổi tối.",
	"Người ta tắt đèn, đi ngủ.","Mai trời lại sáng."]

static func index(id:String) -> int:
	return maxi(0,ORDER.find(id))

static func name_of(id:String) -> String:
	return NAMES[index(id)]

static func before(id:String) -> String:
	return LINES[id][0] if LINES.has(id) else ""

static func after(id:String) -> String:
	return LINES[id][1] if LINES.has(id) else ""

static func clock(ticks:int) -> String:
	var secs := float(ticks)/60.0
	if secs<60.0: return ("%.1f giây"%secs).replace(".",",")
	return "%d phút %02d giây"%[int(secs)/60,int(secs)%60]
