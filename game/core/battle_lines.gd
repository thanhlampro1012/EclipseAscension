extends RefCounted

# Lời nói trong trận. Ngắn, vì người chơi đang bận tay.
const HERO_ULT_LINES := [
	"Sáng lên đi!",
	"Một nhát thôi.",
	"Từ trên cao này.",
	"Vỡ ra nào.",
	"Lạnh một chút nhé.",
	"Nóng đấy!",
	"Nhắm mắt lại.",
	"Tối rồi."
]

const SWAP_LINES := ["Để tôi.","Tránh ra nào.","Tới lượt em!","...","Nghỉ chút đi.","Nhường tôi!","Em đây!","Đứng sau tôi."]

const ART_LINES := {
	"parry": "Lấy được rồi!",
	"perfect": "Hụt nhé."
}

const FINISH_LINE := "Xong rồi. Nghỉ đi."

const BOSS_INTRO_LINES := {
	"knight": "Quay về đi. Hôm nay cũng không có bình minh đâu.",
	"dragon": "Lại một đứa tới phá giấc ngủ của ta.",
	"empress": "Khẽ thôi. Gương nứt bây giờ.",
	"shogun": "Ngươi tới muộn. Cả trận chiến ấy cũng muộn.",
	"archon": "Ta đếm từng vì sao. Đừng làm ta quên số.",
	"storm": "Cứ để trời mưa.",
	"construct": "Mười một giờ. Mười một giờ. Mười một giờ.",
	"behemoth": "Đứng yên giữa trưa thì ai cũng thành đá.",
	"kirin": "Bắt được ta thì ta trả.",
	"fox": "Đoán xem ta đang ở đâu nào.",
	"duelist": "Tôi cũng từng đứng đúng chỗ của bạn.",
	"titan": "Ta nhớ hồi chưa có mặt trời. Yên tĩnh hơn.",
	"sky_wyvern": "Bầu trời này của ta. Cả khúc chiều này nữa.",
	"arachnid": "Đi thêm bước nữa là dính tơ đấy.",
	"eldritch": "Đừng tắt đèn. Xin đừng tắt đèn."
}

const BOSS_SHIFT_LINES := {
	"knight": "Ta đã hứa sẽ đứng đây. Ta không nhớ hứa với ai.",
	"dragon": "Lò cháy lại rồi. Thấy chưa, tại ngươi đấy.",
	"empress": "Ngươi làm xước nó rồi!",
	"shogun": "Đúng rồi. Phải đau thế này mới là đánh trận.",
	"archon": "Quên mất rồi. Lại phải đếm từ đầu.",
	"storm": "Mưa to nữa lên!",
	"construct": "Lỗi. Lỗi. Mười một giờ.",
	"behemoth": "Đá cũng biết nóng.",
	"kirin": "Nhanh hơn đi!",
	"fox": "Ừ, giỏi. Giờ ta không đùa nữa.",
	"duelist": "Đánh hay lắm. Đừng nương tay với tôi.",
	"titan": "Ồn quá.",
	"sky_wyvern": "Xuống đây thì ngươi cũng chẳng yên đâu!",
	"arachnid": "Dệt cả năm mới được, ngươi phá trong một lúc.",
	"eldritch": "Tối quá. Ta không thấy gì nữa."
}
