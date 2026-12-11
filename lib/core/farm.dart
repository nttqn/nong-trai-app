// The whole farm state and every rule that changes it. Pure Dart (no
// Flutter widgets) so it can be unit-tested; time comes from [now].

import 'dart:convert';
import 'dart:math' as math;

import 'achievements.dart';
import 'avatars.dart';
import 'bond.dart';
import 'calendar.dart';
import 'clock.dart';
import 'daynight.dart';
import 'defs.dart';
import 'memories.dart';
import 'quests.dart';
import 'weather.dart';
import 'weekly.dart';

part 'farm_more.dart';
part 'farm_season.dart';
part 'farm_paid.dart';
part 'farm_week.dart';
part 'farm_river.dart';
part 'farm_trader.dart';
part 'farm_truck.dart';
part 'farm_contest.dart';
part 'farm_luck.dart';
part 'farm_workshop.dart';
part 'farm_ocop.dart';
part 'farm_bond.dart';
part 'farm_far.dart';
part 'farm_stock.dart';
part 'farm_friends.dart';
part 'farm_hoi.dart';
part 'farm_todo.dart';
part 'farm_cho_noi.dart';
part 'farm_mentor.dart';
part 'farm_mua_vu.dart';

typedef NowFn = int Function();
/// Game time (core/clock.dart): the phone's date and time setting can't move it.
int wallClock() => GameClock.now();

class Job {
  final String recipe;
  int end;
  Job(this.recipe, this.end);
  Map<String, dynamic> toJson() => {'r': recipe, 'e': end};
  factory Job.fromJson(Map<String, dynamic> j) => Job(j['r'], j['e']);
}

class Obj {
  final int id;
  final String type;
  int x, y;
  String? crop; // field crop or pond fish
  int start = 0, end = 0; // growth/production window, ms epoch; end 0 = idle
  int count = 0; // animals in a pen
  int level = 0; // house level
  int stolen = 0; // taken by neighbours from the current harvest
  /// The crop/fish last put in (Gieo lại sows it again).
  String? last;
  List<Job> jobs = [];
  /// Turned to face the other way (Xoay): drawn mirrored, and a
  /// non-square footprint lies the other way round (w and h swap).
  bool flip = false;
  Obj(this.id, this.type, this.x, this.y);

  BuildingDef get def => bdef(type);
  int get w => flip ? def.h : def.w;
  int get h => flip ? def.w : def.h;
  bool contains(int tx, int ty) => tx >= x && ty >= y && tx < x + w && ty < y + h;

  Map<String, dynamic> toJson() => {
        'i': id, 't': type, 'x': x, 'y': y,
        if (crop != null) 'c': crop,
        if (start != 0) 's': start,
        if (end != 0) 'e': end,
        if (count != 0) 'n': count,
        // a warehouse above what games before 1.16.0 know: they read 'l'
        if (level != 0) 'l': type == 'nha_kho' ? math.min(level, 4) : level,
        if (type == 'nha_kho' && level > 4) 'wl': level,
        if (stolen != 0) 'st': stolen,
        if (last != null) 'lc': last,
        if (jobs.isNotEmpty) 'j': [for (final j in jobs) j.toJson()],
        if (flip) 'f': 1,
      };
  factory Obj.fromJson(Map<String, dynamic> j) => Obj(j['i'], j['t'], j['x'], j['y'])
    ..crop = j['c']
    ..start = j['s'] ?? 0
    ..end = j['e'] ?? 0
    ..count = j['n'] ?? 0
    ..level = j['wl'] ?? j['l'] ?? 0
    ..stolen = j['st'] ?? 0
    ..last = j['lc'] is String ? j['lc'] : null
    ..flip = j['f'] == 1 && Farm.canFlip(j['t'])
    ..jobs = [for (final e in (j['j'] as List? ?? [])) Job.fromJson(e)];
}

class Order {
  final int id;
  final String who;
  final Map<String, int> need;
  final int coins, xp;
  int waitUntil; // >0: slot is empty until then (after a discard)
  Order(this.id, this.who, this.need, this.coins, this.xp, {this.waitUntil = 0});
  Map<String, dynamic> toJson() =>
      {'i': id, 'w': who, 'n': need, 'c': coins, 'x': xp, 'u': waitUntil};
  factory Order.fromJson(Map<String, dynamic> j) => Order(j['i'], j['w'],
      Map<String, int>.from(j['n']), j['c'], j['x'], waitUntil: j['u'] ?? 0);
}

/// Something worth a floating label on the map (tile coords + text).
class Fx {
  final double x, y;
  final String text;
  /// An experience badge (drawn blue, a moment after the item label).
  final bool xp;
  /// The item gained ("+2 🌾"): its drawn icon replaces the emoji when
  /// there is one (render/farm_painter.dart).
  final String? item;
  Fx(this.x, this.y, this.text, {this.xp = false, this.item});
}

class Farm {
  NowFn now;
  int coins = 300, xp = 0, level = 1;
  int nextId = 1, seed = 1;
  final Set<int> lots = {};

  /// Cù lao bên sông (farm_far.dart): the ferry is built, lots owned there,
  /// errands claimed, and a saved cù lao this version could not read.
  bool farOpen = false;
  final Set<int> farLots = {}, farClaimed = {};
  Object? farRaw;

  /// Dọn kho (farm_stock.dart): items never sold by it, and the amount of
  /// each item kept last time.
  final Set<String> lockedItems = {};
  int tidyKeep = 0;

  /// The bank the player is on: 0 home, 1 the cù lao (not saved).
  int land = 0;
  final Map<String, int> inv = {};
  final List<Obj> objs = [];
  final Set<String> projects = {}; // finished village projects
  final Map<String, int> projectLv = {}; // upgrades: 2 or 3 (absent = 1)
  // Đơn đặc biệt hằng ngày: rolled each local day; waitUntil -1 = delivered.
  int dailyDay = 0;
  /// Special orders swapped for a rewarded ad today (reset with the day).
  int dailyRerolls = 0;
  final List<Order> daily = [];
  final List<Order> orders = [];
  final Map<String, int> stats = {};
  int quest = 0, questBase = 0;
  /// Quà đăng nhập: day key of the last gift and the streak day it was.
  int loginDay = 0, loginStreak = 0;
  /// Achievement tiers claimed, and the title shown to neighbours.
  final Map<String, int> ach = {};
  String title = '';
  /// Goods on this player's market stall.
  final List<Stall> stalls = [];
  /// Lễ hội: the festival whose orders are in [fest], and festival
  /// decorations won but not placed yet.
  String festKey = '';

  /// Lunar month ("2026-10") whose full moon was last admired.
  String moonKey = '';
  final List<Order> fest = [];
  final Map<String, int> giftDeco = {};
  /// Sân phơi: grain spread out to dry, how long it has dried (ms), when
  /// that was last worked out, the rain block that last soaked it, grain
  /// lost to rain since it was spread, and whether the tarp is on.
  final Map<String, int> yard = {};
  int yardDry = 0, yardT = 0, yardWet = -1, yardLost = 0;
  bool yardCover = false;

  /// Paid packs (farm_paid.dart): Gói khởi đầu taken, Hầm chứa unlocked,
  /// Thẻ Nhà Nông's last day (day key, 0 = never), its free Xong ngay used
  /// today, Vé Xong ngay held, and storage given by packs.
  bool starterTaken = false, hamChua = false, vuaLua = false;
  int cardUntil = 0, cardUseDay = 0, cardUsed = 0, tickets = 0, paidStorage = 0;
  /// Sự kiện tuần (farm_week.dart): the week (its Monday's day key),
  /// points made in it and milestones claimed. [weekCarried]: milestones
  /// of last week given automatically at the roll-over (not saved; the
  /// event sheet says so once).
  int weekKey = 0, weekPts = 0, weekClaimed = 0, weekCarried = 0;
  /// Câu cá (farm_river.dart): the day, casts used and ads watched.
  int riverDay = 0, riverUsed = 0, riverAds = 0;
  /// Đua top câu cá (1.9.0): the week, its fishing points (every landed
  /// catch, daily casts or not), and the day + coins of casts past the
  /// daily ones (capped, farm_river.dart).
  int fishWeek = 0, fishPts = 0, riverFunDay = 0, riverFunCoins = 0;
  /// Thương lái (farm_trader.dart): the visit its lines are for, and the
  /// lines (waitUntil -1 = sold).
  int traderVisit = 0;
  final List<Order> trader = [];
  /// Chuyến hàng lên phố (farm_truck.dart): the day and its crates
  /// (waitUntil -1 = loaded).
  int truckDay = 0;
  final List<Order> truck = [];
  /// Hội thi nông sản (farm_contest.dart): the week, its best specimen
  /// (hundredths), and the day + specimens counted on it.
  int contestWeek = 0, contestBest = 0, contestDay = 0, contestToday = 0;
  /// The last specimen (not saved; the contest sheet shows it).
  int lastSpecimen = 0;
  /// Thả diều (farm_luck.dart): the day, kites caught on it, and when the
  /// next may fly.
  int kiteDay = 0, kiteN = 0, kiteNext = 0;
  /// Nông sản OCOP (farm_ocop.dart): stars whose reward was taken, and the
  /// star just earned (not saved; the HUD says it once).
  final Map<String, int> ocop = {};
  String ocopFresh = '';
  /// Tình làng nghĩa xóm (farm_bond.dart): points and stories heard per
  /// villager, the day + who got a gift on it, the last day the caller was
  /// seen to, and the heart just reached (not saved).
  final Map<String, int> bond = {}, bondGot = {};
  int bondDay = 0, callerDay = 0;
  final List<String> bondGifts = [];
  String bondFresh = '';
  /// Bạn bè và Đổi công (farm_friends.dart): the list, who added this farm,
  /// its open đổi công, gifts taken (uid|day) and per-day counts.
  final Map<String, Friend> friends = {};
  final List<FriendInvite> friendInvites = [];
  FriendAsk? friendAsk;
  final Set<String> giftSeen = {};
  int giftDayKey = 0, giftsToday = 0, helpDayKey = 0, helpsToday = 0;
  /// Rolls for golden produce and extra goods (tests replace it).
  math.Random luck = math.Random();
  /// Coins the last fun catch sold for (not saved; the fishing sheet says it).
  int lastFunCoins = 0;
  /// Weekly leaderboards whose place prize is still to be looked up
  /// (services/rank_prizes.dart): [board, week, points], board 0 = the
  /// weekly event, 1 = fishing, 2 = Hội thi nông sản. [rankDone]: the last
  /// week settled per board.
  final List<List<int>> rankDue = [];
  final List<int> rankDone = [0, 0, 0];
  /// Ký ức làng quê: 1 = opened, not read yet; 2 = read (gift taken).
  final Map<String, int> mem = {};
  /// Memories opened while playing, for the "ký ức mới" card (not saved).
  final List<String> memFresh = [];
  bool _memInit = false;
  /// Tutorial step (new farms start at 0; [tutDone] when finished).
  int tut = tutDone;
  int rev = 0; // bumps on every change (render caches, autosave)
  final List<Fx> fx = [];
  void Function(int level)? onLevelUp;
  /// Sound cue for each successful action (file names in SoundService).
  void Function(String cue)? onSound;
  void _snd(String cue) => onSound?.call(cue);
  /// Analytics event for milestones (build, order, quest, ...).
  void Function(String name, Map<String, Object> params)? onEvent;
  void _ev(String name, [Map<String, Object> p = const {}]) => onEvent?.call(name, p);
  /// When this farm was last saved (ms since epoch); newest wins in cloud sync.
  int savedAt = 0;
  /// Farm name shown on the leaderboard (empty until the player picks one).
  String name = '';
  /// Ảnh đại diện (core/avatars.dart), '' until the player picks one.
  String avatar = '';
  /// Khung ảnh (avatars.dart frames), '' for none.
  String frame = '';
  /// Hội làng (farm_hoi.dart): the day, and paid results that day per game.
  int hoiDay = 0;
  final Map<String, int> hoiDone = {};
  /// Đám cưới làng (farm_hoi.dart): the week, its gifts, those brought.
  int wedWeek = 0;
  final Map<String, int> wedGifts = {};
  final Set<String> wedDone = {};
  /// Chợ nổi (farm_cho_noi.dart): the session and its boats, sessions
  /// traded at this month, the last one counted, the day a ticket was taken.
  int choNoiKey = 0, choNoiMonth = 0, choNoiCount = 0, choNoiCounted = 0, choNoiTicketDay = 0;
  final List<Barter> choNoi = [];
  /// Kèm cặp (farm_mentor.dart): this farm's sư phụ (state 1 asked, 2
  /// accepted; [mentorFrom] its level then), milestones paid / told, and
  /// the đệ tử it teaches or who asked.
  String mentorUid = '', mentorName = '';
  int mentorState = 0, mentorFrom = 0;
  final Set<int> mentorPaid = {}, mentorSent = {};
  final Map<String, Disciple> disciples = {};
  /// Mùa vụ (farm_mua_vu.dart): the season, its points, milestones claimed.
  int muaVuKey = 0, muaVuPts = 0, muaVuClaimed = 0;

