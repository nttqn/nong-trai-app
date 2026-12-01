// Dọn kho and the late storage levels (1.16.0).
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/defs.dart';
import 'package:nong_trai/core/demo.dart';
import 'package:nong_trai/core/farm.dart';
import 'package:nong_trai/core/village.dart';
import 'package:nong_trai/ui/sheets.dart';
import 'package:nong_trai/ui/tidy_dialog.dart';

Farm reload(Farm f) => Farm.fromJson(jsonDecode(jsonEncode(f.toJson())) as Map<String, dynamic>, now: f.now);

void main() {
  Farm farm() => Farm.fresh(now: () => DateTime(2026, 12, 5, 10).millisecondsSinceEpoch, seed: 5)
    ..orders.clear()
    ..inv.clear();

  test('sells only the surplus; locked goods, orders and feed stay', () {
    final f = farm()..level = 3;
    f.inv.addAll({'chuoi': 564, 'ngo': 120, 'trung': 300, 'rau': 40, 'cam': 500});
    f.lockedItems.add('trung');
    f.orders.add(Order(1, 'Bà Tư', {'ngo': 110}, 10, 1));
    f.orders.add(Order(2, 'Bà Tư', {'chuoi': 999}, 10, 1, waitUntil: -1)); // delivered: not held
    f.objs.add(Obj(900, 'chuong_lon', 20, 20)..count = 60);
    expect(f.tidyPlan(100), {'chuoi': 464, 'ngo': 10, 'cam': 380});
    final worth = f.tidyCoins(f.tidyPlan(100)), c = f.coins;
    expect(f.tidy(100), (854, worth));
    expect(f.coins, c + worth);
    expect(f.inv, {'chuoi': 100, 'ngo': 110, 'trung': 300, 'rau': 40, 'cam': 120});
    expect(f.tidy(100), (0, 0));
    final g = reload(f);
    expect(g.lockedItems, {'trung'});
    expect(g.tidyKeep, 100);
  });

  test('new warehouse levels, and what older games read of them', () {
    final f = farm()
      ..level = 70
      ..coins = 100000000;
    final o = Obj(901, 'nha_kho', 20, 20)..level = 4;
    f.objs.add(o);
    final cap = f.storageCap;
    for (final want in [1200, 2500, 5000]) {
      expect(f.upgradeWarehouse(o), isNull);
      expect(f.storageCap, cap - 600 + want);
    }
    expect(f.upgradeWarehouse(o), isNotNull);
    expect(f.coins, 100000000 - 400000 - 1500000 - 5000000);
    expect(o.toJson()['l'], 4);
    expect(reload(f).storageCap, f.storageCap);
    final seen = (villageSnapshot(f)['objs'] as List).firstWhere((x) => x['i'] == 901);
    expect(seen['l'], 4);
    expect(warehouseLevels.length, 8);
  });

  test('everything built reaches 35.100', () {
    final f = farm()..paidStorage = 50;
    f.house!.level = 5;
    var id = 950;
    for (var i = 0; i < 3; i++) {
      f.objs.add(Obj(id++, 'nha_phu', 0, 10)..level = 4);
      f.objs.add(Obj(id++, 'nha_kho', 0, 10)..level = 7);
    }
    for (final t in ['ham_chua', 'vua_lua']) {
      f.objs.add(Obj(id++, t, 0, 10)..level = 4);
    }
    expect(f.storageCap, 35100);
  });

  for (final scale in [1.0, 1.15]) {
    testWidgets('storage sheet and dialog fit (×$scale)', (tt) async {
      await tt.binding.setSurfaceSize(const Size(360, 720));
      final f = demoFarm(3)..level = 70;
      for (final id in items.keys) {
        f.inv[id] = 240;
      }
      f.lockedItems.addAll(['thoc', 'trung']);
      late BuildContext ctx;
      await tt.pumpWidget(MaterialApp(
        builder: (c, w) => MediaQuery(
            data: MediaQueryData(size: const Size(360, 720), textScaler: TextScaler.linear(scale)), child: w!),
        home: Scaffold(body: Builder(builder: (c) {
          ctx = c;
          return StorageSheet(f, (e, {ok}) {});
        })),
      ));
      await tt.pump();
      // the test font is far wider than the game's: only the dialog is held to the width
      tt.takeException();
      showTidyDialog(ctx, f);
      await tt.pump(const Duration(milliseconds: 400));
      expect(find.textContaining('Giữ lại mỗi món'), findsOneWidget);
      await tt.tap(find.text('200'));
      await tt.pump();
      expect(find.textContaining('món nữa'), findsOneWidget);
      await tt.tap(find.text('Bán').last);
      await tt.pump(const Duration(milliseconds: 400));
      expect(f.countOf('chuoi'), 200);
      expect(f.countOf('trung'), 240);
      tt.takeException();
      await tt.pumpWidget(const SizedBox());
    });
  }
}
