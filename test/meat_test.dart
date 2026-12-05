// Thịt phụ phẩm + Gác bếp (1.19): gà, vịt, trâu, bò pens sometimes give meat
// along with their product; the Gác bếp workshop turns it into dishes.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/defs.dart';
import 'package:nong_trai/core/farm.dart';

/// Every roll comes out as given.
class _Roll implements math.Random {
  _Roll(this.d);
  final double d;
  @override
  double nextDouble() => d;
  @override
  int nextInt(int max) => max - 1;
  @override
  bool nextBool() => false;
}

void main() {
  late int t;
  late Farm f;
  setUp(() {
    t = DateTime(2026, 12, 10, 9).millisecondsSinceEpoch;
    f = Farm.fresh(now: () => t, seed: 5)
      ..level = 30
      ..coins = 1 << 30;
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

  Obj fedPen(String pen) {
    final o = place(pen);
    f.buyAnimal(o);
    f.buyAnimal(o);
    final a = animalForPen(pen)!;
    f.inv[a.feed] = 100;
    expect(f.feed(o), isNull);
    f.inv.remove(a.feed);
    t += a.seconds * 1000;
    return o;
  }

  test('gà, vịt, trâu, bò give meat on a lucky collect, with the product', () {
    f.luck = _Roll(0);
    for (final e in {'chuong_ga': 'thitga', 'chuong_vit': 'thitvit', 'chuong_trau': 'thittrau', 'chuong_bo': 'thitbo'}.entries) {
      final pen = fedPen(e.key);
      final a = animalForPen(e.key)!;
      expect(f.collect(pen), isNull);
      expect(f.countOf(a.product), greaterThan(0), reason: e.key);
      expect(f.countOf(e.value), 2, reason: e.key);
    }
  });

  test('no meat on an unlucky collect; lợn never gives extra meat', () {
    f.luck = _Roll(.99);
    final pen = fedPen('chuong_ga');
    expect(f.collect(pen), isNull);
    expect(f.countOf('thitga'), 0);
    expect(meatOf.containsKey('lon'), isFalse);
  });

  test('chance is 10% and rises 5% a pen level', () {
    expect(meatChance(0), closeTo(.10, 1e-9));
    expect(meatChance(4), closeTo(.30, 1e-9));
    f.luck = _Roll(.12); // misses at level 0, hits at level 1
    final pen = fedPen('chuong_ga');
    pen.level = 1;
    expect(f.collect(pen), isNull);
    expect(f.countOf('thitga'), 2);
  });

  test('meat sits with the animal goods; dishes at most 3 inputs, 1.3–1.65x the inputs', () {
    final keys = items.keys.toList();
    for (final m in meatOf.values) {
      expect(keys.indexOf(m), lessThan(keys.indexOf('caro')), reason: m);
      expect(keys.indexOf(m), greaterThan(keys.indexOf('ken')), reason: m);
    }
    final rs = recipesFor('gac_bep');
    expect(rs.map((r) => r.id), ['lapxuong', 'khoga', 'thittraugacbep', 'khobo', 'vitnauchao']);
    for (final r in rs) {
      expect(r.inputs.length, lessThanOrEqualTo(3), reason: r.id);
      expect(r.level, greaterThanOrEqualTo(bdef('gac_bep').level), reason: r.id);
      final cost = r.inputs.entries.fold(0, (a, e) => a + item(e.key).price * e.value);
      expect(item(r.product).price / cost, inInclusiveRange(1.3, 1.65), reason: r.id);
    }
  });

  test('meat dishes and meat never show up in orders', () {
    f.level = 30;
    place('chuong_ga').count = 2;
    place('chuong_lon').count = 2;
    place('chuong_bo').count = 2;
    place('gac_bep');
    final can = f.producible();
    for (final id in ['khoga', 'khobo', 'thittraugacbep', 'vitnauchao', ...meatOf.values]) {
      expect(can, isNot(contains(id)), reason: id);
    }
  });

  test('a full barn keeps the product and skips the meat', () {
    f.luck = _Roll(0);
    final pen = fedPen('chuong_ga');
    final n = f.readyYield(pen);
    final room = f.storageCap - f.stored;
    f.inv['rom'] = (f.inv['rom'] ?? 0) + room - n;
    expect(f.collect(pen), isNull);
    expect(f.countOf('thitga'), 0);
  });
}