  Farm({NowFn? now}) : now = now ?? wallClock;

  // ---------------------------------------------------------------- setup
  static Farm fresh({NowFn? now, int seed = 7}) {
    final f = Farm(now: now)..seed = seed;
    f.lots.addAll([lotIndex(1, 1), lotIndex(2, 1)]);
    f._add('nha', 6, 6);
    for (var i = 0; i < 4; i++) {
      f._add('ruong', 13 + (i % 2), 7 + i ~/ 2);
    }
    f._add('luong', 15, 7);
    f._add('tre', 6, 10);
    f._add('tre', 7, 11);
    f._add('rom_dong', 9, 6);
    f._scatterObstacles();
    f.inv['thoc'] = 6;
    f.tut = 0;
    f._ocopInit();
    f._fillOrders();
    return f;
  }

  Obj _add(String type, int x, int y) {
    final o = Obj(nextId++, type, x, y);
    objs.add(o);
    if (type == 'nha') o.level = 0;
    if (bdef(type).kind == BKind.tree) {
      final t = trees[type]!;
      o.start = now();
      o.end = o.start + treeMs(t, o);
    }
    _occ = null;
    return o;
  }

  /// Bushes, rocks and stumps to clear, on every lot (or only [only]).
  void _scatterObstacles([bool Function(int lot)? only, int salt = 0]) {
    final rng = math.Random(seed + salt);
    const kinds = ['bui', 'bui', 'da', 'goc_cay'];
    for (var lot = 0; lot < lotsPerSide * lotsPerSide; lot++) {
      if (only != null && !only(lot)) continue;
      final starting = lots.contains(lot);
      final n = starting ? 3 : 4 + rng.nextInt(4);
      final lx = (lot % lotsPerSide) * lotSize, ly = (lot ~/ lotsPerSide) * lotSize;
      var tries = 0, placed = 0;
      while (placed < n && tries++ < 60) {
        final x = lx + rng.nextInt(lotSize), y = ly + rng.nextInt(lotSize);
        if (starting && (x < 10 || y < 8 || x > 15)) continue; // keep the yard clear
        if (_canPlaceRaw(1, 1, x, y, ignoreOwnership: true)) {
          _add(kinds[rng.nextInt(kinds.length)], x, y);
          placed++;
        }
      }
    }
  }

  // ---------------------------------------------------------------- map
  static int lotIndex(int lx, int ly) => lx + ly * lotsPerSide;
  static int lotOf(int x, int y) => y >= farY
      ? farLotBase + x ~/ lotSize + ((y - farY) ~/ lotSize) * farLotsPerSide
      : lotIndex(x ~/ lotSize, y ~/ lotSize);

  static const roadX = 11;

  static String terrain(int x, int y) {
    if (y >= farY) return FarmFar.terrain(x, y - farY);
    if (y <= 1 || isLake(x, y)) return 'water';
    if (x == roadX) return 'road';
    return 'grass';
  }

  /// The lake (hồ sen) in the south-east of the outer ring.
  static bool isLake(int x, int y) {
    final dx = (x + .5 - 29.5) / 3.3, dy = (y + .5 - 29.5) / 2.6;
    return dx * dx + dy * dy <= 1;
  }

  /// Buildings that stand across the village road (the gate).
  static bool spansRoad(String type) => type == 'cong_lang';

  /// Where a placement preview of [type] may sit along x: a road-spanning
  /// building is centred on the road, everything else stays put.
  static int snapX(String type, int x) => spansRoad(type) ? roadX - bdef(type).w ~/ 2 : x;

  bool owned(int x, int y) =>
      y >= farY ? inside(x, y) && farLots.contains(lotOf(x, y) - farLotBase) : lots.contains(lotOf(x, y));

  /// A tile of either bank.
  static bool inside(int x, int y) => y >= farY
      ? x >= 0 && x < farSize && y < farY + farSize
      : x >= 0 && y >= 0 && x < mapSize && y < mapSize;

  /// Where a tile is kept in [occ].
  static int _ti(int x, int y) => y >= farY ? mapSize * mapSize + x + (y - farY) * farSize : x + y * mapSize;

  List<int?>? _occ;
  List<int?> get occ {
    if (_occ != null) return _occ!;
    final m = List<int?>.filled(mapSize * mapSize + farSize * farSize, null);
    for (final o in objs) {
      for (var dx = 0; dx < o.w; dx++) {
        for (var dy = 0; dy < o.h; dy++) {
          final x = o.x + dx, y = o.y + dy;
          if (!inside(x, y)) continue;
          m[_ti(x, y)] = o.id;
        }
      }
    }
    return _occ = m;
  }

  Obj? objAt(int x, int y) {
    if (!inside(x, y)) return null;
    final id = occ[_ti(x, y)];
    return id == null ? null : byId(id);
  }

  Obj? byId(int id) {
    for (final o in objs) {
      if (o.id == id) return o;
    }
    return null;
  }

  bool _canPlaceRaw(int w, int h, int x, int y,
      {int? ignore, bool ignoreOwnership = false}) {
    for (var dx = 0; dx < w; dx++) {
      for (var dy = 0; dy < h; dy++) {
        final tx = x + dx, ty = y + dy;
        if (!inside(tx, ty)) return false;
        if (terrain(tx, ty) != 'grass') return false;
        if (!ignoreOwnership && !owned(tx, ty)) return false;
        final id = occ[_ti(tx, ty)];
        if (id != null && id != ignore) return false;
      }
    }
    return true;
  }

  /// What can be turned to face the other way (Xoay): not plots, paths
  /// and rocks (all alike either way), nor the gate across the road.
  static bool canFlip(String type) {
    final k = bdef(type).kind;
    return k != BKind.paddy && k != BKind.bed && k != BKind.obstacle && type != 'duong_gach' && !spansRoad(type) &&
        !FarmFar.isRaft(type); // the canal is one tile wide
  }

  bool canPlace(String type, int x, int y, {int? ignore, bool flip = false}) {
    final d = bdef(type);
    if (y >= farY ? !farAllowed(type) : farOnlyBuildings.contains(type)) return false;
    if (spansRoad(type)) return _canSpanRoad(d, x, y, ignore: ignore);
    if (FarmFar.isRaft(type)) return !flip && _canPlaceRaft(x, y, ignore: ignore);
    return flip ? _canPlaceRaw(d.h, d.w, x, y, ignore: ignore) : _canPlaceRaw(d.w, d.h, x, y, ignore: ignore);
  }

  /// The gate: centred on the road, every tile owned and free, the side
  /// tiles on grass.
  bool _canSpanRoad(BuildingDef d, int x, int y, {int? ignore}) {
    if (x != snapX(d.id, x) || y <= 1 || y + d.h > mapSize) return false;
    for (var dx = 0; dx < d.w; dx++) {
      for (var dy = 0; dy < d.h; dy++) {
        final tx = x + dx, ty = y + dy;
        if (tx == roadX) {
          if (!owned(tx, ty)) return false;
          final id = occ[tx + ty * mapSize];
          if (id != null && id != ignore) return false;
        } else if (!_canPlaceRaw(1, 1, tx, ty, ignore: ignore)) {
          return false;
        }
      }
    }
    return true;
  }

  /// Saves from before the gate spanned the road: move it onto the road
  /// (nearest free row), or leave it where it is if there is no room.
  void _fixRoadBuildings() {
    for (final o in objs) {
      if (!spansRoad(o.type) || canPlace(o.type, o.x, o.y, ignore: o.id)) continue;
      final rows = [for (var y = 2; y < mapSize; y++) y]..sort((a, b) => (a - o.y).abs().compareTo((b - o.y).abs()));
      for (final y in rows) {
        if (canPlace(o.type, snapX(o.type, o.x), y, ignore: o.id)) {
          o.x = snapX(o.type, o.x);
          o.y = y;
          _occ = null;
          break;
        }
      }
    }
  }

