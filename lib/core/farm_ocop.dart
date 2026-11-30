// Nông sản OCOP: the more of a product the farm makes, the more stars (0-5)
// that product earns: +2% to what it sells for and 1% less time per star.
// Counted in stats['made:<id>'], only what the farm itself grows or makes
// (goods bought on the market or taken from neighbours don't count). Farms
// from before start from what they had ever gained. A part of farm.dart.

part of 'farm.dart';

enum OcopKind { field, fruit, animal, fish, craft }

const ocopKindNames = {
  OcopKind.field: '🌾 Ruộng vườn',
  OcopKind.fruit: '🍊 Cây trái',
  OcopKind.animal: '🐄 Chuồng trại',
  OcopKind.fish: '🐟 Ao cá',
  OcopKind.craft: '🏺 Làng nghề',
};

/// Feed and by-products that are never a speciality.
const _notOcop = {'rom', 'phan', 'cam', 'la_dau'};

/// Every product that can earn stars, with how it is made and how much of
/// it each star takes.
final Map<String, (OcopKind, List<int>)> ocopItems = () {
  final m = <String, (OcopKind, List<int>)>{};
  void put(String id, OcopKind k, List<int> t) {
    if (!_notOcop.contains(id)) m.putIfAbsent(id, () => (k, t));
  }

  for (final c in crops.values) {
    put(c.product, OcopKind.field,
        c.seconds <= 900 ? const [60, 300, 1200, 4000, 10000] : const [40, 200, 700, 2000, 5000]);
  }
  for (final t in trees.values) {
    put(t.product, OcopKind.fruit, const [20, 90, 300, 900, 2200]);
  }
  for (final a in animals.values) {
    put(a.product, OcopKind.animal, const [25, 120, 450, 1300, 3200]);
  }
  for (final f in fishes.values) {
    put(f.product, OcopKind.fish, const [20, 90, 300, 900, 2200]);
  }
  for (final r in recipes.values) {
    put(
        r.product,
        OcopKind.craft,
        r.seconds <= 900
            ? const [20, 80, 300, 800, 2000]
            : r.seconds <= 2700
                ? const [10, 50, 150, 400, 900]
                : const [8, 30, 90, 220, 500]);
  }
  return m;
}();

extension FarmOcop on Farm {
  static const openLevel = 6, maxStars = 5;
  static const priceStep = .02, speedStep = .01;

  bool get ocopOpen => level >= openLevel;
  int made(String id) => stats['made:$id'] ?? 0;

  int ocopStars(String id) {
    final t = ocopOpen ? ocopItems[id]?.$2 : null;
    if (t == null) return 0;
    final n = made(id);
    var s = 0;
    while (s < t.length && n >= t[s]) {
      s++;
    }
    return s;
  }

  /// What a product is worth with its stars.
  double worth(String id) => item(id).price * (1 + priceStep * ocopStars(id));

  /// Share of the making time left with this product's stars.
  double _ocopTime(String id) => 1 - speedStep * ocopStars(id);

  /// Gains [n] of [id] that this farm made itself.
  void _make(String id, int n) {
    _gain(id, n);
    if (!ocopItems.containsKey(id)) return;
    final was = ocopStars(id);
    _stat('made:$id', n);
    final s = ocopStars(id);
    if (s > was) {
      ocopFresh = '🎖️ ${item(id).name} đạt OCOP $s sao! Mở mục OCOP để nhận thưởng';
      _ev('ocop_star', {'item': id, 'stars': s, 'level': level});
    }
  }

  /// Farms from before stars: count what they had ever gained.
  void _ocopInit() {
    if (stats['ocop_init'] == 1) return;
    stats['ocop_init'] = 1;
    for (final id in ocopItems.keys) {
      final n = stats['get:$id'] ?? 0;
      if (n > 0 && made(id) == 0) stats['made:$id'] = n;
    }
  }

  int ocopClaimed(String id) => ocop[id] ?? 0;

  static int starCoins(String id, int star) => 100 * star * star + item(id).price * 5 * star;
  static int starXp(String id, int star) => 4 * star * star + item(id).price * star ~/ 10;

  /// Stars earned whose reward is not taken yet.
  int get ocopReady {
    if (!ocopOpen) return 0;
    var n = 0;
    for (final id in ocopItems.keys) {
      n += math.max(0, ocopStars(id) - ocopClaimed(id));
    }
    return n;
  }

  /// Takes every waiting reward: (stars, coins, xp).
  (int, int, int) claimOcop() {
    var n = 0, c = 0, x = 0;
    for (final id in ocopItems.keys) {
      final s = ocopStars(id);
      for (var k = ocopClaimed(id) + 1; k <= s; k++) {
        n++;
        c += starCoins(id, k);
        x += starXp(id, k);
      }
      if (s > ocopClaimed(id)) ocop[id] = s;
    }
    if (n == 0) return (0, 0, 0);
    coins += c;
    addXp(x);
    _snd('quest');
    _ev('ocop_claim', {'stars': n, 'level': level});
    _changed();
    return (n, c, x);
  }

  /// Products at the top of their stars, and all stars together.
  int get ocopTop => ocopItems.keys.where((id) => ocopStars(id) >= maxStars).length;
  int get ocopTotal => ocopItems.keys.fold(0, (a, id) => a + ocopStars(id));
}
