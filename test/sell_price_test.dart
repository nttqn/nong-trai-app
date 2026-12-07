// Seed, fish and recipe cards show the market price of what they make
// (Play review by văn vũ trương, 2026-12-06), and still fit.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/defs.dart';
import 'package:nong_trai/core/demo.dart';
import 'package:nong_trai/core/farm.dart';
import 'package:nong_trai/ui/panels.dart';
import 'package:nong_trai/ui/widgets.dart';

void main() {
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
    testWidgets('price lines on seed and fish cards fit (text ×$scale)', (tt) async {
      final f = demoFarm(3)..level = 99;
      final a = PanelActions((e, {ok}) {}, (_) {}, (_) {}, () {}, () {});
      for (final type in ['ruong', 'luong', 'ao']) {
        final o = Obj(9500, type, 0, 0);
        // wide enough that the horizontal list builds every card
        await tt.binding.setSurfaceSize(const Size(3000, 720));
        await tt.pumpWidget(MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(size: const Size(3000, 720), textScaler: TextScaler.linear(scale)),
            child: Scaffold(body: SingleChildScrollView(child: ObjPanel(f, o, a))),
          ),
        ));
        await tt.pump();
        expect(tt.takeException(), isNull, reason: type);
        expect(find.text('Bán '), findsWidgets, reason: type);
      }
      final c = crops.values.first;
      expect(find.byWidgetPredicate((w) => w is Coin && w.n == f.sellPrice(fishes.values.first.product)), findsWidgets);
      expect(f.sellPrice(c.product), greaterThan(0));
      await tt.pumpWidget(const SizedBox());
    });
  }
}
