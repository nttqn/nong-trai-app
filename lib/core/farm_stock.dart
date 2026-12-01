// Dọn kho: sells everything above what the player wants to keep of each
// item, never touching locked items, goods that open orders ask for or the
// animals' feed. A part of farm.dart.

part of 'farm.dart';

/// What may be kept of each item.
const tidyKeeps = [50, 100, 200];

extension FarmStock on Farm {
  /// Most of each item still asked for by anything open right now.
  Map<String, int> reserved() {
    final m = <String, int>{};
    void need(Map<String, int> goods) {
      for (final e in goods.entries) {
        m[e.key] = (m[e.key] ?? 0) + e.value;
      }
    }

    for (final list in [orders, daily, fest, truck, trader]) {
      for (final o in list) {
        if (o.waitUntil >= 0) need(o.need);
      }
    }
    final c = caller;
    if (c != null && !c.brings) need({c.item: c.qty});
    // two meals for every pen
    for (final o in objs) {
      if (o.def.kind != BKind.pen || o.count == 0) continue;
      need({animalForPen(o.type)!.feed: o.count * 2});
    }
    return m;
  }

  /// What Dọn kho would sell keeping [keep] of each item.
  Map<String, int> tidyPlan(int keep) {
    final hold = reserved();
    return {
      for (final e in inv.entries)
        if (!lockedItems.contains(e.key) && e.value > math.max(keep, hold[e.key] ?? 0))
          e.key: e.value - math.max(keep, hold[e.key] ?? 0),
    };
  }

  int tidyCoins(Map<String, int> plan) => plan.entries.fold(0, (a, e) => a + sellPrice(e.key) * e.value);

  /// Sells the surplus; (goods sold, coins).
  (int, int) tidy(int keep) {
    final plan = tidyPlan(keep);
    if (plan.isEmpty) return (0, 0);
    final got = tidyCoins(plan), n = plan.values.fold(0, (a, b) => a + b);
    tidyKeep = keep;
    _spend(plan);
    coins += got;
    _stat('sell', n);
    _snd('coin');
    _ev('tidy', {'n': n, 'keep': keep, 'level': level});
    _changed();
    return (n, got);
  }

  void toggleLock(String id) {
    if (!lockedItems.remove(id)) lockedItems.add(id);
    _changed();
  }

  /// Nearly full: time to offer Dọn kho.
  bool get stockTight => stored >= storageCap * .95;

  /// And there is something it would sell (a small new barn has not).
  bool get tidyOffer => stockTight && tidyPlan(tidyKeeps.first).isNotEmpty;
}
