// A building the farm already has as many of as allowed (3 nhà kho, the one
// sân phơi) says so in the shop instead of showing a price that does nothing
// (Play review by Đăng Bảo, 2026-12-07).

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/defs.dart';
import 'package:nong_trai/core/demo.dart';
import 'package:nong_trai/core/farm.dart';
import 'package:nong_trai/ui/sheets.dart';

void main() {
  // real font: the test font fakes overflows (and hides real ones)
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
    testWidgets('full buildings say why they cannot be built (text ×$scale)', (tt) async {
      final f = demoFarm(3);
      f.level = 40;
      f.coins = 10000000;
      f.objs.removeWhere((o) => o.type == 'nha_kho' || o.type == 'san_phoi');
      for (var i = 0; i < warehouseMax; i++) {
        f.objs.add(Obj(9000 + i, 'nha_kho', 0, 0));
      }
      f.objs.add(Obj(9100, 'san_phoi', 0, 0));
      expect(f.canBuy('nha_kho'), 'Tối đa $warehouseMax nhà kho');
      expect(f.canBuy('san_phoi'), 'Đã xây rồi');

      await tt.binding.setSurfaceSize(const Size(360, 720));
      await tt.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: const Size(360, 720), textScaler: TextScaler.linear(scale)),
          child: Scaffold(body: ShopSheet(f)),
        ),
      ));
      await tt.pump();
      expect(find.text('✓ Đã xây (chỉ 1)'), findsOneWidget); // Trồng trọt
      DefaultTabController.of(tt.element(find.byType(TabBar))).index = 2; // Nhà cửa
      await tt.pumpAndSettle();
      expect(find.text('✓ Đủ tối đa $warehouseMax nhà kho'), findsOneWidget);
      expect(tt.takeException(), isNull);
      await tt.pumpWidget(const SizedBox());
    });
  }
}
