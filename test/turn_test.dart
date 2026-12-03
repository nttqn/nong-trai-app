import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/defs.dart';
import 'package:nong_trai/core/farm.dart';

void main() {
  late int t;
  late Farm f;
  setUp(() {
    t = 1000000;
    f = Farm.fresh(now: () => t, seed: 3);
  });

  (int, int) spot(String type, {bool flip = false}) {
    for (var y = 0; y < mapSize; y++) {
      for (var x = 0; x < mapSize; x++) {
        if (f.canPlace(type, x, y, flip: flip)) return (x, y);
      }
    }
    throw StateError('no spot for $type');
  }

  test('what can be turned', () {
    expect(Farm.canFlip('may_xay'), isTrue);
    expect(Farm.canFlip('nha'), isTrue);
    expect(Farm.canFlip('truong'), isTrue);
    expect(Farm.canFlip('chuong_ga'), isTrue);
    expect(Farm.canFlip('ruong'), isFalse);
    expect(Farm.canFlip('luong'), isFalse);
    expect(Farm.canFlip('duong_gach'), isFalse);
    expect(Farm.canFlip('cong_lang'), isFalse);
  });

  test('a turned non-square footprint lies the other way round', () {
    final o = Obj(1, 'truong', 0, 0);
    expect((o.w, o.h), (3, 2));
    o.flip = true;
    expect((o.w, o.h), (2, 3));
    expect(o.contains(1, 2), isTrue);
    expect(o.contains(2, 0), isFalse);
  });

  test('build turned, turn back in place, saved and loaded', () {
    f.coins = 50000;
    f.level = 10;
    final (x, y) = spot('may_xay');
    expect(f.build('may_xay', x, y, flip: true), isNull);
    final m = f.objs.last;
    expect(m.flip, isTrue);
    final g = Farm.fromJson(jsonDecode(jsonEncode(f.toJson())), now: () => t);
    expect(g.objs.firstWhere((o) => o.id == m.id).flip, isTrue);
    expect(f.turn(m), isNull);
    expect(m.flip, isFalse);
    expect(m.toJson().containsKey('f'), isFalse); // unturned saves as before
    expect(f.turn(f.objs.firstWhere((o) => o.type == 'ruong')), isNotNull);
  });

  test('move keeps the facing unless told, and checks the turned footprint', () {
    f.coins = 50000;
    f.level = 10;
    final (x, y) = spot('may_xay');
    f.build('may_xay', x, y);
    final m = f.objs.last;
    expect(f.move(m, x, y, flip: true), isNull);
    expect(m.flip, isTrue);
    expect(f.move(m, x, y), isNull);
    expect(m.flip, isTrue);
  });

  test('turning a 3x2 needs room for 2x3; occupancy follows the turn', () {
    final (x, y) = spot('truong', flip: true);
    final o = Obj(f.nextId++, 'truong', x, y)..flip = true;
    f.objs.add(o);
    f.move(o, x, y); // refresh what stands where
    expect(f.objAt(x + 1, y + 2), same(o));
    expect(f.objAt(x + 2, y), isNot(same(o)));
    // a gift that would block the 3x2 way round: turning back is refused
    final turned = f.canPlace('truong', x, y, ignore: o.id);
    expect(f.turn(o) == null, turned);
  });

  test('a saved flag on what cannot turn is ignored', () {
    final o = Obj.fromJson({'i': 1, 't': 'cong_lang', 'x': 0, 'y': 0, 'f': 1});
    expect(o.flip, isFalse);
    final old = Obj.fromJson({'i': 2, 't': 'may_xay', 'x': 0, 'y': 0});
    expect(old.flip, isFalse);
  });
}