  // ---------------------------------------------------------------- bonuses
  bool has(String project) => projects.contains(project);
  int projectLevel(String id) => has(id) ? (projectLv[id] ?? 1) : 0;
  /// A project's bonus (fraction): base × 1 / 1.5 / 2 by its level.
  double _pb(String id) => has(id) ? projectEffects[id]!.$2 / 100 * projectMult[projectLevel(id) - 1] : 0;
  double get _all => _pb('dinh_lang');
  double get _bedSpeed => _pb('gieng') + _all + perk(Perk.bed);
  double get _paddySpeed => _pb('tram_bom') + _all + perk(Perk.paddy);
  double get _factorySpeed => _pb('tram_dien') + _all + perk(Perk.workshop);
  double get _animalSpeed => _pb('tram_y_te') + _all + perk(Perk.animal);
  double get _treeSpeed => _pb('khuyen_nong') + _all + perk(Perk.tree);
  double get _fishSpeed => _pb('tram_nuoc') + _all + perk(Perk.pond);
  double get xpBonus => _pb('cong_lang') + _pb('truong') + perk(Perk.xp);
  /// Cầu bê tông (1.19): trees, rafts, pens and workshops on the cù lao.
  double get farBonus => _pb('cau_be_tong');
  /// Điểm thu gom rác: chance a bed or a tree gives twice.
  double get doubleChance => _pb('thu_gom_rac');
  /// Khu du lịch: orders with a dish in them pay this much more.
  double get touristBonus => _pb('du_lich');
  /// Trạm khí tượng: the yard dries faster and rain wets less grain.
  double get weatherGuard => _pb('tram_khi_tuong');
  /// Thư viện: the city truck pays this much more.
  double get truckExtra => _pb('thu_vien');
  bool _onFar(Obj? o) => o != null && o.y >= farY;

  /// How much faster the village projects make each kind of work, for the
  /// "Đang được giảm" line of the projects sheet.
  List<(String, double)> get speedSummary => [
        ('Ruộng lúa', _paddySpeed),
        ('Rau màu', _bedSpeed),
        ('Vật nuôi', _animalSpeed),
        ('Máy chế biến', _factorySpeed),
        ('Cây ăn quả', _treeSpeed),
        ('Ao cá', _fishSpeed),
        if (farBonus > 0) ('Ở cù lao (thêm)', farBonus),
      ];
  double get orderBonus =>
      _pb('duong_be_tong') + _pb('nha_van_hoa') + extraHouseCount * extraHouseOrderBonus + (cardActive ? cardOrderBonus : 0) + perk(Perk.order);
  double get marketBonus => _pb('cho_que') + _pb('buu_dien') + perk(Perk.market);
  /// Hợp tác xã: the trader pays this much more.
  double get traderBonus => _pb('htx') + perk(Perk.trader);
  /// Sân thể thao: the daily special orders pay this much more.
  double get dailyBonus => _pb('san_bong') + perk(Perk.daily);

  /// Scales today's undelivered special orders when [dailyBonus] changes
  /// (they were priced when the day rolled).
  void _rescaleDaily(double before) {
    final after = dailyBonus;
    if (after == before) return;
    final k = (1 + orderBonus + after) / (1 + orderBonus + before);
    for (var i = 0; i < daily.length; i++) {
      final o = daily[i];
      if (o.waitUntil < 0) continue;
      daily[i] = Order(o.id, o.who, o.need, (o.coins * k).round(), o.xp, waitUntil: o.waitUntil);
    }
  }

  /// The next upgrade of a finished project, or null at the top.
  ProjectUpgrade? nextProjectUpgrade(String id) {
    final lv = projectLevel(id);
    final ups = projectUpgrades[id];
    if (lv == 0 || ups == null || lv - 1 >= ups.length) return null;
    return ups[lv - 1];
  }

  String? canUpgradeProject(String id) {
    final u = nextProjectUpgrade(id);
    if (u == null) return 'Đã nâng cấp tối đa';
    if (level < u.level) return 'Cần đạt cấp ${u.level}';
    if (coins < u.coins) return 'Không đủ xu';
    for (final e in u.goods.entries) {
      if (countOf(e.key) < e.value) return 'Thiếu ${item(e.key).name}';
    }
    return null;
  }

  String? upgradeProject(String id) {
    final err = canUpgradeProject(id);
    if (err != null) return err;
    final u = nextProjectUpgrade(id)!;
    final dailyWas = dailyBonus;
    coins -= u.coins;
    _spend(u.goods);
    final lv = projectLevel(id) + 1;
    projectLv[id] = lv;
    stats['project_lv:$id'] = lv;
    _rescaleDaily(dailyWas);
    _stat('project_up');
    _snd('build');
    addXp(bdef(id).xp * lv);
    for (final o in objs) {
      if (o.type == id) _fx(o, '⬆️ Cấp $lv');
    }
    _ev('project_upgrade', {'type': id, 'to': lv});
    _changed();
    return null;
  }
  int get orderSlots =>
      4 +
      (has('cho_que') ? 1 : 0) +
      (has('nha_van_hoa') ? 1 : 0) +
      (projectLevel('nha_van_hoa') >= 3 ? 1 : 0) + // review Loan Nguyễn: max level should add a slot
      (has('du_lich') ? 1 : 0);

  int _dur(int seconds, double speed) => (seconds * 1000 * (1 - speed)).round();
  /// Growing time of [c] if planted now: the village bonus, then the
  /// weather (rain helps; a dry spell hurts fields without irrigation).
  int cropMs(CropDef c) {
    final ms = _dur(c.seconds, c.plot == Plot.paddy ? _paddySpeed : _bedSpeed);
    return (ms * weatherCropMult(c) * (cropInSeason(c) ? 1 - seasonSpeed : 1) * (luckyNow ? 1 - FarmLuck.luckySpeed : 1) * _ocopTime(c.product))
        .round();
  }

  Weather get weather => weatherAt(now());

  /// 0.8 under rain, 1.25 in a dry spell unless irrigated, else 1.
  double weatherCropMult(CropDef c) => switch (weather) {
        Weather.rain => 1 - rainSpeed,
        Weather.drought => has(c.plot == Plot.paddy ? 'tram_bom' : 'gieng') ? 1 : 1 + droughtSlow,
        Weather.sunny => 1,
      };
  /// The building's own level (farm_workshop.dart) and the product's OCOP
  /// stars come on top of the village's speed.
  int animalMs(AnimalDef a, [Obj? pen]) => (_dur(a.seconds, _animalSpeed) *
          (pen == null ? 1 : 1 - FarmWorkshop.penSpeed[workLevel(pen)]) *
          (_onFar(pen) ? 1 - farBonus : 1) *
          _ocopTime(a.product))
      .round();
  /// [pond]: on the cù lao (the rafts) the bridge speeds it up.
  int fishMs(FishDef f, [Obj? pond]) =>
      (_dur(f.seconds, _fishSpeed) *
              (pond == null ? 1 : 1 - FarmWorkshop.pondSpeed[workLevel(pond)]) *
              (_onFar(pond) ? 1 - farBonus : 1) *
              _ocopTime(f.product))
          .round();
  /// [o]: the tree itself; on the cù lao's silt it bears sooner.
  int treeMs(TreeDef t, [Obj? o]) =>
      (_dur(t.seconds, _treeSpeed) * _ocopTime(t.product) * (_onFar(o) ? 1 - farTreeSpeed - farBonus : 1)).round();
  int recipeMs(RecipeDef r, [Obj? fac]) => (_dur(r.seconds, _factorySpeed) *
          (fac == null ? 1 : 1 - FarmWorkshop.facSpeed[workLevel(fac)]) *
          (r.building == 'lo_banh' || r.building == 'xuong_mut' ? 1 - perk(Perk.bakery) : 1) *
          (_onFar(fac) ? 1 - farBonus : 1) *
          _ocopTime(r.product))
      .round();

  // ---------------------------------------------------------------- economy
  int get houseLevel => house?.level ?? 0;
  Obj? get house {
    for (final o in objs) {
      if (o.type == 'nha') return o;
    }
    return null;
  }

  /// The extra houses (nhà con cháu) built so far.
  Iterable<Obj> get extraHouses => objs.where((o) => o.type == 'nha_phu');
  int get extraHouseCount => extraHouses.length;
  int extraHouseCap(Obj o) => math.max(
      extraHouseMinStorage, (houseLevels[o.level.clamp(0, houseLevels.length - 1)].storage * extraHouseStorage).round());

  /// An extra house can go one style up, but never past the main house.
  HouseLevel? nextExtraHouse(Obj o) =>
      o.level < extraHouseMaxLevel && o.level + 1 <= houseLevel ? houseLevels[o.level + 1] : null;

  String? upgradeExtraHouse(Obj o) {
    if (o.level >= extraHouseMaxLevel) return 'Nhà đã nâng cấp tối đa';
    final n = nextExtraHouse(o);
    if (n == null) return 'Nâng cấp nhà chính trước đã';
    if (level < n.level) return 'Cần đạt cấp ${n.level}';
    if (coins < n.cost) return 'Không đủ xu';
    coins -= n.cost;
    o.level++;
    _ev('extra_house_upgrade', {'house': o.level, 'level': level});
    _snd('build');
    addXp(25 * o.level);
    _fx(o, '🏡 ${n.name}');
    _changed();
    return null;
  }

  int get storageCap => ((houseLevels[houseLevel].storage +
              paidStorage +
              hamChuaCap +
              extraHouses.fold<int>(0, (s, o) => s + extraHouseCap(o)) +
              objs.where((o) => o.def.kind == BKind.storage).fold(0, (s, o) => s + _warehouse(o).storage)) *
          (1 + _pb('kho_lanh')))
      .round();

  static WarehouseLevel _warehouse(Obj o) => warehouseLevels[o.level.clamp(0, warehouseLevels.length - 1)];

  int get warehouseCount => objs.where((o) => o.def.kind == BKind.storage).length;

  WarehouseLevel? nextWarehouse(Obj o) =>
      o.level + 1 < warehouseLevels.length ? warehouseLevels[o.level + 1] : null;

  String? upgradeWarehouse(Obj o) {
    final n = nextWarehouse(o);
    if (n == null) return 'Nhà kho đã nâng cấp tối đa';
    if (level < n.level) return 'Cần đạt cấp ${n.level}';
    if (coins < n.cost) return 'Không đủ xu';
    coins -= n.cost;
    o.level++;
    _snd('build');
    addXp(15 * o.level);
    _fx(o, '📦 +${n.storage - warehouseLevels[o.level - 1].storage}');
    _ev('warehouse_upgrade', {'level': o.level});
    _changed();
    return null;
  }
  int get stored => inv.values.fold(0, (a, b) => a + b);
  int countOf(String id) => inv[id] ?? 0;
  bool roomFor(int n) => stored + n <= storageCap;

  void _gain(String id, int n) {
    inv[id] = countOf(id) + n;
    _stat('get:$id', n);
  }

  bool _spend(Map<String, int> goods) {
    for (final e in goods.entries) {
      if (countOf(e.key) < e.value) return false;
    }
    for (final e in goods.entries) {
      inv[e.key] = countOf(e.key) - e.value;
      if (inv[e.key] == 0) inv.remove(e.key);
    }
    return true;
  }

  /// Part of a point left over by the bonus, carried to the next gain (not
  /// saved). Until 1.16.0 each gain was rounded on its own: +10% of the one
  /// point a rice plot gives was lost, and +50% of it counted as +100%.
  double _xpFrac = 0;

