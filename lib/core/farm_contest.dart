// Hội thi nông sản (1.13.0): each week one thing is judged, the same for
// every player (khoai to nhất, buồng chuối nặng nhất...). Some harvests of
// it bring a specimen with a random size; the farm's best of the week is
// its score on the weekly board (services/week_board.dart, board 2), with
// the usual place prizes. Big specimens are rare, and only so many a day
// count, so luck and coming back each day matter more than farm size.
// A part of farm.dart.

part of 'farm.dart';

class ContestDef {
  final String id, name, icon, unit;

  /// The crop (crops key) or tree (trees key) that brings specimens.
  final String? crop, tree;
  final double min, max;
  final int decimals;
  const ContestDef(this.id, this.name, this.icon, this.unit, this.min, this.max, this.decimals, {this.crop, this.tree});

  int get level => crop != null ? crops[crop]!.level : trees[tree]!.level;
  String get source => crop != null ? crops[crop]!.name : trees[tree]!.name;

  /// Points are the size in hundredths.
  String fmt(int pts) => '${(pts / 100).toStringAsFixed(decimals).replaceAll('.', ',')} $unit';
}

const contestDefs = [
  ContestDef('khoai', 'Củ khoai to nhất', '🍠', 'kg', .4, 3.2, 2, crop: 'khoai'),
  ContestDef('chuoi', 'Buồng chuối nặng nhất', '🍌', 'kg', 8, 45, 1, tree: 'cay_chuoi'),
  ContestDef('lua', 'Bông lúa trĩu hạt nhất', '🌾', 'hạt', 120, 320, 0, crop: 'lua'),
  ContestDef('ngo', 'Bắp ngô dài nhất', '🌽', 'cm', 15, 42, 1, crop: 'ngo'),
  ContestDef('xoai', 'Quả xoài to nhất', '🥭', 'kg', .3, 1.8, 2, tree: 'cay_xoai'),
  ContestDef('dua', 'Quả dưa hấu nặng nhất', '🍉', 'kg', 2, 18, 1, crop: 'dua'),
];

/// This week's contest: shifted from the weekly event's rotation so the
/// two don't always pair up the same way.
ContestDef contestOf(int weekKey) => contestDefs[(weekIndex(weekKey) + 2) % contestDefs.length];

extension FarmContest on Farm {
  static const contestLevel = 3;

  /// Chance a harvest of the contest crop brings a specimen, and how many
  /// count a day.
  static const contestChance = .3;
  static const contestPerDay = 12;

  ContestDef get contest => contestOf(weekNow);
  bool get contestOpen => level >= contestLevel;
  bool get contestCanEnter => contestOpen && level >= contest.level;

  int get contestLeftToday {
    final d = Farm.dayKey(now());
    return contestPerDay - (contestDay == d ? contestToday : 0);
  }

  /// This week's best, 0 before any (or when the stored one is last week's).
  int get contestBestNow => contestWeek == weekNow ? contestBest : 0;

  /// A new week: last week's best goes to the place prizes.
  void rollContest() {
    final k = weekNow;
    if (k == contestWeek) return;
    if (contestWeek != 0) _rankQueue(2, contestWeek, contestBest);
    contestWeek = k;
    contestBest = 0;
  }

  /// A harvest of crop [cropId] or tree [treeId]: maybe a specimen.
  void _contestHarvest(Obj o, {String? cropId, String? treeId}) {
    if (!contestOpen) return;
    rollContest();
    final c = contest;
    if (level < c.level || (cropId == null ? c.tree != treeId : c.crop != cropId)) return;
    final d = Farm.dayKey(now());
    if (contestDay != d) {
      contestDay = d;
      contestToday = 0;
    }
    if (contestToday >= contestPerDay) return;
    final rng = math.Random(seed * 389 + now() ~/ 3 + (stats['contest_roll'] ?? 0) * 7);
    _stat('contest_roll');
    if (rng.nextDouble() >= contestChance) return;
    contestToday++;
    // big ones are rare (r^4); in the lucky hour the better of two
    var r = math.pow(rng.nextDouble(), 4).toDouble();
    if (luckyNow) r = math.max(r, math.pow(rng.nextDouble(), 4).toDouble());
    final size = c.min + (c.max - c.min) * r;
    final pts = (size * 100).round();
    lastSpecimen = pts;
    _stat('contest_entry');
    final best = pts > contestBest;
    if (best) contestBest = pts;
    _fx(o, '🏅 ${c.fmt(pts)}${best ? ' kỷ lục!' : ''}');
    if (best) _snd('sparkle');
    _ev('contest_entry', {'id': c.id, 'pts': pts, 'level': level});
  }
}
