// Cù lao bên sông: a second piece of land across the river, reached by the
// ferry from cấp 25 (design/cu-lao-ben-song.md). It shares the tile grid
// with the home bank but lies at y >= [farY], so everything that works by
// tile works there too; it is saved apart (`far`) and older versions of
// the game simply don't see it. A part of farm.dart.

part of 'farm.dart';

/// First row of the cù lao's tiles, its size and its lots.
const farY = 100, farSize = 24, farLotsPerSide = farSize ~/ lotSize;

/// Lot ids of the cù lao start here (home lots are 0-35).
const farLotBase = 1000;

/// The lot given with the ferry: the middle of the bank facing home.
const farFirstLot = 1 + 3 * farLotsPerSide;

/// The canal (con rạch) down the middle, and where the monkey bridge is.
const farCanalX = 12, farBridgeY = 18;

const farOpenLevel = 25, farOpenCoins = 60000;
const farOpenGoods = {'dauphu': 8, 'chekho': 5, 'trungmuoi': 10};

/// Price of the n-th lot after the first (n from 0), one level each from 25.
const farLotPrices = [
  90000, 105000, 123000, 144000, 168000, 197000, 231000, 270000, 316000, 369000, 432000, 505000, 591000, 692000, 810000,
];

/// Only grow or stand on the cù lao.
const farCrops = {'hoasen'};
const farOnlyBuildings = {'cay_chomchom', 'cay_thanhlong', 'lo_keo', 'cay_mangcut', 'cay_saurieng', 'bep_mv', 'be_ca'};

/// Bè cá (bản B): rafts on the canal, at most [raftMax], each dearer, and
/// the fish only they raise (a pond raises the others).
/// 8 since a review (Hoàng Trần, 1.18.1): four could not feed the lẩu dishes
/// and the workshop upgrades. The canal holds nine before the monkey bridge.
const raftMax = 8;
const raftCosts = [25000, 45000, 80000, 130000, 190000, 260000, 350000, 450000];
const raftFish = {'dieuhong', 'catra', 'cabasa', 'calang'};

/// What only the cù lao gives, for its achievement.
const farProducts = {'hatsen', 'chomchom', 'thanhlong', 'mangcut', 'saurieng', 'dieuhong', 'catra', 'cabasa', 'calang'};

/// Fruit trees bear this much sooner on its silt.
const farTreeSpeed = .10;

/// Version of the save's contents: an older game must not write over a
/// cloud farm made by a newer one (services/cloud.dart, firestore.rules).
/// 3 from 1.18: bè cá, Bếp miệt vườn and the new trees, which 1.17 would drop.
/// 4 from 1.19: the third wave of village projects (1.18 drops their plots).
/// 5 from 1.19.0: new fish (cá trê, ếch, cá basa, cá lăng), floating
/// market, mùa vụ, mentors; 1.18 drops their ponds and save keys.
const saveVersion = 5;

/// A first errand on the cù lao.
class FarTask {
  final String text, key;
  final int target, coins, xp;
  /// Shown locked below this level.
  final int level;
  const FarTask(this.text, this.key, this.target, this.coins, this.xp, {this.level = farOpenLevel});
}

const farTasks = [
  FarTask('Thu 6 quả chôm chôm', 'get:chomchom', 6, 4000, 300),
  FarTask('Dựng Lò kẹo cù lao', 'build:lo_keo', 1, 6000, 400),
  FarTask('Nấu 3 mẻ kẹo dừa', 'get:keodua', 3, 8000, 500),
  FarTask('Mua thêm một mảnh đất cù lao', 'far_lot', 1, 12000, 800),
  // bản B (indices go on from here: farClaimed keeps them)
  FarTask('Thả một bè cá trên con rạch', 'build:be_ca', 1, 15000, 900, level: 28),
  FarTask('Dựng Bếp miệt vườn', 'build:bep_mv', 1, 15000, 900, level: 28),
  FarTask('Bắt 12 con cá điêu hồng', 'get:dieuhong', 12, 18000, 1000, level: 28),
  FarTask('Hái 9 quả măng cụt', 'get:mangcut', 9, 22000, 1300, level: 31),
  FarTask('Làm 3 hộp kem sầu riêng', 'get:kemsaurieng', 3, 35000, 2000, level: 36),
];