  void addXp(int n) {
    final exact = n * (1 + xpBonus) + _xpFrac;
    final gained = (exact + 1e-6).floor();
    _xpFrac = exact - gained;
    xp += gained;
    _xpGained += gained;
    while (xp >= xpToNext(level)) {
      xp -= xpToNext(level);
      level++;
      coins += 20 * level;
      onLevelUp?.call(level);
    }
    stats['level'] = level;
  }

  void _stat(String key, [int n = 1]) => stats[key] = (stats[key] ?? 0) + n;

  void _changed() {
    rev++;
    _occ = null;
    _flushXp();
  }

  // experience gained by the current action, shown as one "+N KN" badge
  // where the action happened (at the house when it has no place)
  int _xpGained = 0;
  (double, double)? _xpAt;

  void _flushXp() {
    if (_xpGained > 0) {
      final h = house;
      final at = _xpAt ?? (h == null ? (12.0, 9.0) : (h.x + h.w / 2, h.y + h.h / 2));
      fx.add(Fx(at.$1 + .3, at.$2 + .3, '+$_xpGained KN', xp: true));
    }
    _xpGained = 0;
    _xpAt = null;
  }

  void _fx(Obj o, String text, {String? item}) {
    fx.add(Fx(o.x + o.w / 2, o.y + o.h / 2, text, item: item));
    _xpAt ??= (o.x + o.w / 2, o.y + o.h / 2);
  }

  // ---------------------------------------------------------------- building
  int buildCost(String type) {
    final d = bdef(type);
    if (d.kind == BKind.paddy || d.kind == BKind.bed) {
      final n = objs.where((o) => o.type == type).length;
      return d.cost + n * 5; // each extra plot a bit dearer
    }
    if (d.kind == BKind.storage) {
      return warehouseBuildCost[warehouseCount.clamp(0, warehouseBuildCost.length - 1)];
    }
    if (type == 'nha_phu') return extraHouseBuildCost[extraHouseCount.clamp(0, extraHouseBuildCost.length - 1)];
    if (FarmFar.isRaft(type)) return nextRaftCost;
    return d.cost;
  }

  String? canBuy(String type) {
    final d = bdef(type);
    if (festivalDecos.contains(type)) {
      return giftCount(type) > 0 ? null : 'Quà lễ hội: giao đủ đơn lễ hội để nhận';
    }
    if (eventDecos.contains(type)) {
      return giftCount(type) > 0 ? null : 'Quà sự kiện tuần: đạt mốc cuối để nhận';
    }
    final prize = otherGiftDecos[type];
    if (prize != null) return giftCount(type) > 0 ? null : '$prize: chưa nhận được';
    if (type == 'ham_chua' && !hamChua) return 'Mở bằng gói Hầm chứa trong Cửa hàng';
    if (type == 'vua_lua' && !vuaLua) return 'Mở bằng gói Vựa lúa trong Cửa hàng';
    if (level < d.level) return 'Cần đạt cấp ${d.level}';
    if (land == 0 && farOnlyBuildings.contains(type)) return farOpen ? 'Chỉ có ở cù lao: sang sông để dựng' : 'Chỉ có ở cù lao: dựng Bến đò trước';
    if (land == 1 && d.w > 0 && !farAllowed(type)) return 'Chỉ dựng được ở bờ nhà';
    if (type == 'cau_be_tong' && !farOpen) return 'Cần dựng Bến đò sang cù lao trước';
    if (d.unique && (projects.contains(type) || objs.any((o) => o.type == type))) {
      return 'Đã xây rồi';
    }
    if (d.kind == BKind.storage && warehouseCount >= warehouseMax) return 'Tối đa $warehouseMax nhà kho';
    if (FarmFar.isRaft(type) && raftCount >= raftMax) return 'Tối đa $raftMax bè cá';
    if (type == 'nha_phu') {
      final n = extraHouseCount;
      if (n >= extraHouseLevels.length) return 'Tối đa ${extraHouseLevels.length} nhà con cháu';
      if (level < extraHouseLevels[n]) return 'Cần đạt cấp ${extraHouseLevels[n]}';
    }
    if (coins < buildCost(type)) return 'Không đủ xu';
    for (final e in d.goods.entries) {
      if (countOf(e.key) < e.value) return 'Thiếu ${item(e.key).name}';
    }
    return null;
  }

  String? build(String type, int x, int y, {bool flip = false}) {
    final err = canBuy(type);
    if (err != null) return err;
    final d = bdef(type);
    flip = flip && canFlip(type);
    if (d.w > 0 && !canPlace(type, x, y, flip: flip)) return 'Không đặt được ở đây';
    coins -= buildCost(type);
    _spend(d.goods);
    if (isGiftDeco(type)) giftDeco[type] = giftCount(type) - 1;
    if (d.kind == BKind.project) {
      final dailyWas = dailyBonus;
      projects.add(type);
      _rescaleDaily(dailyWas);
      _stat('project:$type');
      _ev('village_project', {'type': type, 'level': level});
    }
    if (d.w > 0) {
      final o = _add(type, x, y)..flip = flip;
      if (d.xp > 0) {
        _xpAt = (o.x + o.w / 2, o.y + o.h / 2);
      } else {
        _fx(o, '✓');
      }
    }
    _stat('build:$type');
    _ev('build', {'type': type, 'level': level});
    _snd('build');
    addXp(d.xp);
    _changed();
    return null;
  }

  String? move(Obj o, int x, int y, {bool? flip}) {
    final f = (flip ?? o.flip) && canFlip(o.type);
    if (!canPlace(o.type, x, y, ignore: o.id, flip: f)) return 'Không đặt được ở đây';
    o.x = x;
    o.y = y;
    o.flip = f;
    _snd('place');
    _changed();
    return null;
  }

  /// Xoay: [o] turned to face the other way where it stands. A
  /// non-square one needs room for its footprint the other way round.
  String? turn(Obj o) {
    if (!canFlip(o.type)) return 'Không xoay được';
    if (!canPlace(o.type, o.x, o.y, ignore: o.id, flip: !o.flip)) return 'Không đủ chỗ để xoay — dời đi chỗ khác rồi xoay';
    o.flip = !o.flip;
    _snd('place');
    _changed();
    return null;
  }

  /// Plots, trees, decorations, pens, ponds and workshops can be removed
  /// (no refund; animals, fish and anything in progress go with it).
  /// Workshops since 1.18 (Play review: "không bán nhà máy được").
  bool canRemove(Obj o) {
    final k = o.def.kind;
    if (k == BKind.storage) return stored <= storageCap - _warehouse(o).storage;
    if (o.type == 'san_phoi' && yard.isNotEmpty) return false; // grain on it
    if (o.type == 'ham_chua' || o.type == 'vua_lua') return false; // a paid building stays
    return k == BKind.paddy || k == BKind.bed || k == BKind.tree || k == BKind.deco || k == BKind.pen || k == BKind.pond ||
        k == BKind.factory;
  }

  void remove(Obj o) {
    objs.remove(o);
    // a festival or event gift goes back to the bag, to put somewhere else
    if (isGiftDeco(o.type)) giftDeco[o.type] = giftCount(o.type) + 1;
    _snd('remove');
    _changed();
  }

  String? clearObstacle(Obj o) {
    if (!owned(o.x, o.y)) return 'Phải mua mảnh đất này trước';
    final d = o.def;
    if (coins < d.cost) return 'Không đủ xu';
    coins -= d.cost;
    objs.remove(o);
    _stat('clear');
    _snd('chop');
    addXp(d.xp);
    _xpAt = (o.x + .5, o.y + .5);
    _changed();
    return null;
  }

