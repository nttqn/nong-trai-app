// Việc nhà (from the Play review by Đăng Bảo, 2026-12-07): what wants doing,
// what comes next, and building counts against their limits.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/defs.dart';
import 'package:nong_trai/core/demo.dart';
import 'package:nong_trai/core/farm.dart';
import 'package:nong_trai/ui/todo_sheet.dart';

void main() {
  Farm farm() {
    final f = demoFarm(3);
    f.level = 30;
    return f;
  }

  test('hungry dog and idle workshop show; the dog counts on the badge', () {
    final f = farm();
    f.objs.removeWhere((o) => o.type == 'cho' || o.def.kind == BKind.factory);
    final dog = Obj(9001, 'cho', 0, 0); // end 0 = hungry
    final mill = Obj(9002, 'may_xay', 2, 0);
    f.objs.addAll([dog, mill]);
    final now = f.todoNow;
    final dogLine = now.firstWhere((l) => l.obj == dog);
    expect(dogLine.urgent, isTrue);
    expect(now.any((l) => l.obj == mill && l.text.contains('đang nghỉ')), isTrue);
    expect(f.todoBadge, greaterThanOrEqualTo(1));

    // fed: off the list, and "Chó đói" waits in Sắp xong
    dog.end = f.now() + 3600 * 1000;
    expect(f.todoNow.any((l) => l.obj == dog), isFalse);
    expect(f.todoNext.any((l) => l.obj == dog && l.at == dog.end), isTrue);
  });

  test('ripe fields of one type make one line with a count', () {
    final f = farm();
    f.objs.removeWhere((o) => o.type == 'ruong');
    for (var i = 0; i < 3; i++) {
      f.objs.add(Obj(9100 + i, 'ruong', i, 0)
        ..crop = crops.keys.first
        ..start = f.now() - 2000
        ..end = f.now() - 1000);
    }
    final lines = f.todoNow.where((l) => l.obj?.type == 'ruong').toList();
    expect(lines, hasLength(1));
    expect(lines.single.n, 3);
    expect(lines.single.text, contains('chín: 3 ô'));
  });

  test('tally: nhà kho full at the limit', () {
    final f = farm();
    f.objs.removeWhere((o) => o.type == 'nha_kho');
    for (var i = 0; i < warehouseMax; i++) {
      f.objs.add(Obj(9200 + i, 'nha_kho', 0, 0));
    }
    final kho = f.buildTally.firstWhere((t) => t.name == 'Nhà kho');
    expect(kho.have, warehouseMax);
    expect(kho.full, isTrue);
  });

  // the sheet in the real font, large text, narrow phone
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

  for (final stage in [0, 3, 5]) {
    for (final scale in [1.0, 1.15]) {
      testWidgets('sheet fits (demo $stage, text ×$scale)', (tt) async {
        final f = demoFarm(stage);
        f.objs.add(Obj(9300, 'cho', 0, 0));
        await tt.binding.setSurfaceSize(const Size(360, 720));
        await tt.pumpWidget(MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(size: const Size(360, 720), textScaler: TextScaler.linear(scale)),
            child: Scaffold(body: TodoSheet(f)),
          ),
        ));
        await tt.pump();
        expect(find.text('Cần làm'), findsOneWidget);
        expect(tt.takeException(), isNull);
        await tt.drag(find.byType(ListView), const Offset(0, -6000));
        await tt.pump();
        expect(find.text('Công trình'), findsOneWidget);
        expect(tt.takeException(), isNull);
        await tt.pumpWidget(const SizedBox());
      });
    }
  }
}
