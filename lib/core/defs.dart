// Static game content: items, crops, animals, fish, trees, recipes,
// buildings and village projects. Everything the farm logic and the
// renderer look up by id lives here.

import 'dart:math' as math;
import 'dart:ui' show Color;

class ItemDef {
  final String id, name, icon;
  final int price; // base market price in xu
  final Color color; // badge colour behind the icon
  const ItemDef(this.id, this.name, this.icon, this.price, this.color);
}

const items = <String, ItemDef>{
  // field crops
  'thoc': ItemDef('thoc', 'Thóc', '🌾', 3, Color(0xFFE8C766)),
  'rom': ItemDef('rom', 'Rơm', '🌾', 2, Color(0xFFC9A55A)),
  'rau': ItemDef('rau', 'Rau muống', '🥬', 5, Color(0xFF7CC46A)),
  'ngo': ItemDef('ngo', 'Ngô', '🌽', 9, Color(0xFFF2D04E)),
  'khoai': ItemDef('khoai', 'Khoai lang', '🍠', 14, Color(0xFFB0577A)),
  'lac': ItemDef('lac', 'Lạc', '🥜', 20, Color(0xFFD9A066)),
  'dau': ItemDef('dau', 'Đậu xanh', '🫛', 25, Color(0xFF8BC34A)),
  'nep': ItemDef('nep', 'Thóc nếp', '🌾', 22, Color(0xFFF5E2A8)),
  'mia': ItemDef('mia', 'Mía', '🎋', 40, Color(0xFF9C5FB5)),
  'ot': ItemDef('ot', 'Ớt', '🌶️', 34, Color(0xFFE5533D)),
  'dua': ItemDef('dua', 'Dưa hấu', '🍉', 62, Color(0xFF4CAF50)),
  'cuc': ItemDef('cuc', 'Hoa cúc', '🌼', 78, Color(0xFFFFC93C)),
  'dautuong': ItemDef('dautuong', 'Đậu tương', '🫘', 30, Color(0xFFE6C77A)),
  'che': ItemDef('che', 'Chè búp', '🍃', 45, Color(0xFF6BAA45)),
  'thoctam': ItemDef('thoctam', 'Thóc tám thơm', '🌾', 26, Color(0xFFF0D98A)),
  // cấp 31+
  'nghe': ItemDef('nghe', 'Củ nghệ', '🫚', 52, Color(0xFFF9A825)),
  'la_dau': ItemDef('la_dau', 'Lá dâu tằm', '🌿', 30, Color(0xFF8BC34A)),
  'coi': ItemDef('coi', 'Cói', '🌾', 55, Color(0xFFB5C46A)),
  'nepcam': ItemDef('nepcam', 'Thóc nếp cẩm', '🌾', 70, Color(0xFF7E57C2)),
  // cù lao
  'hatsen': ItemDef('hatsen', 'Hạt sen', '🪷', 48, Color(0xFFF8BBD0)),
  // animals
  'trung': ItemDef('trung', 'Trứng gà', '🥚', 12, Color(0xFFF3E3C3)),
  'trungvit': ItemDef('trungvit', 'Trứng vịt', '🥚', 18, Color(0xFFB9DCD2)),
  'thit': ItemDef('thit', 'Thịt lợn', '🥩', 70, Color(0xFFF08A8A)),
  'sua': ItemDef('sua', 'Sữa bò', '🥛', 55, Color(0xFFE3EEF7)),
  'phan': ItemDef('phan', 'Phân chuồng', '💩', 30, Color(0xFF8D6E4C)),
  'suade': ItemDef('suade', 'Sữa dê', '🍼', 75, Color(0xFFF1F1E6)),
  'matong': ItemDef('matong', 'Mật ong', '🍯', 120, Color(0xFFFFB300)),
  'ken': ItemDef('ken', 'Kén tằm', '🐛', 90, Color(0xFFFFF59D)),
  // 1.19: meat a pen sometimes gives along with its product (see meatOf)
  'thitga': ItemDef('thitga', 'Thịt gà', '🍗', 45, Color(0xFFF5C49A)),
  'thitvit': ItemDef('thitvit', 'Thịt vịt', '🍗', 60, Color(0xFFE8A97E)),
  'thittrau': ItemDef('thittrau', 'Thịt trâu', '🥩', 95, Color(0xFFC0645A)),
  'thitbo': ItemDef('thitbo', 'Thịt bò', '🥩', 100, Color(0xFFD9735F)),
  // fish
  'caro': ItemDef('caro', 'Cá rô phi', '🐟', 16, Color(0xFF7FB3D5)),
  'catram': ItemDef('catram', 'Cá trắm', '🐟', 30, Color(0xFF5D8AA8)),
  'cachep': ItemDef('cachep', 'Cá chép', '🐠', 48, Color(0xFFF0A040)),
  'tom': ItemDef('tom', 'Tôm càng', '🦐', 70, Color(0xFFF07860)),
  'luon': ItemDef('luon', 'Lươn đồng', '🐍', 90, Color(0xFFA1887F)),
  'caqua': ItemDef('caqua', 'Cá quả', '🐟', 110, Color(0xFF607D8B)),
  // bè cá on the cù lao
  'dieuhong': ItemDef('dieuhong', 'Cá điêu hồng', '🐟', 55, Color(0xFFFF8A80)),
  'catra': ItemDef('catra', 'Cá tra', '🐟', 80, Color(0xFF90A4AE)),
  // 1.19.0: more fish (review: four rafts of two fish were not enough)
  'cache': ItemDef('cache', 'Cá trê', '🐟', 75, Color(0xFF6D6A5C)),
  'ech': ItemDef('ech', 'Ếch đồng', '🐸', 140, Color(0xFF8BC34A)),
  'cabasa': ItemDef('cabasa', 'Cá basa', '🐟', 95, Color(0xFFCFD8DC)),
  'calang': ItemDef('calang', 'Cá lăng', '🐟', 125, Color(0xFFBCAAA4)),
  // fruit
  'chuoi': ItemDef('chuoi', 'Chuối', '🍌', 15, Color(0xFFFFE066)),
  'xoai': ItemDef('xoai', 'Xoài', '🥭', 32, Color(0xFFFFB347)),
  'dua_xiem': ItemDef('dua_xiem', 'Dừa', '🥥', 40, Color(0xFFA1887F)),
  'buoi': ItemDef('buoi', 'Bưởi', '🍈', 55, Color(0xFFC5E1A5)),
  'vai': ItemDef('vai', 'Vải thiều', '🍒', 70, Color(0xFFE57373)),
  'nhan': ItemDef('nhan', 'Nhãn lồng', '🌰', 95, Color(0xFFC8A165)),
  'hong': ItemDef('hong', 'Hồng', '🟠', 85, Color(0xFFFF8A3D)),
  'camvinh': ItemDef('camvinh', 'Cam', '🍊', 100, Color(0xFFFFA726)),
  'mit': ItemDef('mit', 'Mít', '🍈', 125, Color(0xFFCDDC39)),
  'cau': ItemDef('cau', 'Quả cau', '🫒', 150, Color(0xFF9CCC65)),
  'chomchom': ItemDef('chomchom', 'Chôm chôm', '🍒', 92, Color(0xFFEF5350)),
  'thanhlong': ItemDef('thanhlong', 'Thanh long', '🐉', 105, Color(0xFFEC407A)),
  'mangcut': ItemDef('mangcut', 'Măng cụt', '🟣', 125, Color(0xFF7B1FA2)),
  'saurieng': ItemDef('saurieng', 'Sầu riêng', '🍈', 170, Color(0xFF9E9D24)),
  // processed
  'gao': ItemDef('gao', 'Gạo', '🍚', 14, Color(0xFFFFFFFF)),
  'cam': ItemDef('cam', 'Cám', '🟫', 5, Color(0xFFBCAAA4)),
  'banhda': ItemDef('banhda', 'Bánh đa', '🫓', 40, Color(0xFFF5DEB3)),
  'xoi': ItemDef('xoi', 'Xôi lạc', '🍙', 95, Color(0xFFFFF3D6)),
  'banhchung': ItemDef('banhchung', 'Bánh chưng', '🟩', 280, Color(0xFF66BB6A)),
  'banhngo': ItemDef('banhngo', 'Bánh ngô', '🥮', 120, Color(0xFFFFD54F)),
  'nuocmia': ItemDef('nuocmia', 'Nước mía', '🧃', 100, Color(0xFFDCE775)),
  'duong': ItemDef('duong', 'Đường', '🍬', 140, Color(0xFFF8BBD0)),
  'keolac': ItemDef('keolac', 'Kẹo lạc', '🍫', 230, Color(0xFFBF8F5E)),
  'nuocmam': ItemDef('nuocmam', 'Nước mắm', '🍶', 110, Color(0xFFC08B4B)),
  'tuongot': ItemDef('tuongot', 'Tương ớt', '🥫', 260, Color(0xFFD84315)),
  'chaca': ItemDef('chaca', 'Chả cá', '🍥', 150, Color(0xFFFFCC80)),
  'sinhto': ItemDef('sinhto', 'Sinh tố xoài', '🥤', 150, Color(0xFFFFB74D)),
  'dauphu': ItemDef('dauphu', 'Đậu phụ', '⬜', 130, Color(0xFFFFF8E1)),
  'suadaunanh': ItemDef('suadaunanh', 'Sữa đậu nành', '🥛', 240, Color(0xFFFFECB3)),
  'phomai': ItemDef('phomai', 'Phô mai dê', '🧀', 320, Color(0xFFFFE082)),
  'chekho': ItemDef('chekho', 'Chè khô', '🍵', 190, Color(0xFF8BAA5A)),
  'chemat': ItemDef('chemat', 'Trà mật ong', '🧋', 400, Color(0xFFD7A54B)),
  'hongsay': ItemDef('hongsay', 'Hồng sấy', '🍊', 340, Color(0xFFE67E22)),
  'gaotam': ItemDef('gaotam', 'Gạo tám thơm', '🍚', 105, Color(0xFFFFFDF5)),
  'com': ItemDef('com', 'Cốm làng Vòng', '🟢', 110, Color(0xFFA5D66B)),
  'banhdauxanh': ItemDef('banhdauxanh', 'Bánh đậu xanh', '🟨', 300, Color(0xFFFFE57F)),
  'banhcom': ItemDef('banhcom', 'Bánh cốm', '🟩', 460, Color(0xFF7CB342)),
  // cấp 31+
  'tinhbotnghe': ItemDef('tinhbotnghe', 'Tinh bột nghệ', '🟡', 200, Color(0xFFFFCA28)),
  'to': ItemDef('to', 'Tơ tằm', '🧶', 330, Color(0xFFFFF8E1)),
  'chieu': ItemDef('chieu', 'Chiếu cói', '🧺', 300, Color(0xFFD7C27A)),
  'lua_to': ItemDef('lua_to', 'Tấm lụa', '🧣', 820, Color(0xFFE57373)),
  'chaoluon': ItemDef('chaoluon', 'Cháo lươn', '🥣', 330, Color(0xFFFFE0B2)),
  'mutcam': ItemDef('mutcam', 'Mứt cam', '🍬', 600, Color(0xFFFF9800)),
  'nghematong': ItemDef('nghematong', 'Nghệ mật ong', '🫙', 580, Color(0xFFFFB300)),
  'mitsay': ItemDef('mitsay', 'Mít sấy', '🟨', 520, Color(0xFFFFD54F)),
  'xoinepcam': ItemDef('xoinepcam', 'Xôi nếp cẩm', '🍙', 380, Color(0xFF9575CD)),
  'suachuanepcam': ItemDef('suachuanepcam', 'Sữa chua nếp cẩm', '🍧', 450, Color(0xFFB39DDB)),
  'cakho': ItemDef('cakho', 'Cá kho tộ', '🍲', 620, Color(0xFF8D6E63)),
  'trap_cuoi': ItemDef('trap_cuoi', 'Tráp ăn hỏi', '🎁', 2500, Color(0xFFD32F2F)),
  // 1.15: dishes for produce that had none (a player's review)
  'banhkhoai': ItemDef('banhkhoai', 'Bánh khoai', '🥞', 65, Color(0xFFE0A458)),
  'banhchuoi': ItemDef('banhchuoi', 'Bánh chuối', '🍮', 95, Color(0xFFFFE082)),
  'nomrau': ItemDef('nomrau', 'Nộm rau muống', '🥗', 90, Color(0xFF9CCC65)),
  'trungmuoi': ItemDef('trungmuoi', 'Trứng vịt muối', '🥚', 110, Color(0xFFB0BEC5)),
  'nuocduahau': ItemDef('nuocduahau', 'Nước ép dưa hấu', '🍹', 175, Color(0xFFEF5350)),
  'ruocca': ItemDef('ruocca', 'Ruốc cá chép', '🍲', 210, Color(0xFFE6B87A)),
  'chebuoi': ItemDef('chebuoi', 'Chè bưởi', '🍧', 380, Color(0xFFE6EE9C)),
  'tomchua': ItemDef('tomchua', 'Tôm chua', '🍤', 350, Color(0xFFFF8A65)),
  'tracuc': ItemDef('tracuc', 'Trà hoa cúc', '🍵', 320, Color(0xFFFFD54F)),
  'vaisay': ItemDef('vaisay', 'Vải sấy', '🟤', 300, Color(0xFFBC6C5A)),
  'longnhan': ItemDef('longnhan', 'Long nhãn', '🫘', 390, Color(0xFFD7A86E)),
  // cù lao
  'keodua': ItemDef('keodua', 'Kẹo dừa', '🍬', 375, Color(0xFFEFE0C0)),
  'chomchomngam': ItemDef('chomchomngam', 'Chôm chôm ngâm', '🫙', 385, Color(0xFFFFAB91)),
  'mutsen': ItemDef('mutsen', 'Mứt sen', '🍡', 400, Color(0xFFFFF3E0)),
  'nuocthanhlong': ItemDef('nuocthanhlong', 'Nước thanh long', '🧃', 300, Color(0xFFF06292)),
  'chesen': ItemDef('chesen', 'Chè sen long nhãn', '🥣', 660, Color(0xFFFFE0B2)),
  // a player's review: Xưởng đậu phụ and Bếp chè mứt made only three each
  'tuongban': ItemDef('tuongban', 'Tương Bần', '🫙', 195, Color(0xFFBCAAA4)),
  'dauphunhoithit': ItemDef('dauphunhoithit', 'Đậu phụ nhồi thịt', '🍲', 390, Color(0xFFFFCC80)),
  'suachuade': ItemDef('suachuade', 'Sữa chua dê', '🥛', 530, Color(0xFFF5F5F5)),
  'chengo': ItemDef('chengo', 'Chè ngô', '🌽', 320, Color(0xFFFFF176)),
  'chechuoi': ItemDef('chechuoi', 'Chè chuối', '🍌', 350, Color(0xFFFFF9C4)),
  'banhflan': ItemDef('banhflan', 'Bánh flan', '🍮', 430, Color(0xFFFFE082)),
  // cù lao, bản B: Bếp miệt vườn, and three dishes for the big farms
  'laucadieuhong': ItemDef('laucadieuhong', 'Lẩu cá điêu hồng', '🍲', 360, Color(0xFFFFAB91)),
  'goimangcut': ItemDef('goimangcut', 'Gỏi măng cụt', '🥗', 540, Color(0xFFCE93D8)),
  'khocatra': ItemDef('khocatra', 'Khô cá tra', '🐟', 345, Color(0xFFD7B98E)),
  'kemsaurieng': ItemDef('kemsaurieng', 'Kem sầu riêng', '🍨', 820, Color(0xFFFFF59D)),
  'banhpia': ItemDef('banhpia', 'Bánh pía', '🥮', 470, Color(0xFFFFE0B2)),
  'banhtet': ItemDef('banhtet', 'Bánh tét lá cẩm', '🟪', 465, Color(0xFF9575CD)),
  'laumam': ItemDef('laumam', 'Lẩu mắm miền Tây', '🍲', 800, Color(0xFFA1887F)),
  'gioqua': ItemDef('gioqua', 'Giỏ quà miệt vườn', '🧺', 2280, Color(0xFFFFB74D)),
  // 1.19: Gác bếp
  'lapxuong': ItemDef('lapxuong', 'Lạp xưởng gác bếp', '🌭', 520, Color(0xFFC62828)),
  'khoga': ItemDef('khoga', 'Khô gà lá chanh', '🍗', 190, Color(0xFFFFB74D)),
  'thittraugacbep': ItemDef('thittraugacbep', 'Thịt trâu gác bếp', '🥩', 390, Color(0xFF8D4A3A)),
  'khobo': ItemDef('khobo', 'Khô bò', '🥩', 560, Color(0xFFB5452F)),
  'vitnauchao': ItemDef('vitnauchao', 'Vịt nấu chao', '🍲', 380, Color(0xFFE6A15C)),
  // 1.19.0: dishes of the new fish
  'catrenuong': ItemDef('catrenuong', 'Cá trê nướng', '🐟', 370, Color(0xFF8D6E63)),
  'canhchuabasa': ItemDef('canhchuabasa', 'Canh chua cá basa', '🍲', 340, Color(0xFFFFCC80)),
  'echxaosaot': ItemDef('echxaosaot', 'Ếch xào sả ớt', '🍛', 690, Color(0xFFDCE775)),
  'laucalang': ItemDef('laucalang', 'Lẩu cá lăng', '🍲', 780, Color(0xFFFFAB91)),
};

