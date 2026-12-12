// Dev-only farms for screenshots (web builds, ?demo=N).

import 'dart:math' as math;

import 'bond.dart';
import 'calendar.dart';
import 'defs.dart';
import 'farm.dart';
import 'weekly.dart';

Farm demoFarm(int stage, {int house = -1}) {
  final f = Farm.fresh(seed: 11);
  if (stage <= 0) return f;
  final now = f.now();
  f.tut = tutDone;
  f.loginDay = Farm.dayKey(now);
  f.loginStreak = 3;
  f.level = 6 + stage * 4;
  f.coins = 99999;
  // own more land
  f.lots.addAll([Farm.lotIndex(1, 2), Farm.lotIndex(2, 2), Farm.lotIndex(0, 1), Farm.lotIndex(3, 1)]);
  f.objs.removeWhere((o) => o.def.kind == BKind.obstacle && f.owned(o.x, o.y));
  f.house!.level = house >= 0 ? house : (stage * 2 - 1).clamp(0, 4);

  void put(String type, int x, int y, {String? crop, double prog = .5, int count = 0}) {
    if (!f.canPlace(type, x, y)) return;
    f.build(type, x, y);
    final o = f.objs.last;
    if (crop != null) o.crop = crop;
    if (crop != null || count > 0 || o.def.kind == BKind.tree) {
      final len = 600000;
      o.start = now - (len * prog).round();
      o.end = o.start + len;
    }
    o.count = count;
  }

  f.coins = 999999;
  for (var gy = 0; gy < 4; gy++) {
    for (var gx = 0; gx < 4; gx++) {
      put('ruong', 13 + gx, 7 + gy, crop: 'lua', prog: [0.1, 0.45, 0.8, 1.2][(gx + gy) % 4]);
    }
  }
  const beds = ['rau', 'ngo', 'khoai', 'lac', 'dau', 'mia', 'ot', 'dua', 'cuc'];
  for (var i = 0; i < 9; i++) {
    put('luong', 12 + (i % 3), 12 + i ~/ 3, crop: beds[i], prog: i.isEven ? 1.2 : .6);
  }
  put('chuong_ga', 6, 12, count: 5, prog: 1.2);
  put('chuong_vit', 8, 12, count: 4, prog: .4);
  put('chuong_lon', 6, 14, count: 3, prog: .4);
  put('chuong_trau', 8, 14, count: 2, prog: .5);
  put('chuong_bo', 6, 16, count: 3, prog: .5);
  put('ao', 15, 12);
  f.objs.last
    ..crop = 'cachep'
    ..start = now - 700000
    ..end = now - 1000;
  put('ao', 15, 15);
  put('may_xay', 9, 9);
  put('lo_banh', 9, 16);
  put('xuong_mia', 18, 13);
  put('xuong_ca', 18, 15);
  f.objs.last.jobs.add(Job('nuocmam', now + 100000));
  for (final (t, x, y) in [('cay_chuoi', 6, 9), ('cay_xoai', 7, 9), ('cay_dua', 8, 10), ('cay_buoi', 17, 17), ('cay_vai', 16, 17)]) {
    put(t, x, y, prog: 1.2);
  }
  put('hoa_dao', 10, 6);
  put('bu_nhin', 17, 6);
  put('chum', 9, 8);
  put('cay_da', 3, 7);
  f.inv
    ..['thoc'] = 400
    ..['rom'] = 100
    ..['gao'] = 100
    ..['trung'] = 100
    ..['rau'] = 100
    ..['sua'] = 100
    ..['ngo'] = 100
    ..['khoai'] = 100
    ..['trungvit'] = 100
    ..['chuoi'] = 100
    ..['thit'] = 100
    ..['caro'] = 100
    ..['xoi'] = 100
    ..['nuocmia'] = 100
    ..['banhchung'] = 100
    ..['cuc'] = 100
    ..['nuocmam'] = 100;
  // a warehouse on the first free spot
  for (var i = 0; i < mapSize * mapSize && f.warehouseCount == 0; i++) {
    put('nha_kho', i % mapSize, i ~/ mapSize);
  }
  if (f.warehouseCount > 0) f.objs.last.level = stage >= 2 ? 2 : 0;
  if (stage >= 2) {
    f.level = 20;
    for (final (p, x, y) in [
      ('gieng', 10, 10), ('tram_bom', 19, 8), ('tram_dien', 18, 6),
      ('truong', 0, 8), ('tram_y_te', 3, 10), ('cho_que', 19, 17), ('nha_van_hoa', 0, 13),
      ('dinh_lang', 2, 15),
    ]) {
      put(p, x, y);
    }
    // the gate goes on the first free row of the road
    for (var y = 2; y < mapSize && !f.has('cong_lang'); y++) {
      put('cong_lang', Farm.snapX('cong_lang', 0), y);
    }
    f.build('duong_be_tong', 0, 0);
  }
  void anywhere(String type, {int count = 0, double prog = .5}) {
    for (var i = 0; i < mapSize * mapSize; i++) {
      final x = i % mapSize, y = i ~/ mapSize;
      if (f.canPlace(type, x, y)) {
        put(type, x, y, count: count, prog: prog);
        return;
      }
    }
  }
  if (stage >= 3) {
    // late game: new pens, workshops, trees, upgraded projects, daily orders
    f.level = 30;
    f.lots.addAll([for (var i = 0; i < lotsPerSide * lotsPerSide; i++) i]);
    f.objs.removeWhere((o) => o.def.kind == BKind.obstacle);
    anywhere('chuong_de', count: 3, prog: .5);
    anywhere('vuon_ong', count: 3, prog: 1.2);
    anywhere('xuong_dau');
    anywhere('xuong_che');
    anywhere('cay_nhan', prog: 1.2);
    anywhere('cay_hong', prog: 1.2);
    // a house for the children (nhà con cháu)
    final coins = f.coins;
    f.coins = 1 << 30;
    anywhere('nha_phu');
    f.coins = coins;
    for (final o in f.extraHouses) {
      o.level = 2;
    }
    f.projectLv.addAll({'gieng': 3, 'tram_bom': 2, 'dinh_lang': 2});
    f.rollDaily();
  }
  if (stage >= 4) {
    // cấp 31+: silk, turmeric, cói, nếp cẩm, the new trees and workshops
    f.level = 44;
    final coins = f.coins;
    f.coins = 1 << 30;
    anywhere('nha_tam', count: 4, prog: 1.2);
    anywhere('khung_cui');
    f.objs.last.jobs.add(Job('lua_to', now + 100000));
    anywhere('xuong_mut');
    anywhere('gac_bep');
    f.objs.last.jobs.add(Job('khoga', now + 100000));
    for (final m in meatOf.values) {
      f.inv[m] = (f.inv[m] ?? 0) + 4;
    }
    // the second wave of village projects
    final inv = Map.of(f.inv);
    for (final id in ['tram_nuoc', 'khuyen_nong', 'den_duong', 'htx', 'san_bong', 'buu_dien']) {
      for (final e in bdef(id).goods.entries) {
        f.inv[e.key] = (f.inv[e.key] ?? 0) + e.value;
      }
      if (bdef(id).w == 0) {
        f.build(id, 0, 0);
      } else {
        anywhere(id);
      }
    }
    f.inv
      ..clear()
      ..addAll(inv);
    for (final t in ['cay_cam', 'cay_mit', 'cay_cau']) {
      anywhere(t, prog: 1.2);
    }
    f.coins = coins;
    // replant the demo beds and paddies with the new crops
    var i = 0;
    for (final o in f.objs) {
      if (o.crop == null) continue;
      if (o.def.kind == BKind.bed) o.crop = i.isEven ? 'nghe' : 'dau_tam';
      if (o.def.kind == BKind.paddy) o.crop = i.isEven ? 'coi' : 'nep_cam';
      if (o.def.kind == BKind.pond) o.crop = 'luon';
      i++;
    }
  }
  if (stage >= 5) {
    // 1.19: the third wave of village projects
    f.level = 62;
    final coins = f.coins;
    f.coins = 1 << 30;
    // room for them: the lots west of the village, cleared
    for (var lot = 0; lot < lotsPerSide * lotsPerSide; lot++) {
      if (lot % lotsPerSide <= 1) f.lots.add(lot);
    }
    f.objs.removeWhere((o) => o.def.kind == BKind.obstacle);
    for (final id in ['kho_lanh', 'thu_gom_rac', 'du_lich', 'tram_khi_tuong', 'thu_vien']) {
      for (final e in bdef(id).goods.entries) {
        f.inv[e.key] = (f.inv[e.key] ?? 0) + e.value;
      }
      anywhere(id);
    }
    // Gác bếp and some meat (art đợt 27)
    anywhere('gac_bep');
    for (final m in ['thitga', 'thitvit', 'thittrau', 'thitbo', 'lapxuong', 'khoga', 'thittraugacbep', 'khobo', 'vitnauchao']) {
      f.inv[m] = (f.inv[m] ?? 0) + 3;
    }
    f.coins = coins;
  }
  // guard dog, fed, next to the house
  for (var i = 0; i < mapSize * mapSize && f.dog == null; i++) {
    final x = 4 + i % 8, y = 4 + i ~/ 8;
    if (f.canPlace('cho', x, y)) f.build('cho', x, y);
  }
  final dog = f.dog;
  if (dog != null) {
    dog.start = now;
    dog.end = now + FarmMore.dogFedMs;
  }
  // the drying yard, half-dried grain on it
  for (var i = 0; i < mapSize * mapSize && f.dryingYard == null; i++) {
    final x = 13 + i % 8, y = 10 + i ~/ 8;
    if (f.canPlace('san_phoi', x, y)) f.build('san_phoi', x, y);
  }
  if (f.dryingYard != null) {
    f.yard['thoc'] = 24;
    f.yardDry = FarmSeason.yardNeedMs ~/ 2;
    f.yardT = f.now();
  }
  f.stats.addAll({'order': 30 * stage, 'harvest:lua': 120 * stage, 'help': 12, 'steal': 6, 'daily': 4, 'login': 9});
  f.ach.addAll({'harvest': 1, 'help': 1});
  f.title = 'harvest';
  f.inv.clear();
  f.inv.addAll({'thoc': 24, 'rom': 6, 'trung': 5, 'gao': 4, 'ngo': 12});
  if (stage >= 2) {
    f.stalls.addAll([Stall(0, 'dua', 5, 400, now), Stall(1, 'trung', 10, 150, now)]);
  }
  f.coins = 12450;
  f.xp = 40;
  f.fx.clear();
  return f;
}

