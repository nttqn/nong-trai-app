// Nông thôn mới, đợt 3 (1.19): six projects for cấp 45–60 that do not add
// XP or rice speed.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/defs.dart';
import 'package:nong_trai/core/demo.dart';
import 'package:nong_trai/core/farm.dart';
import 'package:nong_trai/ui/sheets.dart';

import 'projects_wave2_test.dart' show unlockOf;

const wave3 = ['cau_be_tong', 'kho_lanh', 'thu_gom_rac', 'du_lich', 'tram_khi_tuong', 'thu_vien'];

/// Always lucky: every roll comes out lowest.
class _Lucky implements math.Random {
  @override
  double nextDouble() => 0;
  @override
  int nextInt(int max) => 0;
  @override
  bool nextBool() => true;
}

Farm reload(Farm f) => Farm.fromJson(jsonDecode(jsonEncode(f.toJson())) as Map<String, dynamic>, now: f.now);

void main() {
  late int t;
  late Farm f;
  setUp(() {
    t = DateTime(2026, 12, 10, 9).millisecondsSinceEpoch;
    f = Farm.fresh(now: () => t, seed: 5)
      ..level = 70
      ..coins = 1 << 30;
    f.tut = tutDone;
  });

  test('wave 3: after the second wave, goods the player can make by then, two upgrades each', () {
    expect(projectOrder.sublist(projectOrder.length - 6), wave3);
    for (final id in wave3) {
      final d = bdef(id);
      expect(d.kind, BKind.project);
      expect(d.level, inInclusiveRange(45, 60));
      for (final g in d.goods.keys) {
        expect(unlockOf(g), lessThanOrEqualTo(d.level - 2), reason: '$id: $g');
      }
      expect(projectUpgrades[id], hasLength(2));
      for (final u in projectUpgrades[id]!) {
        for (final g in u.goods.keys) {
          expect(unlockOf(g), lessThanOrEqualTo(u.level - 1), reason: '$id up ${u.level}: $g');
        }
      }
      expect(projectEffect(id, 3), isNot(contains('{p}')));
    }
    expect(villageTitle(22), 'Miền quê kiểu mẫu');
    expect(villageTitle(19), 'Làng quê xanh sạch đẹp');
    expect(villageTitle(16), 'Làng quê đáng sống');
  });

  test('none of them makes XP or rice faster', () {
    final xp = f.xpBonus, rice = f.cropMs(crops['lua']!);
    f.projects.addAll(wave3);
    for (final id in wave3) {
      f.projectLv[id] = 3;
    }
    expect(f.xpBonus, xp);
    expect(f.cropMs(crops['lua']!), rice);
  });

  test('storage, order slot, truck pay, yard and bridge bonuses', () {
    final cap = f.storageCap, slots = f.orderSlots;
    f.projects.addAll(wave3);
    expect(f.storageCap, (cap * 1.1).round());
    expect(f.orderSlots, slots + 1);
    expect(f.truckExtra, closeTo(.15, 1e-9));
    expect(f.weatherGuard, closeTo(.2, 1e-9));
    expect(f.touristBonus, closeTo(.1, 1e-9));
    expect(f.doubleChance, closeTo(.1, 1e-9));
    f.projectLv['kho_lanh'] = 3;
    expect(f.storageCap, (cap * 1.2).round());
    expect(isDish('banhpia'), isTrue);
    expect(isDish('lua'), isFalse);
  });

  test('the bridge speeds up what is on the cù lao, nothing at home', () {
    final tree = trees['cay_mangcut']!, home = Obj(1, 'cay_cam', 3, 3), far = Obj(2, 'cay_mangcut', 14, farY + 13);
    final raft = Obj(3, 'be_ca', farCanalX, farY + 15), pond = Obj(4, 'ao', 5, 5);
    final r = recipes.values.firstWhere((r) => r.building == 'bep_mv');
    final fac = Obj(5, 'bep_mv', 16, farY + 13);
    final before = (f.treeMs(tree, far), f.treeMs(trees['cay_cam']!, home), f.fishMs(fishes['catra']!, raft),
        f.fishMs(fishes['caro']!, pond), f.recipeMs(r, fac));
    f.projects.add('cau_be_tong');
    expect(f.treeMs(tree, far), lessThan(before.$1));
    expect(f.treeMs(trees['cay_cam']!, home), before.$2);
    expect(f.fishMs(fishes['catra']!, raft), lessThan(before.$3));
    expect(f.fishMs(fishes['caro']!, pond), before.$4);
    expect(f.recipeMs(r, fac), lessThan(before.$5));
  });

  test('the bridge needs the ferry; it has no plot', () {
    for (final e in bdef('cau_be_tong').goods.entries) {
      f.inv[e.key] = e.value;
    }
    expect(f.canBuy('cau_be_tong'), contains('Bến đò'));
    expect(bdef('cau_be_tong').w, 0);
  });

  test('compost: beds and trees give twice when lucky, paddies never; XP the same', () {
    f.projects.add('thu_gom_rac');
    f.luck = _Lucky();
    f.lots.addAll(List.generate(lotsPerSide * lotsPerSide, (i) => i));
    f.objs.removeWhere((o) => o.def.kind == BKind.obstacle);
    Obj place(String type) {
      for (var i = 0; i < mapSize * mapSize; i++) {
        if (f.canPlace(type, i % mapSize, i ~/ mapSize)) {
          expect(f.build(type, i % mapSize, i ~/ mapSize), isNull);
          return f.objs.last;
        }
      }
      throw 'no spot for $type';
    }

    final bed = place('luong'), paddy = place('ruong');
    final bedCrop = crops.values.firstWhere((c) => c.plot == Plot.bed && c.level <= 1);
    final riceCrop = crops['lua']!;
    expect(f.plant(bed, bedCrop.id), isNull);
    expect(f.plant(paddy, riceCrop.id), isNull);
    t += 10 * 86400000;
    final b0 = f.countOf(bedCrop.product), r0 = f.countOf(riceCrop.product);
    final xp0 = f.xp + f.level * 100000000;
    expect(f.harvest(bed), isNull);
    expect(f.countOf(bedCrop.product) - b0, bedCrop.yield * 2);
    expect(f.harvest(paddy), isNull);
    expect(f.countOf(riceCrop.product) - r0, riceCrop.yield);
    expect(f.xp + f.level * 100000000 - xp0, greaterThanOrEqualTo(0));
  });

  test('weather station: the yard is ready sooner', () {
    f.yard['thoc'] = 20;
    f.yardT = t;
    // find an hour where the grain would dry without rain
    int? plain, guarded;
    for (var h = 0; h < 48 && (plain == null || guarded == null); h++) {
      t = DateTime(2026, 12, 10, 0).millisecondsSinceEpoch + h * 3600000;
      f.yardT = t;
      f.projects.remove('tram_khi_tuong');
      plain = f.yardReadyAt;
      f.projects.add('tram_khi_tuong');
      guarded = f.yardReadyAt;
    }
    expect(plain, isNotNull);
    expect(guarded, lessThan(plain!));
  });

  test('a farm with the new projects saves as version 4+ and keeps them', () {
    expect(saveVersion, greaterThanOrEqualTo(4));
    f.projects.addAll(wave3);
    f.projectLv['thu_vien'] = 2;
    final g = reload(f);
    expect(g.projects, containsAll(wave3));
    expect(g.projectLevel('thu_vien'), 2);
  });

  group('sheet', () {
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
      testWidgets('the projects sheet fits a small phone down to the last card (×$scale)', (tt) async {
        await tt.binding.setSurfaceSize(const Size(360, 720));
        for (final farm in [demoFarm(5), demoFarm(5)..projects.removeAll(wave3)]) {
          await tt.pumpWidget(MaterialApp(
              home: MediaQuery(
                  data: MediaQueryData(size: const Size(360, 720), textScaler: TextScaler.linear(scale)),
                  child: Scaffold(body: ProjectsSheet(farm, (e, {ok}) {})))));
          await tt.pump();
          expect(tt.takeException(), isNull);
          await tt.scrollUntilVisible(find.text(bdef('thu_vien').name), 300, scrollable: find.byType(Scrollable).last);
          await tt.pump();
          expect(tt.takeException(), isNull);
        }
        await tt.pumpWidget(const SizedBox());
      });
    }
  });
}
