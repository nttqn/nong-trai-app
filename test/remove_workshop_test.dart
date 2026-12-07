// Workshops can be removed like pens and ponds (Play review by DinhPhong
// Nguyen, 2026-12-05: "không bán nhà máy được"); no refund, queue goes too.

import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/defs.dart';
import 'package:nong_trai/core/demo.dart';
import 'package:nong_trai/core/farm.dart';

void main() {
  test('a workshop can be removed, with its queue, for no coins', () {
    final f = demoFarm(3);
    final mill = Obj(9600, 'may_xay', 0, 0)..jobs = [Job('gao', f.now() + 1000)];
    f.objs.add(mill);
    expect(f.canRemove(mill), isTrue);
    final coins = f.coins;
    f.remove(mill);
    expect(f.objs.contains(mill), isFalse);
    expect(f.coins, coins);
    // the house still cannot go
    expect(f.canRemove(f.objs.firstWhere((o) => o.def.kind == BKind.house)), isFalse);
  });
}
