// Gia đình (1.19): family roles for friends, the bonus on gifts and đổi
// công, the role a friend gives this farm, the save.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/farm.dart';

Farm reload(Farm f) => Farm.fromJson(jsonDecode(jsonEncode(f.toJson())) as Map<String, dynamic>, now: f.now);

void main() {
  late int t;
  late Farm f;
  setUp(() {
    t = DateTime(2026, 12, 5, 10).millisecondsSinceEpoch;
    f = Farm.fresh(now: () => t, seed: 3)
      ..level = 20
      ..coins = 0;
    f.tut = tutDone;
    for (var i = 0; i < 10; i++) {
      f.addFriend('u$i', 'Bạn $i', level: 10 + i);
    }
  });

  test('a role for each friend, up to 8 family, family first in the list', () {
    expect(f.setRole('u0', 'cha'), isNull);
    expect(f.setRole('nobody', 'me'), isNotNull);
    expect(f.setRole('u1', 'vua'), isNotNull);
    for (var i = 1; i < 8; i++) {
      expect(f.setRole('u$i', 'em'), isNull);
    }
    expect(f.familyCount, 8);
    expect(f.setRole('u8', 'anh'), contains('tối đa'));
    expect(f.setRole('u0', 'me'), isNull, reason: 'changing a role is fine at the cap');
    expect(f.setRole('u0', ''), isNull);
    expect(f.setRole('u8', 'anh'), isNull);
    expect(f.friendList.take(8).every((x) => x.family), isTrue);
  });

  test('gifts from family are worth half more; helping family pays a fifth more', () {
    f.setRole('u1', 'me');
    final day = Farm.dayKey(t);
    final plain = f.giftOf('u2', day);
    final fam = f.giftOf('u1', day);
    final c0 = f.coins, x0 = f.xp, k0 = f.tickets;
    f.receiveGift('u1', 'Bạn 1', day);
    switch (fam.$1) {
      case GiftKind.coins:
        expect(f.coins - c0, (fam.$2 * 1.5).round());
      case GiftKind.xp:
        expect(f.xp != x0 || f.level > 20, isTrue);
      case GiftKind.ticket:
        expect(f.tickets - k0, fam.$2);
    }
    expect(plain.$2, greaterThan(0));
    expect(f.helpPayOf('thoc', 10, 'u1').$1, greaterThan(f.helpPayOf('thoc', 10, 'u2').$1));
    expect(f.helpPayOf('thoc', 10).$1, f.helpPayOf('thoc', 10, 'u2').$1);
  });

  test('a friend naming this farm, and roles kept in the save', () {
    expect(f.gotRole('u3', 'Bạn 3', 'cha'), contains('Ba'));
    expect(f.gotRole('u3', 'Bạn 3', 'cha'), isNull);
    expect(f.gotRole('stranger', 'X', 'cha'), isNull);
    expect(f.gotRole('u3', 'Bạn 3', 'zz'), isNull);
    f.setRole('u4', 'ong');
    final g = reload(f);
    expect(g.friends['u3']!.theirRole, 'cha');
    expect(g.friends['u4']!.role, 'ong');
    expect(g.friends['u5']!.family, isFalse);
  });
}