ItemDef item(String id) => items[id]!;

/// Kho tabs (a player's review: cakes with cakes, eggs with eggs).
enum ItemGroup { crop, animal, fish, fruit, food }

extension ItemGroupInfo on ItemGroup {
  String get label => switch (this) {
        ItemGroup.crop => '🌾 Lúa & rau màu',
        ItemGroup.animal => '🥚 Vật nuôi',
        ItemGroup.fish => '🐟 Thủy sản',
        ItemGroup.fruit => '🍊 Trái cây',
        ItemGroup.food => '🍰 Chế biến',
      };
}

/// [items] is written in groups; each group starts at one of these ids and
/// runs to the next (items added later go at the end of their group).
const _groupStarts = {'thoc': ItemGroup.crop, 'trung': ItemGroup.animal, 'caro': ItemGroup.fish,
    'chuoi': ItemGroup.fruit, 'gao': ItemGroup.food};

final Map<String, ItemGroup> _groupOf = () {
  final m = <String, ItemGroup>{};
  var g = ItemGroup.crop;
  for (final id in items.keys) {
    g = _groupStarts[id] ?? g;
    m[id] = g;
  }
  return m;
}();

ItemGroup itemGroup(String id) => _groupOf[id] ?? ItemGroup.food;

/// Which kind of plot a crop grows on.
enum Plot { paddy, bed }

class CropDef {
  final String id, name;
  final Plot plot;
  final int level, seconds, seed, yield, xp;
  final String product;
  final String? bonus; // extra item on harvest (rơm from rice)
  const CropDef(this.id, this.name, this.plot, this.level, this.seconds,
      this.seed, this.product, this.yield, this.xp, {this.bonus});
}

const crops = <String, CropDef>{
  'lua': CropDef('lua', 'Lúa', Plot.paddy, 1, 120, 1, 'thoc', 2, 1, bonus: 'rom'),
  'rau': CropDef('rau', 'Rau muống', Plot.bed, 1, 240, 2, 'rau', 2, 1),
  'ngo': CropDef('ngo', 'Ngô', Plot.bed, 2, 480, 4, 'ngo', 2, 2),
  'khoai': CropDef('khoai', 'Khoai lang', Plot.bed, 3, 900, 6, 'khoai', 2, 3),
  'lac': CropDef('lac', 'Lạc', Plot.bed, 5, 1500, 8, 'lac', 2, 4),
  'dau': CropDef('dau', 'Đậu xanh', Plot.bed, 6, 2100, 10, 'dau', 2, 5),
  'nep': CropDef('nep', 'Lúa nếp', Plot.paddy, 7, 1800, 8, 'nep', 2, 5, bonus: 'rom'),
  'mia': CropDef('mia', 'Mía', Plot.bed, 9, 3600, 15, 'mia', 2, 7),
  'ot': CropDef('ot', 'Ớt', Plot.bed, 11, 2700, 12, 'ot', 2, 6),
  'dua': CropDef('dua', 'Dưa hấu', Plot.bed, 13, 5400, 20, 'dua', 2, 9),
  'cuc': CropDef('cuc', 'Hoa cúc', Plot.bed, 15, 7200, 25, 'cuc', 2, 11),
  'dautuong': CropDef('dautuong', 'Đậu tương', Plot.bed, 20, 3600, 18, 'dautuong', 2, 9),
  'che': CropDef('che', 'Chè', Plot.bed, 22, 6000, 22, 'che', 2, 12),
  'tam': CropDef('tam', 'Lúa tám thơm', Plot.paddy, 25, 4800, 20, 'thoctam', 2, 11, bonus: 'rom'),
  'nghe': CropDef('nghe', 'Nghệ', Plot.bed, 31, 5400, 24, 'nghe', 2, 12),
  'dau_tam': CropDef('dau_tam', 'Dâu tằm', Plot.bed, 32, 3600, 15, 'la_dau', 2, 8),
  'coi': CropDef('coi', 'Cói', Plot.paddy, 34, 6000, 25, 'coi', 2, 13),
  // only on the cù lao (farm_far.dart)
  'hoasen': CropDef('hoasen', 'Sen', Plot.bed, 27, 5760, 24, 'hatsen', 2, 12),
  'nep_cam': CropDef('nep_cam', 'Lúa nếp cẩm', Plot.paddy, 38, 7200, 30, 'nepcam', 2, 16, bonus: 'rom'),
};

