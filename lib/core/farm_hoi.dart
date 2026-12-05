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

  /// Frames the player has earned: one per tier reached in each game.
  List<String> get framesOwned => [
        for (final g in hoiGames)
          for (var t = 1; t <= achTier(achById(g.ach)!); t++) frameId(g.ach, t),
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
