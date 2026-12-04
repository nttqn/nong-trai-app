// Bạn bè và Đổi công (1.18): the list, gifts, đổi công, the save, and the
// sheet on a small phone.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/achievements.dart';
import 'package:nong_trai/core/defs.dart';
import 'package:nong_trai/core/demo.dart';
import 'package:nong_trai/core/farm.dart';
import 'package:nong_trai/services/friends.dart';
import 'package:nong_trai/ui/friends_sheet.dart';

Farm reload(Farm f) => Farm.fromJson(jsonDecode(jsonEncode(f.toJson())) as Map<String, dynamic>, now: f.now);

void main() {
  late int t;
  late Farm f;
  setUp(() {
    t = DateTime(2026, 12, 5, 10).millisecondsSinceEpoch;
    f = Farm.fresh(now: () => t, seed: 3)
      ..level = 20
      ..coins = 1000;
    f.tut = tutDone;
  });

  test('friends: from level 5, at most 30, an invite turns into a friend who added back', () {
    f.level = 4;
    expect(f.addFriend('a', 'An'), contains('cấp 5'));
    f.level = 20;
    expect(f.gotInvite('b', 'Bình', '', 9), isTrue);
    expect(f.gotInvite('b', 'Bình', '', 9), isFalse);
    expect(f.friendsBadge, 1);
    expect(f.addFriend('b', 'Bình', level: 9), isNull);
    expect(f.friends['b']!.back, isTrue);
    expect(f.friendInvites, isEmpty);
    expect(f.addFriend('b', 'Bình'), contains('Đã là'));
    expect(f.addFriend('a', 'An'), isNull);
    expect(f.friends['a']!.back, isFalse);
    expect(f.gotInvite('a', 'An', '', 3), isTrue);
    expect(f.friends['a']!.back, isTrue);
    for (var i = 0; i < 40; i++) {
      f.addFriend('x$i', 'X$i');
    }
    expect(f.friends.length, FarmFriends.maxFriends);
    expect(f.canAddFriend('zz'), contains('Tối đa'));
    f.removeFriend('a');
    expect(f.canAddFriend('zz'), isNull);
  });

  test('gifts: one a day to each friend; taken today or yesterday, once, at most 20 a day', () {
    f.addFriend('a', 'An');
    expect(f.canGiftFriend('a'), isNull);
    f.giftDone('a');
    expect(f.canGiftFriend('a'), contains('đã tặng'));
    expect(f.canGiftFriend('nobody'), isNotNull);
    t += 86400000;
    expect(f.canGiftFriend('a'), isNull);

    final today = Farm.dayKey(t), old = Farm.dayKey(t - 3 * 86400000);
    expect(f.receiveGift('s', 'Sen', old), isNull);
    final c = f.coins, x = f.xp + f.level * 100000, k = f.tickets;
    expect(f.receiveGift('s', 'Sen', today), startsWith('🎁 Sen'));
    expect(f.coins != c || f.xp + f.level * 100000 != x || f.tickets != k, isTrue);
    expect(f.receiveGift('s', 'Sen', today), isNull, reason: 'twice');
    // the same gift whoever works it out
    expect(f.giftOf('s', today), f.giftOf('s', today));
    var n = 1;
    for (var i = 0; i < 30; i++) {
      if (f.receiveGift('p$i', 'P', today) != null) n++;
    }
    expect(n, FarmFriends.giftsPerDay);
    expect(reload(f).receiveGift('s', 'Sen', today), isNull, reason: 'kept in the save');
  });

  test('đổi công: ask for what orders lack, goods come in, the ask fills', () {
    f.orders
      ..clear()
      ..add(Order(1, 'Bà Tư', {'ngo': 12, 'trung': 2}, 100, 10));
    f.inv['ngo'] = 4;
    f.inv['trung'] = 5;
    expect(f.shortages, {'ngo': 8});
    expect(f.canAsk('ngo', 0), isNotNull);
    expect(f.canAsk('ngo', 31), isNotNull);
    expect(f.postAsk('ngo', 8), isNull);
    expect(f.postAsk('ngo', 8), contains('Đang có'));
    final a = f.friendAsk!;
    f.addFriend('b', 'Bình');
    expect(f.receiveHelp('b', 'Bình', 'ngo', 5, a.created), contains('góp 5'));
    expect(f.countOf('ngo'), 9);
    expect(a.got, 5);
    expect(f.friends['b']!.got, 1);
    // for another ask: the goods are still theirs to keep
    f.receiveHelp('c', 'Cúc', 'ngo', 50, 1);
    expect(f.countOf('ngo'), 19, reason: 'at most 10 a help');
    expect(a.got, 5);
    f.receiveHelp('c', 'Cúc', 'ngo', 3, a.created);
    expect(a.full, isTrue);
    expect(f.friendsBadge, 1);
    expect(f.canAsk('lac', 2), isNull, reason: 'a full ask does not block the next');
    expect(reload(f).friendAsk!.got, 8);
    // 24 hours and it is no longer open
    t += FarmFriends.askHours * 3600000 + 1;
    expect(f.askOpen, isFalse);
  });

  test('helping a friend: goods leave, pay comes in, five a day', () {
    f.addFriend('b', 'Bình');
    f.inv['catram'] = 60;
    const ask = OpenAsk('b', 'Bình', 'catram', 30, 25, 111);
    expect(f.canHelp('b', ask, 6), contains('còn thiếu 5'));
    expect(f.canHelp('z', ask, 1), contains('bạn bè'));
    final c = f.coins;
    expect(f.helpDone('b', ask, 5), isNull);
    expect(f.countOf('catram'), 55);
    expect(f.coins - c, (item('catram').price * 5 * FarmFriends.helpPay).round());
    expect(f.friends['b']!.gave, 1);
    const big = OpenAsk('b', 'Bình', 'catram', 30, 0, 222);
    expect(f.canHelp('b', big, 11), isNotNull);
    for (var i = 0; i < 4; i++) {
      expect(f.helpDone('b', big, 1), isNull);
    }
    expect(f.helpsLeft, 0);
    expect(f.canHelp('b', big, 1), contains('đủ 5'));
    t += 86400000;
    expect(f.helpsLeft, FarmFriends.helpsPerDay);
    expect(achById('friend')!.value(f), 5);
  });

  test('a friend\'s ask from the server: closed when full or old', () {
    final now = t;
    expect(Friends.askOf('u', {'item': 'ngo', 'qty': 10, 'got': 4, 'created': now - 1000, 'name': 'An'}, now)!.left, 6);
    expect(Friends.askOf('u', {'item': 'ngo', 'qty': 10, 'got': 10, 'created': now}, now), isNull);
    expect(Friends.askOf('u', {'item': 'ngo', 'qty': 10, 'got': 0, 'created': now - 25 * 3600000}, now), isNull);
    expect(Friends.askOf('u', {'qty': 10}, now), isNull);
  });

  test('the save keeps friends, invites and the ask; a bad one loses nothing else', () {
    demoFriends(f);
    final g = reload(f);
    expect(g.friends.keys, f.friends.keys);
    expect(g.friends['u1']!.back, isTrue);
    expect(g.friends['u1']!.av, 'nv_ba_tu');
    expect(g.friendInvites.single.name, 'Làng Chài Ven Sông');
    expect(g.friendAsk!.item, 'ngo');
    final j = jsonDecode(jsonEncode(f.toJson())) as Map<String, dynamic>;
    j['fr'] = {'l': 'garbage', 'a': 7};
    final h = Farm.fromJson(j, now: f.now);
    expect(h.friends, isEmpty);
    expect(h.level, f.level);
    expect(Farm.fresh(now: () => t).toJson().containsKey('fr'), isFalse);
  });

  group('sheet', () {
    setUpAll(() async {
      final dir = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
      final font = FontLoader('Roboto');
      for (final w in ['regular', 'bold', 'black']) {
        final file = [File('$dir/roboto-$w.ttf'), File('$dir/Roboto-${w[0].toUpperCase()}${w.substring(1)}.ttf')]
            .firstWhere((f) => f.existsSync());
        font.addFont(file.readAsBytes().then((b) => ByteData.sublistView(b)));
      }
      await font.load();
    });

    for (final scale in [1.0, 1.15]) {
      testWidgets('fits a small phone (×$scale), signed in or not', (tt) async {
        await tt.binding.setSurfaceSize(const Size(360, 720));
        Future<void> show(Widget w) async {
          await tt.pumpWidget(MaterialApp(
              home: MediaQuery(
                  data: MediaQueryData(size: const Size(360, 720), textScaler: TextScaler.linear(scale)),
                  child: Scaffold(body: w))));
          await tt.pump();
        }

        Friends.instance.debugAsks(demoFriends(f));
        await show(FriendsSheet(f, (e, {ok}) {}, online: true));
        expect(tt.takeException(), isNull);
        expect(find.text('Góp'), findsWidgets);
        f.closeAsk();
        f.orders
          ..clear()
          ..add(Order(1, 'Bà Tư', {'ngo': 12, 'lac': 30, 'trung': 40, 'sua': 9, 'dau': 7, 'mia': 3, 'rau': 99}, 100, 10));
        await show(FriendsSheet(f, (e, {ok}) {}, online: true));
        expect(tt.takeException(), isNull);
        await show(FriendsSheet(Farm.fresh(now: () => t)..level = 9, (e, {ok}) {}, online: true));
        expect(tt.takeException(), isNull);
        await show(FriendsSheet(f, (e, {ok}) {}, online: false));
        expect(tt.takeException(), isNull);
        Friends.instance.debugAsks(const []);
        await tt.pumpWidget(const SizedBox());
      });
    }
  });
}