class TreeDef {
  final String id, name, product;
  final int level, cost, seconds, yield, xp;
  const TreeDef(this.id, this.name, this.level, this.cost, this.seconds,
      this.product, this.yield, this.xp);
}

const trees = <String, TreeDef>{
  'cay_chuoi': TreeDef('cay_chuoi', 'Cây chuối', 4, 150, 1800, 'chuoi', 3, 3),
  'cay_xoai': TreeDef('cay_xoai', 'Cây xoài', 8, 400, 3600, 'xoai', 3, 5),
  'cay_dua': TreeDef('cay_dua', 'Cây dừa', 11, 650, 5400, 'dua_xiem', 3, 7),
  'cay_buoi': TreeDef('cay_buoi', 'Cây bưởi', 14, 900, 7200, 'buoi', 3, 9),
  'cay_vai': TreeDef('cay_vai', 'Cây vải', 17, 1300, 9000, 'vai', 3, 11),
  'cay_nhan': TreeDef('cay_nhan', 'Cây nhãn', 23, 1800, 10800, 'nhan', 3, 13),
  'cay_hong': TreeDef('cay_hong', 'Cây hồng', 27, 2400, 12600, 'hong', 3, 15),
  // only on the cù lao (farm_far.dart)
  'cay_chomchom': TreeDef('cay_chomchom', 'Cây chôm chôm', 25, 2300, 11520, 'chomchom', 3, 14),
  'cay_thanhlong': TreeDef('cay_thanhlong', 'Cây thanh long', 28, 2700, 12960, 'thanhlong', 3, 15),
  'cay_mangcut': TreeDef('cay_mangcut', 'Cây măng cụt', 31, 3200, 15300, 'mangcut', 3, 17),
  'cay_saurieng': TreeDef('cay_saurieng', 'Cây sầu riêng', 36, 4500, 19800, 'saurieng', 3, 21),
  'cay_cam': TreeDef('cay_cam', 'Cây cam', 33, 3000, 14400, 'camvinh', 3, 17),
  'cay_mit': TreeDef('cay_mit', 'Cây mít', 36, 3800, 16200, 'mit', 3, 20),
  'cay_cau': TreeDef('cay_cau', 'Cây cau', 40, 5000, 18000, 'cau', 3, 22),
};

class AnimalDef {
  final String id, name, pen, feed, product;
  final int level, price, seconds, maxCount, xp;
  const AnimalDef(this.id, this.name, this.pen, this.level, this.price,
      this.feed, this.product, this.seconds, this.maxCount, this.xp);
}

const animals = <String, AnimalDef>{
  'ga': AnimalDef('ga', 'Gà', 'chuong_ga', 2, 30, 'thoc', 'trung', 600, 6, 1),
  'vit': AnimalDef('vit', 'Vịt', 'chuong_vit', 6, 60, 'thoc', 'trungvit', 1200, 6, 2),
  'lon': AnimalDef('lon', 'Lợn', 'chuong_lon', 8, 150, 'cam', 'thit', 3600, 4, 6),
  'bo': AnimalDef('bo', 'Bò sữa', 'chuong_bo', 12, 300, 'rom', 'sua', 2700, 4, 5),
  'trau': AnimalDef('trau', 'Trâu', 'chuong_trau', 10, 250, 'rom', 'phan', 2400, 3, 4),
  'de': AnimalDef('de', 'Dê', 'chuong_de', 21, 400, 'rau', 'suade', 3000, 4, 7),
  'ong': AnimalDef('ong', 'Đàn ong', 'vuon_ong', 24, 500, 'cuc', 'matong', 3600, 3, 9),
  'tamto': AnimalDef('tamto', 'Nong tằm', 'nha_tam', 32, 600, 'la_dau', 'ken', 3000, 4, 10),
};

AnimalDef? animalForPen(String pen) {
  for (final a in animals.values) {
    if (a.pen == pen) return a;
  }
  return null;
}

class FishDef {
  final String id, name, product;
  final int level, fry, seconds, yield, xp;
  const FishDef(this.id, this.name, this.level, this.fry, this.seconds,
      this.product, this.yield, this.xp);
}

const fishes = <String, FishDef>{
  'caro': FishDef('caro', 'Cá rô phi', 4, 20, 1800, 'caro', 4, 3),
  'catram': FishDef('catram', 'Cá trắm', 9, 45, 3600, 'catram', 4, 6),
  'cachep': FishDef('cachep', 'Cá chép', 13, 80, 5400, 'cachep', 4, 9),
  'tom': FishDef('tom', 'Tôm càng', 17, 120, 7200, 'tom', 4, 12),
  'luon': FishDef('luon', 'Lươn đồng', 35, 160, 9000, 'luon', 4, 15),
  'caqua': FishDef('caqua', 'Cá quả', 41, 200, 10800, 'caqua', 4, 18),
  // only on a bè cá (farm_far.dart)
  'dieuhong': FishDef('dieuhong', 'Cá điêu hồng', 28, 110, 9000, 'dieuhong', 6, 15),
  'catra': FishDef('catra', 'Cá tra', 33, 160, 12600, 'catra', 6, 19),
  // 1.19.0
  'cache': FishDef('cache', 'Cá trê', 22, 130, 7200, 'cache', 4, 12),
  'ech': FishDef('ech', 'Ếch đồng', 46, 240, 12600, 'ech', 4, 20),
  'cabasa': FishDef('cabasa', 'Cá basa', 40, 200, 14400, 'cabasa', 6, 22), // bè cá
  'calang': FishDef('calang', 'Cá lăng', 52, 300, 16200, 'calang', 6, 26), // bè cá
};

class RecipeDef {
  final String id, building, product;
  final Map<String, int> inputs;
  final int out, seconds, level, xp;
  const RecipeDef(this.id, this.building, this.level, this.inputs,
      this.product, this.out, this.seconds, this.xp);
}

