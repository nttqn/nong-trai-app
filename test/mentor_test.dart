// Kèm cặp (1.19.0): a đệ tử below cấp 20 and a sư phụ from cấp 40, gifts
// at cấp 10/20/30 for both, each milestone once.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/farm.dart';
import 'package:nong_trai/services/friends.dart';

Farm reload(Farm f) => Farm.fromJson(jsonDecode(jsonEncode(f.toJson())) as Map<String, dynamic>, now: f.now);

void main() {
  final t = DateTime(2026, 12, 11, 10).millisecondsSinceEpoch;
  late Farm kid, master;

  /// What [from] sends arrives at [to].
  String? mail(Farm to, String from, Farm sender, String what) =>
      Friends.mentorMail(to, from, sender.name, '', sender.level, what);

  setUp(() {
    kid = Farm.fresh(now: () => t)
      ..level = 8
      ..name = 'Trại Bé';
    master = Farm.fresh(now: () => t)
      ..level = 45
      ..name = 'Trại Thầy';
    kid.addFriend('m', 'Trại Thầy', level: 45);
    master.addFriend('k', 'Trại Bé', level: 8);
  });

  test('only below 20 asks, only someone from 40 is asked', () {
    final low = Friend('x', 'Trại Nhỏ', level: 30);
    expect(kid.canAskMentor(low), contains('cấp 40'));
    expect(kid.canAskMentor(kid.friends['m']!), isNull);
    kid.level = 20;
    expect(kid.canAskMentor(kid.friends['m']!), contains('dưới cấp 20'));
    // a sư phụ ignores an ask from a player already 20
    expect(master.gotDiscipleAsk('k', 'Trại Bé', '', 20), isNull);
  });

  test('ask, accept, milestones paid once to each side, graduation', () {
    expect(kid.askMentor(kid.friends['m']!), isNull);
    expect(kid.hasMentor && !kid.mentorAccepted, isTrue);
    expect(mail(master, 'k', kid, 'xin'), contains('xin làm đệ tử'));
    expect(master.discipleAsks, 1);
    expect(master.friendsBadge, greaterThanOrEqualTo(1));
    expect(master.acceptDisciple('k'), isNull);
    expect(mail(kid, 'm', master, 'nhan'), contains('nhận bạn làm đệ tử'));
    expect(kid.mentorAccepted, isTrue);
    expect(kid.mentorNext, 10);

    // reaching cấp 10: the đệ tử is paid, then tells the sư phụ
    kid.level = 10;
    final c = kid.coins, tk = kid.tickets;
    expect(kid.payMentorMilestones(), hasLength(1));
    expect(kid.coins, c + FarmMentor.discipleGift[10]!.$1);
    expect(kid.tickets, tk + FarmMentor.discipleGift[10]!.$2);
    expect(kid.payMentorMilestones(), isEmpty, reason: 'once');
    expect(kid.mentorToSend, [10]);
    final mc = master.coins;
    expect(mail(master, 'k', kid, 'moc:10'), contains('cấp 10'));
    expect(master.coins, mc + FarmMentor.mentorGift[10]!.$1);
    expect(mail(master, 'k', kid, 'moc:10'), isNull, reason: 'a repeated message pays nothing');
    kid.mentorTold(10);
    expect(kid.mentorToSend, isEmpty);

    // straight to 31: both 20 and 30 at once, then xuất sư
    kid.level = 31;
    expect(kid.payMentorMilestones(), hasLength(2));
    expect(kid.mentorNext, isNull);
    mail(master, 'k', kid, 'moc:20');
    expect(mail(master, 'k', kid, 'moc:30'), contains('xuất sư'));
    expect(master.disciples['k']!.graduated, isTrue);
    expect(master.activeDisciples, 0);
    expect(mail(master, 'k', kid, 'moc:99'), isNull);
  });

  test('milestones already passed when paired do not pay', () {
    kid.level = 15;
    kid.askMentor(kid.friends['m']!);
    kid.gotMentorAccept('m', 'Trại Thầy');
    expect(kid.mentorNext, 20);
    expect(kid.payMentorMilestones(), isEmpty);
  });

  test('a sư phụ teaches at most five at once; a message from a stranger is ignored', () {
    for (var i = 0; i < FarmMentor.maxDisciples + 1; i++) {
      master.gotDiscipleAsk('k$i', 'Bé $i', '', 5);
    }
    for (var i = 0; i < FarmMentor.maxDisciples; i++) {
      expect(master.acceptDisciple('k$i'), isNull);
    }
    expect(master.acceptDisciple('k${FarmMentor.maxDisciples}'), contains('tối đa'));
    expect(mail(kid, 'stranger', master, 'nhan'), isNull);
    expect(mail(master, 'stranger', kid, 'moc:10'), isNull);
  });

  test('ending it: either side, and it all survives a reload', () {
    kid.askMentor(kid.friends['m']!);
    mail(master, 'k', kid, 'xin');
    master.acceptDisciple('k');
    mail(kid, 'm', master, 'nhan');
    kid.level = 10;
    kid.payMentorMilestones();

    final k2 = reload(kid), m2 = reload(master);
    expect(k2.mentorAccepted, isTrue);
    expect(k2.mentorPaid, {10});
    expect(k2.mentorFrom, 8);
    expect(m2.disciples['k']!.ok, isTrue);

    expect(mail(k2, 'm', m2, 'bo'), contains('thôi kèm'));
    expect(k2.hasMentor, isFalse);
    expect(mail(m2, 'k', k2, 'bo'), contains('thôi làm đệ tử'));
    expect(m2.disciples, isEmpty);
    // a new sư phụ does not pay cấp 10 again
    k2.level = 12;
    k2.addFriend('m2', 'Trại Khác', level: 50);
    k2.askMentor(k2.friends['m2']!);
    k2.gotMentorAccept('m2', 'Trại Khác');
    expect(k2.mentorNext, 20);
  });
}
