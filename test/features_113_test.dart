// 1.13.0: Chuyến hàng lên phố, Hội thi nông sản, giờ hoàng đạo, thả diều
// and the high achievements.

import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/achievements.dart';
import 'package:nong_trai/core/defs.dart';
import 'package:nong_trai/core/farm.dart';
import 'package:nong_trai/core/reminders.dart';
import 'package:nong_trai/core/weather.dart';
import 'package:nong_trai/core/weekly.dart';

void main() {
  late int t;
  Farm farm({int level = 30}) {
    final f = Farm.fresh(now: () => t)..level = level;
    f.tut = tutDone;
    return f;
  }

  Obj first(Farm f, String type) => f.objs.firstWhere((o) => o.type == type);

  /// Noon of the first Wednesday whose week judges rice.
  int riceWeek() {
    var d = DateTime(2026, 12, 2, 12);
    while (contestOf(weekKeyOf(d.millisecondsSinceEpoch)).id != 'lua') {
      d = DateTime(d.year, d.month, d.day + 7, 12);
    }
    return d.millisecondsSinceEpoch;
  }

  tearDown(() => weatherOverride = null);

  group('Chuyến hàng lên phố', () {
    test('a truck a day, crates paid one by one, full truck pays a bonus and a ticket', () {
      t = DateTime(2026, 12, 1, 9).millisecondsSinceEpoch;
      final f = farm();
      f.tickOrders();
      expect(f.truck.length, f.truckCrates);
      expect(f.truckCrates, 7); // level 30
      final ids = f.truck.map((o) => o.need.keys.single).toSet();
      expect(ids.length, f.truck.length); // all different while the farm makes enough kinds
      final o = f.truck.first;
      expect(f.loadTruck(o), 'Chưa đủ hàng');
      final c0 = f.coins, tk0 = f.tickets;
      var paid = 0;
      for (final x in f.truck) {
        final e = x.need.entries.single;
        f.inv[e.key] = f.countOf(e.key) + e.value;
        paid += x.coins;
      }
      final bonus = f.truckBonus;
      expect(bonus, (paid * .5).round());
      for (final x in f.truck) {
        expect(f.loadTruck(x), isNull);
      }
      expect(f.truckFull, isTrue);
      expect(f.coins, c0 + paid + bonus);
      expect(f.tickets, tk0 + FarmTruck.truckTickets);
      expect(f.stats['truck'], 1);
      expect(f.loadTruck(o), isNotNull);
      // same day: same truck; next day: a new one
      final ids0 = f.truck.map((x) => x.id).toList();
      t += 3600 * 1000;
      f.tickOrders();
      expect(f.truck.map((x) => x.id).toList(), ids0);
      t = DateTime(2026, 12, 2, 6).millisecondsSinceEpoch;
      f.tickOrders();
      expect(f.truck.any((x) => ids0.contains(x.id)), isFalse);
      expect(f.truckFull, isFalse);
    });

    test('locked below its level; survives a save', () {
      t = DateTime(2026, 12, 1, 9).millisecondsSinceEpoch;
      final low = farm(level: FarmTruck.truckLevel - 1)..tickOrders();
      expect(low.truck, isEmpty);
      final f = farm()..tickOrders();
      final e = f.truck.first.need.entries.single;
      f.inv[e.key] = e.value;
      f.loadTruck(f.truck.first);
      final g = Farm.fromJson(f.toJson(), now: () => t);
      expect(g.truckDay, f.truckDay);
      expect(g.truck.length, f.truck.length);
      expect(g.truckLoaded, 1);
    });
  });

  group('Hội thi nông sản', () {
    test('the week rotates for everyone; rice harvests bring specimens, best kept', () {
      t = riceWeek();
      weatherOverride = Weather.sunny;
      final f = farm();
      expect(f.contest.id, 'lua');
      final p = first(f, 'ruong');
      var entries = 0;
      for (var i = 0; i < 80 && entries < 3; i++) {
        f.plant(p, 'lua');
        t += 3600 * 1000 ~/ 12; // five minutes
        expect(f.harvest(p), isNull);
        entries = f.stats['contest_entry'] ?? 0;
      }
      expect(entries, greaterThan(0));
      expect(f.contestBest, greaterThanOrEqualTo(12000)); // 120 hạt
      expect(f.contestBest, lessThanOrEqualTo(32000));
      expect(f.contest.fmt(f.contestBest), endsWith(' hạt'));
    });

    test('only so many a day; the week end queues the place lookup', () {
      t = riceWeek();
      weatherOverride = Weather.sunny;
      final f = farm();
      final p = first(f, 'ruong');
      for (var i = 0; i < 200; i++) {
        f.plant(p, 'lua');
        t += 2 * 60 * 1000 + 1;
        f.harvest(p);
        f.inv.clear(); // never a full barn
      }
      expect(f.contestToday, FarmContest.contestPerDay);
      expect(f.contestLeftToday, FarmContest.contestPerDay - f.contestToday);
      final week = f.contestWeek, best = f.contestBest;
      expect(best, greaterThan(0));
      t += 8 * 24 * 3600 * 1000;
      f.tickOrders();
      expect(f.rankDue.any((d) => d[0] == 2 && d[1] == week && d[2] == best), isTrue);
      expect(f.contestBest, 0);
      expect(f.grantRank(2, week, 1), contains('hội thi nông sản'));
      expect(f.rankDone[2], week);
      final g = Farm.fromJson(f.toJson(), now: () => t);
      expect(g.rankDone, f.rankDone);
    });

    test('other crops bring nothing; a pre-1.13 rank list still loads', () {
      t = riceWeek();
      final f = farm();
      final bed = first(f, 'luong');
      for (var i = 0; i < 30; i++) {
        f.plant(bed, 'rau');
        t += 300 * 1000;
        f.harvest(bed);
      }
      expect(f.stats['contest_entry'], isNull);
      final j = f.toJson()..['rank'] = {'due': [], 'done': [20261123, 20261116]};
      final g = Farm.fromJson(j, now: () => t);
      expect(g.rankDone, [20261123, 20261116, 0]);
    });
  });

  group('Giờ hoàng đạo', () {
    test('one watch a day, the same for everyone, speeds crops sown in it', () {
      final day = DateTime(2026, 12, 3);
      final f = farm();
      t = day.millisecondsSinceEpoch;
      final s = f.luckyStartOn(day);
      final h = DateTime.fromMillisecondsSinceEpoch(s).hour;
      expect(h, inInclusiveRange(5, 19));
      expect(h.isOdd, isTrue);
      expect(f.luckyToday, contains('${h}h–${h + 2}h'));
      weatherOverride = Weather.sunny;
      final rice = crops['lua']!;
      t = s - 1000;
      expect(f.luckyNow, isFalse);
      expect(f.luckyMs, 1000);
      final slow = f.cropMs(rice);
      t = s + 1000;
      expect(f.luckyNow, isTrue);
      expect(f.cropMs(rice), (slow * (1 - FarmLuck.luckySpeed)).round());
      t = s + 2 * 3600 * 1000;
      expect(f.luckyNow, isFalse);
      expect(f.luckyNextAt, greaterThan(t));
      // a reminder for the next one
      expect(planReminders(f).any((r) => r.id == 8 && r.at == f.luckyNextAt), isTrue);
    });
  });

  group('Thả diều', () {
    test('daytime, no rain, a few a day, each with a wait', () {
      weatherOverride = Weather.sunny;
      t = DateTime(2026, 12, 1, 6).millisecondsSinceEpoch;
      final f = farm();
      expect(f.kiteUp, isFalse); // too early
      t = DateTime(2026, 12, 1, 8).millisecondsSinceEpoch;
      expect(f.kiteUp, isTrue);
      weatherOverride = Weather.rain;
      expect(f.kiteUp, isFalse);
      weatherOverride = Weather.sunny;
      final c0 = f.coins;
      expect(f.catchKite(), startsWith('🪁'));
      expect(f.coins, c0 + f.kiteCoins);
      expect(f.kiteUp, isFalse); // the wait
      expect(f.catchKite(), isNull);
      var n = 1;
      for (var i = 0; i < 20; i++) {
        t += 91 * 60 * 1000;
        if (DateTime.fromMillisecondsSinceEpoch(t).hour >= 18) break;
        if (f.catchKite() != null) n++;
      }
      expect(n, FarmLuck.kitesPerDay);
      expect(f.stats['kite'], n);
      final g = Farm.fromJson(f.toJson(), now: () => t);
      expect(g.kiteN, f.kiteN);
      expect(g.kiteNext, f.kiteNext);
    });
  });

  test('high achievements pay their own rewards', () {
    final f = farm(level: 100);
    f.stats['order'] = 7639;
    final a = achById('order_hi')!;
    expect(f.achReady(a), isTrue);
    final c0 = f.coins;
    expect(f.claimAch(a), isNull);
    expect(f.coins, c0 + 20000);
    expect(f.claimAch(a), isNull);
    expect(f.claimAch(a), 'Chưa đạt'); // 10000 not yet
    expect(f.achReady(achById('level_hi')!), isTrue);
    expect(achById('order')!.coinsAt(0), achCoins[0]);
  });
}
