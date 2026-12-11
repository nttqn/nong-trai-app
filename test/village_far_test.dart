// Cù lao bản C: neighbours see the cù lao and can help harvest there.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/defs.dart';
import 'package:nong_trai/core/farm.dart';
import 'package:nong_trai/core/village.dart';

void main() {
  late int t;
  late Farm owner;
  late Obj tree;

  setUp(() {
    t = DateTime(2026, 12, 11, 10).millisecondsSinceEpoch;
    owner = Farm.fresh(now: () => t, seed: 5)
      ..level = 40
      ..coins = 50000000;
    owner.inv.addAll(farOpenGoods);
    expect(owner.openFar(), isNull);
    owner.paidStorage = 100000;
    owner.land = 1;
    // the ferry gives two chôm chôm trees: let them ripen
    tree = owner.objs.firstWhere((o) => o.y >= farY && o.def.kind == BKind.tree);
    t = tree.end + 1000;
    owner.land = 0;
  });

  Map<String, dynamic> snap(Farm f) => jsonDecode(jsonEncode(villageSnapshot(f))) as Map<String, dynamic>;

  test('the snapshot carries the cù lao in its own field', () {
    final s = snap(owner);
    expect((s['objs'] as List).every((o) => (o['y'] as num) < farY), isTrue, reason: 'home list unchanged');
    final far = s['far'] as Map;
    expect(far['l'], owner.farLots.toList());
    expect((far['o'] as List).length, owner.objs.where((o) => o.y >= farY).length);
    // at most a full cù lao of tiles
    expect(farSize * farSize, lessThanOrEqualTo(600));

    final nb = farmFromVillage(s, now: () => t);
    expect(nb.farOpen, isTrue);
    final copy = nb.byId(tree.id)!;
    expect(copy.y, greaterThanOrEqualTo(farY));
    expect(nb.readyProduct(copy), isNotNull);

    // a farm without the ferry has no far field, and the copy no cù lao
    final plain = Farm.fresh(now: () => t);
    expect(snap(plain).containsKey('far'), isFalse);
    expect(farmFromVillage(snap(plain), now: () => t).farOpen, isFalse);
    // an older snapshot (no far) still reads
    final old = snap(owner)..remove('far');
    expect(farmFromVillage(old, now: () => t).objs.any((o) => o.y >= farY), isFalse);
  });

  test('a help on the cù lao is applied by the owner like one at home', () {
    final nb = farmFromVillage(snap(owner), now: () => t);
    final copy = nb.byId(tree.id)!;
    final product = nb.readyProduct(copy)!;
    final had = owner.countOf(product);
    expect(owner.applyVisit('help', copy.id, copy.start), isTrue);
    expect(owner.countOf(product), greaterThan(had));
    expect(owner.readyProduct(tree), isNull, reason: 'harvested');
    expect(owner.applyVisit('help', copy.id, copy.start), isFalse, reason: 'once');
  });
}