/// Upgraded workshops and pens, hearts with the villagers and OCOP stars
/// (?ties on web demos).
void demoTies(Farm f) {
  var i = 0;
  for (final o in f.objs) {
    if (f.canLevel(o)) o.level = i++ % 5;
  }
  for (final v in villagerList) {
    f.bond[v.id] = const [460, 250, 120, 60, 15, 4][i++ % 6];
    f.bondGot[v.id] = math.max(0, f.bondHearts(v) - (i.isEven ? 1 : 0));
  }
  var k = 0;
  for (final e in ocopItems.entries) {
    final s = k++ % 7;
    f.stats['made:${e.key}'] = s == 0 ? 0 : (s > 5 ? e.value.$2[4] : (e.value.$2[s - 1] * 1.3).round());
    f.ocop[e.key] = math.max(0, f.ocopStars(e.key) - (k % 9 == 0 ? 1 : 0));
  }
  f.callerDay = 0;
  f.fx.clear();
}

/// Every festival gift placed near the house (?fest on web demos).
void demoFestivalDecos(Farm f) {
  for (final d in festivalDecos) {
    f.giftDeco[d] = 1;
    for (var i = 0; i < mapSize * mapSize; i++) {
      final x = 1 + i % 14, y = 12 + i ~/ 14;
      if (f.canPlace(d, x, y) && f.build(d, x, y) == null) break;
    }
  }
  f.fx.clear();
}

