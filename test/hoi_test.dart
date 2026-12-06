// Hội làng cuối tuần (1.19): ô ăn quan, oẳn tù tì, nhảy dây; titles and
// avatar frames.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/achievements.dart';
import 'package:nong_trai/core/avatars.dart';
import 'package:nong_trai/core/farm.dart';
import 'package:nong_trai/core/oan_quan.dart';
import 'package:nong_trai/ui/avatar.dart';
import 'package:nong_trai/ui/hoi_sheet.dart';

Farm reload(Farm f) => Farm.fromJson(jsonDecode(jsonEncode(f.toJson())) as Map<String, dynamic>, now: f.now);

int total(OanQuan g) => g.s.fold(0, (a, b) => a + b) + g.score[0] + g.score[1] + (g.quan[0] ? 10 : 0) + (g.quan[1] ? 10 : 0);

void main() {
  group('ô ăn quan', () {
    test('sowing one by one, then picking up the next square and going on', () {
      final g = OanQuan();
      final seen = <int>[];
      g.play(5, 1, step: (at, took) => seen.add(at));
      // 5 stones from 5 rightwards: 6 (quan), 7, 8, 9, 10; next is 11 (5 stones): pick up and go on
      expect(seen.take(6), [6, 7, 8, 9, 10, 11]);
      expect(total(g), 70);
      expect(g.turn, 1);
    });

    test('an empty square then a full one: take it, and keep taking over gaps', () {
      final g = OanQuan();
      g.s.setAll(0, [0, 1, 0, 3, 0, 4, 0, 0, 0, 0, 0, 2]);
      g.quan[0] = g.quan[1] = true;
      final took = g.play(1, 1); // 1 → 2; 3 is not empty → pick up 3, sow 4,5,6; next 7 empty → take 8? (empty) → stop
      expect(took, 0);
      final h = OanQuan();
      h.s.setAll(0, [0, 1, 0, 0, 3, 0, 0, 0, 0, 0, 0, 2]);
      // 1 → 2; next 3 empty → take 4 (3 stones); next 5 empty → take 6 (quan, 10)
      expect(h.play(1, 1), 13);
      expect(h.quan[1], isFalse);
    });

    test('the turn ends at a quan square', () {
      final g = OanQuan();
      g.s.setAll(0, [0, 0, 0, 0, 1, 0, 0, 5, 5, 5, 5, 5]);
      g.play(4, 1); // 4 → 5; next is 6, a quan square
      expect(g.s[5], 1);
      expect(g.score[0], 0);
      expect(g.turn, 1);
    });

    test('an empty row is refilled from what that side took, else the game ends', () {
      final g = OanQuan();
      g.s.setAll(0, [0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0]);
      g.s[7] = 0;
      g.score[1] = 7;
      g.play(5, -1); // 5 → 4; next 3 empty, take 2? empty → stop; computer's row is empty → refill
      expect(g.over, isFalse);
      expect(g.score[1], 2);
      expect([for (final i in OanQuan.row(1)) g.s[i]], [1, 1, 1, 1, 1]);
    });

    test('games always end, points are kept, and the computer only makes legal moves', () {
      final rng = math.Random(3);
      var wins = [0, 0, 0];
      for (var n = 0; n < 60; n++) {
        final g = OanQuan();
        var plies = 0;
        while (!g.over && plies++ < 1000) {
          final ms = g.moves();
          expect(ms, isNotEmpty);
          final m = g.turn == 1 ? g.bestMove(rng) : ms[rng.nextInt(ms.length)];
          expect(ms, contains(m));
          g.play(m.$1, m.$2);
          expect(total(g), 70);
        }
        expect(g.over, isTrue);
        wins[g.winner! + 1]++;
      }
      // the computer beats a random player most of the time, but not always
      expect(wins[2], greaterThan(wins[1]));
    });
  });

  test('oẳn tù tì: búa beats kéo, kéo beats bao, bao beats búa', () {
    expect(rpsBeats(0, 2), 1);
    expect(rpsBeats(2, 1), 1);
    expect(rpsBeats(1, 0), 1);
    expect(rpsBeats(2, 0), -1);
    expect(rpsBeats(1, 1), 0);
  });

  test('nhảy dây: a jump in time clears the rope, standing still is caught', () {
    final r = JumpRope();
    // run to just before the first pass, jump, and pass it
    while (r.phase < -.15) {
      expect(r.tick(.01), isTrue);
    }
    r.jump();
    while (r.phase < .2) {
      expect(r.tick(.01), isTrue);
    }
    expect(r.jumps, 1);
    expect(r.period, lessThan(JumpRope.startPeriod));
    while (r.tick(.01)) {}
    expect(r.failed, isTrue);
    expect(r.jumps, 1);
  });

  group('farm', () {
    late int t;
    late Farm f;
    setUp(() {
      t = DateTime(2026, 12, 12, 9).millisecondsSinceEpoch; // a Saturday
      f = Farm.fresh(now: () => t, seed: 5)
        ..level = 20
        ..coins = 0;
      f.tut = tutDone;
    });

    test('open at the weekend from cấp 5; a weekday is practice only', () {
      expect(f.hoiOpen, isTrue);
      t = DateTime(2026, 12, 10, 9).millisecondsSinceEpoch; // Thursday
      expect(f.hoiOpen, isFalse);
      expect(f.hoiDaysToOpen, 2);
      expect(f.hoiResult('rps', 1), isNull);
      expect(f.coins, 0);
      expect(f.stats['hoi_rps_win'], isNull);
      t = DateTime(2026, 12, 13, 9).millisecondsSinceEpoch; // Sunday
      f.level = 4;
      expect(f.hoiOpen, isFalse);
    });

    test('five paid results a day per game; losses pay nothing', () {
      for (var i = 0; i < 7; i++) {
        f.hoiResult('rps', 1);
      }
      expect(f.coins, 5 * f.hoiPay('rps', 1).$1);
      expect(f.hoiPaidLeft('rps'), 0);
      expect(f.hoiPaidLeft('oaq'), 5);
      expect(f.stats['hoi_rps_win'], 7);
      expect(f.hoiResult('oaq', 0), (0, 0));
      expect(f.hoiPaidLeft('oaq'), 5);
      t += 86400000;
      expect(f.hoiPaidLeft('rps'), 5);
      final g = reload(f);
      expect(g.hoiPaidLeft('rps'), 5);
      t -= 86400000;
      expect(reload(f).hoiPaidLeft('rps'), 0);
    });

    test('nhảy dây keeps the best run; titles unlock frames, tier by tier', () {
      f.hoiResult('jump', 20);
      f.hoiResult('jump', 8);
      expect(f.stats['hoi_jump_best'], 20);
      final a = achById('nhayday')!;
      expect(f.claimAch(a), isNull);
      expect(f.framesOwned, ['nd1']);
      expect(f.setFrame('nd2'), isNotNull);
      expect(f.setFrame('nd1'), isNull);
      expect(f.setTitle('nhayday'), isNull);
      expect(f.titleText, 'Vua nhảy dây');
      f.avatar = 'trau';
      expect(f.avatarTag, 'trau|nd1');
      expect(f.avatarTag.length, lessThanOrEqualTo(20));
      final g = reload(f);
      expect(g.frame, 'nd1');
      expect(g.avatar, 'trau');
    });

    test('the longest picture with a frame fits the 20-character av field', () {
      final longest = avatars.reduce((a, b) => a.length >= b.length ? a : b);
      for (final fr in frames.keys) {
        expect(avatarWithFrame(longest, fr).length, lessThanOrEqualTo(20), reason: fr);
      }
    });
  });

  test('avatarOf keeps a known frame and drops unknown parts', () {
    expect(avatarOf('trau|oq3'), 'trau|oq3');
    expect(avatarOf('trau|zz9'), 'trau');
    expect(avatarOf('xx|oq3'), '|oq3');
    expect(avatarOf('trau'), 'trau');
    expect(avatarBase('trau|oq3'), 'trau');
    expect(avatarFrame('trau|oq3'), 'oq3');
    expect(avatarFrame('trau'), '');
  });

  group('screens', () {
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
      testWidgets('the sheet and the three games fit a small phone (×$scale)', (tt) async {
        await tt.binding.setSurfaceSize(const Size(360, 640));
        final t = DateTime(2026, 12, 12, 9).millisecondsSinceEpoch;
        final f = Farm.fresh(now: () => t, seed: 5)..level = 20;
        f.tut = tutDone;
        f.stats['hoi_oaq_win'] = 20;
        f.claimAch(achById('oanquan')!);
        f.claimAch(achById('oanquan')!);
        f.avatar = 'item_thanhlong';
        f.setFrame('oq2');
        Widget wrap(Widget w) => MaterialApp(
            home: MediaQuery(
                data: MediaQueryData(size: const Size(360, 640), textScaler: TextScaler.linear(scale)), child: w));
        for (final w in [
          Scaffold(body: HoiSheet(f, (e, {ok}) {})),
          OanQuanPage(f),
          OanTuTiPage(f),
          NhayDayPage(f),
          Scaffold(body: Center(child: Avatar(f.avatarTag, size: 40))),
        ]) {
          await tt.pumpWidget(wrap(w));
          await tt.pump();
          expect(tt.takeException(), isNull, reason: 'build ${w.runtimeType}');
          await tt.pumpWidget(const SizedBox());
          expect(tt.takeException(), isNull, reason: 'dispose ${w.runtimeType}');
        }
        await tt.pumpWidget(const SizedBox());
      });
    }
  });
}