/// Cloud: a new game on a device whose farm has no cù lao yet takes it from
/// the account's copy before uploading over it (an older game may have
/// played on without it). [cloudData] is the saved JSON text.
Map<String, dynamic>? farOfSave(String cloudData) {
  if (!cloudData.contains('"far"')) return null;
  try {
    final j = jsonDecode(cloudData);
    final far = j is Map ? j['far'] : null;
    return far is Map ? Map<String, dynamic>.from(far) : null;
  } catch (_) {
    return null;
  }
}

extension FarmFar on Farm {
  static bool isFar(int y) => y >= farY;

  /// 'water' or 'grass' at a cù lao tile ([fy] counted from its own 0).
  static String terrain(int x, int fy) {
    if (x < 0 || fy < 0 || x >= farSize || fy >= farSize) return 'water';
    if (x == farCanalX) return 'water';
    // rounded corners
    final dx = math.min(x, farSize - 1 - x), dy = math.min(fy, farSize - 1 - fy);
    return dx + dy < 2 ? 'water' : 'grass';
  }

  /// Objects on the bank the player is on.
  Iterable<Obj> get hereObjs => objs.where((o) => isFar(o.y) == (land == 1));

  bool farAllowed(String type) {
    final k = bdef(type).kind;
    // no rice paddies: a whole second map of rice was never the point
    if (k == BKind.house || k == BKind.project || k == BKind.paddy) return false;
    return !const {'san_phoi', 'ham_chua', 'vua_lua', 'cho'}.contains(type);
  }

  // ---------------------------------------------------------------- bè cá
  static bool isRaft(String type) => type == 'be_ca';

  int get raftCount => objs.where((o) => o.type == 'be_ca').length;
  int get nextRaftCost => raftCosts[raftCount.clamp(0, raftCosts.length - 1)];

  /// A raft lies along the canal, every tile of it bought, free, and clear
  /// of the monkey bridge.
  bool _canPlaceRaft(int x, int y, {int? ignore}) {
    final d = bdef('be_ca');
    if (x != farCanalX) return false;
    for (var dy = 0; dy < d.h; dy++) {
      final ty = y + dy, fy = ty - farY;
      if (fy < 0 || fy >= farSize || fy == farBridgeY) return false;
      if (!owned(x, ty)) return false;
      final id = occ[Farm._ti(x, ty)];
      if (id != null && id != ignore) return false;
    }
    return true;
  }

  /// The fish a pond or a raft takes.
  static Iterable<FishDef> fishFor(Obj pond) =>
      fishes.values.where((f) => raftFish.contains(f.id) == isRaft(pond.type));

  // ---------------------------------------------------------------- ferry
  String? canOpenFar() {
    if (farOpen) return 'Đã có Bến đò';
    if (farRaw != null) return 'Chưa đọc được cù lao đã lưu, hãy cập nhật game';
    if (level < farOpenLevel) return 'Cần đạt cấp $farOpenLevel';
    if (coins < farOpenCoins) return 'Không đủ xu';
    for (final e in farOpenGoods.entries) {
      if (countOf(e.key) < e.value) return 'Thiếu ${item(e.key).name.toLowerCase()}';
    }
    return null;
  }

  /// Builds the ferry landing: the first lot and two young trees with it.
  String? openFar() {
    final err = canOpenFar();
    if (err != null) return err;
    coins -= farOpenCoins;
    _spend(farOpenGoods);
    farOpen = true;
    farLots.add(farFirstLot);
    _occ = null;
    _scatterFar();
    for (final (x, y) in const [(8, farY + 19), (9, farY + 19)]) {
      if (canPlace('cay_chomchom', x, y)) _add('cay_chomchom', x, y);
    }
    _stat('far_open');
    _snd('build');
    _ev('far_open', {'level': level});
    addXp(500);
    _changed();
    return null;
  }

