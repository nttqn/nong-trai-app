// Thành tựu: long-running goals in three tiers. The first tier unlocks a
// title (danh hiệu) the player can show on the region map.

import 'defs.dart';
import 'farm.dart';

class AchDef {
  final String id, icon, title, what;
  final List<int> tiers;
  final int Function(Farm f) value;
  /// Coins and xp per tier when not the usual [achCoins] / [achXp].
  final List<int>? coins, xp;
  const AchDef(this.id, this.icon, this.title, this.what, this.tiers, this.value, {this.coins, this.xp});
  int coinsAt(int tier) => (coins ?? achCoins)[tier];
  int xpAt(int tier) => (xp ?? achXp)[tier];
}

/// Coins and xp for claiming tier 1, 2, 3.
const achCoins = [200, 1000, 5000];
const achXp = [20, 100, 400];

int _sum(Farm f, Iterable<String> keys) => keys.fold(0, (a, k) => a + (f.stats[k] ?? 0));
int _prefix(Farm f, String p) =>
    f.stats.entries.where((e) => e.key.startsWith(p)).fold(0, (a, e) => a + e.value);
int _s(Farm f, String k) => f.stats[k] ?? 0;

final achievements = <AchDef>[
  AchDef('harvest', '🌾', 'Lão nông tri điền', 'Thu hoạch ruộng, luống', [50, 300, 1500], (f) => _prefix(f, 'harvest:')),
  AchDef('animal', '🐄', 'Chủ trại chăn nuôi', 'Thu sản phẩm vật nuôi', [30, 200, 1000],
      (f) => _sum(f, {for (final a in animals.values) 'get:${a.product}'})),
  AchDef('fish', '🎣', 'Lão ngư', 'Bắt cá, tôm ở ao', [20, 120, 600],
      (f) => _sum(f, {for (final x in fishes.values) 'get:${x.product}'})),
  AchDef('fruit', '🍌', 'Chủ vườn cây trái', 'Hái quả', [30, 200, 1000],
      (f) => _sum(f, {for (final t in trees.values) 'get:${t.product}'})),
  AchDef('craft', '🏺', 'Nghệ nhân làng nghề', 'Làm hàng ở xưởng', [30, 200, 1000],
      (f) => _sum(f, {for (final r in recipes.values) 'get:${r.product}'})),
  AchDef('order', '📋', 'Thương lái', 'Giao đơn hàng', [20, 150, 600], (f) => _s(f, 'order')),
  AchDef('daily', '⭐', 'Người giữ chữ tín', 'Giao đơn đặc biệt', [5, 30, 100], (f) => _s(f, 'daily')),
  // tier 3 stays at 10 (the first wave) so tiers claimed before the second wave stay valid
  AchDef('project', '🏛️', 'Trưởng thôn', 'Xây công trình nông thôn mới', [3, 6, 10],
      (f) => f.projects.length),
  AchDef('level', '👑', 'Đại điền chủ', 'Đạt cấp', [10, 20, 30], (f) => f.level),
  AchDef('login', '📅', 'Chăm chỉ', 'Ngày nhận quà đăng nhập', [7, 30, 100], (f) => _s(f, 'login')),
  AchDef('help', '🤝', 'Hàng xóm tốt bụng', 'Thu hoạch hộ hàng xóm', [10, 60, 250], (f) => _s(f, 'help')),
  AchDef('steal', '🧺', 'Vua trộm rau', 'Hái trộm thành công', [5, 40, 150], (f) => _s(f, 'steal')),
  AchDef('caught', '🪧', 'Kẻ trộm xui xẻo', 'Bị bắt quả tang', [1, 10, 40], (f) => _s(f, 'caught')),
  AchDef('market', '🛒', 'Chủ sạp chợ phiên', 'Bán hàng ở chợ phiên', [3, 25, 100], (f) => _s(f, 'market_sold')),
  AchDef('rich', '💰', 'Triệu phú làng', 'Xu đang có', [100000, 1000000, 10000000], (f) => f.coins),
  // 1.13.0: for the big farms (the order board's top had passed 600 by far)
  AchDef('order_hi', '🛺', 'Thương nhân lừng danh', 'Giao đơn hàng', [1000, 3000, 10000], (f) => _s(f, 'order'),
      coins: _hiCoins, xp: _hiXp),
  AchDef('level_hi', '🏯', 'Lão làng', 'Đạt cấp', [50, 80, 120], (f) => f.level, coins: _hiCoins, xp: _hiXp),
  AchDef('truck', '🚚', 'Chành hàng lên phố', 'Xếp đầy chuyến hàng lên phố', [5, 30, 100], (f) => _s(f, 'truck'),
      coins: [1000, 5000, 20000], xp: [100, 400, 1500]),
  AchDef('contest', '🏅', 'Nhà nông kỷ lục', 'Có hàng dự thi nông sản', [5, 40, 200], (f) => _s(f, 'contest_entry')),
  AchDef('workshop', '🛠️', 'Ông chủ xưởng', 'Nâng cấp xưởng, chuồng', [5, 20, 50], (f) => _s(f, 'work_up'),
      coins: [2000, 10000, 40000], xp: [200, 800, 3000]),
  AchDef('ocop', '🎖️', 'Đặc sản OCOP', 'Nông sản đạt 5 sao', [3, 20, 60], (f) => f.ocopTop,
      coins: [5000, 25000, 100000], xp: [300, 1500, 5000]),
  AchDef('bond', '❤️', 'Tình làng nghĩa xóm', 'Trái tim thân thiết với bà con', [12, 30, 60], (f) => f.bondTotal,
      coins: [2000, 10000, 40000], xp: [200, 800, 3000]),
  AchDef('kite', '🪁', 'Tuổi thơ cánh diều', 'Bắt cánh diều', [5, 40, 150], (f) => _s(f, 'kite')),
  // 1.18: Bạn bè và Đổi công
  AchDef('friend', '🤝', 'Đổi công', 'Góp hàng giúp bạn bè', [5, 30, 100], (f) => _s(f, 'friend_help'),
      coins: [2000, 10000, 40000], xp: [200, 800, 3000]),
  // 1.19: Hội làng cuối tuần (farm_hoi.dart); each tier also gives an avatar frame
  AchDef('nhayday', '🪢', 'Vua nhảy dây', 'Nhảy dây liền một hơi', [15, 40, 80], (f) => _s(f, 'hoi_jump_best')),
  AchDef('oanquan', '🪨', 'Vua ô ăn quan', 'Thắng ô ăn quan', [3, 15, 50], (f) => _s(f, 'hoi_oaq_win')),
  AchDef('oantuti', '✊', 'Thánh oẳn tù tì', 'Thắng oẳn tù tì', [5, 30, 100], (f) => _s(f, 'hoi_rps_win')),
  AchDef('damcuoi', '💒', 'Khách quý đám cưới', 'Dự đủ lễ đám cưới làng', [1, 4, 10], (f) => _s(f, 'wedding_done')),
  // 1.18: cù lao, bản B
  AchDef('culao', '🏝️', 'Nhà vườn cù lao', 'Thu đặc sản chỉ có ở cù lao', [50, 300, 1500],
      (f) => _sum(f, {for (final id in farProducts) 'get:$id'}), coins: [2000, 10000, 40000], xp: [200, 800, 3000]),
  // 1.19.0: chợ nổi, kèm cặp, mùa vụ
  AchDef('chonoi', '🛶', 'Bạn hàng chợ nổi', 'Đi phiên chợ nổi có đổi hàng', [10, 60, 200], (f) => _s(f, 'cho_noi_session'),
      coins: [2000, 10000, 40000], xp: [200, 800, 3000]),
  AchDef('mentor', '🎓', 'Thầy giỏi làng', 'Đệ tử lên mốc cấp', [1, 6, 15], (f) => _s(f, 'mentor_reward'),
      coins: [5000, 25000, 100000], xp: [300, 1500, 5000]),
  AchDef('muavu', '🌗', 'Lão nông bốn mùa', 'Đạt mốc cuối một mùa vụ', [1, 4, 12], (f) => _s(f, 'season_top'),
      coins: _hiCoins, xp: _hiXp),
];

const _hiCoins = [20000, 60000, 200000];
const _hiXp = [1500, 5000, 15000];

AchDef? achById(String id) {
  for (final a in achievements) {
    if (a.id == id) return a;
  }
  return null;
}
