// Đổi đơn đặc biệt bằng quảng cáo (Play review by Hoàng Trần, 2026-12-07):
// three a day, same tier, not once delivered, kept in the save.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/demo.dart';
import 'package:nong_trai/core/farm.dart';
import 'package:nong_trai/services/ads.dart';
import 'package:nong_trai/ui/sheets.dart';

void main() {
  Farm farm() {
    final f = demoFarm(3);
    f.level = 20;
    f.dailyDay = 0;
    f.rollDaily();
    return f;
  }

  test('reroll swaps an order for another of its tier, three a day', () {
    final f = farm();
    expect(f.daily, hasLength(3));
    for (var i = 0; i < Farm.dailyRerollMax; i++) {
      final tier = i % 3;
      final o = f.daily[tier];
      final before = f.daily.map((d) => d.id).toList();
      expect(f.rerollDaily(o), isNull);
      expect(f.daily, hasLength(3));
      expect(f.daily[tier].id, isNot(o.id));
      expect([for (var k = 0; k < 3; k++) if (k != tier) f.daily[k].id], [for (var k = 0; k < 3; k++) if (k != tier) before[k]]);
    }
    expect(f.dailyRerollsLeft, 0);
    expect(f.rerollDaily(f.daily.first), isNotNull);

    // kept in the save, and a new day gives three more
    final back = Farm.fromJson(jsonDecode(jsonEncode(f.toJson())));
    expect(back.dailyRerolls, Farm.dailyRerollMax);
    back.dailyDay = 0;
    back.rollDaily();
    expect(back.dailyRerollsLeft, Farm.dailyRerollMax);
  });

  test('a delivered order cannot be swapped', () {
    final f = farm();
    final o = f.daily.first..waitUntil = -1;
    expect(f.rerollDaily(o), 'Đơn này đã giao');
    expect(f.dailyRerolls, 0);
  });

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
    testWidgets('Đổi đơn button fits beside Giao hàng (text ×$scale)', (tt) async {
      final f = farm();
      AdsService.instance.rewardedReady.value = true;
      await tt.binding.setSurfaceSize(const Size(360, 720));
      await tt.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: const Size(360, 720), textScaler: TextScaler.linear(scale)),
          child: Scaffold(body: SizedBox(height: 720, child: OrdersSheet(f, (e, {ok}) {}))),
        ),
      ));
      await tt.pump();
      expect(find.text('📺 Đổi đơn (${Farm.dailyRerollMax})'), findsWidgets);
      expect(tt.takeException(), isNull);
      AdsService.instance.rewardedReady.value = false;
      await tt.pumpWidget(const SizedBox());
    });
  }
}