  /// Bushes and stumps on every lot but the first.
  void _scatterFar() {
    final rng = math.Random(seed + 77);
    const kinds = ['bui', 'bui', 'da', 'goc_cay'];
    for (var lot = 0; lot < farLotsPerSide * farLotsPerSide; lot++) {
      if (lot == farFirstLot) continue;
      final lx = (lot % farLotsPerSide) * lotSize, ly = farY + (lot ~/ farLotsPerSide) * lotSize;
      var tries = 0, placed = 0;
      final n = 4 + rng.nextInt(4);
      while (placed < n && tries++ < 60) {
        final x = lx + rng.nextInt(lotSize), y = ly + rng.nextInt(lotSize);
        if (_canPlaceRaw(1, 1, x, y, ignoreOwnership: true)) {
          _add(kinds[rng.nextInt(kinds.length)], x, y);
          placed++;
        }
      }
    }
  }

  // ---------------------------------------------------------------- land
  bool _farLotAdjacent(int lot) {
    final lx = lot % farLotsPerSide, ly = lot ~/ farLotsPerSide;
    for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
      final nx = lx + dx, ny = ly + dy;
      if (nx < 0 || ny < 0 || nx >= farLotsPerSide || ny >= farLotsPerSide) continue;
      if (farLots.contains(nx + ny * farLotsPerSide)) return true;
    }
    return false;
  }

  int get nextFarLotPrice => farLotPrices[(farLots.length - 1).clamp(0, farLotPrices.length - 1)];
  int get nextFarLotLevel => farOpenLevel + (farLots.length - 1).clamp(0, farLotPrices.length - 1);

  // ---------------------------------------------------------------- errands
  bool farTaskDone(int i) => level >= farTasks[i].level && (stats[farTasks[i].key] ?? 0) >= farTasks[i].target;
  int get farTasksReady => !farOpen
      ? 0
      : [for (var i = 0; i < farTasks.length; i++) if (farTaskDone(i) && !farClaimed.contains(i)) i].length;

  bool claimFarTask(int i) {
    if (!farOpen || farClaimed.contains(i) || !farTaskDone(i)) return false;
    farClaimed.add(i);
    coins += farTasks[i].coins;
    addXp(farTasks[i].xp);
    _snd('quest');
    _ev('far_task', {'index': i, 'level': level});
    _changed();
    return true;
  }

  /// Ripe or finished things on the other bank, for the ferry's badge.
  int get otherReady => farOpen ? objs.where((o) => isFar(o.y) != (land == 1) && _ripe(o)).length : 0;

  // ---------------------------------------------------------------- save
  /// What goes under `far`, or null before the ferry. Contents that could
  /// not be read are written back untouched.
  Object? _farJson() {
    if (farRaw != null) return farRaw;
    if (!farOpen) return null;
    return {
      'l': farLots.toList(),
      'q': farClaimed.toList(),
      'o': [for (final o in objs) if (isFar(o.y)) o.toJson()],
    };
  }

  void _farLoad(Object? raw) {
    if (raw == null) return;
    try {
      final j = Map<String, dynamic>.from(raw as Map);
      final newLots = [for (final l in j['l'] as List) (l as num).toInt()];
      final newObjs = [for (final o in j['o'] as List) ?Farm._readObj(o)].where((o) => isFar(o.y)).toList();
      farLots.addAll(newLots);
      farClaimed.addAll([for (final q in (j['q'] as List? ?? const [])) (q as num).toInt()]);
      objs.addAll(newObjs);
      farOpen = true;
    } catch (_) {
      farRaw = raw; // keep it for a version that can read it
    }
    _occ = null;
  }

  /// Takes the cù lao of the account's copy when this farm has none.
  bool adoptFar(Map<String, dynamic>? far) {
    if (far == null || farOpen || farRaw != null) return false;
    _farLoad(far);
    if (!farOpen) return false;
    // ids here may have been used meanwhile
    for (var i = 0; i < objs.length; i++) {
      final o = objs[i];
      if (isFar(o.y)) objs[i] = Obj.fromJson({...o.toJson(), 'i': nextId++});
    }
    _changed();
    return true;
  }
}
