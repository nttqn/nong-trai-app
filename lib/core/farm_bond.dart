// Tình làng nghĩa xóm: thân thiết with the twelve villagers. Orders, gifts
// of what they like and the daily caller add points; each of five hearts
// tells a little of their story with a gift, and the third and fifth give
// a lasting help (bond.dart). A part of farm.dart.

part of 'farm.dart';

/// Today's caller: brings something, or asks for something.
class Caller {
  final Villager v;
  final bool brings;
  final String item;
  final int qty;
  const Caller(this.v, this.brings, this.item, this.qty);
}

extension FarmBond on Farm {
  static const openLevel = 4, giftsPerDay = 3;
  static const hearts = [10, 40, 110, 240, 450];
  static const ptsOrder = 2, ptsOrderLiked = 3, ptsDaily = 5, ptsGift = 6, ptsAsked = 8, ptsBrought = 3;

  bool get bondOpen => level >= openLevel;
  int bondPts(Villager v) => bond[v.id] ?? 0;
  int bondHearts(Villager v) {
    final p = bondPts(v);
    return hearts.where((h) => p >= h).length;
  }

  int get bondTotal => villagerList.fold(0, (a, v) => a + bondHearts(v));

  /// A villager's help: nothing below three hearts, half until five.
  double perk(Perk k) {
    if (bond.isEmpty) return 0;
    for (final v in villagerList) {
      if (v.perk != k) continue;
      final h = bondHearts(v);
      return h >= 5 ? v.pct * 2 / 100 : (h >= 3 ? v.pct / 100 : 0);
    }
    return 0;
  }

  void _bondAdd(Villager v, int n) {
    final was = bondHearts(v), dailyWas = dailyBonus;
    bond[v.id] = math.min(hearts.last, bondPts(v) + n);
    final h = bondHearts(v);
    if (h > was) {
      bondFresh = '❤️ ${v.name} thân thiết mức $h! Mở mục Bà con để nghe chuyện';
      _rescaleDaily(dailyWas);
      _ev('bond_heart', {'who': v.id, 'hearts': h, 'level': level});
    }
  }

  /// An order (it keeps the villager's name) was delivered.
  void _bondOrder(Order o, {bool special = false}) {
    final v = villagerByName(o.who);
    if (v == null) return;
    _bondAdd(v, special ? ptsDaily : (o.need.keys.any(v.likes.contains) ? ptsOrderLiked : ptsOrder));
  }

  // -------------------------------------------------------------- stories
  int bondClaimed(Villager v) => bondGot[v.id] ?? 0;
  bool bondReady(Villager v) => bondHearts(v) > bondClaimed(v);
  int get bondBadge =>
      !bondOpen ? 0 : villagerList.where(bondReady).length + (caller != null ? 1 : 0);

  /// Reward of heart [h] (1-5): coins, xp, Vé Xong ngay.
  (int, int, int) heartReward(int h) => (
        const [200, 600, 1500, 4000, 10000][h - 1] + level * const [10, 30, 60, 120, 250][h - 1],
        const [20, 60, 150, 400, 1000][h - 1],
        h == 3 ? 1 : (h == 5 ? 2 : 0),
      );

  /// Hears the next story; the heart it was for, or 0.
  int claimHeart(Villager v) {
    if (!bondReady(v)) return 0;
    final h = bondClaimed(v) + 1;
    final (c, x, t) = heartReward(h);
    bondGot[v.id] = h;
    coins += c;
    tickets += t;
    addXp(x);
    _snd('quest');
    _ev('bond_story', {'who': v.id, 'heart': h});
    _changed();
    return h;
  }

  // -------------------------------------------------------------- gifts
  int likeQty(String id) {
    final p = item(id).price;
    return p < 10 ? 8 : (p < 30 ? 4 : (p < 90 ? 2 : 1));
  }

  List<String> get giftsToday => bondDay == _today ? bondGifts : const [];
  int get giftsLeft => math.max(0, giftsPerDay - giftsToday.length);

  /// Why [v] can't be given anything today, or null.
  String? giftBlocked(Villager v) {
    if (bondPts(v) >= hearts.last) return 'Đã thân thiết hết mức';
    if (giftsToday.contains(v.id)) return 'Hôm nay đã biếu quà ${v.name} rồi';
    if (giftsLeft <= 0) return 'Mỗi ngày biếu quà được $giftsPerDay người';
    return null;
  }

  String? canGift(Villager v, String id) {
    final b = giftBlocked(v);
    if (b != null) return b;
    if (!v.likes.contains(id)) return '${v.name} không thích món này';
    if (countOf(id) < likeQty(id)) return 'Cần ${likeQty(id)} ${item(id).name.toLowerCase()}';
    return null;
  }

  String? gift(Villager v, String id) {
    final err = canGift(v, id);
    if (err != null) return err;
    if (bondDay != _today) {
      bondDay = _today;
      bondGifts.clear();
    }
    _spend({id: likeQty(id)});
    bondGifts.add(v.id);
    _bondAdd(v, ptsGift);
    addXp(2 + item(id).price * likeQty(id) ~/ 8);
    _stat('gift');
    _snd('collect');
    _changed();
    return null;
  }

  // -------------------------------------------------------------- caller
  /// Who has come by today, or null (none, or already seen to).
  Caller? get caller {
    if (!bondOpen || callerDay == _today || tutActive) return null;
    final rng = math.Random(seed * 17 + _today);
    final v = villagerList[rng.nextInt(villagerList.length)];
    final brings = rng.nextInt(100) < 40;
    final pick = rng.nextInt(1 << 20);
    final can = producible();
    if (brings) {
      // something from their own house, never dearer than what this farm makes
      final id = v.likes.lastWhere(can.contains, orElse: () => v.likes.first);
      return Caller(v, true, id, math.max(1, likeQty(id) ~/ 2));
    }
    final liked = v.likes.where(can.contains).toList();
    final pool = liked.isNotEmpty ? liked : (can.isNotEmpty ? can : const ['thoc']);
    final id = pool[pick % pool.length];
    return Caller(v, false, id, likeQty(id));
  }

  /// What giving the caller what they ask pays: (coins, xp).
  (int, int) callerPay(Caller c) {
    final v = item(c.item).price * c.qty;
    return ((v * 1.3 * (1 + orderBonus)).round() + 5 * level, 2 + level + v ~/ 5);
  }

  String? answerCaller() {
    final c = caller;
    if (c == null) return 'Khách đã về rồi';
    if (c.brings) {
      if (!roomFor(c.qty)) return 'Kho đầy, chưa cất được quà!';
      _gain(c.item, c.qty);
      _bondAdd(c.v, ptsBrought);
    } else {
      if (!_spend({c.item: c.qty})) return 'Cần ${c.qty} ${item(c.item).name.toLowerCase()}';
      final (p, x) = callerPay(c);
      coins += p;
      addXp(x);
      _bondAdd(c.v, ptsAsked);
    }
    callerDay = _today;
    _stat('caller');
    _snd(c.brings ? 'collect' : 'cash');
    _ev('caller', {'who': c.v.id, 'brings': c.brings ? 1 : 0});
    _changed();
    return null;
  }

  /// Sends the caller home without anything.
  void dismissCaller() {
    if (caller == null) return;
    callerDay = _today;
    _changed();
  }

  /// Farms from before: a head start from the orders already delivered.
  void _bondInit() {
    final n = math.min(hearts[1], (stats['order'] ?? 0) ~/ 12);
    if (n <= 0) return;
    for (final v in villagerList) {
      bond[v.id] = n;
    }
  }
}