const recipes = <String, RecipeDef>{
  'gao': RecipeDef('gao', 'may_xay', 3, {'thoc': 3}, 'gao', 1, 180, 1),
  'cam': RecipeDef('cam', 'may_xay', 3, {'thoc': 2}, 'cam', 2, 120, 1),
  'banhda': RecipeDef('banhda', 'lo_banh', 7, {'gao': 2}, 'banhda', 1, 900, 3),
  'xoi': RecipeDef('xoi', 'lo_banh', 7, {'nep': 2, 'lac': 1}, 'xoi', 1, 1200, 5),
  'banhngo': RecipeDef('banhngo', 'lo_banh', 12, {'ngo': 2, 'sua': 1}, 'banhngo', 1, 1800, 7),
  'banhchung': RecipeDef('banhchung', 'lo_banh', 9,
      {'nep': 2, 'dau': 1, 'thit': 1}, 'banhchung', 1, 3600, 12),
  'nuocmia': RecipeDef('nuocmia', 'xuong_mia', 10, {'mia': 2}, 'nuocmia', 1, 300, 4),
  'duong': RecipeDef('duong', 'xuong_mia', 10, {'mia': 3}, 'duong', 1, 1800, 6),
  'keolac': RecipeDef('keolac', 'xuong_mia', 11, {'lac': 2, 'duong': 1}, 'keolac', 1, 2400, 9),
  'sinhto': RecipeDef('sinhto', 'xuong_mia', 12, {'xoai': 2, 'sua': 1}, 'sinhto', 1, 900, 6),
  'nuocmam': RecipeDef('nuocmam', 'xuong_ca', 13, {'caro': 4}, 'nuocmam', 1, 3600, 7),
  'chaca': RecipeDef('chaca', 'xuong_ca', 13, {'catram': 2, 'trung': 1}, 'chaca', 1, 1800, 8),
  'tuongot': RecipeDef('tuongot', 'xuong_ca', 14, {'ot': 3, 'duong': 1}, 'tuongot', 1, 2700, 10),
  'gaotam': RecipeDef('gaotam', 'may_xay', 25, {'thoctam': 3}, 'gaotam', 1, 600, 6),
  'com': RecipeDef('com', 'may_xay', 26, {'nep': 3}, 'com', 1, 1500, 8),
  'banhdauxanh': RecipeDef('banhdauxanh', 'lo_banh', 23, {'dau': 3, 'duong': 1}, 'banhdauxanh', 1, 2700, 12),
  'banhcom': RecipeDef('banhcom', 'lo_banh', 27, {'com': 2, 'duong': 1}, 'banhcom', 1, 3000, 14),
  'dauphu': RecipeDef('dauphu', 'xuong_dau', 20, {'dautuong': 3}, 'dauphu', 1, 1800, 9),
  'suadaunanh': RecipeDef('suadaunanh', 'xuong_dau', 21, {'dautuong': 2, 'duong': 1}, 'suadaunanh', 1, 1500, 10),
  'phomai': RecipeDef('phomai', 'xuong_dau', 28, {'suade': 3}, 'phomai', 1, 3600, 16),
  'chekho': RecipeDef('chekho', 'xuong_che', 22, {'che': 3}, 'chekho', 1, 2700, 12),
  'chemat': RecipeDef('chemat', 'xuong_che', 24, {'chekho': 1, 'matong': 1}, 'chemat', 1, 2400, 15),
  'hongsay': RecipeDef('hongsay', 'xuong_che', 29, {'hong': 3}, 'hongsay', 1, 4200, 17),
  // cấp 31+
  'tinhbotnghe': RecipeDef('tinhbotnghe', 'may_xay', 31, {'nghe': 3}, 'tinhbotnghe', 1, 2400, 10),
  'to': RecipeDef('to', 'khung_cui', 32, {'ken': 3}, 'to', 1, 2400, 14),
  'chieu': RecipeDef('chieu', 'khung_cui', 34, {'coi': 4}, 'chieu', 1, 3600, 15),
  'lua_to': RecipeDef('lua_to', 'khung_cui', 35, {'to': 2}, 'lua_to', 1, 4800, 24),
  'chaoluon': RecipeDef('chaoluon', 'lo_banh', 35, {'luon': 2, 'gao': 2}, 'chaoluon', 1, 1800, 13),
  'mutcam': RecipeDef('mutcam', 'xuong_mut', 36, {'camvinh': 3, 'duong': 1}, 'mutcam', 1, 3600, 18),
  'nghematong': RecipeDef('nghematong', 'xuong_mut', 36, {'tinhbotnghe': 1, 'matong': 2}, 'nghematong', 1, 3000, 17),
  'mitsay': RecipeDef('mitsay', 'xuong_che', 37, {'mit': 3}, 'mitsay', 1, 4800, 19),
  'xoinepcam': RecipeDef('xoinepcam', 'lo_banh', 38, {'nepcam': 3, 'dua_xiem': 1}, 'xoinepcam', 1, 2400, 15),
  'suachuanepcam': RecipeDef('suachuanepcam', 'xuong_mut', 39, {'nepcam': 2, 'sua': 3}, 'suachuanepcam', 1, 3000, 17),
  'cakho': RecipeDef('cakho', 'xuong_ca', 41, {'caqua': 2, 'nuocmam': 1, 'duong': 1}, 'cakho', 1, 4200, 22),
  'trap_cuoi': RecipeDef('trap_cuoi', 'khung_cui', 44, {'cau': 4, 'banhcom': 1, 'lua_to': 1}, 'trap_cuoi', 1, 7200, 45),
  // 1.15: every crop, fruit, egg and fish goes into something
  'banhkhoai': RecipeDef('banhkhoai', 'lo_banh', 7, {'khoai': 3}, 'banhkhoai', 1, 900, 3),
  'banhchuoi': RecipeDef('banhchuoi', 'lo_banh', 8, {'chuoi': 3, 'gao': 1}, 'banhchuoi', 1, 1200, 4),
  'nomrau': RecipeDef('nomrau', 'lo_banh', 9, {'rau': 4, 'lac': 2}, 'nomrau', 1, 900, 4),
  'trungmuoi': RecipeDef('trungmuoi', 'xuong_ca', 13, {'trungvit': 4}, 'trungmuoi', 1, 2400, 6),
  'nuocduahau': RecipeDef('nuocduahau', 'xuong_mia', 14, {'dua': 2}, 'nuocduahau', 1, 900, 7),
  'ruocca': RecipeDef('ruocca', 'xuong_ca', 15, {'cachep': 3}, 'ruocca', 1, 2400, 9),
  'chebuoi': RecipeDef('chebuoi', 'lo_banh', 16, {'buoi': 2, 'dau': 1, 'duong': 1}, 'chebuoi', 1, 3000, 13),
  'tomchua': RecipeDef('tomchua', 'xuong_ca', 18, {'tom': 3, 'ot': 1}, 'tomchua', 1, 3600, 13),
  'tracuc': RecipeDef('tracuc', 'xuong_che', 22, {'cuc': 3}, 'tracuc', 1, 2700, 13),
  'vaisay': RecipeDef('vaisay', 'xuong_che', 23, {'vai': 3}, 'vaisay', 1, 3600, 13),
  'longnhan': RecipeDef('longnhan', 'xuong_che', 24, {'nhan': 3}, 'longnhan', 1, 4200, 16),
  // Lò kẹo cù lao
  'keodua': RecipeDef('keodua', 'lo_keo', 25, {'dua_xiem': 3, 'duong': 1}, 'keodua', 1, 3000, 14),
  'chomchomngam': RecipeDef('chomchomngam', 'lo_keo', 26, {'chomchom': 3}, 'chomchomngam', 1, 3600, 15),
  'mutsen': RecipeDef('mutsen', 'lo_keo', 27, {'hatsen': 3, 'duong': 1}, 'mutsen', 1, 3600, 15),
  'nuocthanhlong': RecipeDef('nuocthanhlong', 'lo_keo', 28, {'thanhlong': 2}, 'nuocthanhlong', 1, 1500, 10),
  'chesen': RecipeDef('chesen', 'lo_keo', 30, {'hatsen': 2, 'longnhan': 1}, 'chesen', 1, 3000, 17),
  // three more each for the two workshops that made only three
  'tuongban': RecipeDef('tuongban', 'xuong_dau', 20, {'dautuong': 3, 'nep': 2}, 'tuongban', 1, 2700, 9),
  'dauphunhoithit': RecipeDef('dauphunhoithit', 'xuong_dau', 22, {'dauphu': 1, 'thit': 2}, 'dauphunhoithit', 1, 2400, 12),
  'suachuade': RecipeDef('suachuade', 'xuong_dau', 29, {'suade': 3, 'duong': 1}, 'suachuade', 1, 3000, 16),
  'chengo': RecipeDef('chengo', 'xuong_mut', 36, {'ngo': 4, 'nep': 2, 'duong': 1}, 'chengo', 1, 2400, 14),
  'chechuoi': RecipeDef('chechuoi', 'xuong_mut', 37, {'chuoi': 4, 'dua_xiem': 1, 'duong': 1}, 'chechuoi', 1, 2700, 15),
  'banhflan': RecipeDef('banhflan', 'xuong_mut', 38, {'trung': 4, 'sua': 2, 'duong': 1}, 'banhflan', 1, 3000, 16),
  // Bếp miệt vườn (cù lao, bản B)
  'laucadieuhong': RecipeDef('laucadieuhong', 'bep_mv', 28, {'dieuhong': 2, 'ot': 1, 'nuocmam': 1}, 'laucadieuhong', 1, 2400, 14),
  'goimangcut': RecipeDef('goimangcut', 'bep_mv', 32, {'mangcut': 2, 'tom': 2}, 'goimangcut', 1, 2700, 16),
  'khocatra': RecipeDef('khocatra', 'bep_mv', 33, {'catra': 3}, 'khocatra', 1, 3600, 16),
  'kemsaurieng': RecipeDef('kemsaurieng', 'bep_mv', 36, {'saurieng': 2, 'sua': 2, 'duong': 1}, 'kemsaurieng', 1, 3000, 19),
  'banhpia': RecipeDef('banhpia', 'bep_mv', 37, {'saurieng': 1, 'dau': 2, 'trungmuoi': 1}, 'banhpia', 1, 3600, 19),
  // for the big farms, who had nothing new past cấp 45
  'banhtet': RecipeDef('banhtet', 'bep_mv', 42, {'nepcam': 3, 'dau': 2, 'thit': 1}, 'banhtet', 1, 4800, 24),
  'laumam': RecipeDef('laumam', 'bep_mv', 48, {'catra': 3, 'caqua': 2, 'nuocmam': 1}, 'laumam', 1, 5400, 32),
  'gioqua': RecipeDef('gioqua', 'lo_keo', 54, {'keodua': 2, 'banhpia': 1, 'mutsen': 1}, 'gioqua', 1, 7200, 55),
  // 1.19: Gác bếp. Lạp xưởng comes first (upgrades ask for it) because pork is a pen's main product;
  // the rest need meat that only drops now and then, so they never show up in orders.
  'lapxuong': RecipeDef('lapxuong', 'gac_bep', 18, {'thit': 3, 'duong': 1}, 'lapxuong', 1, 2400, 15),
  'khoga': RecipeDef('khoga', 'gac_bep', 18, {'thitga': 2, 'ot': 1}, 'khoga', 1, 1800, 9),
  'thittraugacbep': RecipeDef('thittraugacbep', 'gac_bep', 19, {'thittrau': 2, 'ot': 2}, 'thittraugacbep', 1, 4200, 16),
  'khobo': RecipeDef('khobo', 'gac_bep', 20, {'thitbo': 2, 'ot': 1, 'duong': 1}, 'khobo', 1, 3600, 20),
  'vitnauchao': RecipeDef('vitnauchao', 'gac_bep', 22, {'thitvit': 2, 'dauphu': 1}, 'vitnauchao', 1, 2700, 14),
  // 1.19.0: the new fish
  'catrenuong': RecipeDef('catrenuong', 'xuong_ca', 23, {'cache': 3, 'ot': 1}, 'catrenuong', 1, 2700, 12),
  'canhchuabasa': RecipeDef('canhchuabasa', 'bep_mv', 40, {'cabasa': 2, 'ot': 1, 'rau': 3}, 'canhchuabasa', 1, 2700, 18),
  'echxaosaot': RecipeDef('echxaosaot', 'bep_mv', 46, {'ech': 3, 'ot': 2}, 'echxaosaot', 1, 3600, 26),
  'laucalang': RecipeDef('laucalang', 'bep_mv', 52, {'calang': 3, 'nghe': 1, 'nuocmam': 1}, 'laucalang', 1, 4800, 34),
};

/// Meat a pen sometimes gives along with its product (1.19), by animal.
const meatOf = {'ga': 'thitga', 'vit': 'thitvit', 'trau': 'thittrau', 'bo': 'thitbo'};

/// Chance a collect also gives meat: 10%, up 5% a pen level.
double meatChance(int penLevel) => .10 + .05 * penLevel;

/// Dishes added after a workshop opened (1.15 on): never asked for by workshop upgrades, so what players had
/// been saving up for the next level stays the same.
const newDishes = {
  'banhkhoai', 'banhchuoi', 'nomrau', 'trungmuoi', 'nuocduahau', 'ruocca',
  'chebuoi', 'tomchua', 'tracuc', 'vaisay', 'longnhan',
  'tuongban', 'dauphunhoithit', 'suachuade', 'chengo', 'chechuoi', 'banhflan',
  'laucadieuhong', 'goimangcut', 'khocatra', 'kemsaurieng', 'banhpia', 'banhtet', 'laumam', 'gioqua',
  'catrenuong', 'canhchuabasa', 'echxaosaot', 'laucalang',
};

