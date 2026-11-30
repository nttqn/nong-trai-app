// The twelve villagers of the order board: what each likes, how they help
// a close friend, and their story told one heart at a time. Rules are in
// farm_bond.dart; this file is only data.

/// How a villager helps from three hearts on (doubled at five).
enum Perk { bakery, pond, market, workshop, paddy, bed, tree, xp, animal, daily, order, trader }

const perkText = {
  Perk.bakery: 'Bếp làm bánh, bếp chè mứt nhanh hơn {p}%',
  Perk.pond: 'Ao cá cho thu hoạch nhanh hơn {p}%',
  Perk.market: 'Bán ở chợ được giá hơn {p}%',
  Perk.workshop: 'Mọi xưởng chế biến nhanh hơn {p}%',
  Perk.paddy: 'Ruộng lúa chín nhanh hơn {p}%',
  Perk.bed: 'Luống rau màu lớn nhanh hơn {p}%',
  Perk.tree: 'Cây ăn quả ra quả nhanh hơn {p}%',
  Perk.xp: '+{p}% kinh nghiệm',
  Perk.animal: 'Vật nuôi cho sản phẩm nhanh hơn {p}%',
  Perk.daily: 'Đơn đặc biệt thưởng thêm {p}% xu',
  Perk.order: 'Đơn hàng thưởng thêm {p}% xu',
  Perk.trader: 'Thương lái trả giá cao hơn {p}%',
};

class Villager {
  final String id, name, icon, job;

  /// Favourite goods, from early to late game.
  final List<String> likes;
  final Perk perk;

  /// Help at three hearts, in percent.
  final int pct;

  /// What they say at the door: asking, and bringing something.
  final String ask, bring;

  /// One story per heart.
  final List<String> stories;
  const Villager(this.id, this.name, this.icon, this.job, this.likes, this.perk, this.pct, this.ask, this.bring, this.stories);

  String perkLine(int hearts) => perkText[perk]!.replaceAll('{p}', '${hearts >= 5 ? pct * 2 : pct}');
}

Villager? villagerByName(String name) {
  for (final v in villagerList) {
    if (v.name == name) return v;
  }
  return null;
}

