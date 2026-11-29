// Giờ hoàng đạo and thả diều (1.13.0). A part of farm.dart.
//
// Giờ hoàng đạo: each local day one two-hour watch (canh giờ) between 5h
// and 21h is lucky, the same for everyone: crops sown in it grow faster
// and contest specimens (farm_contest.dart) come out bigger.
//
// Thả diều: in the daytime, when it isn't raining, a kite drifts over the
// village now and then; tapping it brings a small gift. A few a day.

part of 'farm.dart';

/// The watches the lucky hour can fall in: (earthly branch, first hour).
const luckyWatches = [
  ('Mão', 5), ('Thìn', 7), ('Tỵ', 9), ('Ngọ', 11), ('Mùi', 13), ('Thân', 15), ('Dậu', 17), ('Tuất', 19),
];

/// Index into [luckyWatches] for the local day [dayKey] (20261129).
int luckyWatchOf(int dayKey) => math.Random(dayKey * 7 + 3).nextInt(luckyWatches.length);

/// "giờ Thìn (7h–9h)".
String luckyLabel(int dayKey) {
  final (name, h) = luckyWatches[luckyWatchOf(dayKey)];
  return 'giờ $name (${h}h–${h + 2}h)';
}

extension FarmLuck on Farm {
  static const luckySpeed = .15;
  static const luckyLevel = 3;
  static const _watchMs = 2 * 3600 * 1000;

  DateTime get _lNow => DateTime.fromMillisecondsSinceEpoch(now());

  /// Start of the lucky watch on [day] (local ms).
  int luckyStartOn(DateTime day) {
    final h = luckyWatches[luckyWatchOf(day.year * 10000 + day.month * 100 + day.day)].$2;
    return DateTime(day.year, day.month, day.day, h).millisecondsSinceEpoch;
  }

  bool get luckyOpen => level >= luckyLevel;

  bool get luckyNow {
    if (!luckyOpen) return false;
    final s = luckyStartOn(_lNow), t = now();
    return t >= s && t < s + _watchMs;
  }

  /// Ms until the lucky watch ends (while in it) or the next begins.
  int get luckyMs {
    final t = now();
    if (luckyNow) return luckyStartOn(_lNow) + _watchMs - t;
    return luckyNextAt - t;
  }

  /// When the next lucky watch begins.
  int get luckyNextAt {
    final d = _lNow, s = luckyStartOn(d);
    return now() < s ? s : luckyStartOn(DateTime(d.year, d.month, d.day + 1));
  }

  String get luckyToday => luckyLabel(Farm.dayKey(now()));

  // ------------------------------------------------------------ thả diều
  static const kiteLevel = 2;
  static const kitesPerDay = 4;

  /// A kite can be in the sky now: daytime, no rain, not all of today's
  /// caught, and the wait since the last one is over.
  bool get kiteUp {
    if (level < kiteLevel) return false;
    final h = _lNow.hour;
    if (h < 7 || h >= 18 || weather == Weather.rain) return false;
    if (kiteDay == Farm.dayKey(now()) && kiteN >= kitesPerDay) return false;
    return now() >= kiteNext;
  }

  int get kiteCoins => 40 + 12 * level;
  int get kiteXp => 3 + level ~/ 2;

  /// The kite was caught: what it brought, for the toast; null if none.
  String? catchKite() {
    if (!kiteUp) return null;
    final d = Farm.dayKey(now());
    if (kiteDay != d) {
      kiteDay = d;
      kiteN = 0;
    }
    kiteN++;
    final rng = math.Random(seed * 571 + now() ~/ 1000);
    // the next one in 40 to 90 minutes
    kiteNext = now() + (40 + rng.nextInt(51)) * 60 * 1000;
    final ticket = rng.nextInt(100) < 8;
    final c = kiteCoins, x = kiteXp;
    coins += c;
    addXp(x);
    if (ticket) tickets++;
    _stat('kite');
    _snd('quest');
    _ev('kite', {'level': level, 'ticket': ticket ? 1 : 0});
    _changed();
    return '🪁 Bắt được cánh diều: +${fmtNum(c)} xu, +$x KN${ticket ? ', +1 Vé Xong ngay' : ''}';
  }
}