/// What a workshop makes, by unlock level (then in table order).
List<RecipeDef> recipesFor(String building) {
  final order = recipes.keys.toList();
  return recipes.values.where((r) => r.building == building).toList()
    ..sort((a, b) => a.level != b.level
        ? a.level.compareTo(b.level)
        : order.indexOf(a.id).compareTo(order.indexOf(b.id)));
}

enum BKind { paddy, bed, pen, pond, tree, factory, house, storage, project, deco, obstacle }

class BuildingDef {
  final String id, name, desc;
  final BKind kind;
  final int w, h, level, cost, xp;
  final Map<String, int> goods; // goods contributed (projects)
  final bool unique;
  const BuildingDef(this.id, this.name, this.kind, this.w, this.h, this.level,
      this.cost,
      {this.desc = '', this.xp = 0, this.goods = const {}, this.unique = false});
}

const buildings = <String, BuildingDef>{
  'ruong': BuildingDef('ruong', 'Ruộng lúa', BKind.paddy, 1, 1, 1, 10,
      desc: 'Ô ruộng nước để cấy lúa.'),
  'luong': BuildingDef('luong', 'Luống rau màu', BKind.bed, 1, 1, 1, 10,
      desc: 'Luống đất trồng rau, ngô, khoai, lạc, mía...'),
  'chuong_ga': BuildingDef('chuong_ga', 'Chuồng gà', BKind.pen, 2, 2, 2, 150,
      desc: 'Gà ăn thóc, đẻ trứng.', xp: 5),
  'ao': BuildingDef('ao', 'Ao cá', BKind.pond, 2, 2, 4, 300,
      desc: 'Đào ao thả cá, tôm.', xp: 8),
  'chuong_vit': BuildingDef('chuong_vit', 'Chuồng vịt', BKind.pen, 2, 2, 6, 400,
      desc: 'Vịt ăn thóc, đẻ trứng vịt.', xp: 10),
  'chuong_lon': BuildingDef('chuong_lon', 'Chuồng lợn', BKind.pen, 2, 2, 8, 800,
      desc: 'Lợn ăn cám, cho thịt.', xp: 15),
  'chuong_trau': BuildingDef('chuong_trau', 'Chuồng trâu', BKind.pen, 2, 2, 10, 1200,
      desc: 'Trâu ăn rơm, cho phân chuồng để bón ruộng.', xp: 18),
  'chuong_bo': BuildingDef('chuong_bo', 'Chuồng bò', BKind.pen, 2, 2, 12, 1600,
      desc: 'Bò sữa ăn rơm, cho sữa.', xp: 22),
  'ham_chua': BuildingDef('ham_chua', 'Hầm chứa', BKind.deco, 2, 2, 1, 0,
      desc: 'Hầm đá ong mát lạnh: thêm 250 chỗ chứa, nâng cấp bằng xu lên 500, 1000, 3000, 6000. Mở bằng gói Hầm chứa trong Cửa hàng.', unique: true),
  'vua_lua': BuildingDef('vua_lua', 'Vựa lúa', BKind.deco, 2, 2, 1, 0,
      desc: 'Vựa lúa sàn gỗ, cót tre đầy ắp: thêm 500 chỗ chứa, nâng cấp bằng xu lên 1000, 2000, 6000, 12000. Mở bằng gói Vựa lúa trong Cửa hàng.', unique: true),
  'nha_kho': BuildingDef('nha_kho', 'Nhà kho', BKind.storage, 2, 2, 3, 600,
      desc: 'Thêm chỗ chứa nông sản cho kho chung. Nâng cấp được.', xp: 10),
  'may_xay': BuildingDef('may_xay', 'Máy xay xát', BKind.factory, 2, 2, 3, 400,
      desc: 'Xay thóc thành gạo và cám.', xp: 8),
  'lo_banh': BuildingDef('lo_banh', 'Bếp làm bánh', BKind.factory, 2, 2, 7, 1200,
      desc: 'Bánh đa, xôi lạc, bánh khoai, bánh chuối, nộm rau, bánh chưng, chè bưởi.', xp: 15),
  'xuong_mia': BuildingDef('xuong_mia', 'Xưởng mía đường', BKind.factory, 2, 2, 10, 2000,
      desc: 'Nước mía, đường, kẹo lạc, sinh tố, nước ép dưa hấu.', xp: 20),
  'xuong_ca': BuildingDef('xuong_ca', 'Xưởng nước mắm', BKind.factory, 2, 2, 13, 3200,
      desc: 'Nước mắm, chả cá, tương ớt, trứng muối, ruốc cá, tôm chua.', xp: 25),
  'chuong_de': BuildingDef('chuong_de', 'Chuồng dê', BKind.pen, 2, 2, 21, 2200,
      desc: 'Dê ăn rau, cho sữa dê.', xp: 26),
  'vuon_ong': BuildingDef('vuon_ong', 'Vườn ong', BKind.pen, 2, 2, 24, 2800,
      desc: 'Ong hút mật hoa cúc, cho mật ong.', xp: 30),
  'xuong_dau': BuildingDef('xuong_dau', 'Xưởng đậu phụ', BKind.factory, 2, 2, 20, 4500,
      desc: 'Đậu phụ, tương Bần, đậu phụ nhồi thịt, sữa đậu nành, phô mai dê, sữa chua dê.', xp: 30),
  'xuong_che': BuildingDef('xuong_che', 'Lò sao sấy', BKind.factory, 2, 2, 22, 6000,
      desc: 'Sao chè khô, trà hoa cúc, trà mật ong, sấy vải, nhãn, hồng.', xp: 35),
  'nha_tam': BuildingDef('nha_tam', 'Nhà nuôi tằm', BKind.pen, 2, 2, 32, 7000,
      desc: 'Tằm ăn lá dâu, nhả kén.', xp: 40),
  'khung_cui': BuildingDef('khung_cui', 'Nhà khung cửi', BKind.factory, 2, 2, 32, 9000,
      desc: 'Ươm tơ, dệt lụa, dệt chiếu cói, sửa tráp ăn hỏi.', xp: 45),
  'xuong_mut': BuildingDef('xuong_mut', 'Bếp chè mứt', BKind.factory, 2, 2, 36, 12000,
      desc: 'Mứt cam, nghệ mật ong, chè ngô, chè chuối, bánh flan, sữa chua nếp cẩm.', xp: 50),
  'gac_bep': BuildingDef('gac_bep', 'Gác bếp', BKind.factory, 2, 2, 18, 9000,
      desc: 'Hun khói thịt trên gác bếp: lạp xưởng, khô gà lá chanh, thịt trâu gác bếp, khô bò, vịt nấu chao.', xp: 40),
  'lo_keo': BuildingDef('lo_keo', 'Lò kẹo cù lao', BKind.factory, 2, 2, 25, 30000,
      desc: 'Kẹo dừa, chôm chôm ngâm, mứt sen, nước thanh long, chè sen long nhãn.', xp: 60),
  'bep_mv': BuildingDef('bep_mv', 'Bếp miệt vườn', BKind.factory, 2, 2, 28, 45000,
      desc: 'Lẩu cá điêu hồng, gỏi măng cụt, khô cá tra, kem sầu riêng, bánh pía, bánh tét lá cẩm, lẩu mắm.', xp: 70),
  // 1x2 along the canal (con rạch), the only water inside the cù lao
  'be_ca': BuildingDef('be_ca', 'Bè cá', BKind.pond, 1, 2, 28, 25000, xp: 40,
      desc: 'Bè nuôi cá thả trên con rạch giữa cù lao: cá điêu hồng, cá tra. Tối đa 4 bè.'),
  'cay_chomchom': BuildingDef('cay_chomchom', 'Cây chôm chôm', BKind.tree, 1, 1, 25, 2300),
  'cay_mangcut': BuildingDef('cay_mangcut', 'Cây măng cụt', BKind.tree, 1, 1, 31, 3200),
  'cay_saurieng': BuildingDef('cay_saurieng', 'Cây sầu riêng', BKind.tree, 1, 1, 36, 4500),
  'cay_thanhlong': BuildingDef('cay_thanhlong', 'Cây thanh long', BKind.tree, 1, 1, 28, 2700),
  'cay_cam': BuildingDef('cay_cam', 'Cây cam', BKind.tree, 1, 1, 33, 3000),
  'cay_mit': BuildingDef('cay_mit', 'Cây mít', BKind.tree, 1, 1, 36, 3800),
  'cay_cau': BuildingDef('cay_cau', 'Cây cau', BKind.tree, 1, 1, 40, 5000),
  'cay_nhan': BuildingDef('cay_nhan', 'Cây nhãn', BKind.tree, 1, 1, 23, 1800),
  'cay_hong': BuildingDef('cay_hong', 'Cây hồng', BKind.tree, 1, 1, 27, 2400),
  'cay_chuoi': BuildingDef('cay_chuoi', 'Cây chuối', BKind.tree, 1, 1, 4, 150),
  'cay_xoai': BuildingDef('cay_xoai', 'Cây xoài', BKind.tree, 1, 1, 8, 400),
  'cay_dua': BuildingDef('cay_dua', 'Cây dừa', BKind.tree, 1, 1, 11, 650),
  'cay_buoi': BuildingDef('cay_buoi', 'Cây bưởi', BKind.tree, 1, 1, 14, 900),
  'cay_vai': BuildingDef('cay_vai', 'Cây vải', BKind.tree, 1, 1, 17, 1300),
  'nha': BuildingDef('nha', 'Nhà', BKind.house, 3, 3, 1, 0, unique: true),
  'nha_phu': BuildingDef('nha_phu', 'Nhà con cháu', BKind.house, 3, 3, 20, 30000, xp: 300,
      desc: 'Nhà cho con cháu ra ở riêng: chứa thêm bằng một căn nhà chính cùng kiểu (ít nhất 100) và con cháu phụ giao hàng (+8% xu mỗi đơn). Nâng cấp được tới Biệt thự nhà vườn.'),
  'san_phoi': BuildingDef('san_phoi', 'Sân phơi thóc', BKind.deco, 2, 2, 3, 250, xp: 5, unique: true,
      desc: 'Gặt lúa xong đem thóc ra phơi: khô rồi được thêm 50%. Trời mưa nhớ cất thóc!'),
  // festival decorations (given by lễ hội, see core/calendar.dart)
  'cay_neu': BuildingDef('cay_neu', 'Cây nêu ngày Tết', BKind.deco, 1, 1, 1, 0, xp: 10,
      desc: 'Quà Tết Nguyên đán: cây nêu trừ tà, đón năm mới.'),
  'den_long': BuildingDef('den_long', 'Giàn đèn lồng', BKind.deco, 1, 1, 1, 0, xp: 10,
      desc: 'Quà Rằm tháng Giêng.'),
  'cay_du': BuildingDef('cay_du', 'Cây đu hội làng', BKind.deco, 2, 1, 1, 0, xp: 10,
      desc: 'Quà Hội làng mùa xuân: cây đu tre cho trai gái làng đánh đu.'),
  'gio_qua': BuildingDef('gio_qua', 'Thúng hoa quả', BKind.deco, 1, 1, 1, 0, xp: 10,
      desc: 'Quà Tết Đoan ngọ.'),
  'chau_sen': BuildingDef('chau_sen', 'Chậu sen', BKind.deco, 1, 1, 1, 0, xp: 10,
      desc: 'Quà Rằm tháng Bảy.'),
  'den_ong_sao': BuildingDef('den_ong_sao', 'Đèn ông sao', BKind.deco, 1, 1, 1, 0, xp: 10,
      desc: 'Quà Tết Trung thu.'),
  'coi_gia': BuildingDef('coi_gia', 'Cối giã gạo', BKind.deco, 1, 1, 1, 0, xp: 10,
      desc: 'Quà Tết cơm mới.'),
  // decorations
  'rom_dong': BuildingDef('rom_dong', 'Đống rơm', BKind.deco, 1, 1, 2, 40, xp: 1),
  'chum': BuildingDef('chum', 'Chum nước', BKind.deco, 1, 1, 3, 60, xp: 1),
  'bu_nhin': BuildingDef('bu_nhin', 'Bù nhìn rơm', BKind.deco, 1, 1, 4, 80, xp: 1,
      desc: 'Bù nhìn đội nón lá: đuổi chim sẻ khỏi ruộng quanh nó (3 ô) và bắt kẻ hái trộm (+15% mỗi bù nhìn).'),
  'cho': BuildingDef('cho', 'Chó giữ nhà', BKind.deco, 1, 1, 5, 400, xp: 5, unique: true,
      desc: 'Cho ăn mỗi ngày để chó canh vườn: thêm 25% bắt kẻ hái trộm.'),
  'hoa_dao': BuildingDef('hoa_dao', 'Cây đào', BKind.deco, 1, 1, 6, 200, xp: 2),
  'tre': BuildingDef('tre', 'Bụi tre', BKind.deco, 1, 1, 2, 50, xp: 1),
  'cay_da': BuildingDef('cay_da', 'Cây đa', BKind.deco, 2, 2, 9, 600, xp: 5),
  // more decorations (1.8.0)
  'hang_rao': BuildingDef('hang_rao', 'Hàng rào tre', BKind.deco, 1, 1, 2, 20, xp: 1,
      desc: 'Rào tre đan quanh vườn, đặt nối nhau thành hàng.'),
  'duong_gach': BuildingDef('duong_gach', 'Ngõ lát gạch', BKind.deco, 1, 1, 3, 15, xp: 1,
      desc: 'Gạch đỏ lát ngõ, lát lối đi giữa vườn.'),
  'chong_tre': BuildingDef('chong_tre', 'Chõng tre', BKind.deco, 1, 1, 5, 250, xp: 2,
      desc: 'Chõng tre hóng mát, ấm chè xanh buổi trưa.'),
  'cong_ngo': BuildingDef('cong_ngo', 'Cổng ngõ', BKind.deco, 1, 1, 6, 400, xp: 3,
      desc: 'Cổng ngõ mái ngói nhỏ trước nhà.'),
  'gian_hoa': BuildingDef('gian_hoa', 'Giàn hoa giấy', BKind.deco, 1, 1, 8, 600, xp: 3,
      desc: 'Giàn hoa giấy đỏ rực trước ngõ.'),
  'cot_den': BuildingDef('cot_den', 'Cột đèn ngõ', BKind.deco, 1, 1, 10, 800, xp: 4,
      desc: 'Cột đèn sáng ngõ xóm khi đêm xuống.'),
  'ao_sen': BuildingDef('ao_sen', 'Ao sen nhỏ', BKind.deco, 2, 2, 12, 2500, xp: 8,
      desc: 'Ao sen trước nhà, hè về hoa nở thơm ngát.'),
  'cay_mai': BuildingDef('cay_mai', 'Cây mai vàng', BKind.deco, 1, 1, 14, 1500, xp: 5,
      desc: 'Mai vàng nở rộ, sắc xuân quanh năm.'),
  'hon_non_bo': BuildingDef('hon_non_bo', 'Hòn non bộ', BKind.deco, 1, 1, 18, 4000, xp: 8,
      desc: 'Bể non bộ có núi đá, cây si và thác nước nhỏ.'),
  // weekly event gifts (core/weekly.dart): only won, never sold
  'bo_lua': BuildingDef('bo_lua', 'Bó lúa vàng', BKind.deco, 1, 1, 1, 0, xp: 10,
      desc: 'Quà sự kiện Tuần được mùa.'),
  'o_ga': BuildingDef('o_ga', 'Ổ rơm gà ấp', BKind.deco, 1, 1, 1, 0, xp: 10,
      desc: 'Quà sự kiện Tuần chăn nuôi.'),
  'gian_bau': BuildingDef('gian_bau', 'Giàn bầu', BKind.deco, 1, 1, 1, 0, xp: 10,
      desc: 'Quà sự kiện Hội chợ trái cây.'),
  'thuyen_nan': BuildingDef('thuyen_nan', 'Thuyền nan', BKind.deco, 1, 1, 1, 0, xp: 10,
      desc: 'Quà sự kiện Tuần ao cá.'),
  'binh_gom': BuildingDef('binh_gom', 'Bình gốm hoa', BKind.deco, 1, 1, 1, 0, xp: 10,
      desc: 'Quà sự kiện Tuần làng nghề.'),
  'xe_bo': BuildingDef('xe_bo', 'Xe bò chở hàng', BKind.deco, 2, 1, 1, 0, xp: 10,
      desc: 'Quà sự kiện Tuần giao hàng.'),
  // chợ nổi gifts (farm_cho_noi.dart): only won, never sold
  'beo_cho_noi': BuildingDef('beo_cho_noi', 'Cây bẹo chợ nổi', BKind.deco, 1, 1, 1, 0, xp: 10,
      desc: 'Cây sào treo hàng của ghe chợ nổi: bán gì treo nấy.'),
  'xuong_ba_la': BuildingDef('xuong_ba_la', 'Xuồng ba lá', BKind.deco, 1, 1, 1, 0, xp: 10,
      desc: 'Chiếc xuồng nhỏ miền Tây, kéo lên bờ phơi nắng.'),
  'khap_nuoc': BuildingDef('khap_nuoc', 'Khạp nước sành', BKind.deco, 1, 1, 1, 0, xp: 10,
      desc: 'Khạp sành hứng nước mưa bên hiên nhà.'),
  'den_hoa_dang': BuildingDef('den_hoa_dang', 'Đèn hoa đăng', BKind.deco, 1, 1, 1, 0, xp: 10,
      desc: 'Đèn hoa sen thả sông, sáng lung linh khi trời tối.'),
  // mùa vụ gifts (farm_mua_vu.dart): the top milestone of a season
  'guong_nuoc': BuildingDef('guong_nuoc', 'Guồng nước', BKind.deco, 1, 1, 1, 0, xp: 10,
      desc: 'Guồng tre quay đều đưa nước lên ruộng. Quà Mùa cá nổi.'),
  'co_hoi': BuildingDef('co_hoi', 'Cờ hội', BKind.deco, 1, 1, 1, 0, xp: 10,
      desc: 'Cột cờ ngũ sắc ngày hội làng. Quà Mùa trái chín.'),
  'den_keo_quan': BuildingDef('den_keo_quan', 'Đèn kéo quân', BKind.deco, 1, 1, 1, 0, xp: 10,
      desc: 'Đèn giấy quay bóng người cưỡi ngựa. Quà Mùa làng nghề.'),
  'trong_hoi': BuildingDef('trong_hoi', 'Trống hội', BKind.deco, 1, 1, 1, 0, xp: 10,
      desc: 'Trống cái trên giá gỗ, đánh mở hội. Quà Mùa chăn nuôi.'),
  // obstacles on new land
  'bui': BuildingDef('bui', 'Bụi rậm', BKind.obstacle, 1, 1, 1, 15, xp: 1),
  'da': BuildingDef('da', 'Tảng đá', BKind.obstacle, 1, 1, 1, 40, xp: 2),
  'goc_cay': BuildingDef('goc_cay', 'Gốc cây', BKind.obstacle, 1, 1, 1, 30, xp: 2),
  // village projects (Nông thôn mới)
  'gieng': BuildingDef('gieng', 'Giếng làng', BKind.project, 1, 1, 3, 300,
      goods: {'thoc': 10}, unique: true, xp: 20,
      desc: 'Nước sạch tưới rau: luống rau màu lớn nhanh hơn 10%.'),
  // 3 tiles wide: pillars on the grass either side, the arch over the road.
  'cong_lang': BuildingDef('cong_lang', 'Cổng làng', BKind.project, 3, 1, 5, 1200,
      goods: {'rom': 10, 'gao': 5}, unique: true, xp: 40,
      desc: 'Cổng làng khang trang: +10% kinh nghiệm.'),
  'duong_be_tong': BuildingDef('duong_be_tong', 'Bê tông hóa đường làng',
      BKind.project, 0, 0, 6, 2000,
      goods: {'gao': 10, 'trung': 10}, unique: true, xp: 60,
      desc: 'Đường làng đổ bê tông, xe vào tận nơi: đơn hàng thưởng thêm 10% xu.'),
  'tram_bom': BuildingDef('tram_bom', 'Trạm bơm thủy lợi', BKind.project, 2, 2, 7, 3000,
      goods: {'thoc': 30, 'rau': 10}, unique: true, xp: 80,
      desc: 'Dẫn nước vào đồng: ruộng lúa chín nhanh hơn 20%.'),
  'tram_dien': BuildingDef('tram_dien', 'Trạm biến áp', BKind.project, 1, 1, 9, 4500,
      goods: {'ngo': 10, 'khoai': 10}, unique: true, xp: 100,
      desc: 'Điện về làng: máy móc chế biến nhanh hơn 20%.'),
  'truong': BuildingDef('truong', 'Trường mầm non', BKind.project, 3, 2, 10, 6000,
      goods: {'trung': 15, 'gao': 15, 'sua': 5}, unique: true, xp: 140,
      desc: 'Con em có chỗ học: +15% kinh nghiệm.'),
  'tram_y_te': BuildingDef('tram_y_te', 'Trạm y tế xã', BKind.project, 2, 2, 12, 8000,
      goods: {'trungvit': 10, 'chuoi': 10}, unique: true, xp: 170,
      desc: 'Thú y và y tế: vật nuôi cho sản phẩm nhanh hơn 15%.'),
  'cho_que': BuildingDef('cho_que', 'Chợ quê', BKind.project, 3, 3, 13, 11000,
      goods: {'thit': 5, 'caro': 10, 'rau': 20}, unique: true, xp: 200,
      desc: 'Chợ phiên đông vui: bán ở chợ được giá hơn 15%, thêm 1 ô đơn hàng.'),
  'nha_van_hoa': BuildingDef('nha_van_hoa', 'Nhà văn hóa thôn', BKind.project, 3, 2, 15, 16000,
      goods: {'xoi': 5, 'nuocmia': 5}, unique: true, xp: 260,
      desc: 'Nơi sinh hoạt cộng đồng: thêm 1 ô đơn hàng, đơn thưởng thêm 10% xu.'),
  'dinh_lang': BuildingDef('dinh_lang', 'Đình làng', BKind.project, 3, 3, 18, 30000,
      goods: {'banhchung': 5, 'cuc': 10, 'nuocmam': 3}, unique: true, xp: 400,
      desc: 'Hội làng mỗi năm: mọi thứ lớn nhanh hơn 10%.'),
  // second wave: cấp 20–33, where most players are
  'tram_nuoc': BuildingDef('tram_nuoc', 'Trạm cấp nước sạch', BKind.project, 2, 2, 20, 40000,
      goods: {'catram': 10, 'chaca': 5}, unique: true, xp: 450,
      desc: 'Nước sạch về từng nhà, ao được thay nước: ao cá cho thu hoạch nhanh hơn 15%.'),
  'khuyen_nong': BuildingDef('khuyen_nong', 'Trạm khuyến nông', BKind.project, 2, 2, 22, 50000,
      goods: {'dautuong': 20, 'dauphu': 5, 'phan': 5}, unique: true, xp: 500,
      desc: 'Cán bộ khuyến nông chỉ cách chăm vườn: cây ăn quả ra quả nhanh hơn 15%.'),
  // no plot of its own: solar lamps all along the village road
  'den_duong': BuildingDef('den_duong', 'Đèn đường năng lượng mặt trời', BKind.project, 0, 0, 24, 60000,
      goods: {'suade': 10, 'chekho': 5}, unique: true, xp: 550,
      desc: 'Đường làng sáng đèn suốt đêm: kẻ hái trộm dễ bị bắt hơn 10%.'),
  'htx': BuildingDef('htx', 'Hợp tác xã nông nghiệp', BKind.project, 3, 2, 27, 80000,
      goods: {'gaotam': 15, 'chekho': 5, 'suadaunanh': 5}, unique: true, xp: 650,
      desc: 'Bà con góp sức bán chung: thương lái trả giá cao hơn 10%.'),
  'san_bong': BuildingDef('san_bong', 'Sân thể thao thôn', BKind.project, 3, 3, 30, 110000,
      goods: {'phomai': 5, 'chemat': 5, 'banhcom': 3}, unique: true, xp: 750,
      desc: 'Chiều chiều đá bóng, bóng chuyền: đơn đặc biệt hằng ngày thưởng thêm 20% xu.'),
  'buu_dien': BuildingDef('buu_dien', 'Bưu điện văn hóa xã', BKind.project, 2, 2, 33, 150000,
      goods: {'tinhbotnghe': 5, 'chemat': 5, 'nhan': 20}, unique: true, xp: 850,
      desc: 'Gửi hàng đi khắp nơi: thêm 1 sạp Chợ phiên, bán ở chợ được giá hơn 10%.'),
  // third wave (1.19): cấp 45–60, for the farms that finished the second.
  // No XP and no rice speed: those are what took rice-only farms past 180.
  // No plot of its own: it replaces the cù lao's monkey bridge (far_land.dart).
  'cau_be_tong': BuildingDef('cau_be_tong', 'Cầu bê tông qua rạch', BKind.project, 0, 0, 45, 220000,
      goods: {'mitsay': 5, 'chaoluon': 5, 'mangcut': 20}, unique: true, xp: 950,
      desc: 'Thay cầu khỉ ở cù lao bằng cầu bê tông, xe chở hàng qua lại: '
          'cây, bè cá, chuồng và xưởng ở cù lao nhanh hơn 10%.'),
  'kho_lanh': BuildingDef('kho_lanh', 'Kho lạnh hợp tác xã', BKind.project, 2, 2, 48, 260000,
      goods: {'suachuanepcam': 5, 'cakho': 4, 'banhflan': 5}, unique: true, xp: 1050,
      desc: 'Kho mát giữ nông sản tươi lâu: kho chứa thêm 10%.'),
  'thu_gom_rac': BuildingDef('thu_gom_rac', 'Điểm thu gom rác thải', BKind.project, 2, 2, 51, 300000,
      goods: {'chieu': 6, 'to': 6, 'nghematong': 4}, unique: true, xp: 1150,
      desc: 'Phân loại rác, ủ phân hữu cơ bón vườn: rau màu và cây ăn quả có 10% cơ hội thu gấp đôi.'),
  'du_lich': BuildingDef('du_lich', 'Khu du lịch sinh thái', BKind.project, 3, 2, 54, 340000,
      goods: {'banhpia': 5, 'kemsaurieng': 4, 'xoinepcam': 6}, unique: true, xp: 1250,
      desc: 'Khách phố về chơi quê: thêm 1 ô đơn hàng, đơn có món chế biến thưởng thêm 10% xu.'),
  'tram_khi_tuong': BuildingDef('tram_khi_tuong', 'Trạm khí tượng xã', BKind.project, 1, 1, 57, 380000,
      goods: {'mitsay': 8, 'chechuoi': 8, 'khocatra': 6}, unique: true, xp: 1350,
      desc: 'Báo mưa nắng từng giờ: sân phơi khô nhanh hơn 20%, mưa làm ướt ít thóc hơn 20%.'),
  'thu_vien': BuildingDef('thu_vien', 'Thư viện xã', BKind.project, 2, 2, 60, 420000,
      goods: {'chesen': 6, 'suachuanepcam': 8, 'banhtet': 6}, unique: true, xp: 1450,
      desc: 'Sách hay dạy cách làm ăn, chào hàng: Chuyến hàng lên phố trả thêm 15% xu.'),
};

