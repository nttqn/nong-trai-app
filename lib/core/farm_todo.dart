// Việc nhà: one list of what wants a hand now and what comes next, on both
// banks, and how many of each building the farm has against its limit.
// From the Play review by Đăng Bảo (2026-12-07): the dog was forgotten, and
// nobody said nhà kho stops at 3. A part of farm.dart.

part of 'farm.dart';

/// One line of Việc nhà: [n] places like [obj] (where the camera goes),
/// or, for the waiting list, the first one ready at [at].
class TodoLine {
  final String icon, text;
  final Obj? obj;
  final int n;
  final int? at;
  /// Spoils if left (rain on the yard, a hungry dog): counts on the HUD
  /// badge. Idle workshops and empty plots may stay so on purpose.
  final bool urgent;
  const TodoLine(this.icon, this.text, {this.obj, this.n = 1, this.at, this.urgent = false});
  bool get far => obj != null && FarmFar.isFar(obj!.y);
}

/// How many of a building the farm has; [max] null = no limit.
class BuildTally {
  final String icon, name;
  final int have;
  final int? max;
  const BuildTally(this.icon, this.name, this.have, [this.max]);
  bool get full => max != null && have >= max!;
}

extension FarmTodo on Farm {
  /// Objects of this bank first, so a line jumps to the near one.
  List<Obj> get _todoObjs {
    final here = land == 1;
    return [...objs.where((o) => FarmFar.isFar(o.y) == here), ...objs.where((o) => FarmFar.isFar(o.y) != here)];
  }

  static String _icon(Obj o) => switch (o.def.kind) {
        BKind.paddy => '🌾',
        BKind.bed => '🥬',
        BKind.tree => '🍊',
        BKind.pen => '🐔',
        BKind.pond => '🐟',
        BKind.factory => '🏭',
        _ => '📍',
      };

  /// What wants doing now, most pressing first.
  List<TodoLine> get todoNow {
    final out = <TodoLine>[];
    // lines that gather several places of one type (and bank)
    final groups = <String, List<Obj>>{};
    final order = <String>[];
    void put(String key, Obj o) {
      if (!groups.containsKey(key)) order.add(key);
      (groups[key] ??= []).add(o);
    }

    String bank(Obj o) => farOpen && FarmFar.isFar(o.y) ? ' (cù lao)' : '';
    // trees, pens and ponds of every type share a line; fields and
    // workshops keep one line per type
    String group(Obj o) => switch (o.def.kind) {
          BKind.tree || BKind.pen || BKind.pond => o.def.kind.name,
          _ => o.type,
        };

    // rain on spread grain first: it spoils
    final yardObj = dryingYard;
    if (yardObj != null) {
      if (yardRainSoon) {
        out.add(TodoLine('🌧️', 'Trời sắp mưa: che bạt cho thóc đang phơi', obj: yardObj, urgent: true));
      } else if (yardDone) {
        out.add(TodoLine('☀️', 'Thóc phơi đã khô: đóng bao', obj: yardObj));
      } else if (yard.isNotEmpty && yardCover && weather != Weather.rain) {
        out.add(TodoLine('⛅', 'Trời tạnh rồi: mở bạt cho thóc khô', obj: yardObj, urgent: true));
      }
    }
    final d = dog;
    if (d != null && !dogAwake(d)) out.add(TodoLine('🐕', 'Chó giữ nhà đang đói: cho ăn để canh vườn', obj: d, urgent: true));

    for (final o in _todoObjs) {
      final k = o.def.kind;
      final ready = switch (k) {
        BKind.paddy || BKind.bed || BKind.tree || BKind.pen || BKind.pond => readyProduct(o) != null,
        BKind.factory => readyJobs(o) > 0,
        _ => false,
      };
      if (ready) {
        put('ready|${group(o)}|${bank(o)}', o);
      } else if ((k == BKind.paddy || k == BKind.bed) && o.crop == null) {
        put('empty|${o.type}|${bank(o)}', o);
      } else if (k == BKind.pond && o.crop == null) {
        put('empty|${group(o)}|${bank(o)}', o);
      } else if (k == BKind.pen && o.count == 0) {
        put('nopet|${o.type}|${bank(o)}', o);
      } else if (k == BKind.pen && o.end == 0) {
        put('hungry|${group(o)}|${bank(o)}', o);
      } else if (k == BKind.factory && o.jobs.isEmpty) {
        put('idle|${o.type}|${bank(o)}', o);
      }
    }
    const rank = {'ready': 0, 'hungry': 1, 'idle': 2, 'empty': 3, 'nopet': 4};
    order.sort((a, b) => rank[a.split('|')[0]]!.compareTo(rank[b.split('|')[0]]!));
    for (final key in order) {
      final list = groups[key]!;
      final o = list.first, n = list.length;
      final name = o.def.name;
      final where = bank(o);
      final text = switch ((key.split('|')[0], o.def.kind)) {
        ('ready', BKind.paddy || BKind.bed) => '$name chín: $n ô$where',
        ('ready', BKind.tree) => 'Cây ăn quả chín: $n cây$where',
        ('ready', BKind.pen) => 'Chuồng trại có hàng: $n chuồng$where',
        ('ready', BKind.pond) => 'Ao, bè có cá: $n$where',
        ('ready', BKind.factory) => '$name làm xong hàng${n > 1 ? ': $n xưởng' : ''}$where',
        ('ready', _) => '$name có hàng: $n$where',
        ('hungry', _) => 'Chuồng chưa cho ăn: $n chuồng$where',
        ('idle', _) => '$name đang nghỉ${n > 1 ? ': $n xưởng' : ''}$where',
        ('empty', BKind.pond) => 'Ao, bè chưa thả cá: $n$where',
        ('empty', _) => '$name bỏ trống: $n ô$where',
        _ => '$name chưa có con: $n$where',
      };
      out.add(TodoLine(_icon(o), text, obj: o, n: n));
    }
    return out;
  }

