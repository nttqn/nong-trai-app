// 1.19.0 sheets on a narrow phone with large text, in the real font:
// nothing overflows (chợ nổi, mùa vụ, kèm cặp).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/defs.dart';
import 'package:nong_trai/core/farm.dart';
import 'package:nong_trai/ui/cho_noi_sheet.dart';
import 'package:nong_trai/ui/friends_sheet.dart';
import 'package:nong_trai/ui/mua_vu_sheet.dart';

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

  /// A level-[lv] farm with the cù lao, a raft and plenty of everything.
  Farm farm(int t, {int lv = 45}) {
    final f = Farm.fresh(now: () => t, seed: 5)
      ..level = lv
      ..coins = 50000000;
    f.inv.addAll(farOpenGoods);
    f.openFar();
    f.buyLot(farLotBase + farFirstLot + 1);
    f.objs.removeWhere((o) => o.y >= farY && o.def.kind == BKind.obstacle && f.owned(o.x, o.y));
    f.land = 1;
    f.build('be_ca', farCanalX, farY + 19);
    f.land = 0;
    f.paidStorage = 1000000;
    for (final id in items.keys) {
      f.inv[id] = 30;
    }
    return f;
  }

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

    testWidgets('chợ nổi fits, open and closed (text ×$scale)', (tt) async {
      for (final h in [7, 12]) {
        final f = farm(DateTime(2026, 12, 5, h).millisecondsSinceEpoch);
        await show(tt, ChoNoiSheet(f, (e, {ok}) {}));
        expect(tt.takeException(), isNull, reason: 'chợ nổi ${h}h');
        if (h == 7) {
          expect(find.text('Đổi'), findsNWidgets(3));
          await tt.tap(find.text('Đổi').first);
          await tt.pump();
          expect(find.text('✅ Đã đổi'), findsOneWidget);
          expect(tt.takeException(), isNull);
        }
      }
      await tt.pumpWidget(const SizedBox());
    });

    testWidgets('mùa vụ fits, locked and open (text ×$scale)', (tt) async {
      final t = DateTime(2026, 12, 11, 10).millisecondsSinceEpoch;
      for (final lv in [30, 188]) {
        final f = Farm.fresh(now: () => t)..level = lv;
        if (lv > 60) {
          f.rollMuaVu();
          f.muaVuPts = f.muaVu.targets[3];
          f.claimMuaVu();
        }
        await show(tt, MuaVuSheet(f, (e, {ok}) {}));
        expect(tt.takeException(), isNull, reason: 'mùa vụ cấp $lv');
        await tt.drag(find.byType(ListView), const Offset(0, -900));
        await tt.pump();
        expect(tt.takeException(), isNull, reason: 'scrolled');
      }
      await tt.pumpWidget(const SizedBox());
    });

    testWidgets('kèm cặp card fits, đệ tử and sư phụ (text ×$scale)', (tt) async {
      final t = DateTime(2026, 12, 11, 10).millisecondsSinceEpoch;
      final kid = Farm.fresh(now: () => t)..level = 8;
      kid.addFriend('m', 'Nông Trại Ông Ba Đồng Tháp', level: 45);
      await show(tt, FriendsSheet(kid, (e, {ok}) {}, online: true));
      expect(tt.takeException(), isNull, reason: 'no mentor yet');
      kid.askMentor(kid.friends['m']!);
      kid.gotMentorAccept('m', 'Nông Trại Ông Ba Đồng Tháp');
      await show(tt, FriendsSheet(kid, (e, {ok}) {}, online: true));
      expect(tt.takeException(), isNull, reason: 'with mentor');
      expect(find.textContaining('Sư phụ:'), findsOneWidget);

      final master = Farm.fresh(now: () => t)..level = 45;
      for (var i = 0; i < 4; i++) {
        master.gotDiscipleAsk('k$i', 'Trại Gà Út Hiền Số $i Miệt Vườn', '', 5 + i);
        if (i > 0) master.acceptDisciple('k$i');
      }
      master.gotDiscipleMilestone('k3', 10);
      await show(tt, FriendsSheet(master, (e, {ok}) {}, online: true));
      expect(tt.takeException(), isNull, reason: 'mentor');
      expect(find.text('Nhận'), findsOneWidget);
      await tt.pumpWidget(const SizedBox());
    });
  }
}
