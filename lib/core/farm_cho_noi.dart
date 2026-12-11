// Chợ nổi (cù lao bản C, 1.19.0): two market sessions a day on the cù lao's
// river, 6–9 and 17–20 local time, three boats a session. Goods for goods,
// never coins, so it is not the trader nor the stalls: the farm gives what
// it makes and gets something else worth about a third more. One boat a day
// may trade a Vé Xong ngay for fish. Ten sessions in a month with at least
// one trade give a river decoration. A part of farm.dart.

part of 'farm.dart';

/// One boat's offer: [give] for [get] × [getQty] ('' = a Vé Xong ngay).
class Barter {
  final String boat;
  final Map<String, int> give;
  final String get;
  final int getQty;
  bool done;
  Barter(this.boat, this.give, this.get, this.getQty, {this.done = false});

  bool get ticket => get.isEmpty;

  Map<String, dynamic> toJson() => {'b': boat, 'g': give, 'i': get, 'q': getQty, if (done) 'd': 1};
  static Barter? fromJson(Object? o) {
    if (o is! Map) return null;
    final give = <String, int>{};
    final g = o['g'];
    if (g is Map) {
      for (final e in g.entries) {
        if (items.containsKey(e.key) && e.value is num) give['${e.key}'] = (e.value as num).toInt();
      }
    }
    final get = o['i'] is String ? o['i'] as String : '';
    if (give.isEmpty || (get.isNotEmpty && !items.containsKey(get))) return null;
    return Barter('${o['b'] ?? 'Xuồng'}', give, get, (o['q'] as num?)?.toInt() ?? 1, done: o['d'] == 1);
  }
}

/// Decorations won at the floating market, one a month in turn.
const choNoiDecos = ['beo_cho_noi', 'xuong_ba_la', 'khap_nuoc', 'den_hoa_dang'];

const _boats = ['Xuồng cô Ba', 'Ghe chú Tư', 'Ghe bà Năm', 'Xuồng anh Út', 'Ghe dì Bảy', 'Xuồng ông Hai'];

extension FarmChoNoi on Farm {
  /// Sessions (local hours) and how many with a trade win the month's deco.
  static const sessions = [(6, 9), (17, 20)];
  static const boatsPerSession = 3;
  static const monthGoal = 10;

  DateTime get _cnNow => DateTime.fromMillisecondsSinceEpoch(now());

  /// The session now (day key × 10 + 1 morning / 2 evening), 0 when closed.
  int get choNoiSessionNow {
    final h = _cnNow.hour;
    for (var i = 0; i < sessions.length; i++) {
      if (h >= sessions[i].$1 && h < sessions[i].$2) return Farm.dayKey(now()) * 10 + i + 1;
    }
    return 0;
  }

  bool get choNoiOpen => farOpen && choNoiSessionNow != 0;

  /// Ms until the session ends (open) or the next one starts (closed).
  int get choNoiMs {
    final d = _cnNow;
    for (final (a, b) in sessions) {
      if (d.hour < a) return DateTime(d.year, d.month, d.day, a).millisecondsSinceEpoch - now();
      if (d.hour < b) return DateTime(d.year, d.month, d.day, b).millisecondsSinceEpoch - now();
    }
    return DateTime(d.year, d.month, d.day + 1, sessions.first.$1).millisecondsSinceEpoch - now();
  }

  int get _monthKey => _cnNow.year * 100 + _cnNow.month;

  /// Sessions with a trade this month.
  int get choNoiMonthCount => choNoiMonth == _monthKey ? choNoiCount : 0;

  /// The decoration this month's ten sessions give.
  String get choNoiMonthDeco => choNoiDecos[_cnNow.month % choNoiDecos.length];

  /// Offers the player can take now (HUD badge).
  int get choNoiReady {
    if (!choNoiOpen || choNoiKey != choNoiSessionNow) return 0;
    return choNoi.where((b) => !b.done && canBarter(b) == null).length;
  }

