// Hội làng cuối tuần (1.19, from a player's review): folk games on
// Saturdays and Sundays — ô ăn quan against the computer, oẳn tù tì and
// nhảy dây. The first few results a day of each game pay xu and XP; the
// running totals unlock titles (achievements.dart) and avatar frames
// (avatars.dart). A part of farm.dart.

part of 'farm.dart';

class HoiGame {
  final String id, name, icon, how;

  /// The achievement (and frame family) it feeds.
  final String ach;
  const HoiGame(this.id, this.name, this.icon, this.how, this.ach);
}

const hoiGames = [
  HoiGame('oaq', 'Ô ăn quan', '🪨', 'Rải sỏi, ăn quan với máy. Thắng thì được thưởng.', 'oanquan'),
  HoiGame('rps', 'Oẳn tù tì', '✊', 'Búa, bao, kéo với máy, ai thắng 2 ván trước thì thắng.', 'oantuti'),
  HoiGame('jump', 'Nhảy dây', '🪢', 'Chạm để nhảy qua dây. Dây quay nhanh dần.', 'nhayday'),
];

HoiGame hoiGame(String id) => hoiGames.firstWhere((g) => g.id == id);

extension FarmHoi on Farm {
  static const openLevel = 5;

  /// Results a day, per game, that pay.
  static const paidPerDay = 5;

  bool get hoiUnlocked => level >= openLevel;

  /// Saturday or Sunday (on the game clock).
  bool get hoiWeekend => DateTime.fromMillisecondsSinceEpoch(now()).weekday >= DateTime.saturday;
  bool get hoiOpen => hoiUnlocked && hoiWeekend;

  /// Whole days until Saturday (1..5) on a weekday, 0 at the weekend.
  int get hoiDaysToOpen {
    final wd = DateTime.fromMillisecondsSinceEpoch(now()).weekday;
    return wd >= DateTime.saturday ? 0 : DateTime.saturday - wd;
  }

  int hoiPaidLeft(String game) {
    final d = Farm.dayKey(now());
    return paidPerDay - (hoiDay == d ? (hoiDone[game] ?? 0) : 0);
  }

  /// Badge for the menu tile: paid results left today, when open.
  int get hoiBadge => hoiOpen ? hoiGames.fold(0, (a, g) => a + hoiPaidLeft(g.id)) : 0;

  /// What a result pays: (xu, xp). [score] is jumps for nhảy dây, 1 for a
  /// win at the others, 0 for a loss.
  (int, int) hoiPay(String game, int score) {
    if (score <= 0) return (0, 0);
    return switch (game) {
      'oaq' => (60 + 6 * level, 15),
      'rps' => (20 + 2 * level, 5),
      _ => (math.min(score, 100) * (2 + level ~/ 10), math.min(score, 100) ~/ 5),
    };
  }

  /// A finished game of [game]: counts it toward the titles and, while
  /// today's paid results last, pays. Returns what it paid, or null if
  /// the hội is closed.
  (int, int)? hoiResult(String game, int score) {
    if (!hoiOpen) return null;
    final g = hoiGame(game);
    if (game == 'jump') {
      if (score > (stats['hoi_jump_best'] ?? 0)) stats['hoi_jump_best'] = score;
    } else if (score > 0) {
      _stat('hoi_${game}_win');
    }
    _stat('hoi_play');
    var pay = (0, 0);
    if (score > 0 && hoiPaidLeft(game) > 0) {
      final d = Farm.dayKey(now());
      if (hoiDay != d) {
        hoiDay = d;
        hoiDone.clear();
      }
      hoiDone[game] = (hoiDone[game] ?? 0) + 1;
      pay = hoiPay(game, score);
      coins += pay.$1;
      addXp(pay.$2);
    }
    _ev('hoi_play', {'game': g.id, 'score': score, 'paid': pay.$1});
    _changed();
    return pay;
  }

  /// Frames the player has earned: one per tier reached in each game
  /// and in the weddings.
  List<String> get framesOwned => [
        for (final a in [...hoiGames.map((g) => g.ach), 'damcuoi'])
          for (var t = 1; t <= achTier(achById(a)!); t++) frameId(a, t),
      ];

