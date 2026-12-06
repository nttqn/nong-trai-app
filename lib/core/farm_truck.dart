// Chuyến hàng lên phố (1.13.0): once a day a truck from the city waits at
// the farm gate for 6 to 9 crates, one kind of goods each, bigger than the
// usual orders. Each crate is paid when loaded; a full truck pays a bonus
// on top and a Vé Xong ngay. A new truck comes the next local day. It
// gives the big farms a use for what they pile up. A part of farm.dart.

part of 'farm.dart';

extension FarmTruck on Farm {
  static const truckLevel = 8;
  static const truckTickets = 1;

  bool get truckOpen => level >= truckLevel;

  /// Crates a truck takes at this level.
  int get truckCrates => 6 + (level >= 20 ? 1 : 0) + (level >= 35 ? 1 : 0) + (level >= 50 ? 1 : 0);

  /// The whole truck loaded: half again of what its crates paid.
  int get truckBonus => (truck.fold<int>(0, (a, o) => a + o.coins) * .5).round();
  int get truckBonusXp => (truck.fold<int>(0, (a, o) => a + o.xp) * .5).round();

  bool get truckToday => truckDay == Farm.dayKey(now()) && truck.isNotEmpty;
  bool get truckFull => truck.isNotEmpty && truck.every((o) => o.waitUntil < 0);
  int get truckLoaded => truck.where((o) => o.waitUntil < 0).length;

  /// Crates that could be loaded right now (HUD badge).
  int get truckReady {
    if (!truckOpen || !truckToday) return 0;
    return truck.where((o) => o.waitUntil >= 0 && o.need.entries.every((e) => countOf(e.key) >= e.value)).length;
  }

  /// Ms until the next truck (local midnight).
  int get truckNextMs {
    final d = DateTime.fromMillisecondsSinceEpoch(now());
    return DateTime(d.year, d.month, d.day + 1).millisecondsSinceEpoch - now();
  }

  /// Today's truck, rolled once per local day.
  void rollTruck() {
    if (!truckOpen) return;
    final k = Farm.dayKey(now());
    if (k == truckDay && truck.isNotEmpty) return;
    truckDay = k;
    truck.clear();
    final rng = math.Random(seed * 211 + k);
    final pool = producible()..sort((a, b) => item(a).price.compareTo(item(b).price));
    if (pool.isEmpty) pool.add('thoc');
    // different goods while the farm has enough kinds
    final pick = <String>[];
    final left = [...pool];
    while (pick.length < truckCrates) {
      if (left.isEmpty) left.addAll(pool);
      pick.add(left.removeAt(rng.nextInt(left.length)));
    }
    for (final id in pick) {
      final p = item(id).price;
      final base = p < 10 ? 10 : p < 30 ? 6 : p < 90 ? 4 : p < 200 ? 3 : 2;
      final q = base + rng.nextInt(base);
      final value = p * q;
      final pay = (worth(id) * q * (1.6 + rng.nextDouble() * .3) * (1 + orderBonus + truckExtra)).round();
      truck.add(Order(nextId++, 'Xe hàng', {id: q}, pay, math.max(3, (value / 5).round())));
    }
    _changed();
  }

  /// Loads one crate onto the truck.
  String? loadTruck(Order o) {
    if (!truckToday || !truck.contains(o)) return 'Xe hàng đã đi rồi';
    if (o.waitUntil < 0) return 'Thùng này đã xếp lên xe';
    if (!_spend(o.need)) return 'Chưa đủ hàng';
    coins += o.coins;
    addXp(o.xp);
    o.waitUntil = -1;
    _stat('truck_crate');
    _weekAdd(WeekKind.order, 1);
    _snd('cash');
    if (truckFull) {
      coins += truckBonus;
      addXp(truckBonusXp);
      tickets += truckTickets;
      _stat('truck');
      if (house != null) _fx(house!, '🚚 +${fmtNum(truckBonus)} xu');
      _ev('truck_full', {'level': level, 'count': stats['truck']!});
    }
    _changed();
    return null;
  }
}