BuildingDef bdef(String id) => buildings[id]!;

/// Goods made in a workshop (món chế biến).
final Set<String> dishProducts = {for (final r in recipes.values) r.product};
bool isDish(String id) => dishProducts.contains(id);

const projectOrder = [
  'gieng', 'cong_lang', 'duong_be_tong', 'tram_bom', 'tram_dien', 'truong',
  'tram_y_te', 'cho_que', 'nha_van_hoa', 'dinh_lang',
  'tram_nuoc', 'khuyen_nong', 'den_duong', 'htx', 'san_bong', 'buu_dien',
  'cau_be_tong', 'kho_lanh', 'thu_gom_rac', 'du_lich', 'tram_khi_tuong', 'thu_vien',
];

/// Upgrades of a finished village project (to level 2, then 3).
class ProjectUpgrade {
  final int level, coins;
  final Map<String, int> goods;
  const ProjectUpgrade(this.level, this.coins, this.goods);
}

const projectUpgrades = <String, List<ProjectUpgrade>>{
  'gieng': [
    ProjectUpgrade(20, 3000, {'dautuong': 10, 'rau': 30}),
    ProjectUpgrade(25, 9000, {'che': 15, 'dauphu': 5}),
  ],
  'cong_lang': [
    ProjectUpgrade(20, 5000, {'gao': 30, 'rom': 30}),
    ProjectUpgrade(26, 14000, {'gaotam': 10, 'banhdauxanh': 3}),
  ],
  'duong_be_tong': [
    ProjectUpgrade(21, 6000, {'gao': 30, 'trungvit': 20}),
    ProjectUpgrade(26, 16000, {'dauphu': 8, 'nuocmam': 5}),
  ],
  'tram_bom': [
    ProjectUpgrade(21, 7000, {'thoc': 60, 'nep': 20}),
    ProjectUpgrade(27, 18000, {'thoctam': 30, 'gaotam': 10}),
  ],
  'tram_dien': [
    ProjectUpgrade(22, 9000, {'ngo': 30, 'duong': 5}),
    ProjectUpgrade(27, 20000, {'suadaunanh': 5, 'chekho': 5}),
  ],
  'truong': [
    ProjectUpgrade(22, 11000, {'sua': 15, 'banhngo': 5}),
    ProjectUpgrade(28, 24000, {'suade': 15, 'banhdauxanh': 5}),
  ],
  'tram_y_te': [
    ProjectUpgrade(23, 13000, {'chuoi': 30, 'trung': 30}),
    ProjectUpgrade(28, 26000, {'matong': 10, 'phomai': 3}),
  ],
  'cho_que': [
    ProjectUpgrade(23, 16000, {'thit': 15, 'cachep': 10}),
    ProjectUpgrade(29, 32000, {'chemat': 5, 'hongsay': 3}),
  ],
  'nha_van_hoa': [
    ProjectUpgrade(24, 20000, {'xoi': 10, 'keolac': 5}),
    ProjectUpgrade(29, 38000, {'banhcom': 5, 'chemat': 5}),
  ],
  'dinh_lang': [
    ProjectUpgrade(25, 40000, {'banhchung': 10, 'nhan': 15}),
    ProjectUpgrade(30, 80000, {'banhcom': 10, 'hongsay': 5, 'phomai': 5}),
  ],
  'tram_nuoc': [
    ProjectUpgrade(26, 60000, {'cachep': 15, 'dauphu': 5}),
    ProjectUpgrade(32, 120000, {'tom': 15, 'nuocmam': 10}),
  ],
  'khuyen_nong': [
    ProjectUpgrade(28, 70000, {'nhan': 15, 'chekho': 5}),
    ProjectUpgrade(34, 140000, {'hong': 15, 'tinhbotnghe': 5}),
  ],
  'den_duong': [
    ProjectUpgrade(29, 80000, {'chemat': 5, 'gaotam': 10}),
    ProjectUpgrade(35, 150000, {'hongsay': 5, 'to': 3}),
  ],
  'htx': [
    ProjectUpgrade(32, 110000, {'banhcom': 5, 'phomai': 3}),
    ProjectUpgrade(37, 180000, {'chieu': 3, 'hongsay': 5}),
  ],
  'san_bong': [
    ProjectUpgrade(35, 150000, {'to': 5, 'tinhbotnghe': 5}),
    ProjectUpgrade(40, 220000, {'mutcam': 3, 'chieu': 5}),
  ],
  'buu_dien': [
    ProjectUpgrade(38, 200000, {'mitsay': 3, 'chaoluon': 3}),
    ProjectUpgrade(42, 280000, {'cakho': 3, 'lua_to': 1}),
  ],
  'cau_be_tong': [
    ProjectUpgrade(49, 300000, {'cakho': 4, 'kemsaurieng': 3}),
    ProjectUpgrade(55, 420000, {'laumam': 3, 'chesen': 5}),
  ],
  'kho_lanh': [
    ProjectUpgrade(52, 340000, {'trap_cuoi': 1, 'mutcam': 5}),
    ProjectUpgrade(58, 460000, {'gioqua': 1, 'nghematong': 6}),
  ],
  'thu_gom_rac': [
    ProjectUpgrade(55, 380000, {'banhtet': 5, 'chengo': 8}),
    ProjectUpgrade(61, 520000, {'lua_to': 4, 'laumam': 4}),
  ],
  'du_lich': [
    ProjectUpgrade(58, 440000, {'gioqua': 2, 'chesen': 5}),
    ProjectUpgrade(64, 600000, {'trap_cuoi': 2, 'laumam': 5}),
  ],
  'tram_khi_tuong': [
    ProjectUpgrade(61, 480000, {'cakho': 6, 'lua_to': 4}),
    ProjectUpgrade(67, 650000, {'gioqua': 2, 'mutcam': 8}),
  ],
  'thu_vien': [
    ProjectUpgrade(64, 520000, {'trap_cuoi': 2, 'nghematong': 8}),
    ProjectUpgrade(70, 700000, {'gioqua': 3, 'laumam': 6}),
  ],
};