  // ---------------------------------------------------------------- land
  bool lotAdjacent(int lot) {
    if (lot >= farLotBase) return _farLotAdjacent(lot - farLotBase);
    final lx = lot % lotsPerSide, ly = lot ~/ lotsPerSide;
    for (final d in const [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
      final nx = lx + d[0], ny = ly + d[1];
      if (nx < 0 || ny < 0 || nx >= lotsPerSide || ny >= lotsPerSide) continue;
      if (lots.contains(lotIndex(nx, ny))) return true;
    }
    return false;
  }

  /// Price and level of lot [lot], on whichever bank it is.
  int lotPriceOf(int lot) => lot >= farLotBase ? nextFarLotPrice : nextLotPrice;
  int lotLevelOf(int lot) => lot >= farLotBase ? nextFarLotLevel : nextLotLevel;

  int get nextLotPrice => lotPrice(lots.length);
  int get nextLotLevel => lotLevel(lots.length);

  String? canBuyLot(int lot) {
    if (lot >= farLotBase ? farLots.contains(lot - farLotBase) : lots.contains(lot)) return 'Đã là đất của bạn';
    if (!lotAdjacent(lot)) return 'Chỉ mua được mảnh liền kề đất nhà';
    if (level < lotLevelOf(lot)) return 'Cần đạt cấp ${lotLevelOf(lot)}';
    if (coins < lotPriceOf(lot)) return 'Không đủ xu';
    return null;
  }

  String? buyLot(int lot) {
    final err = canBuyLot(lot);
    if (err != null) return err;
    coins -= lotPriceOf(lot);
    if (lot >= farLotBase) {
      farLots.add(lot - farLotBase);
      _stat('far_lot');
      _ev('buy_far_lot', {'lots': farLots.length, 'level': level});
    } else {
      lots.add(lot);
      _stat('lot');
      _ev('buy_lot', {'lots': lots.length});
    }
    _snd('build');
    addXp(10 * lots.length);
    _changed();
    return null;
  }

  // ---------------------------------------------------------------- fields
  bool isReady(Obj o) => o.end != 0 && now() >= o.end;
  double progress(Obj o) {
    if (o.end == 0) return 0;
    final total = o.end - o.start;
    if (total <= 0) return 1;
    return ((now() - o.start) / total).clamp(0.0, 1.0);
  }

  int remainingMs(Obj o) => math.max(0, o.end - now());

  bool cropFits(Obj field, CropDef c) =>
      (c.plot == Plot.paddy) == (field.def.kind == BKind.paddy);

  String? plant(Obj f, String cropId) {
    final c = crops[cropId]!;
    if (!cropFits(f, c)) {
      return c.plot == Plot.paddy ? 'Lúa phải cấy dưới ruộng nước' : 'Cây này trồng trên luống';
    }
    if (f.crop != null) return null;
    if (level < c.level) return 'Cần đạt cấp ${c.level}';
    if (farCrops.contains(cropId) && f.y < farY) return '${c.name} chỉ hợp đất phù sa cù lao';
    if (coins < c.seed) return 'Không đủ xu mua giống';
    coins -= c.seed;
    f.crop = cropId;
    f.last = cropId;
    f.start = now();
    f.end = f.start + cropMs(c);
    _stat('plant:$cropId');
    _snd('plant');
    _changed();
    return null;
  }

  String? harvest(Obj f) {
    if (f.crop == null || !isReady(f)) return null;
    final c = crops[f.crop]!;
    final extra = c.bonus != null ? 1 : 0;
    var n = readyYield(f);
    if (!roomFor(n + extra)) return 'Kho đầy! Bán bớt hoặc nâng cấp nhà';
    // Điểm thu gom rác: compost on the beds (not the paddies); goods only,
    // the XP stays the same
    if (c.plot == Plot.bed && _twice() && roomFor(n * 2 + extra)) n *= 2;
    _make(c.product, n);
    if (c.bonus != null) _gain(c.bonus!, 1);
    _stat('harvest:${c.id}');
    _snd('harvest');
    addXp(c.xp);
    _fx(f, '+$n ${item(c.product).icon}', item: c.product);
    if (c.plot == Plot.paddy) _spreadGrain(c.product, n);
    _weekAdd(WeekKind.field, n);
    _contestHarvest(f, cropId: c.id);
    f.last = f.crop;
    f.crop = null;
    f.start = f.end = 0;
    f.stolen = 0;
    _changed();
    return null;
  }

  String? fertilize(Obj f) {
    if (f.crop == null || isReady(f)) return null;
    if (countOf('phan') < 1) return 'Cần phân chuồng (nuôi trâu)';
    _spend({'phan': 1});
    final t = now();
    f.end = t + (f.end - t) ~/ 2;
    _stat('fertilize');
    _snd('sparkle');
    _fx(f, '⚡');
    _changed();
    return null;
  }

  bool _twice() {
    final p = doubleChance;
    return p > 0 && luck.nextDouble() < p;
  }

  // ---------------------------------------------------------------- trees
  String? pickTree(Obj o) {
    final t = trees[o.type]!;
    if (!isReady(o)) return null;
    var n = readyYield(o);
    if (!roomFor(n)) return 'Kho đầy!';
    if (_twice() && roomFor(n * 2)) n *= 2;
    _make(t.product, n);
    _snd('pick');
    addXp(t.xp);
    _fx(o, '+$n ${item(t.product).icon}', item: t.product);
    _weekAdd(WeekKind.fruit, n);
    _contestHarvest(o, treeId: o.type);
    o.stolen = 0;
    o.start = now();
    o.end = o.start + treeMs(t, o);
    _changed();
    return null;
  }

  // ---------------------------------------------------------------- pens
  String? buyAnimal(Obj pen) {
    final a = animalForPen(pen.type)!;
    if (pen.count >= penMax(pen)) return 'Chuồng đã đầy';
    if (coins < a.price) return 'Không đủ xu';
    coins -= a.price;
    pen.count++;
    _stat('buy:${a.id}');
    _snd(a.id);
    addXp(1);
    _changed();
    return null;
  }

  String? feed(Obj pen) {
    final a = animalForPen(pen.type)!;
    if (pen.count == 0) return 'Chuồng chưa có con nào';
    if (pen.end != 0) return null;
    if (countOf(a.feed) < pen.count) {
      return 'Cần ${pen.count} ${item(a.feed).name} để cho ăn';
    }
    _spend({a.feed: pen.count});
    pen.start = now();
    pen.end = pen.start + animalMs(a, pen);
    _stat('feed:${a.id}');
    _snd('feed');
    _changed();
    return null;
  }

  String? collect(Obj pen) {
    final a = animalForPen(pen.type)!;
    if (!isReady(pen)) return null;
    final n = readyYield(pen);
    if (!roomFor(n)) return 'Kho đầy!';
    _make(a.product, n);
    final meat = meatOf[a.id];
    var meatN = 0;
    if (meat != null && luck.nextDouble() < meatChance(workLevel(pen))) {
      meatN = 1 + luck.nextInt(2);
      if (!roomFor(meatN)) meatN = 0;
      if (meatN > 0) _make(meat, meatN);
    }
    final (gold, goldCoins) = _rollGold(pen, a.product, n);
    if (gold > 0) {
      coins += goldCoins;
      _stat('golden', gold);
      fx.add(Fx(pen.x + pen.w / 2 - .5, pen.y + pen.h / 2 - .5, '🌟 +${fmtNum(goldCoins)} 🪙'));
    }
    _snd(a.id);
    addXp(a.xp * pen.count);
    _fx(pen, '+$n ${item(a.product).icon}', item: a.product);
    if (meatN > 0) fx.add(Fx(pen.x + pen.w / 2 + .4, pen.y + pen.h / 2 + .3, '+$meatN ${item(meat!).name}', item: meat));
    _weekAdd(WeekKind.animal, n);
    pen.start = pen.end = 0;
    pen.stolen = 0;
    _changed();
    return null;
  }

  // ---------------------------------------------------------------- ponds
  String? stock(Obj pond, String fishId) {
    final f = fishes[fishId]!;
    if (pond.crop != null) return null;
    if (raftFish.contains(fishId) != FarmFar.isRaft(pond.type)) {
      return raftFish.contains(fishId) ? '${f.name} chỉ nuôi trên bè cá' : 'Bè cá chỉ nuôi ${raftFish.map((id) => fishes[id]!.name.toLowerCase()).join(', ')}';
    }
    if (level < f.level) return 'Cần đạt cấp ${f.level}';
    if (coins < f.fry) return 'Không đủ xu mua giống';
    coins -= f.fry;
    pond.crop = fishId;
    pond.last = fishId;
    pond.start = now();
    pond.end = pond.start + fishMs(f, pond);
    _stat('stock:$fishId');
    _snd('splash');
    _changed();
    return null;
  }

  String? catchFish(Obj pond) {
    if (pond.crop == null || !isReady(pond)) return null;
    final f = fishes[pond.crop]!;
    final n = readyYield(pond);
    if (!roomFor(n)) return 'Kho đầy!';
    _make(f.product, n);
    _snd('splash');
    addXp(f.xp);
    _fx(pond, '+$n ${item(f.product).icon}', item: f.product);
    _weekAdd(WeekKind.fish, n);
    pond.crop = null;
    pond.start = pond.end = 0;
    pond.stolen = 0;
    _changed();
    return null;
  }

  // ---------------------------------------------------------------- factories
  String? startJob(Obj fac, String recipeId) {
    final r = recipes[recipeId]!;
    if (level < r.level) return 'Cần đạt cấp ${r.level}';
    // finished batches are taken first and never hold a queue slot (review
    // Châu Châu, 1.18.1: the queue stopped until they were collected); if
    // the storage is full they wait, up to another queue's worth
    final t = now();
    if (fac.jobs.any((j) => t >= j.end)) collectJobs(fac);
    if (fac.jobs.length - readyJobs(fac) >= queueMax(fac)) return 'Hàng chờ đã đầy';
    if (fac.jobs.length >= 2 * queueMax(fac)) return 'Kho đầy, chưa lấy được hàng!';
    if (!_spend(r.inputs)) return 'Thiếu nguyên liệu';
    final begin = fac.jobs.isEmpty ? t : math.max(t, fac.jobs.last.end);
    fac.jobs.add(Job(recipeId, begin + recipeMs(r, fac)));
    _snd('work');
    _changed();
    return null;
  }

  int readyJobs(Obj fac) => fac.jobs.where((j) => now() >= j.end).length;

  String? collectJobs(Obj fac) {
    final t = now();
    var got = 0;
    String? err;
    while (fac.jobs.isNotEmpty && t >= fac.jobs.first.end) {
      final r = recipes[fac.jobs.first.recipe]!;
      if (!roomFor(r.out)) {
        err = 'Kho đầy!';
        break;
      }
      fac.jobs.removeAt(0);
      // a better workshop sometimes makes one more (if it fits)
      final more = luck.nextDouble() < FarmWorkshop.facExtra[workLevel(fac)] && roomFor(r.out + 1);
      final out = r.out + (more ? 1 : 0);
      _make(r.product, out);
      addXp(r.xp);
      _fx(fac, '${more ? '🌟 ' : ''}+$out ${item(r.product).icon}', item: r.product);
      _weekAdd(WeekKind.craft, out);
      got++;
    }
    if (got > 0) {
      _snd('collect');
      _changed();
    }
    return err;
  }

  // ---------------------------------------------------------------- rewards

  /// What [speedUp] would skip on [o], in ms (0 = nothing to speed up).
  int speedUpMs(Obj o) {
    final t = now();
    if (o.def.kind == BKind.factory) {
      for (final j in o.jobs) {
        if (j.end > t) return j.end - t;
      }
      return 0;
    }
    return o.end > t ? o.end - t : 0;
  }

  /// Rewarded-ad boost: finishes what [o] is growing/making right now (for
  /// a workshop, the batch in progress; the queue behind it moves up).
  String? speedUp(Obj o) {
    final d = speedUpMs(o);
    if (d <= 0) return 'Không có gì để làm nhanh';
    if (o.def.kind == BKind.factory) {
      for (final j in o.jobs) {
        if (j.end > now()) j.end -= d;
      }
    } else {
      o.start -= d;
      o.end -= d;
    }
    _stat('speedup');
    _snd('sparkle');
    _fx(o, '⚡');
    _changed();
    return null;
  }

  /// Extra coins (rewarded ad on level-up).
  void bonusCoins(int n) {
    coins += n;
    _fx(house ?? objs.first, '+$n 🪙');
    _snd('coin');
    _changed();
  }

  /// Rough progress score: compares two saves of the same farm.
  int get progressScore => level * 1000000 + xp;

  // ---------------------------------------------------------------- house
  HouseLevel? get nextHouse =>
      houseLevel + 1 < houseLevels.length ? houseLevels[houseLevel + 1] : null;

  String? upgradeHouse() {
    final n = nextHouse;
    if (n == null) return 'Nhà đã nâng cấp tối đa';
    if (level < n.level) return 'Cần đạt cấp ${n.level}';
    if (coins < n.cost) return 'Không đủ xu';
    coins -= n.cost;
    house!.level++;
    stats['house'] = house!.level;
    _ev('house_upgrade', {'house': house!.level, 'level': level});
    _snd('build');
    addXp(25 * house!.level);
    _fx(house!, '🏠 ${n.name}');
    _changed();
    return null;
  }

  // ---------------------------------------------------------------- market
  int sellPrice(String id) => (worth(id) * (1 + marketBonus)).round();

  String? sell(String id, int n) {
    if (countOf(id) < n || n <= 0) return 'Không đủ hàng';
    _spend({id: n});
    coins += sellPrice(id) * n;
    _stat('sell', n);
    _snd('coin');
    _changed();
    return null;
  }

  // ---------------------------------------------------------------- orders
  /// Items the player can currently produce (orders only ask for these).
  List<String> producible() {
    final out = <String>{};
    final types = objs.map((o) => o.type).toSet();
    for (final c in crops.values) {
      if (c.level <= level && (farOpen || !farCrops.contains(c.id))) {
        final plot = c.plot == Plot.paddy ? 'ruong' : 'luong';
        if (types.contains(plot)) out.add(c.product);
      }
    }
    for (final o in objs) {
      final k = o.def.kind;
      if (k == BKind.pen && o.count > 0) out.add(animalForPen(o.type)!.product);
      if (k == BKind.tree) out.add(trees[o.type]!.product);
    }
    for (final f in fishes.values) {
      if (f.level <= level && types.contains(raftFish.contains(f.id) ? 'be_ca' : 'ao')) out.add(f.product);
    }
    for (final r in recipes.values) {
      if (r.level <= level && types.contains(r.building) &&
          r.inputs.keys.every(out.contains)) {
        out.add(r.product);
      }
    }
    out.remove('rom');
    out.remove('phan');
    return out.toList()..sort();
  }

  Order _makeOrder(math.Random rng) {
    final pool = producible();
    if (pool.isEmpty) pool.add('thoc');
    final kinds = math.min(pool.length, 1 + rng.nextInt(level < 3 ? 2 : 3));
    final pick = <String>{};
    while (pick.length < kinds) {
      pick.add(pool[rng.nextInt(pool.length)]);
    }
    final need = <String, int>{};
    var value = 0;
    var worthSum = 0.0; // with OCOP stars: what is paid; xp goes by the plain price
    for (final id in pick) {
      final p = item(id).price;
      final maxQ = p < 10 ? 6 : p < 30 ? 4 : p < 90 ? 3 : 2;
      final q = 1 + rng.nextInt(maxQ);
      need[id] = q;
      value += p * q;
      worthSum += worth(id) * q;
    }
    // Khu du lịch: visitors from the city pay more for a dish
    final tourist = pick.any(isDish) ? touristBonus : 0.0;
    final coins = (worthSum * (1.45 + rng.nextDouble() * 0.4) * (1 + orderBonus + tourist)).round();
    final xpGain = math.max(2, (value / 6).round());
    return Order(nextId++, villagers[rng.nextInt(villagers.length)], need, coins, xpGain);
  }

  void _fillOrders() {
    final rng = math.Random(seed * 7919 + nextId);
    while (orders.length < orderSlots) {
      orders.add(_makeOrder(rng));
    }
  }

  // ---------------------------------------------------------------- neighbours
  /// What a ripe [o] gives (product id), or null if nothing is ready.
  String? readyProduct(Obj o) {
    if (!isReady(o)) return null;
    return switch (o.def.kind) {
      BKind.paddy || BKind.bed => o.crop == null ? null : crops[o.crop]!.product,
      BKind.tree => trees[o.type]!.product,
      BKind.pen => o.count > 0 ? animalForPen(o.type)!.product : null,
      BKind.pond => o.crop == null ? null : fishes[o.crop]!.product,
      _ => null,
    };
  }

  /// How many [o] gives now, less what neighbours took (never below 1).
  int readyYield(Obj o) {
    final full = switch (o.def.kind) {
      BKind.paddy || BKind.bed => o.crop == null ? 0 : crops[o.crop]!.yield,
      BKind.tree => trees[o.type]!.yield,
      BKind.pen => o.count,
      BKind.pond => o.crop == null ? 0 : fishes[o.crop]!.yield + FarmWorkshop.pondMore[workLevel(o)],
      _ => 0,
    };
    return math.max(1, full - o.stolen);
  }

  /// Something a neighbour could still take one of.
  bool canBeStolen(Obj o) => readyProduct(o) != null && readyYield(o) > 1;

  /// Harvest/pick/collect/catch, whichever fits [o].
  String? harvestAny(Obj o) => switch (o.def.kind) {
        BKind.paddy || BKind.bed => harvest(o),
        BKind.tree => pickTree(o),
        BKind.pen => collect(o),
        BKind.pond => catchFish(o),
        _ => null,
      };

  // ---------------------------------------------------------------- do it all
  /// Things that one tap of Thu hết would take in: ripe fields, trees,
  /// pens and ponds, finished workshop batches and dry grain on the yard.
  bool _ripe(Obj o) => switch (o.def.kind) {
        BKind.paddy || BKind.bed || BKind.tree || BKind.pen || BKind.pond => readyProduct(o) != null,
        BKind.factory => readyJobs(o) > 0,
        BKind.deco => o.type == 'san_phoi' && yardDone,
        _ => false,
      };

  int get readyCount => hereObjs.where(_ripe).length;

  /// Thu hết: takes in everything ripe, nearest the house first. Stops at
  /// a full storage. Returns how many places gave something, and why it
  /// stopped early (null when it got everything).
  (int, String?) harvestAll() {
    var n = 0;
    final h = house;
    final hx = h?.x ?? 6, hy = h?.y ?? 6;
    final todo = hereObjs.where(_ripe).toList()
      ..sort((a, b) => ((a.x - hx).abs() + (a.y - hy).abs()).compareTo((b.x - hx).abs() + (b.y - hy).abs()));
    for (final o in todo) {
      final err = o.def.kind == BKind.factory
          ? collectJobs(o)
          : o.type == 'san_phoi'
              ? collectYard()
              : harvestAny(o);
      if (err != null) {
        if (n > 0) _stat('harvest_all');
        return (n, err);
      }
      n++;
    }
    if (n > 0) {
      _stat('harvest_all');
      _ev('harvest_all', {'n': n, 'level': level});
    }
    return (n, null);
  }

  /// What Gieo lại would do: empty plots and ponds with a last crop/fish
  /// still allowed, and idle pens with animals.
  bool _redo(Obj o) => switch (o.def.kind) {
        BKind.paddy || BKind.bed =>
          o.crop == null && o.last != null && crops[o.last] != null && crops[o.last]!.level <= level &&
              cropFits(o, crops[o.last]!),
        BKind.pond => o.crop == null && o.last != null && fishes[o.last] != null && fishes[o.last]!.level <= level,
        BKind.pen => o.count > 0 && o.end == 0,
        _ => false,
      };

  int get redoCount => hereObjs.where(_redo).length;

  /// Gieo lại: sows each empty plot with what grew there last, restocks the
  /// ponds and feeds the pens. Returns (sown, stocked, fed) and the first
  /// thing that ran out (seed money or feed).
  (int, int, int, String?) redoAll() {
    var sown = 0, stocked = 0, fed = 0;
    String? err;
    for (final o in hereObjs.where(_redo).toList()) {
      final k = o.def.kind;
      final e = k == BKind.pen ? feed(o) : k == BKind.pond ? stock(o, o.last!) : plant(o, o.last!);
      if (e != null) {
        // out of seed money or feed: say so, but keep doing what still can
        err ??= e;
        continue;
      }
      if (k == BKind.pen) {
        fed++;
      } else if (k == BKind.pond) {
        stocked++;
      } else {
        sown++;
      }
    }
    if (sown + stocked + fed > 0) {
      _stat('redo_all');
      _ev('redo_all', {'n': sown + stocked + fed, 'level': level});
    }
    return (sown, stocked, fed, err);
  }

  static const helpLimit = 10, stealLimit = 3;

  /// Per-day counts of what this player did at each neighbour.
  final Map<String, int> visitLog = {};
  String _vk(String uid, String kind) => '${dayKey(now())}|$uid|$kind';
  int visitCount(String uid, String kind) => visitLog[_vk(uid, kind)] ?? 0;

  void _visitAdd(String uid, String kind) {
    final today = '${dayKey(now())}|';
    visitLog.removeWhere((k, _) => !k.startsWith(today));
    visitLog[_vk(uid, kind)] = visitCount(uid, kind) + 1;
  }

  /// Reward for harvesting [product] for a neighbour: xp and coins.
  (int, int) helpReward(String product) => (math.max(2, item(product).price ~/ 4), 2 * level);

  /// Visitor side: helped neighbour [uid] harvest [product].
  String? rewardHelp(String uid, String product) {
    if (visitCount(uid, 'help') >= helpLimit) return 'Hôm nay đã giúp nhà này đủ $helpLimit lần';
    final (x, c) = helpReward(product);
    _visitAdd(uid, 'help');
    coins += c;
    addXp(x);
    _stat('help');
    _snd('harvest');
    _changed();
    return null;
  }

  /// Fine when a scarecrow catches you picking.
  int get stealFine => 10 * level;

  /// Visitor side: took one [product] from neighbour [uid].
  String? takeStolen(String uid, String product) {
    if (visitCount(uid, 'steal') >= stealLimit) return 'Hôm nay đã hái trộm nhà này đủ $stealLimit lần';
    if (!roomFor(1)) return 'Kho đầy!';
    _visitAdd(uid, 'steal');
    _gain(product, 1);
    _stat('steal');
    _snd('pick');
    _changed();
    return null;
  }

  /// Visitor side: caught by a scarecrow; pays the fine.
  int payFine(String uid) {
    _visitAdd(uid, 'steal');
    final f = math.min(coins, stealFine);
    coins -= f;
    _stat('caught');
    _snd('error');
    _changed();
    return f;
  }

  /// Chance a steal is caught: 15% per scarecrow (at most 45%), plus 25%
  /// while the guard dog is fed, plus the solar street lamps; at most 90%.
  double get catchChance {
    final d = dog;
    return math.min(.9, math.min(.45, .15 * objs.where((o) => o.type == 'bu_nhin').length) +
        (d != null && dogAwake(d) ? FarmMore.dogCatch : 0) +
        _pb('den_duong'));
  }

  /// Owner side: applies what a neighbour did while away. Returns false
  /// when it no longer fits (already harvested, replanted, storage full).
  bool applyVisit(String kind, int objId, int start, {int fine = 0}) {
    if (kind == 'caught') {
      coins += fine;
      _changed();
      return true;
    }
    final o = byId(objId);
    if (o == null || o.start != start || readyProduct(o) == null) return false;
    if (kind == 'help') return harvestAny(o) == null;
    if (kind == 'steal' && canBeStolen(o)) {
      o.stolen++;
      _changed();
      return true;
    }
    return false;
  }

  // ---------------------------------------------------------------- daily
  static const dailyLevel = 6;

  static int dayKey(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    return d.year * 10000 + d.month * 100 + d.day;
  }

  /// Ms until the daily orders change (local midnight).
  int get dailyResetMs {
    final d = DateTime.fromMillisecondsSinceEpoch(now());
    return DateTime(d.year, d.month, d.day + 1).millisecondsSinceEpoch - now();
  }

  /// Coins for delivering all three daily orders.
  int get dailyAllBonus => 150 * level;

  bool get dailyAllDone => daily.isNotEmpty && daily.every((o) => o.waitUntil < 0);

  /// New special orders when the day changes.
  void rollDaily() {
    if (level < dailyLevel) return;
    final k = dayKey(now());
    if (k == dailyDay && daily.isNotEmpty) return;
    dailyDay = k;
    dailyRerolls = 0;
    daily.clear();
    final rng = math.Random(seed * 31 + k);
    for (var tier = 0; tier < 3; tier++) {
      daily.add(_makeDaily(rng, tier));
    }
    _changed();
  }

  /// A special order: bigger, from the dearer goods, paid about double.
  Order _makeDaily(math.Random rng, int tier, {List<String>? goods, double pay = 1}) {
    final pool = [...(goods ?? producible())]..sort((a, b) => item(a).price.compareTo(item(b).price));
    if (pool.isEmpty) pool.add('thoc');
    final from = (pool.length * const [0.0, .35, .6][tier]).floor().clamp(0, pool.length - 1);
    final top = pool.sublist(from);
    final kinds = math.min(top.length, 2 + (tier == 2 ? 1 : 0));
    final pick = <String>{};
    while (pick.length < kinds) {
      pick.add(top[rng.nextInt(top.length)]);
    }
    final need = <String, int>{};
    var value = 0;
    var worthSum = 0.0;
    for (final id in pick) {
      final p = item(id).price;
      final base = p < 10 ? 8 : p < 30 ? 6 : p < 90 ? 4 : p < 200 ? 3 : 2;
      final q = base + rng.nextInt(base) + tier;
      need[id] = q;
      value += p * q;
      worthSum += worth(id) * q;
    }
    // festival orders (goods given) don't get the sports ground's bonus
    final coins = (worthSum * (2.1 + tier * .3) * (1 + orderBonus + (goods == null ? dailyBonus : 0)) * pay).round();
    final xpGain = math.max(5, (value / 4).round());
    return Order(nextId++, villagers[rng.nextInt(villagers.length)], need, coins, xpGain);
  }

  /// Đổi đơn: a rewarded ad swaps an undelivered special order for another
  /// of the same tier (Play review by Hoàng Trần, 2026-12-07).
  static const dailyRerollMax = 3;
  int get dailyRerollsLeft => math.max(0, dailyRerollMax - dailyRerolls);

  String? rerollDaily(Order o) {
    final i = daily.indexOf(o);
    if (i < 0 || o.waitUntil < 0) return 'Đơn này đã giao';
    if (dailyRerollsLeft == 0) return 'Hôm nay đã đổi đủ $dailyRerollMax đơn';
    final rng = math.Random(seed * 31 + dailyDay * 7 + dailyRerolls * 1009 + i);
    final old = o.need.keys.toSet();
    var n = _makeDaily(rng, i);
    // other goods than before when the pool allows
    for (var tries = 0; tries < 5 && n.need.keys.toSet().containsAll(old); tries++) {
      n = _makeDaily(rng, i);
    }
    daily[i] = n;
    dailyRerolls++;
    _stat('daily_reroll');
    _ev('daily_reroll', {'tier': i, 'level': level});
    _changed();
    return null;
  }

  String? deliverDaily(Order o) {
    if (o.waitUntil < 0) return 'Đã giao rồi';
    if (!_spend(o.need)) return 'Chưa đủ hàng';
    coins += o.coins;
    addXp(o.xp);
    o.waitUntil = -1;
    _stat('daily');
    _bondOrder(o, special: true);
    _weekAdd(WeekKind.order, 3);
    _snd('cash');
    _ev('daily_delivered', {'count': stats['daily']!, 'level': level});
    if (dailyAllDone) {
      coins += dailyAllBonus;
      if (house != null) _fx(house!, '🎁 +${fmtNum(dailyAllBonus)} xu');
      _ev('daily_all_done', {'level': level});
    }
    _changed();
    return null;
  }

  /// Turn waiting slots into fresh orders once their timer is up.
  void tickOrders() {
    rollDaily();
    rollFestival();
    if (weekOpen) rollWeek();
    if (level >= FarmRiver.riverLevel) rollFish();
    if (contestOpen) rollContest();
    rollTrader();
    rollTruck();
    settleYard();
    checkMemories();
    final t = now();
    final rng = math.Random(seed * 31 + nextId + t ~/ 1000);
    var changed = false;
    for (var i = 0; i < orders.length; i++) {
      if (orders[i].waitUntil > 0 && t >= orders[i].waitUntil) {
        orders[i] = _makeOrder(rng);
        changed = true;
      }
    }
    if (orders.length < orderSlots) {
      _fillOrders();
      changed = true;
    }
    if (changed) _changed();
  }

  bool canDeliver(Order o) =>
      o.waitUntil == 0 && o.need.entries.every((e) => countOf(e.key) >= e.value);

  String? deliver(Order o) {
    if (o.waitUntil > 0) return null;
    if (!_spend(o.need)) return 'Chưa đủ hàng';
    coins += o.coins;
    addXp(o.xp);
    _stat('order');
    _bondOrder(o);
    _weekAdd(WeekKind.order, 1);
    _ev('order_delivered', {'count': stats['order']!, 'level': level});
    _snd('cash');
    final i = orders.indexOf(o);
    orders[i] = Order(nextId++, '', const {}, 0, 0, waitUntil: now() + 20 * 1000);
    _changed();
    return null;
  }

  /// A waiting order slot fills right away (rewarded ad).
  void callOrder(Order o) {
    final i = orders.indexOf(o);
    if (i < 0 || o.waitUntil <= 0) return;
    orders[i] = _makeOrder(math.Random(seed * 31 + nextId + now()));
    _stat('call_order');
    _changed();
  }

  void discard(Order o) {
    final i = orders.indexOf(o);
    if (i < 0) return;
    orders[i] = Order(nextId++, '', const {}, 0, 0, waitUntil: now() + 90 * 1000);
    _changed();
  }

  // ---------------------------------------------------------------- quests
  QuestDef? get currentQuest => quest < questChain.length ? questChain[quest] : null;

  int questValue(QuestDef q) {
    final v = stats[q.key] ?? (q.key == 'level' ? level : 0);
    return q.absolute ? v : v - questBase;
  }

  bool get questDone {
    final q = currentQuest;
    return q != null && questValue(q) >= q.target;
  }

  void claimQuest() {
    final q = currentQuest;
    if (q == null || !questDone) return;
    coins += q.coins;
    addXp(q.xp);
    quest++;
    _snd('quest');
    _ev('quest_done', {'index': quest, 'level': level});
    final n = currentQuest;
    questBase = n == null ? 0 : (stats[n.key] ?? 0);
    _changed();
  }

  // ---------------------------------------------------------------- save
  Map<String, dynamic> toJson() => {
        'v': 1,
        'map': mapSize,
        'coins': coins, 'xp': xp, 'level': level, 'nextId': nextId, 'seed': seed,
        'lots': lots.toList(),
        'inv': inv,
        'objs': [for (final o in objs) if (o.y < farY) o.toJson()],
        if (farOpen || farRaw != null) 'far': _farJson(),
        'projects': projects.toList(),
        if (projectLv.isNotEmpty) 'projectLv': projectLv,
        if (dailyDay != 0) 'dailyDay': dailyDay,
        if (daily.isNotEmpty) 'daily': [for (final o in daily) o.toJson()],
        if (dailyRerolls != 0) 'dailyRr': dailyRerolls,
        if (visitLog.isNotEmpty) 'visitLog': visitLog,
        'orders': [for (final o in orders) o.toJson()],
        'stats': stats,
        'quest': quest, 'questBase': questBase, 'qv': questChainVersion,
        'savedAt': savedAt,
        if (name.isNotEmpty) 'name': name,
        if (avatar.isNotEmpty) 'av': avatar,
        if (frame.isNotEmpty) 'fra': frame,
        if (hoiDay != 0) 'hoi': {'d': hoiDay, 'n': hoiDone},
        if (wedWeek != 0) 'wed': {'w': wedWeek, 'g': wedGifts, 'd': wedDone.toList()},
        if (loginDay != 0) 'login': [loginDay, loginStreak],
        if (ach.isNotEmpty) 'ach': ach,
        if (title.isNotEmpty) 'title': title,
        if (stalls.isNotEmpty) 'stalls': [for (final s in stalls) s.toJson()],
        if (tut != tutDone) 'tut': tut,
        if (moonKey.isNotEmpty) 'moon': moonKey,
        if (festKey.isNotEmpty) 'fest': {'k': festKey, 'o': [for (final o in fest) o.toJson()]},
        if (giftDeco.isNotEmpty) 'gift': giftDeco,
        if (starterTaken || hamChua || vuaLua || cardUntil != 0 || tickets != 0 || paidStorage != 0)
          'paid': {
            's': starterTaken ? 1 : 0, 'h': hamChua ? 1 : 0, if (vuaLua) 'v': 1, 'c': cardUntil, 'cd': cardUseDay, 'cu': cardUsed,
            't': tickets, 'st': paidStorage,
          },
        if (mem.isNotEmpty) 'mem': mem,
        if (weekKey != 0) 'week': [weekKey, weekPts, weekClaimed],
        if (riverDay != 0) 'river': [riverDay, riverUsed, riverAds],
        if (fishWeek != 0 || riverFunDay != 0) 'fishw': [fishWeek, fishPts, riverFunDay, riverFunCoins],
        if (traderVisit != 0) 'trader': {'v': traderVisit, 'o': [for (final o in trader) o.toJson()]},
        if (choNoiKey != 0 || choNoiMonth != 0) 'cn': _choNoiJson(),
        'kc': ?_mentorJson(),
        if (muaVuKey != 0) 'mv': [muaVuKey, muaVuPts, muaVuClaimed],
        if (rankDue.isNotEmpty || rankDone.any((w) => w != 0)) 'rank': {'due': rankDue, 'done': rankDone},
        if (truckDay != 0) 'truck': {'d': truckDay, 'o': [for (final o in truck) o.toJson()]},
        if (contestWeek != 0) 'contest': [contestWeek, contestBest, contestDay, contestToday],
        if (kiteDay != 0 || kiteNext != 0) 'kite': [kiteDay, kiteN, kiteNext],
        if (lockedItems.isNotEmpty || tidyKeep != 0) 'stock': {'l': lockedItems.toList(), 'k': tidyKeep},
        'fr': ?_friendsJson(),
        if (ocop.isNotEmpty) 'ocop': ocop,
        'bond': {
          'p': bond, 'g': bondGot, 'd': bondDay, 'c': callerDay,
          if (bondGifts.isNotEmpty) 'l': bondGifts,
        },
        if (yard.isNotEmpty)
          'yard': {'g': yard, 'd': yardDry, 't': yardT, 'w': yardWet, 'l': yardLost, 'c': yardCover},
      };

  /// One saved object, or null: one bad object must not lose the farm.
  static Obj? _readObj(Object? o) {
    try {
      final obj = Obj.fromJson(Map<String, dynamic>.from(o as Map));
      if (!buildings.containsKey(obj.type)) return null;
      // a crop or fish this version does not know (a newer neighbour's
      // farm): leave the plot empty rather than crash on it
      final k = obj.def.kind;
      final c = obj.crop;
      if (c != null &&
          ((k == BKind.pond && !fishes.containsKey(c)) ||
              ((k == BKind.paddy || k == BKind.bed) && !crops.containsKey(c)))) {
        obj.crop = null;
      }
      return obj;
    } catch (_) {
      return null;
    }
  }

  static Farm fromJson(Map<String, dynamic> j, {NowFn? now}) {
    final f = Farm(now: now)
      ..coins = j['coins']
      ..xp = j['xp']
      ..level = j['level']
      ..nextId = j['nextId']
      ..seed = j['seed'] ?? 7
      ..quest = j['quest'] ?? 0
      ..questBase = j['questBase'] ?? 0
      ..savedAt = j['savedAt'] ?? 0
      ..name = j['name'] ?? ''
      ..avatar = avatarBase(avatarOf(j['av']))
      ..frame = j['fra'] is String && frames.containsKey(j['fra']) ? j['fra'] as String : ''
      ..title = j['title'] ?? ''
      ..tut = j['tut'] ?? tutDone
      ..moonKey = j['moon'] ?? '';
    // quests added since the save: stay on the same quest in the new chain
    final (mq, finished) = migrateQuest(f.quest, j['qv'] ?? 1);
    f.quest = mq;
    final login = j['login'] as List?;
    if (login != null && login.length == 2) {
      f.loginDay = login[0];
      f.loginStreak = login[1];
    }
    f.ach.addAll(Map<String, int>.from(j['ach'] ?? const {}));
    final wed = j['wed'];
    if (wed is Map && wed['g'] is Map) {
      f.wedWeek = (wed['w'] as num?)?.toInt() ?? 0;
      for (final e in (wed['g'] as Map).entries) {
        if (items.containsKey(e.key) && e.value is num) f.wedGifts['${e.key}'] = (e.value as num).toInt();
      }
      f.wedDone.addAll([for (final x in (wed['d'] as List? ?? const [])) '$x']);
    }
    final hoi = j['hoi'];
    if (hoi is Map) {
      f.hoiDay = (hoi['d'] as num?)?.toInt() ?? 0;
      final n = hoi['n'];
      if (n is Map) {
        for (final e in n.entries) {
          if (e.value is num) f.hoiDone['${e.key}'] = (e.value as num).toInt();
        }
      }
    }
    f.stalls.addAll([for (final s in (j['stalls'] as List? ?? const [])) Stall.fromJson(Map<String, dynamic>.from(s))]);
    // saves from the smaller map: same tiles, lots renumbered, and the new
    // outer lots get their bushes and rocks
    final oldSide = ((j['map'] as num?)?.toInt() ?? legacyMapSize) ~/ lotSize;
    for (final lot in (j['lots'] as List).cast<int>()) {
      f.lots.add(oldSide == lotsPerSide ? lot : lotIndex(lot % oldSide, lot ~/ oldSide));
    }
    f.inv.addAll(Map<String, int>.from(j['inv']));
    for (final o in j['objs'] as List) {
      final obj = _readObj(o);
      if (obj != null) f.objs.add(obj);
    }
    if (oldSide < lotsPerSide) {
      try {
        f._scatterObstacles((lot) => lot % lotsPerSide >= oldSide || lot ~/ lotsPerSide >= oldSide, 1);
      } catch (_) {
        // the outer lots just stay clear
      }
    }
    f.projects.addAll((j['projects'] as List).cast<String>());
    f.projectLv.addAll(Map<String, int>.from(j['projectLv'] ?? const {}));
    f.dailyDay = j['dailyDay'] ?? 0;
    f.dailyRerolls = j['dailyRr'] ?? 0;
    f.visitLog.addAll(Map<String, int>.from(j['visitLog'] ?? const {}));
    f.daily.addAll([for (final o in (j['daily'] as List? ?? const [])) Order.fromJson(o)]);
    f.orders.addAll([for (final o in j['orders']) Order.fromJson(o)]);
    f.stats.addAll(Map<String, int>.from(j['stats']));
    // a farm that had finished the old chain counts the next quest from now,
    // not from its lifetime stats
    if (finished && f.currentQuest != null) f.questBase = f.stats[f.currentQuest!.key] ?? 0;
    try {
      final fe = j['fest'] as Map?;
      if (fe != null) {
        f.festKey = fe['k'] ?? '';
        f.fest.addAll([for (final o in (fe['o'] as List? ?? const [])) Order.fromJson(Map<String, dynamic>.from(o))]);
      }
      f.giftDeco.addAll(Map<String, int>.from(j['gift'] ?? const {}));
      final pd = j['paid'] as Map?;
      if (pd != null) {
        f.starterTaken = pd['s'] == 1;
        f.hamChua = pd['h'] == 1;
        f.vuaLua = pd['v'] == 1;
        f.cardUntil = (pd['c'] as num?)?.toInt() ?? 0;
        f.cardUseDay = (pd['cd'] as num?)?.toInt() ?? 0;
        f.cardUsed = (pd['cu'] as num?)?.toInt() ?? 0;
        f.tickets = (pd['t'] as num?)?.toInt() ?? 0;
        f.paidStorage = (pd['st'] as num?)?.toInt() ?? 0;
      }
      f.mem.addAll(Map<String, int>.from(j['mem'] ?? const {}));
      final wk = j['week'] as List?;
      if (wk != null && wk.length == 3) {
        f.weekKey = (wk[0] as num).toInt();
        f.weekPts = (wk[1] as num).toInt();
        f.weekClaimed = (wk[2] as num).toInt();
      }
      final rv = j['river'] as List?;
      if (rv != null && rv.length == 3) {
        f.riverDay = (rv[0] as num).toInt();
        f.riverUsed = (rv[1] as num).toInt();
        f.riverAds = (rv[2] as num).toInt();
      }
      final fw = j['fishw'] as List?;
      if (fw != null && fw.length >= 4) {
        f.fishWeek = (fw[0] as num).toInt();
        f.fishPts = (fw[1] as num).toInt();
        f.riverFunDay = (fw[2] as num).toInt();
        f.riverFunCoins = (fw[3] as num).toInt();
      }
      final tr = j['trader'] as Map?;
      if (tr != null) {
        f.traderVisit = (tr['v'] as num?)?.toInt() ?? 0;
        f.trader.addAll([for (final o in (tr['o'] as List? ?? const [])) Order.fromJson(Map<String, dynamic>.from(o))]);
      }
      f._choNoiFrom(j['cn']);
      f._mentorFrom(j['kc']);
      final mv = j['mv'];
      if (mv is List && mv.length >= 3 && mv.every((x) => x is num)) {
        f.muaVuKey = (mv[0] as num).toInt();
        f.muaVuPts = (mv[1] as num).toInt();
        f.muaVuClaimed = (mv[2] as num).toInt();
      }
      final rk = j['rank'] as Map?;
      if (rk != null) {
        for (final d in (rk['due'] as List? ?? const [])) {
          final l = [for (final v in d as List) (v as num).toInt()];
          if (l.length == 3) f.rankDue.add(l);
        }
        final dn = rk['done'] as List?;
        // two boards before 1.13.0, three since
        if (dn != null && dn.length >= 2) {
          for (var i = 0; i < math.min(dn.length, f.rankDone.length); i++) {
            f.rankDone[i] = (dn[i] as num).toInt();
          }
        }
      }
      final tk = j['truck'] as Map?;
      if (tk != null) {
        f.truckDay = (tk['d'] as num?)?.toInt() ?? 0;
        f.truck.addAll([for (final o in (tk['o'] as List? ?? const [])) Order.fromJson(Map<String, dynamic>.from(o))]);
      }
      final ct = j['contest'] as List?;
      if (ct != null && ct.length >= 4) {
        f.contestWeek = (ct[0] as num).toInt();
        f.contestBest = (ct[1] as num).toInt();
        f.contestDay = (ct[2] as num).toInt();
        f.contestToday = (ct[3] as num).toInt();
      }
      final kt = j['kite'] as List?;
      if (kt != null && kt.length >= 3) {
        f.kiteDay = (kt[0] as num).toInt();
        f.kiteN = (kt[1] as num).toInt();
        f.kiteNext = (kt[2] as num).toInt();
      }
      final y = j['yard'] as Map?;
      if (y != null) {
        f.yard.addAll(Map<String, int>.from(y['g'] ?? const {}));
        f.yardDry = y['d'] ?? 0;
        f.yardT = y['t'] ?? 0;
        f.yardWet = y['w'] ?? -1;
        f.yardLost = y['l'] ?? 0;
        f.yardCover = y['c'] ?? false;
      }
    } catch (_) {
      // festival and drying yard state is never worth losing a farm over
    }
    try {
      f._ocopInit();
      f.ocop.addAll(Map<String, int>.from(j['ocop'] ?? const {}));
      final sk = j['stock'] as Map?;
      if (sk != null) {
        f.lockedItems.addAll([for (final x in (sk['l'] as List? ?? const [])) '$x']);
        f.tidyKeep = (sk['k'] as num?)?.toInt() ?? 0;
      }
      final bd = j['bond'] as Map?;
      if (bd == null) {
        f._bondInit();
      } else {
        f.bond.addAll(Map<String, int>.from(bd['p'] ?? const {}));
        f.bondGot.addAll(Map<String, int>.from(bd['g'] ?? const {}));
        f.bondDay = (bd['d'] as num?)?.toInt() ?? 0;
        f.callerDay = (bd['c'] as num?)?.toInt() ?? 0;
        f.bondGifts.addAll([for (final x in (bd['l'] as List? ?? const [])) '$x']);
      }
    } catch (_) {
      // stars and hearts must not lose a farm either
    }
    f._farLoad(j['far']);
    try {
      f._friendsLoad(j['fr']);
    } catch (_) {
      // friends are never worth losing a farm over
    }
    f._occ = null;
    try {
      f._fixRoadBuildings();
    } catch (_) {}
    return f;
  }
}

String fmtTime(int ms) {
  final s = (ms / 1000).ceil();
  if (s < 60) return '${s}s';
  final m = s ~/ 60;
  if (m < 60) return '${m}p ${(s % 60).toString().padLeft(2, '0')}s';
  return '${m ~/ 60}g ${(m % 60).toString().padLeft(2, '0')}p';
}

String fmtSecs(int s) => fmtTime(s * 1000);

/// Compact amount for the HUD: 2,97tr above a million, 296k above 100.000.
String fmtShort(int n) {
  String dec(double v) {
    var t = v.toStringAsFixed(v >= 100 ? 0 : (v >= 10 ? 1 : 2));
    if (t.contains('.')) t = t.replaceFirst(RegExp(r'\.?0+$'), '');
    return t.replaceAll('.', ',');
  }

  if (n.abs() >= 1000000000) return '${dec(n / 1e9)}tỷ';
  if (n.abs() >= 1000000) return '${dec(n / 1e6)}tr';
  if (n.abs() >= 100000) return '${n ~/ 1000}k';
  return fmtNum(n);
}

String fmtNum(int n) {
  final s = n.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return n < 0 ? '-$b' : b.toString();
}
