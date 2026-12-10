// Cù lao, bản B (1.18): bè cá on the canal, măng cụt and sầu riêng, Bếp
// miệt vườn, three dishes for the big farms, errands and an achievement.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/achievements.dart';
import 'package:nong_trai/core/defs.dart';
import 'package:nong_trai/core/farm.dart';

Farm reload(Farm f) => Farm.fromJson(jsonDecode(jsonEncode(f.toJson())) as Map<String, dynamic>, now: f.now);

void main() {
  late int t;
  late Farm f;

  /// The ferry, standing on the cù lao, with the lot east of the first one
  /// (x 12-17, rows 18-23 of the cù lao: the canal's south end).
  setUp(() {
    t = DateTime(2026, 12, 5, 10).millisecondsSinceEpoch;
    f = Farm.fresh(now: () => t, seed: 5)
      ..level = 40
      ..coins = 50000000;
    f.inv.addAll(farOpenGoods);
    expect(f.openFar(), isNull);
    expect(f.buyLot(farLotBase + farFirstLot + 1), isNull);
    // clear the bushes off the bought land
    f.objs.removeWhere((o) => o.y >= farY && o.def.kind == BKind.obstacle && f.owned(o.x, o.y));
    f = reload(f)..land = 1;
  });

  test('a raft goes only on the bought canal, never over the bridge', () {
    const y = farY + 19;
    expect(f.canPlace('be_ca', farCanalX, y), isTrue);
    expect(f.canPlace('be_ca', farCanalX + 1, y), isFalse, reason: 'on land');
    expect(f.canPlace('be_ca', farCanalX, farY + farBridgeY), isFalse, reason: 'bridge');
    expect(f.canPlace('be_ca', farCanalX, farY + farBridgeY - 1), isFalse, reason: 'bridge, second tile');
    expect(f.canPlace('be_ca', farCanalX, farY + 23), isFalse, reason: 'off the end');
    expect(f.canPlace('be_ca', farCanalX, farY + 4), isFalse, reason: 'not bought');
    expect(f.canPlace('be_ca', farCanalX, y, flip: true), isFalse);
    expect(Farm.canFlip('be_ca'), isFalse);
    // home bank: neither on its river nor its lake
    expect(f.canPlace('be_ca', 5, 0), isFalse);
    expect(f.canPlace('be_ca', 29, 29), isFalse);
    f.land = 0;
    expect(f.canBuy('be_ca'), contains('cù lao'));
    f.land = 1;
    // nothing else goes on the canal
    expect(f.canPlace('ao', farCanalX, y), isFalse);
    expect(f.canPlace('luong', farCanalX, y), isFalse);
  });

  test('rafts: dearer each, at most eight, moved along the canal', () {
    f.level = 60;
    for (var i = 0; i < 6; i++) {
      for (var l = 0; l < farLotsPerSide * farLotsPerSide; l++) {
        if (f.canBuyLot(farLotBase + l) == null) f.buyLot(farLotBase + l);
      }
    }
    f.coins = 5000000;
    expect(raftCosts.length, raftMax);
    final paid = <int>[];
    for (final fy in [0, 2, 4, 6, 8, 10, 12, 14]) {
      final c = f.coins;
      expect(f.build('be_ca', farCanalX, farY + fy), isNull, reason: 'fy $fy');
      paid.add(c - f.coins);
    }
    expect(paid, raftCosts);
    expect(f.canBuy('be_ca'), contains('Tối đa'));
    expect(f.build('be_ca', farCanalX, farY + 16), isNotNull);
    final r = f.objs.firstWhere((o) => o.type == 'be_ca');
    expect(f.move(r, farCanalX, farY + 3), isNotNull, reason: 'onto the next raft');
    expect(f.move(r, farCanalX, farY + 20), isNull);
    expect(f.objAt(farCanalX, farY + 21)!.id, r.id);
    expect(f.turn(r), isNotNull);
  });

  test('rafts raise only their fish, ponds only theirs', () {
    expect(f.build('be_ca', farCanalX, farY + 19), isNull);
    expect(f.build('ao', 14, farY + 20), isNull);
    final raft = f.objs.firstWhere((o) => o.type == 'be_ca');
    final pond = f.objs.firstWhere((o) => o.type == 'ao' && o.y >= farY);
    expect(f.stock(pond, 'catra'), contains('bè cá'));
    expect(f.stock(raft, 'caro'), contains('Bè cá'));
    expect(FarmFar.fishFor(raft).map((x) => x.id).toSet(), raftFish);
    expect(FarmFar.fishFor(pond).map((x) => x.id), isNot(contains('dieuhong')));
    expect(f.stock(raft, 'catra'), isNull);
    expect(raft.crop, 'catra');
    t += fishes['catra']!.seconds * 1000;
    final had = f.countOf('catra');
    expect(f.catchFish(raft), isNull);
    expect(f.countOf('catra') - had, greaterThanOrEqualTo(6));
    expect(f.stats['get:catra'], greaterThanOrEqualTo(6));
    expect(f.producible(), containsAll(['catra', 'dieuhong']));
  });

  test('a farm with ponds but no raft is never asked for raft fish', () {
    f.land = 0;
    final home = f.objs.where((o) => o.y < farY).map((o) => o.type).toSet();
    if (!home.contains('ao')) {
      for (var x = 0; x < mapSize && !f.objs.any((o) => o.type == 'ao'); x++) {
        for (var y = 2; y < mapSize; y++) {
          if (f.build('ao', x, y) == null) break;
        }
      }
    }
    final p = f.producible();
    expect(p, contains('caro'));
    expect(p, isNot(contains('catra')));
    expect(p, isNot(contains('dieuhong')));
  });

  test('new trees and the kitchen stand only on the cù lao', () {
    for (final id in ['cay_mangcut', 'cay_saurieng', 'bep_mv', 'be_ca']) {
      expect(farOnlyBuildings, contains(id));
    }
    expect(f.build('cay_mangcut', 14, farY + 20), isNull);
    expect(f.build('bep_mv', 15, farY + 21), isNull);
    f.land = 0;
    expect(f.canBuy('cay_saurieng'), contains('cù lao'));
    expect(f.canPlace('bep_mv', 13, 12), isFalse);
  });

  test('every new product has a dish, every dish pays, the big ones come late', () {
    final used = {for (final r in recipes.values) ...r.inputs.keys};
    expect(used, containsAll(['mangcut', 'saurieng', 'dieuhong', 'catra']));
    for (final r in [...recipesFor('bep_mv'), recipes['gioqua']!]) {
      final cost = r.inputs.entries.fold(0, (a, e) => a + item(e.key).price * e.value);
      expect(item(r.product).price / cost, inInclusiveRange(1.3, 1.65), reason: r.id);
      expect(r.level, greaterThanOrEqualTo(bdef(r.building).level), reason: r.id);
      expect(newDishes, contains(r.id), reason: r.id);
      expect(r.inputs.length, lessThanOrEqualTo(3), reason: '${r.id}: four chips do not fit a recipe card');
    }
    expect([for (final id in ['banhtet', 'laumam', 'gioqua']) recipes[id]!.level], [42, 48, 54]);
    // Lò kẹo's upgrades still ask for kẹo dừa
    expect(recipesFor('lo_keo').first.id, 'keodua');
    expect(recipesFor('bep_mv').first.id, 'laucadieuhong');
    // kho tabs: fruit with fruit, fish with fish
    expect(itemGroup('mangcut'), ItemGroup.fruit);
    expect(itemGroup('saurieng'), ItemGroup.fruit);
    expect(itemGroup('catra'), ItemGroup.fish);
    expect(itemGroup('dieuhong'), ItemGroup.fish);
    expect(itemGroup('gioqua'), ItemGroup.food);
  });

  test('errands of bản B wait for their level; the first four keep their places', () {
    expect(farTasks.take(4).map((x) => x.key), ['get:chomchom', 'build:lo_keo', 'get:keodua', 'far_lot']);
    final i = farTasks.indexWhere((x) => x.key == 'get:kemsaurieng');
    f.stats['get:kemsaurieng'] = 3;
    f.level = 35;
    expect(f.farTaskDone(i), isFalse);
    expect(f.claimFarTask(i), isFalse);
    f.level = 36;
    expect(f.claimFarTask(i), isTrue);
    expect(reload(f).farClaimed, contains(i));
  });

  test('the cù lao achievement counts its own produce only', () {
    final a = achById('culao')!;
    f.stats['get:caro'] = 500;
    expect(a.value(f), 0);
    f.stats['get:catra'] = 30;
    f.stats['get:chomchom'] = 20;
    expect(a.value(f), 50);
    expect(f.achReady(a), isTrue);
  });

  test('a save with rafts and the new trees round-trips; it is version 3+', () {
    expect(saveVersion, greaterThanOrEqualTo(3));
    expect(f.build('be_ca', farCanalX, farY + 19), isNull);
    expect(f.build('cay_saurieng', 14, farY + 20), isNull);
    expect(f.stock(f.objs.firstWhere((o) => o.type == 'be_ca'), 'dieuhong'), isNull);
    final g = reload(f);
    final raft = g.objs.firstWhere((o) => o.type == 'be_ca');
    expect((raft.x, raft.y, raft.crop), (farCanalX, farY + 19, 'dieuhong'));
    expect(g.objs.any((o) => o.type == 'cay_saurieng' && o.y == farY + 20), isTrue);
    expect(g.raftCount, 1);
  });
}
