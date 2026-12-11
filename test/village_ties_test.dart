// Nâng cấp xưởng/chuồng, Tình làng nghĩa xóm, Nông sản OCOP.

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/bond.dart';
import 'package:nong_trai/core/defs.dart';
import 'package:nong_trai/core/demo.dart';
import 'package:nong_trai/core/farm.dart';
import 'package:nong_trai/ui/bond_sheet.dart';
import 'package:nong_trai/ui/ocop_sheet.dart';
import 'package:nong_trai/ui/panels.dart';

class Always implements math.Random {
  final double v;
  Always(this.v);
  @override
  bool nextBool() => v < .5;
  @override
  double nextDouble() => v;
  @override
  int nextInt(int max) => 0;
}

void main() {
  var t = DateTime(2026, 12, 2, 9).millisecondsSinceEpoch;
  Farm farm({int level = 40}) {
    final f = Farm.fresh(now: () => t)
      ..level = level
      ..coins = 100000000;
    f.tut = tutDone;
    f.objs.add(Obj(9000, 'chuong_ga', 20, 20)..count = 6);
    f.objs.add(Obj(9001, 'may_xay', 23, 20));
    f.house!.level = 5;
    return f;
  }

  void stock(Farm f, Map<String, int> goods) => goods.forEach((k, v) => f.inv[k] = f.countOf(k) + v);

  Farm reload(Farm f) => Farm.fromJson(jsonDecode(jsonEncode(f.toJson())), now: () => t);

  group('workshops and pens', () {
    test('levels cost coins and goods, stop at five, and survive a save', () {
      for (final type in ['chuong_ga', 'may_xay']) {
        final f = farm(level: 99);
        final o = f.objs.firstWhere((o) => o.type == type);
        var last = 0;
        for (var k = 0; k < 4; k++) {
          final u = f.nextWork(o)!;
          expect(u.coins, greaterThan(last));
          last = u.coins;
          f.inv.clear();
          expect(f.upgradeWork(o), startsWith('Thiếu'));
          stock(f, u.goods);
          final c = f.coins;
          expect(f.upgradeWork(o), isNull);
          expect(f.coins, c - u.coins);
        }
        expect(o.level, 4);
        expect(f.upgradeWork(o), isNotNull);
        expect(reload(f).objs.firstWhere((x) => x.type == type).level, 4);
      }
    });

    test('every upgrade asks for goods that can be made by then', () {
      final f = farm();
      for (final d in buildings.values) {
        if (d.kind != BKind.factory && d.kind != BKind.pen) continue;
        final o = Obj(1, d.id, 0, 0);
        for (var k = 0; k < 4; k++) {
          o.level = k;
          final u = f.nextWork(o)!;
          for (final id in u.goods.keys) {
            final r = recipes.values.where((r) => r.product == id);
            if (r.isNotEmpty) expect(r.first.level, lessThanOrEqualTo(u.level), reason: '${d.id} $k $id');
          }
        }
      }
    });

    test('a better mill is faster, queues more and can give one extra', () {
      final f = farm();
      final o = f.byId(9001)!;
      final base = f.recipeMs(recipes['gao']!, o);
      o.level = 4;
      expect(f.recipeMs(recipes['gao']!, o), (base * .8).round());
      stock(f, {'thoc': 15});
      for (var i = 0; i < 5; i++) {
        expect(f.startJob(o, 'gao'), isNull);
      }
      stock(f, {'thoc': 3});
      expect(f.startJob(o, 'gao'), 'Hàng chờ đã đầy');
      f.luck = Always(0);
      t += 3600000;
      f.collectJobs(o);
      expect(f.countOf('gao'), 10);
      f.luck = Always(.99);
      f.startJob(o, 'gao');
      t += 3600000;
      f.collectJobs(o);
      expect(f.countOf('gao'), 11);
    });

    test('finished batches do not block the queue; a new batch takes them', () {
      final f = farm();
      final o = f.byId(9001)!;
      stock(f, {'thoc': 12});
      for (var i = 0; i < 3; i++) {
        expect(f.startJob(o, 'gao'), isNull);
      }
      expect(f.startJob(o, 'gao'), 'Hàng chờ đã đầy');
      f.luck = Always(0);
      t += 24 * 3600000;
      expect(f.readyJobs(o), 3);
      expect(f.startJob(o, 'gao'), isNull);
      expect(f.countOf('gao'), 3);
      expect(o.jobs.length, 1);
    });

    test('a better pen holds more and sells golden produce', () {
      final f = farm();
      final o = f.byId(9000)!..level = 4;
      expect(f.penMax(o), 8);
      expect(f.buyAnimal(o), isNull);
      expect(f.buyAnimal(o), isNull);
      expect(f.buyAnimal(o), isNotNull);
      stock(f, {'thoc': 8});
      expect(f.feed(o), isNull);
      t += 3600000;
      f.luck = Always(0);
      final c = f.coins;
      expect(f.collect(o), isNull);
      expect(f.countOf('trung'), 8);
      expect(f.coins, c + 8 * 3 * 12);
    });

    test('a pond (not a raft) levels up: more fish a catch, faster', () {
      final f = farm();
      final o = Obj(9002, 'ao', 26, 20);
      f.objs.add(o);
      expect(f.canLevel(o), isTrue);
      expect(f.canLevel(Obj(9003, 'be_ca', 0, 0)), isFalse);
      final base = f.fishMs(fishes['caro']!, o);
      expect(f.nextWork(o)!.goods.keys, ['caro']);
      stock(f, {'caro': 15});
      expect(f.upgradeWork(o), isNull);
      expect(f.workLevel(o), 1);
      o.level = 4;
      expect(f.nextWork(o), isNull);
      expect(f.fishMs(fishes['caro']!, o), (base * .84).round());
      expect(f.stock(o, 'caro'), isNull);
      t += 24 * 3600000;
      final n = f.countOf('caro');
      expect(f.catchFish(o), isNull);
      expect(f.countOf('caro'), n + 4 + 4);
    });
  });

  group('OCOP', () {
    test('stars raise price and speed; market goods do not count', () {
      final f = farm();
      final p = f.sellPrice('duong');
      final ms = f.recipeMs(recipes['duong']!);
      f.stats['made:duong'] = 2000;
      expect(f.ocopStars('duong'), 5);
      expect(f.worth('duong'), closeTo(140 * 1.1, .001));
      expect(f.sellPrice('duong'), greaterThan(p));
      expect(f.recipeMs(recipes['duong']!), (ms * .95).round());
      f.boughtStall('rau', 20, 10);
      expect(f.made('rau'), 0);
      expect(f.stats['get:rau'], 20);
    });

    test('old farms start from what they had gained; rewards are taken once', () {
      final f = farm();
      f.stats
        ..remove('ocop_init')
        ..['get:ngo'] = 350;
      final g = reload(f);
      expect(g.ocopStars('ngo'), 2);
      expect(g.ocopReady, 2);
      final (n, c, x) = g.claimOcop();
      expect(n, 2);
      expect(c, FarmOcop.starCoins('ngo', 1) + FarmOcop.starCoins('ngo', 2));
      expect(x, greaterThan(0));
      expect(g.claimOcop().$1, 0);
      expect(reload(g).ocopReady, 0);
    });

    test('closed below its level', () {
      final f = farm(level: 5);
      f.stats['made:gao'] = 5000;
      expect(f.ocopStars('gao'), 0);
      expect(f.ocopReady, 0);
    });
  });

  group('bonds', () {
    test('the twelve villagers match the order board', () {
      expect(villagerList.map((v) => v.name), villagers);
      expect({for (final v in villagerList) v.perk}.length, Perk.values.length);
      for (final v in villagerList) {
        expect(v.stories.length, FarmBond.hearts.length);
        for (final id in v.likes) {
          expect(items, contains(id));
        }
      }
    });

    test('orders bring hearts; three and five hearts help', () {
      final f = farm();
      final v = villagerByName('Thầy Minh')!;
      final base = f.xpBonus;
      f.orders[0] = Order(1, v.name, {'thoc': 1}, 5, 1);
      expect(f.deliver(f.orders[0]), isNull);
      expect(f.bondPts(v), FarmBond.ptsOrder);
      f.bond[v.id] = 110;
      expect(f.xpBonus, closeTo(base + .04, 1e-9));
      f.bond[v.id] = 450;
      expect(f.xpBonus, closeTo(base + .08, 1e-9));
    });

    test('gifts: three people a day, one each, liked things only', () {
      final f = farm();
      stock(f, {'thoc': 100, 'rau': 20, 'ngo': 20, 'trung': 20});
      final v = villagerList;
      expect(f.gift(v[0], 'rau'), isNotNull); // not liked
      expect(f.gift(v[0], 'thoc'), isNull);
      expect(f.gift(v[0], 'thoc'), isNotNull); // twice
      expect(f.gift(v[1], 'thoc'), isNull);
      expect(f.gift(v[2], 'rau'), isNull);
      expect(f.gift(v[4], 'thoc'), isNotNull); // three already
      expect(reload(f).giftsLeft, 0);
      t += 24 * 3600000;
      expect(f.gift(v[4], 'thoc'), isNull);
    });

    test('a caller once a day, either way', () {
      final f = farm();
      var brought = 0, asked = 0;
      for (var d = 0; d < 40; d++) {
        t += 24 * 3600000;
        final c = f.caller!;
        final pts = f.bondPts(c.v);
        if (c.brings) {
          brought++;
        } else {
          asked++;
          stock(f, {c.item: c.qty});
        }
        expect(f.answerCaller(), isNull);
        expect(f.bondPts(c.v), greaterThan(pts));
        expect(f.caller, isNull);
        f.inv.clear();
      }
      expect(brought, greaterThan(5));
      expect(asked, greaterThan(5));
    });

    test('stories in order, each paid once; old farms get a head start', () {
      final f = farm();
      final v = villagerList.first;
      f.bond[v.id] = 120;
      final k = f.tickets;
      expect([f.claimHeart(v), f.claimHeart(v), f.claimHeart(v), f.claimHeart(v)], [1, 2, 3, 0]);
      expect(f.tickets, k + 1);
      expect(reload(f).bondClaimed(v), 3);

      final old = farm()..stats['order'] = 5000;
      final j = (jsonDecode(jsonEncode(old.toJson())) as Map<String, dynamic>)..remove('bond');
      expect(Farm.fromJson(j, now: () => t).bondHearts(v), 2);
    });
  });

  // narrow phone with large text, in the real font: nothing overflows
  setUpAll(() async {
    final dir = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
    final font = FontLoader('Roboto');
    for (final w in ['regular', 'bold', 'black']) {
      final file = [File('$dir/roboto-$w.ttf'), File('$dir/Roboto-${w[0].toUpperCase()}${w.substring(1)}.ttf')]
          .firstWhere((f) => f.existsSync());
      font.addFont(file.readAsBytes().then((b) => ByteData.sublistView(b)));
    }
    await font.load();
  });

  for (final scale in [1.0, 1.15]) {
    Future<void> show(WidgetTester tt, Widget w) async {
      await tt.binding.setSurfaceSize(const Size(360, 720));
      await tt.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: const Size(360, 720), textScaler: TextScaler.linear(scale)),
          child: Scaffold(body: w),
        ),
      ));
      await tt.pump();
    }

    testWidgets('sheets and panels fit (text ×$scale)', (tt) async {
      final f = demoFarm(3);
      f.callerDay = 0;
      for (final v in villagerList) {
        f.bond[v.id] = 120;
      }
      f.stats['made:gao'] = 5000;
      await show(tt, BondSheet(f, (e, {ok}) {}));
      expect(tt.takeException(), isNull, reason: 'bond');
      await tt.drag(find.byType(ListView), const Offset(0, -900));
      await tt.pump();
      expect(tt.takeException(), isNull, reason: 'bond scrolled');
      for (final v in villagerList) {
        await show(tt, VillagerSheet(f, v, (e, {ok}) {}));
        expect(tt.takeException(), isNull, reason: v.id);
      }
      await show(tt, OcopSheet(f, (e, {ok}) {}));
      expect(tt.takeException(), isNull, reason: 'ocop');
      final a = PanelActions((e, {ok}) {}, (_) {}, (_) {}, () {}, () {});
      for (final type in ['chuong_ga', 'xuong_ca']) {
        final o = Obj(7000, type, 0, 0)..level = 3;
        if (type == 'xuong_ca') {
          o.jobs = [for (var i = 0; i < 4; i++) Job('nuocmam', f.now() + (i == 0 ? -1 : 100000 * i))];
        }
        await show(tt, SingleChildScrollView(child: ObjPanel(f, o, a)));
        expect(tt.takeException(), isNull, reason: type);
        await tt.tap(find.text('Nâng cấp').last);
        await tt.pump(const Duration(seconds: 1));
        expect(tt.takeException(), isNull, reason: '$type dialog');
        await tt.tap(find.text('Để sau'));
        await tt.pump(const Duration(seconds: 1));
      }
      // every recipe card of every workshop (1.16: "Có: N" under the name),
      // on a surface wide enough that the horizontal list builds them all
      for (final lv in [99, 1]) {
        f.level = lv;
        for (final b in buildings.values.where((b) => recipesFor(b.id).isNotEmpty)) {
          final w = 130.0 * recipesFor(b.id).length + 60;
          await tt.binding.setSurfaceSize(Size(w, 720));
          await tt.pumpWidget(MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(size: Size(w, 720), textScaler: TextScaler.linear(scale)),
              child: Scaffold(body: SingleChildScrollView(child: ObjPanel(f, Obj(7001, b.id, 0, 0), a))),
            ),
          ));
          await tt.pump();
          expect(tt.takeException(), isNull, reason: '${b.id} cấp $lv');
        }
      }
      await tt.pumpWidget(const SizedBox());
    });
  }
}
