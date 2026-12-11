// Cù lao bên sông: the ferry, land, what grows there, and its save.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/defs.dart';
import 'package:nong_trai/core/demo.dart';
import 'package:nong_trai/core/farm.dart';
import 'package:nong_trai/core/village.dart';
import 'package:nong_trai/render/farm_painter.dart';
import 'package:nong_trai/ui/far_sheet.dart';

Farm reload(Farm f) => Farm.fromJson(jsonDecode(jsonEncode(f.toJson())) as Map<String, dynamic>, now: f.now);

void main() {
  late int t;
  late Farm f;
  setUp(() {
    t = DateTime(2026, 12, 5, 10).millisecondsSinceEpoch;
    f = Farm.fresh(now: () => t, seed: 5)
      ..level = 30
      ..coins = 5000000;
    f.inv.addAll(farOpenGoods);
  });

  test('opening: level, coins, goods; first lot and two trees', () {
    f.level = 24;
    expect(f.openFar(), contains('cấp 25'));
    f.level = 25;
    f.inv.remove('chekho');
    expect(f.openFar(), contains('chè khô'));
    f.inv['chekho'] = 5;
    final home = [for (final o in f.objs) o.id];
    expect(f.openFar(), isNull);
    expect(f.coins, 5000000 - farOpenCoins);
    expect(f.countOf('dauphu'), 0);
    expect(f.openFar(), isNotNull);
    final far = f.objs.where((o) => o.y >= farY).toList();
    expect(far.where((o) => o.type == 'cay_chomchom').length, 2);
    expect(f.objs.where((o) => o.y < farY).map((o) => o.id), home);
    final seen = <int>{};
    for (final o in far) {
      expect(Farm.terrain(o.x, o.y), 'grass');
      expect(seen.add(o.x + o.y * 1000), isTrue);
    }
    expect(f.projects, isEmpty);
  });

  test('same x, y on the two banks do not meet', () {
    f.openFar();
    f.land = 1;
    expect(f.build('luong', 7, farY + 20), isNull);
    expect(f.objAt(7, farY + 20)!.type, 'luong');
    expect(f.objAt(7, 20)?.type, isNot('luong'));
    expect(f.owned(7, 20), isFalse);
    for (final id in ['ruong', 'nha_phu', 'san_phoi', 'cho', 'gieng', 'cong_lang']) {
      expect(f.canPlace(id, 8, farY + 20), isFalse, reason: id);
    }
    expect(f.canPlace('lo_keo', 8, farY + 20), isTrue);
    expect(f.canPlace('lo_keo', 13, 12), isFalse);
    expect(f.canPlace('luong', farCanalX, farY + 20), isFalse);
    expect(f.canPlace('luong', -1, farY + 20), isFalse);
    expect(f.canPlace('luong', 7, 50), isFalse);
    f.land = 0;
    expect(f.canBuy('lo_keo'), contains('cù lao'));
    f.land = 1;
    expect(f.canBuy('san_phoi'), contains('bờ nhà'));
    expect(f.canBuy('ruong'), contains('bờ nhà'));
  });

  test('lots: adjacent, dearer, one level each; home land untouched', () {
    f.openFar();
    final home = f.lots.toSet(), price = f.nextLotPrice;
    expect(f.canBuyLot(farLotBase), contains('liền kề'));
    const next = farLotBase + farFirstLot + 1;
    expect(f.lotPriceOf(next), 90000);
    f.level = 25;
    expect(f.buyLot(next), isNull);
    expect(f.farLots, {farFirstLot, farFirstLot + 1});
    expect(f.lots, home);
    expect(f.nextLotPrice, price);
    expect(f.lotPriceOf(farLotBase), 105000);
    expect(f.canBuyLot(farLotBase + farFirstLot - 1), contains('cấp 26'));
    expect(f.stats['far_lot'], 1);
    expect(farLotPrices.length, farLotsPerSide * farLotsPerSide - 1);
    f.level = 60;
    f.coins = 10000000;
    var guard = 0;
    while (f.farLots.length < 16 && guard++ < 40) {
      for (var l = 0; l < 16; l++) {
        if (f.canBuyLot(farLotBase + l) == null) f.buyLot(farLotBase + l);
      }
    }
    expect(f.farLots.length, 16);
  });

  test('lotus only there, trees sooner there, Thu hết on one bank', () {
    f.openFar();
    f.land = 1;
    f.build('luong', 7, farY + 20);
    final bed = f.objs.last;
    expect(f.plant(bed, 'hoasen'), isNull);
    f.land = 0;
    var placed = false;
    for (var i = 0; i < mapSize * mapSize && !placed; i++) {
      placed = f.build('luong', i % mapSize, i ~/ mapSize) == null;
    }
    expect(f.plant(f.objs.last, 'hoasen'), contains('cù lao'));
    final tree = f.objs.firstWhere((o) => o.type == 'cay_chomchom');
    final def = trees['cay_chomchom']!;
    expect(f.treeMs(def, tree) / f.treeMs(def), closeTo(.9, .001));
    expect(tree.end - tree.start, f.treeMs(def, tree));
    t = bed.end + 1;
    expect(f.otherReady, greaterThan(0));
    final n = f.otherReady;
    f.land = 1;
    expect(f.readyCount, n);
    expect(f.harvestAll().$1, n);
    expect(f.countOf('hatsen'), 2);
    expect(f.redoCount, greaterThan(0));
  });

  test('a farm without the ferry is never asked for its produce', () {
    f.level = 40;
    f.objs.add(Obj(9001, 'luong', 13, 7));
    expect(f.producible(), isNot(contains('hatsen')));
    expect(f.producible(), isNot(contains('chomchom')));
  });

  test('save: apart from home, round-trips, older readers see home only', () {
    f.openFar();
    f.buyLot(farLotBase + farFirstLot + 1);
    f.land = 1;
    f.build('luong', 7, farY + 20);
    f.plant(f.objs.last, 'hoasen');
    final j = jsonDecode(jsonEncode(f.toJson())) as Map<String, dynamic>;
    expect((j['objs'] as List).every((o) => o['y'] < farY), isTrue);
    expect((j['lots'] as List).every((l) => l < 36), isTrue);
    final g = reload(f);
    expect(g.land, 0);
    expect(g.farOpen, isTrue);
    expect(g.farLots, f.farLots);
    expect(jsonEncode(g.toJson()['far']), jsonEncode(f.toJson()['far']));
    expect(jsonEncode(g.toJson()['objs']), jsonEncode(f.toJson()['objs']));
    expect(g.objAt(7, farY + 20)!.crop, 'hoasen');
    expect((villageSnapshot(f)['objs'] as List).every((o) => o['y'] < farY), isTrue);
    // 1.19.0 (bản C): neighbours see the cù lao, from its own field
    expect(farmFromVillage(jsonDecode(jsonEncode(villageSnapshot(f))) as Map<String, dynamic>).farOpen, isTrue);
    expect(Farm.fresh(seed: 2).toJson().containsKey('far'), isFalse);
  });

  test('an unreadable cù lao is kept as it was and home still opens', () {
    final j = jsonDecode(jsonEncode(f.toJson())) as Map<String, dynamic>;
    j['far'] = {'l': 'hỏng', 'o': 3};
    final g = Farm.fromJson(j, now: () => t);
    expect(g.objs.length, f.objs.length);
    expect(g.farOpen, isFalse);
    expect(g.toJson()['far'], {'l': 'hỏng', 'o': 3});
    f.openFar();
    final k = jsonDecode(jsonEncode(f.toJson())) as Map<String, dynamic>;
    (k['far']['o'] as List).add({'t': 'nothing'});
    final h = Farm.fromJson(k, now: () => t);
    expect(h.farOpen, isTrue);
    expect(h.objs.length, f.objs.length);
  });

  test('an unreadable cù lao cannot be paid for twice', () {
    final j = jsonDecode(jsonEncode(f.toJson())) as Map<String, dynamic>;
    j['far'] = {'l': 'hỏng'};
    final g = Farm.fromJson(j, now: () => t);
    expect(g.openFar(), isNotNull);
    expect(g.coins, 5000000);
  });

  test('an older game played on: the cù lao comes back from the cloud copy', () {
    f.openFar();
    f.land = 1;
    f.build('luong', 7, farY + 20);
    final cloud = jsonEncode(f.toJson());
    final old = jsonDecode(cloud) as Map<String, dynamic>..remove('far');
    final g = Farm.fromJson(old, now: () => t);
    expect(g.farOpen, isFalse);
    final first = g.nextId;
    expect(g.adoptFar(farOfSave(cloud)), isTrue);
    expect(g.farOpen, isTrue);
    expect(g.objAt(7, farY + 20)!.type, 'luong');
    expect(g.objs.where((o) => o.y >= farY).length, f.objs.where((o) => o.y >= farY).length);
    expect(g.objs.where((o) => o.y >= farY).every((o) => o.id >= first), isTrue);
    expect({for (final o in g.objs) o.id}.length, g.objs.length);
    expect(g.adoptFar(farOfSave(cloud)), isFalse); // once
    expect(farOfSave('{"coins":1}'), isNull);
    expect(farOfSave('not json "far"'), isNull);
  });

  test('the xp bonus is paid to the full, no more', () {
    int gain(List<int> steps, void Function(Farm) setup) {
      final g = Farm.fresh(now: () => t, seed: 5)
        ..level = 60
        ..xp = 0;
      setup(g);
      for (final n in steps) {
        g.addXp(n);
      }
      expect(g.level, 60);
      return g.xp;
    }

    final ones = List.filled(1000, 1);
    expect(gain(ones, (_) {}), 1000);
    expect(gain(ones, (g) => g.projects.add('cong_lang')), closeTo(1100, 1));
    expect(gain(ones, (g) {
      g.projects.addAll(['cong_lang', 'truong']);
      g.projectLv.addAll({'cong_lang': 3, 'truong': 3});
    }), closeTo(1500, 1));
    expect(gain([7, 3], (g) => g.projects.add('cong_lang')), 11);
  });

  test('errands pay once', () {
    f.openFar();
    f.stats['get:chomchom'] = 6;
    expect(f.farTasksReady, 1);
    final c = f.coins;
    expect(f.claimFarTask(0), isTrue);
    expect(f.coins, greaterThanOrEqualTo(c + 4000));
    expect(f.claimFarTask(0), isFalse);
    expect(f.claimFarTask(1), isFalse);
    expect(reload(f).farClaimed, {0});
  });

  test('every cù lao product has a use, every dish pays', () {
    final used = {for (final r in recipes.values) ...r.inputs.keys};
    expect(used, containsAll(['hatsen', 'chomchom', 'thanhlong']));
    for (final r in recipesFor('lo_keo')) {
      final cost = r.inputs.entries.fold(0, (a, e) => a + item(e.key).price * e.value);
      expect(item(r.product).price / cost, inInclusiveRange(1.3, 1.65), reason: r.id);
    }
  });

  test('taps find what is on the bank shown', () {
    f.openFar();
    final tree = f.objs.firstWhere((o) => o.type == 'cay_chomchom');
    final far = ViewState()..land = 1;
    expect(hitTest(f, farIso.p(tree.x + .5, tree.y + .5), far)?.id, tree.id);
    expect(hitTest(f, worldIso.p(tree.x + .5, tree.y + .5))?.id, isNot(tree.id));
    final (x, y) = farIso.toGrid(farIso.p(3, farY + 4.0));
    expect((x.round(), y.round()), (3, farY + 4));
    for (final (px, py) in [(0.0, 0.0), (24.0, 0.0), (0.0, 24.0), (24.0, 24.0)]) {
      final p = farIso.p(px, farY + py);
      expect(p.dx, inInclusiveRange(0, worldW));
      expect(p.dy, inInclusiveRange(0, worldH));
    }
  });

  for (final scale in [1.0, 1.15]) {
    testWidgets('the ferry sheet fits (×$scale) and the painter runs', (tt) async {
      await tt.binding.setSurfaceSize(const Size(360, 720));
      Future<void> show(Widget w) async {
        await tt.pumpWidget(MaterialApp(
            home: MediaQuery(
                data: MediaQueryData(size: const Size(360, 720), textScaler: TextScaler.linear(scale)),
                child: Scaffold(body: w))));
        await tt.pump();
        expect(tt.takeException(), isNull);
      }

      await show(FarSheet(f, (e, {ok}) {}, () {}));
      final d = demoFarm(4);
      demoFar(d);
      expect(d.objs.where((o) => o.y >= farY && o.def.kind == BKind.bed), isNotEmpty);
      await show(FarSheet(d, (e, {ok}) {}, () {}));
      for (final land in [0, 1]) {
        await show(CustomPaint(
            size: const Size(worldW, worldH),
            painter: FarmPainter(d, ViewState()..land = land, ValueNotifier(1.0), GroundCache())));
      }
      await tt.pumpWidget(const SizedBox());
    });
  }
}