/// Names match [villagers] in defs.dart (orders keep the name).
const villagerList = <Villager>[
  Villager('ba_tu', 'Bà Tư', '👵', 'Thợ bánh của làng', ['thoc', 'gao', 'dau', 'nep', 'duong', 'com', 'nepcam'], Perk.bakery, 5,
      'Bà đang nhóm bếp mà thiếu ít đồ, nhà mình cho bà xin nhé?', 'Mẻ đầu bà để phần nhà mình đây, cất đi mà dùng.', [
    'Bà Tư dậy từ ba giờ sáng để nhóm lò. Bà bảo lửa rơm phải cháy đều thì bánh mới chín từ trong ra ngoài, vội là hỏng cả mẻ.',
    'Chiếc cối đá ở góc bếp là của hồi môn. Ngày bà về làm dâu, mẹ bà gánh nó qua hai con đò, vừa đi vừa dặn: "Có cối là có cái ăn".',
    'Năm đói, bà nấu cháo cám chia cho cả xóm. Đến giờ vẫn có người xa quê về, ghé nhà bà chỉ để gọi một tiếng "mẹ Tư".',
    'Bà có ba người con, ai cũng đi xa. Tết nào bà cũng gói thêm mấy cặp bánh chưng, vì "lỡ đâu đứa nào về muộn".',
    'Bà Tư trao cho bạn quyển sổ ghi công thức, chữ đã nhòe khói bếp. "Bà già rồi. Bánh của làng này, từ nay nhờ nhà mình giữ lấy."',
  ]),
  Villager('ong_sau', 'Ông Sáu', '🧓', 'Lão chài ven sông', ['thoc', 'caro', 'catram', 'nuocmam', 'chaca', 'luon'], Perk.pond, 4,
      'Hôm nay ông ra sông muộn mà nhà hết đồ. Cho ông xin ít nhé?', 'Sáng nay trúng mẻ, ông chia phần cho nhà mình.', [
    'Ông Sáu nhìn màu nước là biết hôm nay cá ở đâu. Hỏi bí quyết, ông chỉ cười: "Ngồi với sông sáu chục năm thì sông nó mách cho".',
    'Con thuyền của ông vá chín chỗ. Con cháu đòi mua thuyền mới, ông không chịu: thuyền này từng chở cả xóm chạy lụt.',
    'Trận lụt năm ấy, ông chèo suốt hai đêm đón người trên mái nhà. Người cuối cùng ông đón lên thuyền sau này thành bà Sáu.',
    'Bà Sáu mất đã mười năm. Chiều nào ông cũng thả một bông hoa xuống khúc sông trước cửa, rồi mới thu lưới về.',
    'Ông Sáu dạy bạn cách nghe nước: ghé tai vào mạn thuyền, cá quẫy chỗ nào thì động chỗ ấy. "Nghề này ông chỉ truyền cho người nhà thôi."',
  ]),
  Villager('co_lan', 'Cô Lan', '👩', 'Chủ sạp chợ quê', ['rau', 'chuoi', 'trung', 'cuc', 'mutcam', 'lua_to'], Perk.market, 3,
      'Sạp cô đang đông khách mà hết hàng, để lại cho cô ít nhé?', 'Chợ hôm nay còn ít hàng ngon, cô mang cho nhà mình.', [
    'Cô Lan nhớ mặt từng người mua. Ai thích chuối chín cây, ai hay mua chịu, cô nhớ hết mà chẳng cần ghi sổ.',
    'Hồi mới mở sạp, cô bị chê "trẻ quá, biết gì mà bán". Cô lẳng lặng cân đủ từng lạng suốt một năm, thế là khách kéo về.',
    'Quyển sổ nợ của cô có một trang bị xé. Đó là nợ của nhà bị cháy; cô bảo "giấy rách mất rồi, chẳng nhớ ai nợ gì".',
    'Cô từng có chỗ bán ở chợ phố, tiền gấp đôi. Đi được ba tháng thì về, vì "ở đấy chẳng ai hỏi hôm qua mình ốm hay khỏe".',
    'Cô Lan treo lên sạp tấm biển mới: hàng nhà bạn được bày ở chỗ đẹp nhất. "Hàng tốt thì phải nằm chỗ sáng."',
  ]),
  Villager('chu_bay', 'Chú Bảy', '👨‍🔧', 'Thợ mộc, thợ máy', ['ngo', 'khoai', 'banhda', 'nuocmia', 'mitsay', 'chieu'], Perk.workshop, 3,
      'Chú sửa máy cả buổi, đói quá. Nhà mình có gì cho chú xin?', 'Chú đi làm được biếu nhiều quá, chia cho nhà mình.', [
    'Cái gì hỏng vào tay chú Bảy cũng chạy lại. Trẻ con mang cả con quay sứt đến, chú cũng ngồi gọt cho bằng được.',
    'Chú học nghề từ năm mười hai tuổi. Món đầu tiên chú đóng là cái ghế ba chân; nó vẫn ở góc xưởng, chỉ mình chú dám ngồi.',
    'Cổng làng cũ đổ sau trận bão, chú dựng lại một mình trong chín ngày. Hỏi công, chú lấy đúng một ấm chè.',
    'Con trai chú không theo nghề mộc mà đi học kỹ sư. Chú buồn một hôm, rồi đóng cho con cái bàn học đẹp nhất đời mình.',
    'Chú Bảy đi một vòng quanh xưởng nhà bạn, siết lại từng con ốc. "Máy cũng như người, có người để ý thì nó bền."',
  ]),
  Villager('anh_hai', 'Anh Hai', '👨‍🌾', 'Thợ cày giỏi nhất làng', ['thoc', 'ngo', 'trung', 'xoi', 'gaotam', 'xoinepcam'], Perk.paddy, 4,
      'Sắp vào vụ cày, cho anh xin ít đồ mời anh em nhé?', 'Nhà anh được mùa, biếu nhà mình ăn lấy thảo.', [
    'Anh Hai cày thẳng đến mức đứng đầu bờ ngắm mà tưởng kẻ bằng thước. Anh bảo mắt phải nhìn gốc cây cuối ruộng, đừng nhìn lưỡi cày.',
    'Con trâu của anh tên là Mực. Trưa nào anh cũng cho nó đằm mình rồi mới ăn cơm: "Nó kéo cày trước, thì nó được nghỉ trước".',
    'Anh từng lên phố phụ hồ hai năm. Một đêm ngửi thấy mùi lúa từ chuyến xe chở rơm đi qua, sáng hôm sau anh xin về.',
    'Anh đang để dành tiền hỏi vợ. Hỏi cô nào thì anh đỏ mặt, nhưng cả làng đều thấy anh hay đi cày vòng qua ruộng rau nhà chị Ba.',
    'Anh Hai sang cày giúp bạn thửa ruộng khó nhất, từ tinh mơ đến tối mịt. "Anh em trong làng, vụ của nhà này cũng là vụ của nhà kia."',
  ]),
  Villager('chi_ba', 'Chị Ba', '👩‍🌾', 'Người trồng rau khéo tay', ['rau', 'khoai', 'lac', 'ot', 'tuongot', 'nghe'], Perk.bed, 4,
      'Chị định nấu bữa cho lũ trẻ, cho chị xin một ít được không?', 'Vườn chị hái không kịp, mang sang biếu nhà mình đây.', [
    'Luống rau của chị Ba lúc nào cũng xanh. Chị nói chuyện với rau mỗi sáng, ai cười thì chị bảo "rau nó thích nghe đấy".',
    'Chị chia hạt giống cho cả xóm, chỉ dặn một điều: cuối vụ nhớ để lại vài cây ra hoa, cho sang năm còn cái mà gieo.',
    'Ngày xưa chị đỗ trường sư phạm nhưng ở nhà chăm mẹ ốm. Giờ tối nào chị cũng kèm chữ cho lũ trẻ bên luống rau.',
    'Chị biết có người hay cày vòng qua ruộng nhà mình. Chị chẳng nói gì, chỉ để sẵn ấm nước vối ở bờ ruộng.',
    'Chị Ba trao cho bạn gói hạt giống cất kỹ trong chum. "Giống của mẹ chị. Trồng ở đất nhà mình, chị yên tâm."',
  ]),
  Villager('bac_nam', 'Bác Năm', '👴', 'Chủ vườn cây lâu năm', ['rau', 'chuoi', 'xoai', 'buoi', 'hongsay', 'camvinh'], Perk.tree, 4,
      'Các cháu về chơi đông quá, cho bác xin ít đồ đãi chúng nó nhé?', 'Vườn bác sai quá, bác mang cho nhà mình một ít.', [
    'Bác Năm biết tuổi từng cây trong vườn. Cây bưởi già nhất trồng năm bác sinh, nên bác gọi nó là "anh cả".',
    'Mỗi đứa cháu ra đời, bác trồng một cây. Vườn bác giờ có mười một cây trẻ, mỗi cây buộc một dải vải màu.',
    'Có người trả giá cao đòi mua đất vườn làm nhà nghỉ. Bác rót chè mời khách rồi bảo: "Cây nó không biết dọn nhà đâu chú ạ".',
    'Năm rét đậm, bác thức trắng đốt rơm sưởi cho vườn. Cây sống cả, còn bác ốm mất nửa tháng mà vẫn cười.',
    'Bác Năm chiết cho bạn một cành từ cây "anh cả". "Cây này chưa cho ai cành nào. Nhà mình trồng, coi như hai nhà có họ."',
  ]),
  Villager('thay_minh', 'Thầy Minh', '👨‍🏫', 'Thầy giáo làng', ['trung', 'khoai', 'lac', 'chekho', 'banhdauxanh', 'chemat'], Perk.xp, 4,
      'Lớp thầy có mấy em đến lớp bụng đói, nhà mình giúp thầy nhé?', 'Học trò cũ về thăm biếu nhiều quá, thầy chia cho nhà mình.', [
    'Thầy Minh dạy ở làng đã hai mươi bảy năm. Lớp thầy có em là con của học trò cũ, và thầy vẫn gọi nhầm tên con bằng tên bố.',
    'Xe đạp của thầy có cái giỏ rất to. Ngày mưa, trong giỏ không phải sách mà là dép của lũ trẻ lội suối.',
    'Có năm lũ cuốn mất trường, thầy dạy ngay ở sân đình. Bảng là cánh cửa, phấn là gạch non, mà năm ấy cả lớp lên lớp đủ.',
    'Thầy được mời lên huyện làm quản lý ba lần. Lần nào thầy cũng xin hoãn một năm, "cho xong khóa này đã".',
    'Thầy Minh tặng bạn cuốn sổ chép tay về đất, nước và thời tiết của làng suốt hai mươi bảy năm. "Đây là bài học dài nhất thầy từng soạn."',
  ]),
  Villager('co_hoa', 'Cô Hoa', '👩‍⚕️', 'Cán bộ thú y', ['ngo', 'trung', 'trungvit', 'sua', 'suade', 'phomai'], Perk.animal, 4,
      'Cô trực cả đêm đỡ đẻ cho đàn lợn, cho cô xin ít đồ bồi dưỡng nhé?', 'Bà con biếu cô nhiều quá, cô chia bớt cho nhà mình.', [
    'Cô Hoa nghe tiếng gà là biết con nào ốm. Cô đi hết bốn mươi nhà trong làng chỉ với một cái túi vải và đôi ủng.',
    'Con chó mù ở trạm là do cô nhặt về. Nó thuộc đường từng nhà, nên có hôm nó lại dẫn cô đi.',
    'Năm dịch, cô ở luôn trong chuồng ba tuần không về nhà. Cả làng chỉ mất hai con gà, và cô vẫn nhớ chúng là gà nhà ai.',
    'Hồi nhỏ cô sợ bò. Cô bảo sợ thì càng phải học cho hiểu, hiểu rồi thì thương, thương rồi thì hết sợ.',
    'Cô Hoa đặt tên cho từng con vật nuôi nhà bạn và ghi vào sổ của trạm. "Có tên rồi thì cô phải chăm như người nhà thôi."',
  ]),
  Villager('truong_thon', 'Ông Trưởng thôn', '👨‍💼', 'Người lo việc chung', ['thoc', 'gao', 'thit', 'banhchung', 'hongsay', 'cakho'], Perk.daily, 5,
      'Chiều nay làng họp, thiếu ít đồ tiếp khách. Nhà mình góp giúp nhé?', 'Làng có phần cho các hộ chăm làm, tôi mang tới đây.', [
    'Ông Trưởng thôn có cái loa tay đã rè. Ông không thay, vì "nghe tiếng rè là bà con biết ngay tôi gọi".',
    'Ông đi bộ kiểm tra đường làng mỗi sáng và nhặt từng hòn gạch. Đôi dép của ông mòn vẹt một bên vì hay đi sát rãnh nước.',
    'Ngày vận động làm đường, ông là người đầu tiên phá tường nhà mình lùi vào hai mét. Hôm sau cả xóm cùng phá theo.',
    'Ông mơ làng có sân cho trẻ con đá bóng từ khi còn trẻ. Ông vẽ cái sân ấy lên mặt sau tờ lịch, treo suốt ba mươi năm.',
    'Ông Trưởng thôn mời bạn đánh hồi trống khai hội. "Tiếng trống này phải để người làng tin nhất gióng lên."',
  ]),
  Villager('be_na', 'Bé Na', '👧', 'Cô bé hay chạy việc vặt', ['ngo', 'chuoi', 'khoai', 'keolac', 'sinhto', 'suachuanepcam'], Perk.order, 2,
      'Bạn con đến chơi mà nhà hết quà rồi, cho con xin một ít nha!', 'Con để dành phần cho nhà mình đó!', [
    'Bé Na chạy nhanh nhất xóm. Nhờ ai chuyển lời thì lâu, nhờ bé thì chưa nói hết câu bé đã ở cổng nhà bên.',
    'Trong túi áo bé lúc nào cũng có ba thứ: viên bi, hạt bưởi phơi khô và mẩu giấy ghi "điều ước số một".',
    'Bố mẹ bé đi làm xa, bé ở với bà. Chiều nào bé cũng ra cổng làng ngồi một lúc, bảo là "con chờ gió mát".',
    'Bé bỏ ống được một ít tiền. Bé hỏi bạn: từng này đã đủ mua vé xe cho cả bố và mẹ chưa?',
    'Bố mẹ bé về làng ở hẳn. Bé chạy một mạch sang nhà bạn, giơ mẩu giấy "điều ước số một" đã được gạch đi.',
  ]),
  Villager('chu_tam', 'Chú Tám', '🧔', 'Người lái đò', ['rau', 'khoai', 'catram', 'tuongot', 'chemat', 'chaoluon'], Perk.trader, 4,
      'Chuyến này chú đi dài ngày, xin nhà mình ít đồ mang theo nhé?', 'Ghe dưới xuôi gửi chú mấy món, chú chia cho nhà mình.', [
    'Chú Tám thuộc mọi bến từ làng ra cửa sông. Chú đếm đường bằng câu hò: hết bảy câu là tới chợ, hết hai mươi là tới phố.',
    'Chú không lấy tiền đò của học sinh. Chú bảo hồi nhỏ chú phải bỏ học vì không có đò qua sông.',
    'Cái đèn bão trên mũi đò chưa tắt đêm nào. Có lần nhờ nó mà ba chiếc ghe lạc trong sương tìm được bờ.',
    'Từ khi làng có cầu, khách đi đò thưa dần. Chú buồn chút thôi, rồi sơn lại đò: "Cầu thì nhanh, nhưng đò thì có chuyện để kể".',
    'Chú Tám giới thiệu bạn với các lái buôn quen: "Đây là người nhà tôi". Từ đó ghe nào cập bến cũng trả giá tử tế hơn.',
  ]),
];