  String? setFrame(String id) {
    if (id.isNotEmpty && !framesOwned.contains(id)) return 'Chưa có khung này';
    frame = id;
    _changed();
    return null;
  }

  /// The picture and frame as sent with the farm's name ('av').
  String get avatarTag => avatarWithFrame(avatar, frame);
}

// ------------------------------------------------------------------ đám cưới
/// Đám cưới làng: each weekend one villager marries off a child or
/// grandchild; the farm brings three gifts (lễ mừng) from what it makes.
class Wedding {
  final String host, what;
  const Wedding(this.host, this.what);
  Villager get v => villagerList.firstWhere((x) => x.id == host);
  String get title => 'Đám cưới nhà ${v.name}';
}

const weddings = [
  Wedding('bac_nam', 'gả con gái út'),
  Wedding('ong_sau', 'cưới vợ cho con trai'),
  Wedding('ba_tu', 'cưới vợ cho cháu nội'),
  Wedding('chu_bay', 'gả con gái'),
  Wedding('truong_thon', 'cưới vợ cho con trai út'),
];

/// What may be brought to a wedding, cheapest first.
const weddingGoods = [
  'trung', 'gao', 'nep', 'xoi', 'thitga', 'thit', 'thitvit', 'chieu', 'cau', 'xoinepcam', 'banhcom', 'lua_to', 'trap_cuoi',
];

Wedding weddingOf(int weekKey) => weddings[weekIndex(weekKey) % weddings.length];

extension FarmWedding on Farm {
  static const gifts = 3;

  Wedding get wedding => weddingOf(weekNow);

  /// Goods this farm can come by: what it makes, and meat from its pens.
  Set<String> get _canBring {
    final p = producible().toSet();
    return {
      for (final id in weddingGoods)
        if (p.contains(id) || meatOf.entries.any((e) => e.value == id && p.contains(animals[e.key]!.product))) id,
    };
  }

  /// This weekend's lễ mừng, fixed the first time it is asked for.
  Map<String, int> get weddingGifts {
    final k = weekNow;
    if (wedWeek != k || wedGifts.isEmpty) {
      wedWeek = k;
      wedGifts.clear();
      wedDone.clear();
      var can = _canBring.toList()..sort((a, b) => item(b).price.compareTo(item(a).price));
      if (can.length < gifts) can = [...can, ...['trung', 'gao', 'thoc'].where((x) => !can.contains(x))];
      final top = can.take(5).toList()..shuffle(math.Random(weekIndex(k)));
      final target = 300 + 40 * level;
      for (final id in top.take(gifts)) {
        wedGifts[id] = (target / item(id).price).round().clamp(1, 20);
      }
    }
    return wedGifts;
  }

  bool get weddingDone => weddingGifts.keys.every(wedDone.contains);

  (int, int) weddingPay(String id) {
    final n = weddingGifts[id] ?? 0;
    return ((item(id).price * n * 1.5).round(), 10 + level ~/ 2);
  }

  String? canBringGift(String id) {
    if (!hoiOpen) return 'Đám cưới làng tổ chức vào thứ Bảy, Chủ nhật';
    final n = weddingGifts[id];
    if (n == null) return 'Không có trong lễ mừng';
    if (wedDone.contains(id)) return 'Đã mừng món này';
    if (countOf(id) < n) return 'Thiếu ${item(id).name.toLowerCase()}';
    return null;
  }

  /// Brings gift [id]; the last one also means the feast. Its text.
  String? bringGift(String id) {
    final err = canBringGift(id);
    if (err != null) return err;
    final n = weddingGifts[id]!;
    _spend({id: n});
    final (c, x) = weddingPay(id);
    coins += c;
    addXp(x);
    wedDone.add(id);
    _bondAdd(wedding.v, FarmBond.ptsAsked);
    _ev('wedding_gift', {'item': id, 'qty': n});
    if (weddingDone) {
      final bonus = 500 + 50 * level;
      coins += bonus;
      _stat('wedding_done');
      _ev('wedding_done', {'host': wedding.host, 'level': level});
    }
    _snd('coin');
    _changed();
    return null;
  }

  /// The feast's bonus, for the sheet.
  int get weddingBonus => 500 + 50 * level;
}
