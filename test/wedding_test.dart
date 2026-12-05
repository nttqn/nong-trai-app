// Đám cưới làng (1.19): three lễ mừng a weekend, fixed for the week, from
// what the farm makes; the feast's bonus, the title and frames.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/achievements.dart';
import 'package:nong_trai/core/farm.dart';

Farm reload(Farm f) => Farm.fromJson(jsonDecode(jsonEncode(f.toJson())) as Map<String, dynamic>, now: f.now);

void main() {
  late int t;
  late Farm f;
  setUp(() {
    t = DateTime(2026, 12, 12, 9).millisecondsSinceEpoch; // Saturday
    f = Farm.fresh(now: () => t, seed: 5)
      ..level = 30
      ..coins = 1 << 20;
    f.tut = tutDone;
  });

  Obj place(String type) {
    for (var y = 0; y < 40; y++) {
      for (var x = 0; x < 40; x++) {
        if (f.build(type, x, y) == null) return f.objs.last;
      }
    }
    fail('no room for $type');
  }

  test('three gifts from what the farm can make, fixed for the week', () {
    place('chuong_ga').count = 2;
    place('chuong_vit').count = 2;
    place('luong');
    final g = Map.of(f.weddingGifts);
    expect(g, hasLength(FarmWedding.gifts));
    for (final e in g.entries) {
      expect(weddingGoods.contains(e.key) || ['trung', 'gao', 'thoc'].contains(e.key), isTrue, reason: e.key);
      expect(e.value, inInclusiveRange(1, 20));
    }
    expect(g.keys, isNot(contains('trap_cuoi')), reason: 'nothing this farm cannot make');
    f.level = 60;
    place('khung_cui');
    expect(f.weddingGifts, g, reason: 'the week keeps its gifts');
    final host = f.wedding.host;
    t += 7 * 86400000;
    expect(f.wedding.host, isNot(host), reason: 'a new host each week');
    expect(f.weddingGifts, isNot(same(g)));
  });

  test('bringing the gifts pays, the last one is the feast; weekdays only prepare', () {
    final g = Map.of(f.weddingGifts);
    for (final e in g.entries) {
      f.inv[e.key] = e.value;
    }
    t = DateTime(2026, 12, 10, 9).millisecondsSinceEpoch; // Thursday, same week
    expect(f.bringGift(g.keys.first), contains('thứ Bảy'));
    t = DateTime(2026, 12, 13, 9).millisecondsSinceEpoch; // Sunday
    final c0 = f.coins;
    final first = g.keys.first;
    expect(f.bringGift(first), isNull);
    expect(f.coins - c0, f.weddingPay(first).$1);
    expect(f.bringGift(first), contains('Đã mừng'));
    final r = reload(f);
    expect(r.wedDone, {first});
    expect(r.weddingGifts, g);
    for (final id in g.keys.skip(1)) {
      expect(f.bringGift(id), isNull);
    }
    expect(f.weddingDone, isTrue);
    expect(f.stats['wedding_done'], 1);
    expect(f.claimAch(achById('damcuoi')!), isNull);
    expect(f.framesOwned, contains('dc1'));
    expect(f.setFrame('dc1'), isNull);
    expect(f.avatarTag.length, lessThanOrEqualTo(20));
  });

  test('a short barn is told what is missing', () {
    final id = f.weddingGifts.keys.first;
    f.inv.remove(id);
    expect(f.bringGift(id), contains('Thiếu'));
  });
}