  /// Lines for the HUD badge (what the one-tap buttons do not cover).
  /// Only the yard and the dog can be urgent, so the badge looks at those
  /// two and not at every plot (it is read on each HUD build, every second;
  /// on a 1000-paddy farm the whole list cost milliseconds each time).
  int get todoBadge {
    var n = 0;
    final yardObj = dryingYard;
    if (yardObj != null &&
        (yardRainSoon || (!yardDone && yard.isNotEmpty && yardCover && weather != Weather.rain))) {
      n++;
    }
    final d = dog;
    if (d != null && !dogAwake(d)) n++;
    return n;
  }

  /// What comes next: the first of each kind still growing or working.
  List<TodoLine> get todoNext {
    final t = now();
    final best = <String, (Obj, int)>{};
    void soon(String key, Obj o, int at) {
      if (at <= t) return;
      final b = best[key];
      if (b == null || at < b.$2) best[key] = (o, at);
    }

    for (final o in _todoObjs) {
      switch (o.def.kind) {
        case BKind.paddy || BKind.bed:
          if (o.crop != null) soon('Ruộng, luống chín', o, o.end);
        case BKind.tree:
          soon('Cây ra quả', o, o.end);
        case BKind.pen:
          if (o.count > 0 && o.end != 0) soon('Chuồng có hàng', o, o.end);
        case BKind.pond:
          if (o.crop != null) soon('Ao, bè có cá', o, o.end);
        case BKind.factory:
          for (final j in o.jobs) {
            soon('Xưởng xong mẻ', o, j.end);
          }
        default:
      }
    }
    final out = [
      for (final e in best.entries)
        TodoLine(_icon(e.value.$1), e.key, obj: e.value.$1, at: e.value.$2),
    ];
    final yardAt = yardReadyAt, yardObj = dryingYard;
    if (yardAt != null && yardObj != null) out.add(TodoLine('☀️', 'Thóc phơi khô', obj: yardObj, at: yardAt));
    final d = dog;
    if (d != null && dogAwake(d)) out.add(TodoLine('🐕', 'Chó đói', obj: d, at: d.end));
    out.sort((a, b) => a.at!.compareTo(b.at!));
    return out;
  }

  /// Buildings with a limit first (how many more may go up), then how many
  /// of each kind the farm has.
  List<BuildTally> get buildTally {
    int of(String type) => objs.where((o) => o.type == type).length;
    int kind(BKind k) => objs.where((o) => o.def.kind == k).length;
    return [
      if (level >= bdef('nha_kho').level) BuildTally('🏚️', 'Nhà kho', warehouseCount, warehouseMax),
      if (level >= FarmSeason.yardLevel) BuildTally('☀️', 'Sân phơi thóc', of('san_phoi'), 1),
      if (level >= bdef('cho').level) BuildTally('🐕', 'Chó giữ nhà', of('cho'), 1),
      if (level >= extraHouseLevels.first) BuildTally('🏠', 'Nhà con cháu', extraHouseCount, extraHouseLevels.length),
      if (farOpen) BuildTally('🛶', 'Bè cá', raftCount, raftMax),
      if (hamChua) BuildTally('🪨', 'Hầm chứa', of('ham_chua'), 1),
      if (vuaLua) BuildTally('🌾', 'Vựa lúa', of('vua_lua'), 1),
      BuildTally('🌾', 'Ruộng lúa', of('ruong')),
      BuildTally('🥬', 'Luống rau màu', of('luong')),
      if (kind(BKind.tree) > 0) BuildTally('🍊', 'Cây ăn quả', kind(BKind.tree)),
      if (kind(BKind.pen) > 0) BuildTally('🐔', 'Chuồng trại', kind(BKind.pen)),
      if (kind(BKind.pond) > 0) BuildTally('🐟', 'Ao, bè', kind(BKind.pond)),
      if (kind(BKind.factory) > 0) BuildTally('🏭', 'Xưởng', kind(BKind.factory)),
    ];
  }
}
