// Chợ nổi (cù lao bản C, 1.19.0): goods for goods, two sessions a day,
// one ticket a day, ten sessions a month win a river decoration.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/defs.dart';
import 'package:nong_trai/core/farm.dart';
import 'package:nong_trai/core/weekly.dart';

Farm reload(Farm f) => Farm.fromJson(jsonDecode(jsonEncode(f.toJson())) as Map<String, dynamic>, now: f.now);

void main() {
  late int t;
  late Farm f;

  setUp(() {
    t = DateTime(2026, 12, 5, 7).millisecondsSinceEpoch;
    f = Farm.fresh(now: () => t, seed: 5)
      ..level = 45
      ..coins = 50000000;
    f.inv.addAll(farOpenGoods);
    expect(f.openFar(), isNull);
    expect(f.buyLot(farLotBase + farFirstLot + 1), isNull);
    f.objs.removeWhere((o) => o.y >= farY && o.def.kind == BKind.obstacle && f.owned(o.x, o.y));
    f.land = 1;
    expect(f.build('be_ca', farCanalX, farY + 19), isNull);
    // a stock of everything, and room for it
    f.paidStorage = 1000000;
    for (final id in items.keys) {
      f.inv[id] = 200;
    }
  });

  test('open 6–9 and 17–20 only, and only with the cù lao', () {
    expect(f.choNoiOpen, isTrue);
    t = DateTime(2026, 12, 5, 12).millisecondsSinceEpoch;
    expect(f.choNoiOpen, isFalse);
    expect(f.choNoiMs, Duration(hours: 5).inMilliseconds);
    t = DateTime(2026, 12, 5, 19, 59).millisecondsSinceEpoch;
    expect(f.choNoiOpen, isTrue);
    t = DateTime(2026, 12, 5, 21).millisecondsSinceEpoch;
    expect(f.choNoiOpen, isFalse);
    expect(f.choNoiMs, Duration(hours: 9).inMilliseconds, reason: 'next morning at 6');
    final home = Farm.fresh(now: () => DateTime(2026, 12, 5, 7).millisecondsSinceEpoch)..level = 45;
    expect(home.choNoiOpen, isFalse, reason: 'no ferry yet');
  });

  test('three boats; each gives back about a third more; a ticket boat for raft fish', () {
    f.rollChoNoi();
    expect(f.choNoi.length, FarmChoNoi.boatsPerSession);
    expect(f.choNoi.where((b) => b.ticket).length, 1);
    for (final b in f.choNoi.where((b) => !b.ticket)) {
      final give = b.give.entries.fold(0, (a, e) => a + item(e.key).price * e.value);
      final get = item(b.get).price * b.getQty;
      expect(get / give, inInclusiveRange(1.2, 1.6), reason: '${b.give} -> ${b.getQty} ${b.get}');
      expect(b.give.containsKey(b.get), isFalse);
    }
    final ticket = f.choNoi.firstWhere((b) => b.ticket);
    expect(raftFish.map((id) => fishes[id]!.product), contains(ticket.give.keys.first));
    // the same session rolls the same boats
    final before = [for (final b in f.choNoi) b.toJson()];
    f.rollChoNoi();
    expect([for (final b in f.choNoi) b.toJson()], before);
  });

  test('a trade spends and gives once; a ticket once a day', () {
    f.rollChoNoi();
    final b = f.choNoi.firstWhere((b) => !b.ticket);
    final give = b.give.entries.first;
    final had = f.countOf(give.key), got = f.countOf(b.get);
    expect(f.barter(b).$1, isNull);
    expect(f.countOf(give.key), had - give.value);
    expect(f.countOf(b.get), got + b.getQty);
    expect(f.barter(b).$1, 'Đã đổi rồi');

    final tk = f.choNoi.firstWhere((b) => b.ticket);
    final tickets = f.tickets;
    expect(f.barter(tk).$1, isNull);
    expect(f.tickets, tickets + 1);
    // the evening session of the same day has no ticket boat
    t = DateTime(2026, 12, 5, 18).millisecondsSinceEpoch;
    f.rollChoNoi();
    expect(f.choNoi.where((b) => b.ticket), isEmpty);
    // and a trade after the market closes is refused
    final late = f.choNoi.first;
    t = DateTime(2026, 12, 5, 21).millisecondsSinceEpoch;
    expect(f.barter(late).$1, contains('tan'));
  });

  test('ten sessions with a trade in a month give the month\'s decoration once', () {
    final deco = f.choNoiMonthDeco;
    expect(otherGiftDecos.containsKey(deco), isTrue);
    expect(f.canBuy(deco), isNotNull);
    String? note;
    for (var i = 0; i < 12; i++) {
      t = DateTime(2026, 12, 5 + i ~/ 2, i.isEven ? 7 : 18).millisecondsSinceEpoch;
      f.rollChoNoi();
      // two trades in one session count once
      for (final b in f.choNoi.where((b) => !b.ticket).take(2)) {
        final (err, n) = f.barter(b);
        expect(err, isNull);
        note ??= n;
      }
      expect(f.choNoiMonthCount, i + 1);
    }
    expect(note, contains(bdef(deco).name));
    expect(f.giftCount(deco), 1, reason: 'once a month');
    expect(f.canBuy(deco), isNull);
    // a new month starts from zero
    t = DateTime(2027, 1, 2, 7).millisecondsSinceEpoch;
    expect(f.choNoiMonthCount, 0);
  });

  test('the market survives a save and reload', () {
    f.rollChoNoi();
    expect(f.barter(f.choNoi.first).$1, isNull);
    final g = reload(f);
    expect(g.choNoiKey, f.choNoiKey);
    expect([for (final b in g.choNoi) b.toJson()], [for (final b in f.choNoi) b.toJson()]);
    expect(g.choNoiMonthCount, 1);
    expect(g.choNoiTicketDay, f.choNoiTicketDay);
  });
}
