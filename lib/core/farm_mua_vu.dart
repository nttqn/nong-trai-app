// Mùa vụ (1.19.0): goals for the big farms, from cấp 60, past where the
// quests and buildings end. A season is four calendar weeks, the same for
// everyone, with one theme in turn (fish, fruit, workshop goods, animal
// goods: never rice, which a rice-only farm would win by itself). Points
// come from the same harvests as the weekly event; six milestones give
// coins and Vé Xong ngay (no xp: no faster levels), the last one also the
// season's decoration. Unclaimed milestones are given when the season
// rolls over. A part of farm.dart.

part of 'farm.dart';

class MuaVu {
  final String id, name, icon, desc, deco;
  final WeekKind kind;
  final List<int> targets;
  const MuaVu(this.id, this.name, this.icon, this.desc, this.kind, this.targets, this.deco);
}

const muaVus = [
  MuaVu('mua_ca', 'Mùa cá nổi', '🐟', 'Mỗi con cá, tôm bắt ở ao, bè cá hay câu ngoài sông được 1 điểm.', WeekKind.fish,
      [300, 800, 1500, 2500, 4000, 6000], 'guong_nuoc'),
  MuaVu('mua_trai', 'Mùa trái chín', '🍊', 'Mỗi quả hái trên cây ăn quả được 1 điểm.', WeekKind.fruit,
      [400, 1000, 2000, 3500, 5500, 8000], 'co_hoi'),
  MuaVu('mua_nghe', 'Mùa làng nghề', '🏺', 'Mỗi món lấy ra từ máy xay, bếp, xưởng chế biến được 1 điểm.', WeekKind.craft,
      [500, 1300, 2600, 4500, 7000, 10000], 'den_keo_quan'),
  MuaVu('mua_chan_nuoi', 'Mùa chăn nuôi', '🐃', 'Mỗi trứng, sữa, thịt, mật, kén... lấy ở chuồng trại được 1 điểm.',
      WeekKind.animal, [600, 1600, 3200, 5500, 8500, 12000], 'trong_hoi'),
];

/// Coins per milestone grow with the level; tickets fixed.
const muaVuCoinMult = [1, 2, 4, 7, 12, 20];
const muaVuTickets = [1, 1, 2, 2, 3, 5];
int muaVuCoins(int tier, int level) => muaVuCoinMult[tier] * (200 + 20 * level);

/// Weeks in a season.
const muaVuWeeks = 4;

/// Season number of the week [weekKey] (weekly.dart), the same for everyone.
int muaVuIndex(int weekKey) => weekIndex(weekKey) ~/ muaVuWeeks;
MuaVu muaVuOf(int index) => muaVus[index % muaVus.length];

/// When season [index] ends (local Monday 00:00 after its fourth week).
int muaVuEndMs(int index) {
  final start = DateTime.utc(1970, 1, 5).add(Duration(days: index * muaVuWeeks * 7));
  return DateTime(start.year, start.month, start.day + muaVuWeeks * 7).millisecondsSinceEpoch;
}

extension FarmMuaVu on Farm {
  static const openLevel = 60;

  bool get muaVuOpen => level >= openLevel;
  int get muaVuNow => muaVuIndex(weekKeyOf(now()));
  MuaVu get muaVu => muaVuOf(muaVuNow);
  int get muaVuEndsIn => muaVuEndMs(muaVuNow) - now();

  /// A new season: milestones reached and not claimed are given now.
  void rollMuaVu() {
    final k = muaVuNow;
    if (k == muaVuKey) return;
    if (muaVuKey != 0 && muaVuPts > 0) {
      final old = muaVuOf(muaVuKey);
      while (muaVuClaimed < old.targets.length && muaVuPts >= old.targets[muaVuClaimed]) {
        _giveMuaVu(old, muaVuClaimed);
        muaVuClaimed++;
      }
      _ev('season_end', {'theme': old.id, 'pts': muaVuPts, 'tiers': muaVuClaimed});
    }
    muaVuKey = k;
    muaVuPts = 0;
    muaVuClaimed = 0;
    _changed();
  }

  /// Points for [kind] while it is this season's theme (from _weekAdd).
  void _muaVuAdd(WeekKind kind, int n) {
    if (!muaVuOpen || n <= 0) return;
    rollMuaVu();
    if (muaVu.kind != kind) return;
    muaVuPts += n;
  }

  int get muaVuReady {
    if (!muaVuOpen || muaVuKey != muaVuNow) return 0;
    final t = muaVu;
    var n = 0;
    for (var i = muaVuClaimed; i < t.targets.length && muaVuPts >= t.targets[i]; i++) {
      n++;
    }
    return n;
  }

  String? claimMuaVu() {
    if (!muaVuOpen) return 'Mùa vụ mở từ cấp $openLevel';
    rollMuaVu();
    final t = muaVu;
    if (muaVuClaimed >= t.targets.length) return 'Đã nhận hết quà mùa này';
    if (muaVuPts < t.targets[muaVuClaimed]) return 'Chưa đủ điểm';
    _giveMuaVu(t, muaVuClaimed);
    muaVuClaimed++;
    _snd('quest');
    _ev('season_claim', {'theme': t.id, 'tier': muaVuClaimed, 'level': level});
    _changed();
    return null;
  }

  void _giveMuaVu(MuaVu t, int tier) {
    coins += muaVuCoins(tier, level);
    tickets += muaVuTickets[tier];
    _stat('season_tier');
    if (tier == t.targets.length - 1) {
      giftDeco[t.deco] = giftCount(t.deco) + 1;
      _stat('season_top');
      if (house != null) _fx(house!, '🎁 ${bdef(t.deco).name}');
    }
  }
}
