// Mùa vụ (1.19.0): four-week seasons from cấp 60, points from the same
// harvests as the weekly event, six milestones, unclaimed ones given at the
// roll-over, the top one a decoration.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/defs.dart';
import 'package:nong_trai/core/farm.dart';
import 'package:nong_trai/core/weekly.dart';

Farm reload(Farm f) => Farm.fromJson(jsonDecode(jsonEncode(f.toJson())) as Map<String, dynamic>, now: f.now);

void main() {
  test('a season is four weeks, the same theme for everyone, in turn', () {
    final a = DateTime(2026, 12, 7, 10).millisecondsSinceEpoch;
    final i = muaVuIndex(weekKeyOf(a));
    // every day of its four weeks is the same season
    final start = DateTime.utc(1970, 1, 5).add(Duration(days: i * 28));
    for (var d = 0; d < 28; d++) {
      final ms = DateTime(start.year, start.month, start.day + d, 12).millisecondsSinceEpoch;
      expect(muaVuIndex(weekKeyOf(ms)), i, reason: 'day $d');
    }
    final after = DateTime(start.year, start.month, start.day + 28, 0, 1).millisecondsSinceEpoch;
    expect(muaVuIndex(weekKeyOf(after)), i + 1);
    expect(muaVuEndMs(i), DateTime(start.year, start.month, start.day + 28).millisecondsSinceEpoch);
    expect({for (var k = 0; k < 4; k++) muaVuOf(i + k).id}.length, 4);
    // never rice: a rice-only farm would win it by itself
    expect(muaVus.map((m) => m.kind), isNot(contains(WeekKind.field)));
    for (final m in muaVus) {
      expect(otherGiftDecos[m.deco], 'Quà mùa vụ');
      expect(m.targets.length, muaVuTickets.length);
    }
  });

  group('points and milestones', () {
    late int t;
    late Farm f;
    late Obj pond;

    setUp(() {
      // a fish season
      t = DateTime(2026, 12, 7, 10).millisecondsSinceEpoch;
      while (muaVuOf(muaVuIndex(weekKeyOf(t))).kind != WeekKind.fish) {
        t += const Duration(days: 7).inMilliseconds;
      }
      f = Farm.fresh(now: () => t)
        ..level = 60
        ..coins = 10000000;
      f.paidStorage = 100000;
      String? err = 'none';
      for (var y = 6; y < 12 && err != null; y++) {
        for (var x = 8; x < 17 && err != null; x++) {
          err = f.build('ao', x, y);
        }
      }
      expect(err, isNull);
      pond = f.objs.lastWhere((o) => o.type == 'ao');
    });

    int fishOnce() {
      expect(f.stock(pond, 'caro'), isNull);
      t += fishes['caro']!.seconds * 1000 + 1000;
      final before = f.countOf('caro');
      expect(f.catchFish(pond), isNull);
      return f.countOf('caro') - before;
    }

    test('fish caught count; below cấp 60 nothing', () {
      f.level = 59;
      fishOnce();
      expect(f.muaVuPts, 0);
      f.level = 60;
      final n = fishOnce();
      expect(f.muaVuPts, n);
      expect(reload(f).muaVuPts, n);
    });

    test('claim in order; the last gives the decoration; leftovers given at roll-over', () {
      final m = f.muaVu;
      f.rollMuaVu();
      expect(f.claimMuaVu(), 'Chưa đủ điểm');
      f.muaVuPts = m.targets[2];
      expect(f.muaVuReady, 3);
      final c = f.coins, tk = f.tickets;
      expect(f.claimMuaVu(), isNull);
      expect(f.coins, c + muaVuCoins(0, 60));
      expect(f.tickets, tk + muaVuTickets[0]);
      expect(f.muaVuReady, 2);

      // the season ends with milestones 2-3 unclaimed: given then
      f.muaVuPts = m.targets.last;
      final c2 = f.coins;
      t = muaVuEndMs(f.muaVuNow) + 3600000;
      f.rollMuaVu();
      var owed = 0;
      for (var i = 1; i < m.targets.length; i++) {
        owed += muaVuCoins(i, 60);
      }
      expect(f.coins, c2 + owed);
      expect(f.giftCount(m.deco), 1);
      expect(f.stats['season_top'], 1);
      expect(f.muaVuPts, 0);
      expect(f.muaVu.id, isNot(m.id));
      expect(f.canBuy(m.deco), isNull);
    });
  });
}