/// What a project does: text with {p} for its percentage, and the base
/// percentage at level 1 (×1.5 at level 2, ×2 at level 3).
const projectEffects = <String, (String, int)>{
  'gieng': ('Luống rau màu lớn nhanh hơn {p}%', 10),
  'cong_lang': ('+{p}% kinh nghiệm', 10),
  'duong_be_tong': ('Đơn hàng thưởng thêm {p}% xu', 10),
  'tram_bom': ('Ruộng lúa chín nhanh hơn {p}%', 20),
  'tram_dien': ('Máy móc chế biến nhanh hơn {p}%', 20),
  'truong': ('+{p}% kinh nghiệm', 15),
  'tram_y_te': ('Vật nuôi cho sản phẩm nhanh hơn {p}%', 15),
  'cho_que': ('Bán ở chợ được giá hơn {p}%, thêm 1 ô đơn hàng và 1 sạp Chợ phiên', 15),
  'nha_van_hoa': ('Thêm 1 ô đơn hàng, đơn thưởng thêm {p}% xu', 10),
  'dinh_lang': ('Mọi thứ lớn nhanh hơn {p}%', 10),
  'tram_nuoc': ('Ao cá cho thu hoạch nhanh hơn {p}%', 15),
  'khuyen_nong': ('Cây ăn quả ra quả nhanh hơn {p}%', 15),
  'den_duong': ('Kẻ hái trộm dễ bị bắt hơn {p}%', 10),
  'htx': ('Thương lái trả giá cao hơn {p}%', 10),
  'san_bong': ('Đơn đặc biệt hằng ngày thưởng thêm {p}% xu', 20),
  'buu_dien': ('Thêm 1 sạp Chợ phiên, bán ở chợ được giá hơn {p}%', 10),
  'cau_be_tong': ('Cây, bè cá, chuồng và xưởng ở cù lao nhanh hơn {p}%', 10),
  'kho_lanh': ('Kho chứa thêm {p}%', 10),
  'thu_gom_rac': ('Rau màu và cây ăn quả có {p}% cơ hội thu gấp đôi', 10),
  'du_lich': ('Thêm 1 ô đơn hàng, đơn có món chế biến thưởng thêm {p}% xu', 10),
  'tram_khi_tuong': ('Sân phơi khô nhanh hơn {p}%, mưa làm ướt ít thóc hơn {p}%', 20),
  'thu_vien': ('Chuyến hàng lên phố trả thêm {p}% xu', 15),
};

