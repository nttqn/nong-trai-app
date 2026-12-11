// Nâng cấp xưởng và chuồng: every workshop and pen has five levels
// (Obj.level 0-4). A workshop gets faster, queues more and sometimes makes
// one more; a pen gets faster, holds more animals and sometimes gives
// golden produce, bought on the spot at three times its price. Paid in xu
// and the building's own goods: somewhere for the xu of big farms to go.
// A part of farm.dart.

part of 'farm.dart';

class WorkUpgrade {
  final int level, coins;
  final Map<String, int> goods;
  const WorkUpgrade(this.level, this.coins, this.goods);
}

extension FarmWorkshop on Farm {
  static const maxLevel = 4; // shown as Cấp 5
  static const openLevel = 10;

  /// Index = Obj.level.
  static const facSpeed = [0.0, .05, .10, .15, .20];
  static const facExtra = [0.0, .04, .06, .08, .10];
  static const facQueue = [3, 3, 4, 4, 5];
  static const penSpeed = [0.0, .04, .08, .12, .16];
  static const penMore = [0, 0, 1, 1, 2];
  static const penGold = [0.0, .03, .06, .09, .12];
  static const goldPay = 3;
  /// Ao cá (not the rafts): more fish a catch and faster, so one pond can
  /// stand for several (review Hoàng Trần, 1.18.1: ponds took the land).
  static const pondMore = [0, 1, 2, 3, 4];
  static const pondSpeed = [0.0, .04, .08, .12, .16];

  static const _coinK = [2, 6, 18, 50], _levelUp = [0, 6, 14, 22];

  bool canLevel(Obj o) => o.def.kind == BKind.factory || o.def.kind == BKind.pen || o.type == 'ao';

  /// A level from a save, kept inside the tables.
  int workLevel(Obj o) => canLevel(o) ? o.level.clamp(0, maxLevel) : 0;

  int queueMax(Obj fac) => facQueue[workLevel(fac)];
  int penMax(Obj pen) => animalForPen(pen.type)!.maxCount + penMore[workLevel(pen)];

  /// What the next level asks for, or null at the top.
  WorkUpgrade? nextWork(Obj o) {
    final k = workLevel(o);
    if (!canLevel(o) || k >= maxLevel) return null;
    final d = o.def;
    final need = math.max(openLevel, d.level) + _levelUp[k];
    final coins = (2000 + d.cost) * _coinK[k];
    if (o.type == 'ao') {
      return WorkUpgrade(need, coins, {
        'caro': const [15, 30, 60, 100][k],
        if (k >= 2) 'tom': k == 2 ? 10 : 20,
      });
    }
    if (d.kind == BKind.pen) {
      return WorkUpgrade(need, coins, {animalForPen(o.type)!.product: const [15, 30, 60, 100][k]});
    }
    final rs = recipesFor(o.type);
    // the dearest thing this workshop makes by then, for the last two levels
    var best = rs.first;
    for (final r in rs) {
      if (!newDishes.contains(r.id) && r.level <= need && item(r.product).price > item(best.product).price) best = r;
    }
    return WorkUpgrade(need, coins, {
      rs.first.product: const [10, 20, 30, 40][k],
      if (k >= 2 && best.product != rs.first.product) best.product: k == 2 ? 5 : 10,
    });
  }

  String? canUpgradeWork(Obj o) {
    final u = nextWork(o);
    if (u == null) return 'Đã nâng cấp tối đa';
    if (level < u.level) return 'Cần đạt cấp ${u.level}';
    if (coins < u.coins) return 'Không đủ xu';
    for (final e in u.goods.entries) {
      if (countOf(e.key) < e.value) return 'Thiếu ${item(e.key).name.toLowerCase()}';
    }
    return null;
  }

  String? upgradeWork(Obj o) {
    final err = canUpgradeWork(o);
    if (err != null) return err;
    final u = nextWork(o)!;
    coins -= u.coins;
    _spend(u.goods);
    o.level = workLevel(o) + 1;
    _stat('work_up');
    _snd('build');
    addXp(40 * o.level + o.def.level * 5);
    _fx(o, '⭐ Cấp ${o.level + 1}');
    _ev('work_upgrade', {'type': o.type, 'to': o.level + 1, 'level': level});
    _changed();
    return null;
  }

  /// What level [k] (0-4) gives, for the panel.
  static String effect(BKind kind, int k) {
    String pct(double v) => '${(v * 100).round()}%';
    if (k <= 0) return 'Chưa nâng cấp';
    if (kind == BKind.pond) return 'Nhanh hơn ${pct(pondSpeed[k])} · thêm ${pondMore[k]} con mỗi mẻ';
    return kind == BKind.factory
        ? 'Nhanh hơn ${pct(facSpeed[k])} · ${facQueue[k]} ô chờ · ${pct(facExtra[k])} được thêm 1 món'
        : 'Nhanh hơn ${pct(penSpeed[k])}${penMore[k] > 0 ? ' · thêm ${penMore[k]} con' : ''} · ${pct(penGold[k])} ra sản phẩm vàng';
  }

  /// Golden produce among [n] collected from [pen]: how many, and the
  /// coins paid for it.
  (int, int) _rollGold(Obj pen, String product, int n) {
    final p = penGold[workLevel(pen)];
    if (p <= 0) return (0, 0);
    var g = 0;
    for (var i = 0; i < n; i++) {
      if (luck.nextDouble() < p) g++;
    }
    return (g, g * goldPay * sellPrice(product));
  }
}