/// The 1.8.0 decorations (sold and weekly-event gifts) placed together
/// (?decos on web demos), for checking their drawings; [gifts]: the chợ nổi
/// and mùa vụ ones instead, spaced (?decos=4).
void demoNewDecos(Farm f, {bool spaced = false, bool gifts = false}) {
  const sold = ['hang_rao', 'duong_gach', 'chong_tre', 'cong_ngo', 'gian_hoa', 'cot_den', 'ao_sen', 'cay_mai', 'hon_non_bo'];
  f.level = math.max(f.level, 20);
  f.coins += 100000;
  for (final d in gifts ? [...otherGiftDecos.keys, 'cot_den', 'thuyen_nan', 'chong_tre'] : [...sold, ...eventDecos]) {
    if (isGiftDeco(d)) f.giftDeco[d] = 1;
    for (var i = 0; i < mapSize * mapSize; i++) {
      // spaced: one every other tile, for sizing art against each other
      final x = spaced ? 1 + i % 7 * 2 : 1 + i % 14, y = spaced ? 12 + i ~/ 7 * 2 : 12 + i ~/ 14;
      if (f.canPlace(d, x, y) && f.build(d, x, y) == null) break;
    }
  }
  f.fx.clear();
}

/// A paved yard (Ngõ lát gạch) around the kennel and other decorations
/// (?decos=3), for checking that flat tiles join up and cover nothing.
void demoBrickYard(Farm f) {
  f.level = math.max(f.level, 20);
  f.coins += 100000;
  for (final d in ['cho', 'cot_den', 'chum', 'hon_non_bo']) {
    for (var i = 0; i < 40; i++) {
      final x = 3 + i % 4 * 2, y = 13 + i ~/ 4 * 2;
      if (f.canPlace(d, x, y) && f.build(d, x, y) == null) break;
    }
  }
  for (var y = 12; y < 18; y++) {
    for (var x = 2; x < 10; x++) {
      if (f.canPlace('duong_gach', x, y)) f.build('duong_gach', x, y);
    }
  }
  f.fx.clear();
}