  /// New boats when a session starts.
  void rollChoNoi() {
    if (!farOpen) return;
    final k = choNoiSessionNow;
    if (k == 0 || k == choNoiKey) return;
    choNoiKey = k;
    choNoi.clear();
    final rng = math.Random(seed * 977 + k);
    final pool = producible()..sort((a, b) => item(a).price.compareTo(item(b).price));
    if (pool.length < 2) return;
    final boats = [..._boats]..shuffle(rng);
    final used = <String>{};
    // the ticket boat first, at most once a day: fish from the rafts
    final today = Farm.dayKey(now());
    if (choNoiTicketDay != today) {
      final fish = [for (final id in raftFish) if (pool.contains(fishes[id]!.product)) fishes[id]!.product];
      if (fish.isNotEmpty) {
        final id = fish[rng.nextInt(fish.length)];
        // about 450 xu of fish for one ticket
        choNoi.add(Barter(boats.removeAt(0), {id: math.max(3, (450 / item(id).price).round())}, '', 1));
        used.add(id);
      }
    }
    var guard = 0;
    while (choNoi.length < boatsPerSession && guard++ < 50) {
      final give = pool[rng.nextInt(pool.length)];
      if (used.contains(give)) continue;
      // something dearer than what is given, from the dearer half
      final dear = pool.where((id) => id != give && !used.contains(id) && item(id).price >= item(give).price).toList();
      if (dear.isEmpty) continue;
      final get = dear[rng.nextInt(dear.length)];
      final gp = item(get).price, pp = item(give).price;
      final getQty = gp >= 300 ? 1 : gp >= 100 ? 2 : gp >= 30 ? 3 : 5;
      // the farm gives about 75% of what it gets (a third more back)
      final giveQty = math.max(1, (gp * getQty * (.72 + rng.nextDouble() * .06) / pp).round());
      if (giveQty > 40) continue;
      choNoi.add(Barter(boats.removeAt(0), {give: giveQty}, get, getQty));
      used
        ..add(give)
        ..add(get);
    }
    _changed();
  }

  String? canBarter(Barter b) {
    if (!choNoiOpen || choNoiKey != choNoiSessionNow || !choNoi.contains(b)) return 'Chợ nổi đã tan, hẹn phiên sau';
    if (b.done) return 'Đã đổi rồi';
    if (b.ticket && choNoiTicketDay == Farm.dayKey(now())) return 'Mỗi ngày chỉ đổi 1 vé';
    for (final e in b.give.entries) {
      if (countOf(e.key) < e.value) return 'Chưa đủ ${item(e.key).name.toLowerCase()}';
    }
    final gave = b.give.values.fold(0, (a, n) => a + n);
    if (!b.ticket && !roomFor(math.max(0, b.getQty - gave))) return 'Kho đầy!';
    return null;
  }

  /// Makes one trade. Returns a line for the player, or why not (err).
  (String?, String?) barter(Barter b) {
    final err = canBarter(b);
    if (err != null) return (err, null);
    _spend(b.give);
    if (b.ticket) {
      tickets++;
      choNoiTicketDay = Farm.dayKey(now());
    } else {
      _gain(b.get, b.getQty);
    }
    b.done = true;
    _stat('cho_noi');
    String? note;
    // the first trade of a session counts towards the month
    if (choNoiCounted != choNoiKey) {
      choNoiCounted = choNoiKey;
      if (choNoiMonth != _monthKey) {
        choNoiMonth = _monthKey;
        choNoiCount = 0;
      }
      choNoiCount++;
      _stat('cho_noi_session');
      if (choNoiCount == monthGoal) {
        final d = choNoiMonthDeco;
        giftDeco[d] = giftCount(d) + 1;
        note = '🎁 Đi đủ $monthGoal phiên chợ nổi tháng này: nhận ${bdef(d).name} (Xây dựng → Trang trí)';
      }
    }
    _snd('cash');
    _ev('cho_noi', {'ticket': b.ticket ? 1 : 0, 'level': level});
    _changed();
    return (null, note);
  }

  Map<String, dynamic> _choNoiJson() => {
        'k': choNoiKey, 'o': [for (final b in choNoi) b.toJson()],
        'm': choNoiMonth, 'n': choNoiCount, 'c': choNoiCounted, 't': choNoiTicketDay,
      };

  void _choNoiFrom(Object? j) {
    if (j is! Map) return;
    choNoiKey = (j['k'] as num?)?.toInt() ?? 0;
    for (final o in (j['o'] as List? ?? const [])) {
      final b = Barter.fromJson(o);
      if (b != null) choNoi.add(b);
    }
    choNoiMonth = (j['m'] as num?)?.toInt() ?? 0;
    choNoiCount = (j['n'] as num?)?.toInt() ?? 0;
    choNoiCounted = (j['c'] as num?)?.toInt() ?? 0;
    choNoiTicketDay = (j['t'] as num?)?.toInt() ?? 0;
  }
}