const projectMult = [1.0, 1.5, 2.0];

/// What level 3 adds besides the bigger percentage (Farm.orderSlots,
/// Farm.stallSlots).
const projectLv3Extra = <String, String>{
  'cho_que': 'thêm 1 sạp Chợ phiên nữa',
  'nha_van_hoa': 'thêm 1 ô đơn hàng nữa',
};

String projectEffect(String id, int lv) {
  final e = projectEffects[id]!;
  final text = e.$1.replaceAll('{p}', '${(e.$2 * projectMult[lv - 1]).round()}');
  final extra = projectLv3Extra[id];
  return lv >= 3 && extra != null ? '$text; $extra' : text;
}

/// Village title by number of finished projects.
String villageTitle(int done) {
  if (done >= 22) return 'Miền quê kiểu mẫu';
  if (done >= 19) return 'Làng quê xanh sạch đẹp';
  if (done >= 16) return 'Làng quê đáng sống';
  if (done >= 13) return 'Nông thôn mới thông minh';
  if (done >= 10) return 'Nông thôn mới kiểu mẫu';
  if (done >= 8) return 'Nông thôn mới nâng cao';
  if (done >= 6) return 'Xã Nông thôn mới';
  if (done >= 4) return 'Làng văn hóa';
  if (done >= 2) return 'Thôn khá';
  return 'Thôn nghèo';
}

class HouseLevel {
  final String name;
  final int level, cost, storage;
  const HouseLevel(this.name, this.level, this.cost, this.storage);
}

/// A warehouse (nhà kho) per level: name, extra storage, cost to reach it.
class WarehouseLevel {
  final String name;
  final int storage, cost, level;
  const WarehouseLevel(this.name, this.storage, this.cost, this.level);
}

const warehouseLevels = [
  WarehouseLevel('Nhà kho gỗ', 60, 0, 3),
  WarehouseLevel('Nhà kho gạch', 120, 3000, 8),
  WarehouseLevel('Nhà kho lớn', 200, 9000, 13),
  // 1.10: storage for the mid game, when the item list keeps growing
  WarehouseLevel('Kho bê tông', 350, 30000, 25),
  WarehouseLevel('Kho tổng', 600, 90000, 35),
  // 1.16: for the late game, which had nothing left to spend on
  WarehouseLevel('Kho lạnh', 1200, 400000, 45),
  WarehouseLevel('Kho liên xã', 2500, 1500000, 55),
  WarehouseLevel('Tổng kho vùng', 5000, 5000000, 65),
];

/// Extra houses (nhà con cháu): the n-th one needs this level and price.
const extraHouseLevels = [20, 26, 32];
const extraHouseBuildCost = [30000, 80000, 180000];
/// Each extra house holds what a main house of its style holds (at least
/// [extraHouseMinStorage]), and adds this share to order coins. Until 1.10
/// it was half the storage at 60k/180k/450k, and nobody built one.
const extraHouseStorage = 1.0, extraHouseMinStorage = 100, extraHouseOrderBonus = .08;
/// Nhà con cháu go up to Biệt thự nhà vườn; Nhà thờ họ is the main house's alone.
const extraHouseMaxLevel = 4;

/// At most this many warehouses; each one built costs more.
const warehouseMax = 3;
const warehouseBuildCost = [600, 2500, 7000];

const houseLevels = [
  HouseLevel('Nhà tranh vách đất', 1, 0, 60),
  HouseLevel('Nhà gạch mái ngói', 5, 2000, 120),
  HouseLevel('Nhà mái bằng', 9, 7000, 200),
  HouseLevel('Nhà ống hai tầng', 14, 20000, 300),
  HouseLevel('Biệt thự nhà vườn', 19, 50000, 450),
  HouseLevel('Nhà thờ họ ba gian', 32, 150000, 700),
];

int xpToNext(int level) => (20 * math.pow(level, 1.55)).round();

/// Land is sold in lots of [lotSize]×[lotSize] tiles.
/// The map grew from 24 (4x4 lots) to 36 (6x6 lots) on 2026-11-04; older
/// saves are moved over in Farm.fromJson (see legacyMapSize).
const mapSize = 36, lotSize = 6, lotsPerSide = mapSize ~/ lotSize;
const legacyMapSize = 24;

int lotPrice(int nth) => const [0, 0, 400, 1000, 2000, 3500, 5500, 8000,
    11000, 15000, 20000, 26000, 33000, 41000, 50000, 60000,
    // the outer ring added with the bigger map
    80000, 92000, 105000, 120000, 137000, 156000, 178000, 203000, 231000, 263000,
    300000, 342000, 390000, 445000, 507000, 578000, 659000, 751000, 856000, 980000][nth.clamp(0, 35)];
int lotLevel(int nth) => const [1, 1, 2, 4, 6, 8, 10, 12, 13, 14, 15, 16, 17,
    18, 19, 20,
    21, 21, 22, 22, 23, 24, 24, 25, 26, 26, 27, 28, 28, 29, 30, 31, 32, 33, 34, 35][nth.clamp(0, 35)];

const villagers = [
  'Bà Tư', 'Ông Sáu', 'Cô Lan', 'Chú Bảy', 'Anh Hai', 'Chị Ba', 'Bác Năm',
  'Thầy Minh', 'Cô Hoa', 'Ông Trưởng thôn', 'Bé Na', 'Chú Tám',
];