/// The ferry built and a few things growing on the cù lao (?far on web
/// demos); [stay] to be standing there.
void demoFar(Farm f, {bool stay = true}) {
  f.level = math.max(f.level, 37);
  f.coins += 2000000;
  f.inv.addAll(farOpenGoods);
  f.openFar();
  f.land = 1;
  f.buyLot(farLotBase + farFirstLot + 1);
  f.buyLot(farLotBase + farFirstLot - farLotsPerSide);
  f.buyLot(farLotBase + farFirstLot - farLotsPerSide + 1); // the canal north of the bridge
  f.objs.removeWhere((o) => o.y >= farY && o.def.kind == BKind.obstacle && f.owned(o.x, o.y));
  f.rev++;
  f.move(f.objs.last, f.objs.last.x, f.objs.last.y); // refresh what stands where
  final now = f.now();
  void put(String type, int x, int y, {String? crop, double prog = .5}) {
    if (f.build(type, x, farY + y) != null) return;
    final o = f.objs.last;
    if (crop != null) o.crop = crop;
    if (crop != null || o.def.kind == BKind.tree) {
      o.start = now - (600000 * prog).round();
      o.end = o.start + 600000;
    }
  }

  for (var i = 0; i < 9; i++) {
    put('luong', 7 + i % 3, 14 + i ~/ 3, crop: 'hoasen', prog: [.1, .6, 1.2][i % 3]);
  }
  for (var i = 0; i < 4; i++) {
    put('cay_chomchom', 11, 13 + i, prog: i.isEven ? 1.2 : .5);
    put('cay_thanhlong', 14 + i, 19, prog: i.isEven ? 1.2 : .5);
  }
  put('lo_keo', 14, 21);
  put('ao', 7, 21);
  // bản B: two rafts on the canal, the new trees, Bếp miệt vườn
  put('be_ca', farCanalX, 13, crop: 'catra', prog: 1.2);
  put('be_ca', farCanalX, 15, crop: 'dieuhong', prog: .4);
  for (var i = 0; i < 2; i++) {
    put('cay_mangcut', 14 + i, 13, prog: i.isEven ? 1.2 : .5);
    put('cay_saurieng', 14 + i, 15, prog: i.isEven ? .5 : 1.2);
  }
  put('bep_mv', 16, 13);
  // 1.19: with ?demo=5 the farm is past cấp 45 and has the concrete bridge
  if (f.level >= bdef('cau_be_tong').level) {
    f.inv.addAll(bdef('cau_be_tong').goods);
    f.build('cau_be_tong', 0, 0);
  }
  f.land = stay ? 1 : 0;
  f.fx.clear();
}

/// Bạn bè for web demos (?sheet=friends): five friends, one invite, this
/// farm's đổi công half full; returns the friends' own asks.
List<OpenAsk> demoFriends(Farm f) {
  f.level = math.max(f.level, 20);
  final now = f.now();
  final day = Farm.dayKey(now);
  const people = [
    ('u1', 'Nhà Bác Tư', 'nv_ba_tu', 31),
    ('u2', 'Trang trại Hoa Sen', '', 24),
    ('u3', 'Vườn cô Lan', 'nv_co_lan', 18),
    ('u4', 'Ruộng Đồng Xanh', '', 42),
    ('u5', 'Gia đình Năm Lúa', '', 12),
  ];
  for (final (i, p) in people.indexed) {
    f.friends[p.$1] = Friend(p.$1, p.$2, av: p.$3, level: p.$4, since: day, back: i != 4, gave: 3 - i % 3, got: i % 4,
        giftDay: i == 1 ? day : 0, role: const ['ba', '', 'co', '', ''][i], theirRole: const ['', '', '', '', 'anh'][i]);
  }
  f.friendInvites.add(const FriendInvite('u6', 'Làng Chài Ven Sông', '', 27));
  f.friendAsk = FriendAsk('ngo', 20, now - 3 * 3600000, got: 8);
  f.inv['catram'] = 14;
  f.inv['dauphu'] = 6;
  return [
    OpenAsk('u1', 'Nhà Bác Tư', 'catram', 15, 6, now - 3600000),
    OpenAsk('u4', 'Ruộng Đồng Xanh', 'dauphu', 10, 2, now - 7200000),
  ];
}

/// ?rice=1: every free tile on the home bank a planted paddy, like the
/// cấp 180+ all-rice farms (frame-time checks on big farms).
void demoRiceFarm(Farm f) {
  final coins = f.coins;
  f.coins = 1000000000000; // not 1 << 40: 256 on the web
  for (var y = 0; y < mapSize; y++) {
    for (var x = 0; x < mapSize; x++) {
      f.build('ruong', x, y);
    }
  }
  f.coins = coins;
  final t = f.now();
  var i = 0;
  for (final o in f.objs) {
    if (o.type != 'ruong') continue;
    o.crop = 'lua';
    // a mix of seedlings, growing and ripe
    o.start = t - (i % 3) * 40000;
    o.end = o.start + 60000;
    i++;
  }
}
