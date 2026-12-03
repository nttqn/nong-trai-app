import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/avatars.dart';
import 'package:nong_trai/core/chat.dart';
import 'package:nong_trai/core/farm.dart';
import 'package:nong_trai/core/village.dart';
import 'package:nong_trai/services/leaderboard.dart';

void main() {
  test('avatarOf keeps known ids only', () {
    expect(avatarOf('trau'), 'trau');
    expect(avatarOf('nv_be_na'), 'nv_be_na');
    expect(avatarOf('../../evil'), '');
    expect(avatarOf(42), '');
    expect(avatarOf(null), '');
    expect(avatars.toSet().length, avatars.length);
    for (final id in avatars) {
      expect(id.length <= 20, isTrue, reason: id); // rules: av.size() <= 20
    }
  });

  test('avatar survives save, village and board row', () {
    final f = Farm.fresh(seed: 3)
      ..name = 'Vườn Test'
      ..avatar = 'ga';
    final back = Farm.fromJson(jsonDecode(jsonEncode(f.toJson())) as Map<String, dynamic>);
    expect(back.avatar, 'ga');
    expect(farmFromVillage(jsonDecode(jsonEncode(villageSnapshot(f))) as Map<String, dynamic>).avatar, 'ga');
    expect(lbRow(f)['av'], 'ga');
    expect(LbEntry.fromDoc('u', {...lbRow(f), 'score': f.level * 1000000})!.av, 'ga');
  });

  test('no avatar: field left out, old saves load', () {
    final f = Farm.fresh(seed: 3)..name = 'A';
    expect(f.toJson().containsKey('av'), isFalse);
    expect(lbRow(f).containsKey('av'), isFalse);
    expect(villageSnapshot(f).containsKey('av'), isFalse);
    final j = f.toJson()..['av'] = 'not_a_real_one';
    expect(Farm.fromJson(j).avatar, '');
  });

  test('chat message reads av, unknown shows default', () {
    final m = ChatMsg.fromMap('k', {'uid': 'u', 'name': 'A', 'level': 3, 'text': 'chào', 'at': 1, 'av': 'vit'});
    expect(m!.av, 'vit');
    final old = ChatMsg.fromMap('k', {'uid': 'u', 'name': 'A', 'level': 3, 'text': 'chào', 'at': 1});
    expect(old!.av, '');
  });
}
