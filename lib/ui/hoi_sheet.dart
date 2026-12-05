// 🎪 Hội làng cuối tuần: the list of folk games and their titles, and the
// three games (ô ăn quan, oẳn tù tì, nhảy dây). The rules and pay are in
// core/farm_hoi.dart and core/oan_quan.dart.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../core/achievements.dart';
import '../core/avatars.dart';
import '../core/defs.dart';
import '../core/farm.dart';
import '../core/oan_quan.dart';
import '../services/sound.dart';
import 'avatar.dart';
import 'sheets.dart' show Report;
import 'widgets.dart';

class HoiSheet extends StatefulWidget {
  final Farm farm;
  final Report report;
  const HoiSheet(this.farm, this.report, {super.key});
  @override
  State<HoiSheet> createState() => _HoiSheetState();
}

class _HoiSheetState extends State<HoiSheet> {
  Farm get f => widget.farm;

  Future<void> _play(HoiGame g) async {
    SoundService.instance.play('tap');
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => switch (g.id) {
        'oaq' => OanQuanPage(f),
        'rps' => OanTuTiPage(f),
        _ => NhayDayPage(f),
      },
    ));
    if (mounted) setState(() {});
    widget.report(null);
  }

  @override
  Widget build(BuildContext context) {
    final open = f.hoiOpen;
    return Column(children: [
      SheetHeader('🎪 Hội làng cuối tuần', trailing: Coin(f.coins, size: 15)),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(12, 0, 12, 16), children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: cardDeco(color: open ? const Color(0xFFFFF0C9) : const Color(0xFFF1EBDD)),
            child: Text(
              open
                  ? 'Hội làng đang mở! Mỗi trò được thưởng xu và kinh nghiệm ${FarmHoi.paidPerDay} lần mỗi ngày. '
                      'Chơi giỏi để có danh hiệu và khung ảnh đại diện đồng, bạc, vàng.'
                  : 'Hội làng mở vào thứ Bảy và Chủ nhật (còn ${f.hoiDaysToOpen} ngày). '
                      'Hôm nay bạn vẫn chơi thử được, nhưng chưa tính thưởng và danh hiệu.',
              style: const TextStyle(color: brown, fontSize: 13.5, height: 1.35, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 10),
          _weddingCard(open),
          const SizedBox(height: 10),
          for (final g in hoiGames) ...[_gameCard(g, open), const SizedBox(height: 10)],
        ]),
      ),
    ]);
  }

  Widget _weddingCard(bool open) {
    final w = f.wedding;
    final gifts = f.weddingGifts;
    final done = f.weddingDone;
    final a = achById('damcuoi')!;
    final tier = f.achTier(a);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: cardDeco(color: const Color(0xFFFFE4E1)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Text('💒', style: TextStyle(fontSize: 30)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(w.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFFC62828))),
              Text('${w.v.name} ${w.what}, mời cả làng đến chung vui. Mang lễ mừng đến góp vui nhé!',
                  style: const TextStyle(fontSize: 12.5, color: brown, height: 1.3)),
            ]),
          ),
        ]),
        const SizedBox(height: 8),
        for (final e in gifts.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [
              ItemIcon(e.key, size: 30),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${e.value} ${item(e.key).name.toLowerCase()} · có ${f.countOf(e.key)}\n'
                  '+${fmtNum(f.weddingPay(e.key).$1)} xu, tình thân với ${w.v.name}',
                  style: const TextStyle(fontSize: 12.5, color: brown, fontWeight: FontWeight.w700, height: 1.3),
                ),
              ),
              if (f.wedDone.contains(e.key))
                const Text('✅', style: TextStyle(fontSize: 22))
              else
                PillButton('Mừng',
                    dense: true,
                    color: const Color(0xFFD84315),
                    onTap: open && f.countOf(e.key) >= e.value ? () => _bring(e.key) : null),
            ]),
          ),
        Text(
          done
              ? '🎉 Bạn đã dự tiệc cưới! Hẹn cuối tuần sau.'
              : (open
                  ? 'Mừng đủ ${gifts.length} món để dự tiệc: thêm ${fmtNum(f.weddingBonus)} xu.'
                  : 'Đám cưới tổ chức vào thứ Bảy, Chủ nhật. Chuẩn bị lễ mừng từ bây giờ nhé!'),
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: done ? greenDark : brownLight),
        ),
        Text(
          tier >= 3
              ? '👑 ${a.title}: đã đạt khung vàng'
              : '${a.icon} ${a.title}: ${f.stats['wedding_done'] ?? 0}/${a.tiers[tier]} đám cưới → khung ${frameTierNames[tier + 1]}',
          style: const TextStyle(fontSize: 12, color: brown, fontWeight: FontWeight.w800),
        ),
      ]),
    );
  }

  void _bring(String id) {
    final wasDone = f.weddingDone;
    final err = f.bringGift(id);
    setState(() {});
    widget.report(err,
        ok: f.weddingDone && !wasDone
            ? '🎉 Dự tiệc cưới nhà ${f.wedding.v.name}: +${fmtNum(f.weddingBonus)} xu'
            : 'Đã mừng ${item(id).name.toLowerCase()}');
  }

  Widget _gameCard(HoiGame g, bool open) {
    final a = achById(g.ach)!;
    final tier = f.achTier(a);
    final value = a.value(f);
    final next = tier < 3 ? a.tiers[tier] : null;
    final left = f.hoiPaidLeft(g.id);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: cardDeco(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(g.icon, style: const TextStyle(fontSize: 30)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(g.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: brown)),
              Text(g.how, style: const TextStyle(fontSize: 12.5, color: brownLight, height: 1.3)),
            ]),
          ),
          if (tier > 0) Avatar(avatarWithFrame(f.avatar, frameId(g.ach, tier)), size: 40),
        ]),
        const SizedBox(height: 8),
        Text(
          next == null
              ? '👑 ${a.title}: đã đạt khung vàng'
              : '${a.icon} ${a.title}: ${a.what.toLowerCase()} ${fmtNum(math.min(value, next))}/${fmtNum(next)} '
                  '→ khung ${frameTierNames[tier + 1]}${tier == 0 ? ' và danh hiệu' : ''}',
          style: const TextStyle(fontSize: 12.5, color: brown, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
            child: Text(
              open ? (left > 0 ? 'Còn $left lần thưởng hôm nay' : 'Hết lượt thưởng hôm nay, vẫn chơi vui được') : 'Chơi thử',
              style: TextStyle(fontSize: 12.5, color: left > 0 && open ? greenDark : brownLight, fontWeight: FontWeight.w800),
            ),
          ),
          PillButton(open ? 'Chơi' : 'Chơi thử', onTap: () => _play(g)),
        ]),
      ]),
    );
  }
}

// ------------------------------------------------------------------ shared

/// A game page: cream background, a header with the game's name, and a
/// confirm before leaving a game that is still going.
class _GameScaffold extends StatelessWidget {
  final String title;
  final bool playing;
  final Widget child;
  const _GameScaffold({required this.title, required this.playing, required this.child});

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !playing,
        onPopInvokedWithResult: (did, _) async {
          if (did) return;
          final ok = await showDialog<bool>(
            context: context,
            builder: (d) => AlertDialog(
              backgroundColor: cream,
              title: const Text('Bỏ ván này?', style: TextStyle(color: brown, fontWeight: FontWeight.w900)),
              content: const Text('Ván đang chơi sẽ không được tính.', style: TextStyle(color: brown)),
              actions: [
                TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Chơi tiếp')),
                TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Bỏ ván')),
              ],
            ),
          );
          if (ok == true && context.mounted) Navigator.of(context).pop();
        },
        child: Scaffold(
          backgroundColor: const Color(0xFFF6EBCB),
          body: SafeArea(
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                child: Row(children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_rounded, color: brown),
                  ),
                  Expanded(
                    child: Text(title,
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: brown)),
                  ),
                ]),
              ),
              Expanded(child: child),
            ]),
          ),
        ),
      );
}

/// Records a finished game and shows what it paid. True to play again.
Future<bool> _finish(BuildContext context, Farm f, String game, int score, String headline) async {
  final pay = f.hoiResult(game, score);
  SoundService.instance.play(score > 0 ? 'quest' : 'tap');
  final String line;
  if (pay == null) {
    line = 'Chơi thử: hội làng mở vào thứ Bảy, Chủ nhật mới tính thưởng.';
  } else if (pay.$1 > 0) {
    line = 'Thưởng: +${fmtNum(pay.$1)} xu, +${pay.$2} kinh nghiệm';
  } else if (score > 0) {
    line = 'Hôm nay đã hết lượt thưởng trò này, nhưng ván thắng vẫn tính cho danh hiệu.';
  } else {
    line = 'Chơi lại nhé!';
  }
  final again = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (d) => AlertDialog(
      backgroundColor: cream,
      title: Text(headline, style: const TextStyle(color: brown, fontWeight: FontWeight.w900)),
      content: Text(line, style: const TextStyle(color: brown, fontSize: 14.5)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Về hội làng')),
        TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Chơi lại')),
      ],
    ),
  );
  return again == true;
}

// -------------------------------------------------------------- ô ăn quan

class OanQuanPage extends StatefulWidget {
  final Farm farm;
  const OanQuanPage(this.farm, {super.key});
  @override
  State<OanQuanPage> createState() => _OanQuanPageState();
}

class _OanQuanPageState extends State<OanQuanPage> {
  final rng = math.Random();
  var g = OanQuan();

  /// What is drawn while a move plays out, and the square it is at.
  OanQuan? shown;
  int hot = -1;
  bool busy = false;
  int? picked;
  String note = 'Lượt của bạn: chạm một ô ở hàng dưới';

  @override
  Widget build(BuildContext context) {
    final b = shown ?? g;
    return _GameScaffold(
      title: '🪨 Ô ăn quan',
      playing: !g.over && (g.score[0] + g.score[1] > 0 || busy),
      child: LayoutBuilder(builder: (context, c) {
        final w = math.min(c.maxWidth - 16, 520.0);
        final cell = w / 7;
        return Column(children: [
          const SizedBox(height: 8),
          _scoreRow(b),
          const Spacer(),
          const Text('Hàng của máy', style: TextStyle(color: brownLight, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          SizedBox(
            width: w,
            height: cell * 2,
            child: Row(children: [
              _quanCell(b, 0, cell),
              Column(children: [
                Row(children: [for (final i in const [11, 10, 9, 8, 7]) _cell(b, i, cell)]),
                Row(children: [for (final i in const [1, 2, 3, 4, 5]) _cell(b, i, cell)]),
              ]),
              _quanCell(b, 6, cell),
            ]),
          ),
          const SizedBox(height: 4),
          const Text('Hàng của bạn', style: TextStyle(color: greenDark, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(note,
                textAlign: TextAlign.center,
                style: const TextStyle(color: brown, fontSize: 14.5, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 46,
            child: picked == null
                ? null
                : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    PillButton('◀ Rải sang trái', onTap: () => _move(picked!, -1)),
                    const SizedBox(width: 12),
                    PillButton('Rải sang phải ▶', onTap: () => _move(picked!, 1)),
                  ]),
          ),
          const Spacer(flex: 2),
        ]);
      }),
    );
  }

  Widget _scoreRow(OanQuan b) => Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        _score('Bạn', b.score[0], b.turn == 0 && !b.over),
        _score('Máy', b.score[1], b.turn == 1 && !b.over),
      ]);

  Widget _score(String who, int pts, bool on) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: on ? const Color(0xFFFFE08A) : cream,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFD9B97A), width: 2),
        ),
        child: Text('$who: $pts điểm', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: brown)),
      );

  Widget _cell(OanQuan b, int i, double size) {
    final mine = i >= 1 && i <= 5;
    final can = mine && !busy && g.turn == 0 && !g.over && g.s[i] > 0;
    return GestureDetector(
      onTap: can
          ? () => setState(() {
                picked = i;
                note = 'Rải ô này sang trái hay sang phải?';
              })
          : null,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: i == hot
              ? const Color(0xFFFFD54F)
              : (picked == i ? const Color(0xFFC5E1A5) : (mine ? const Color(0xFFF3E3B5) : const Color(0xFFD9C08A))),
          border: Border.all(color: can ? greenDark : const Color(0xFF8D6E4C), width: can ? 2.2 : 1.5),
        ),
        child: _stones(b.s[i], size, false),
      ),
    );
  }

  Widget _quanCell(OanQuan b, int i, double size) => Container(
        width: size,
        height: size * 2,
        decoration: BoxDecoration(
          color: i == hot ? const Color(0xFFFFD54F) : const Color(0xFFDCC48E),
          border: Border.all(color: const Color(0xFF8D6E4C), width: 1.5),
          borderRadius: i == 0
              ? BorderRadius.horizontal(left: Radius.circular(size))
              : BorderRadius.horizontal(right: Radius.circular(size)),
        ),
        child: _stones(b.s[i], size, i == 0 ? b.quan[0] : b.quan[1]),
      );

  Widget _stones(int n, double size, bool quan) {
    final dots = math.min(n, 12);
    return Stack(alignment: Alignment.center, children: [
      Wrap(alignment: WrapAlignment.center, spacing: 1.5, runSpacing: 1.5, children: [
        if (quan)
          Container(
            width: size * .42,
            height: size * .34,
            decoration: BoxDecoration(color: const Color(0xFF6D4C41), borderRadius: BorderRadius.circular(size)),
          ),
        for (var k = 0; k < dots; k++)
          Container(
            width: size * .17,
            height: size * .17,
            decoration: BoxDecoration(
              color: [const Color(0xFF78909C), const Color(0xFF8D6E63), const Color(0xFF546E7A)][k % 3],
              shape: BoxShape.circle,
            ),
          ),
      ]),
      if (n > 0)
        Positioned(
          right: 3,
          bottom: 1,
          child: Text('$n', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: brown)),
        ),
    ]);
  }

  /// Plays a move on [g], then shows it stone by stone.
  Future<void> _move(int sq, int dir) async {
    final steps = <(OanQuan, int, bool)>[];
    final who = g.turn;
    final took = g.play(sq, dir, step: (at, t) => steps.add((g.copy(), at, t)));
    setState(() {
      busy = true;
      picked = null;
      note = who == 0 ? 'Bạn đang rải...' : 'Máy đang rải...';
    });
    for (final s in steps) {
      if (!mounted) return;
      setState(() {
        shown = s.$1;
        hot = s.$2;
      });
      if (s.$3) SoundService.instance.play('coin');
      await Future<void>.delayed(Duration(milliseconds: s.$3 ? 420 : 170));
    }
    if (!mounted) return;
    setState(() {
      shown = null;
      hot = -1;
      busy = false;
      note = took > 0 ? '${who == 0 ? 'Bạn' : 'Máy'} ăn được $took điểm. ' : '';
      if (!g.over) note += g.turn == 0 ? 'Lượt của bạn.' : 'Lượt của máy...';
    });
    if (g.over) return _end();
    if (g.turn == 1) {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      final m = g.bestMove(rng);
      await _move(m.$1, m.$2);
    }
  }

  Future<void> _end() async {
    final w = g.winner;
    final again = await _finish(
      context,
      widget.farm,
      'oaq',
      w == 0 ? 1 : 0,
      w == 0 ? '🎉 Bạn thắng ${g.score[0]}–${g.score[1]}!' : (w == -1 ? 'Hòa ${g.score[0]}–${g.score[1]}' : 'Máy thắng ${g.score[1]}–${g.score[0]}'),
    );
    if (!mounted) return;
    if (!again) return Navigator.of(context).pop();
    setState(() {
      g = OanQuan();
      note = 'Lượt của bạn: chạm một ô ở hàng dưới';
    });
  }
}

// -------------------------------------------------------------- oẳn tù tì

class OanTuTiPage extends StatefulWidget {
  final Farm farm;
  const OanTuTiPage(this.farm, {super.key});
  @override
  State<OanTuTiPage> createState() => _OanTuTiPageState();
}

/// 0 búa (rock), 1 bao (paper), 2 kéo (scissors).
const rpsIcons = ['✊', '✋', '✌️'];
const rpsNames = ['Búa', 'Bao', 'Kéo'];

/// 1 if [a] beats [b], -1 if it loses, 0 for the same.
int rpsBeats(int a, int b) => a == b ? 0 : ((a - b + 3) % 3 == 1 ? 1 : -1);

class _OanTuTiPageState extends State<OanTuTiPage> {
  final rng = math.Random();
  int me = 0, cpu = 0;
  int? myHand, cpuHand;
  String chant = 'Chọn búa, bao hay kéo';
  bool busy = false;

  Future<void> _throw(int hand) async {
    setState(() {
      busy = true;
      myHand = null;
      cpuHand = null;
    });
    for (final w in ['Oẳn...', 'Oẳn... tù...', 'Oẳn... tù... tì!']) {
      setState(() => chant = w);
      SoundService.instance.play('tap');
      await Future<void>.delayed(const Duration(milliseconds: 380));
      if (!mounted) return;
    }
    final c = rng.nextInt(3);
    final r = rpsBeats(hand, c);
    setState(() {
      myHand = hand;
      cpuHand = c;
      if (r > 0) me++;
      if (r < 0) cpu++;
      chant = r == 0 ? 'Hòa, ra lại!' : (r > 0 ? 'Bạn thắng ván này!' : 'Máy thắng ván này!');
      busy = false;
    });
    if (me < 2 && cpu < 2) return;
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    final again = await _finish(context, widget.farm, 'rps', me >= 2 ? 1 : 0,
        me >= 2 ? '🎉 Bạn thắng $me–$cpu!' : 'Máy thắng $cpu–$me');
    if (!mounted) return;
    if (!again) return Navigator.of(context).pop();
    setState(() {
      me = cpu = 0;
      myHand = cpuHand = null;
      chant = 'Chọn búa, bao hay kéo';
    });
  }

  @override
  Widget build(BuildContext context) => _GameScaffold(
        title: '✊ Oẳn tù tì',
        playing: me + cpu > 0,
        child: Column(children: [
          const SizedBox(height: 12),
          Text('Bạn $me – $cpu Máy',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: brown)),
          const Text('Ai thắng 2 ván trước thì thắng', style: TextStyle(color: brownLight, fontSize: 13)),
          const Spacer(),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _hand('Máy', cpuHand),
            _hand('Bạn', myHand),
          ]),
          const SizedBox(height: 20),
          Text(chant, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFFD84315))),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              for (var i = 0; i < 3; i++)
                GestureDetector(
                  onTap: busy || me >= 2 || cpu >= 2 ? null : () => _throw(i),
                  child: Container(
                    width: 92,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: cardDeco(),
                    child: Column(children: [
                      Text(rpsIcons[i], style: const TextStyle(fontSize: 40)),
                      Text(rpsNames[i], style: const TextStyle(fontWeight: FontWeight.w900, color: brown, fontSize: 15)),
                    ]),
                  ),
                ),
            ]),
          ),
        ]),
      );

  Widget _hand(String who, int? h) => Column(children: [
        Text(who, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: brownLight)),
        const SizedBox(height: 6),
        Container(
          width: 110,
          height: 110,
          alignment: Alignment.center,
          decoration: cardDeco(color: const Color(0xFFFFF0C9)),
          child: Text(h == null ? (busy ? '✊' : '❔') : rpsIcons[h], style: const TextStyle(fontSize: 56)),
        ),
      ]);
}

// --------------------------------------------------------------- nhảy dây

class NhayDayPage extends StatefulWidget {
  final Farm farm;
  const NhayDayPage(this.farm, {super.key});
  @override
  State<NhayDayPage> createState() => _NhayDayPageState();
}

/// Nhảy dây timing: the rope turns once a [period] (starting at [startPeriod],
/// a little faster after every jump, down to [minPeriod]) and passes under
/// the feet when its phase crosses a whole number; a jump keeps the feet up
/// for [air] seconds.
class JumpRope {
  static const startPeriod = 1.15, minPeriod = .55, speedUp = .985, air = .42;

  double phase = -.8; // a little lead-in before the first pass
  double period = startPeriod;
  double? jumpAt;
  double t = 0;
  int jumps = 0;
  bool failed = false;

  bool get airborne => jumpAt != null && t - jumpAt! < air;

  /// Height of the jump, 0..1.
  double get lift => airborne ? math.sin(math.pi * (t - jumpAt!) / air) : 0;

  void jump() {
    if (!airborne && !failed) jumpAt = t;
  }

  /// Moves time on by [dt] seconds; false once the rope has caught the feet.
  bool tick(double dt) {
    if (failed) return false;
    t += dt;
    final before = phase;
    phase += dt / period;
    if (phase.floor() > before.floor()) {
      // the rope passes under the feet
      if (!airborne) {
        failed = true;
        return false;
      }
      jumps++;
      period = math.max(minPeriod, period * speedUp);
    }
    return true;
  }
}

class _NhayDayPageState extends State<NhayDayPage> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  JumpRope? rope;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _start() {
    setState(() => rope = JumpRope());
    _last = Duration.zero;
    _ticker.start();
  }

  void _onTick(Duration d) {
    final r = rope;
    if (r == null) return;
    final dt = _last == Duration.zero ? 0.0 : (d - _last).inMicroseconds / 1e6;
    _last = d;
    final before = r.jumps;
    final ok = r.tick(math.min(dt, .05));
    if (r.jumps > before) SoundService.instance.play('tap');
    setState(() {});
    if (!ok) {
      _ticker.stop();
      _end(r.jumps);
    }
  }

  Future<void> _end(int jumps) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    final best = widget.farm.stats['hoi_jump_best'] ?? 0;
    final again = await _finish(context, widget.farm, 'jump', jumps,
        jumps > best && jumps > 0 ? '🎉 Kỷ lục mới: $jumps lần!' : 'Bạn nhảy được $jumps lần');
    if (!mounted) return;
    if (!again) return Navigator.of(context).pop();
    _start();
  }

  @override
  Widget build(BuildContext context) {
    final r = rope;
    return _GameScaffold(
      title: '🪢 Nhảy dây',
      playing: r != null && !r.failed && r.jumps > 0,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) {
          if (r == null) return _start();
          r.jump();
        },
        child: Column(children: [
          const SizedBox(height: 10),
          Text(r == null ? 'Kỷ lục: ${widget.farm.stats['hoi_jump_best'] ?? 0} lần' : '${r.jumps} lần',
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: brown)),
          Expanded(child: CustomPaint(painter: _RopePainter(r), size: Size.infinite)),
          Padding(
            padding: const EdgeInsets.only(bottom: 28),
            child: Text(
              r == null ? 'Chạm để bắt đầu. Chạm đúng lúc dây sắp chạm đất để nhảy qua.' : 'Chạm màn hình để nhảy!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: brownLight),
            ),
          ),
        ]),
      ),
    );
  }
}

class _RopePainter extends CustomPainter {
  final JumpRope? r;
  _RopePainter(this.r);

  void _emoji(Canvas c, String e, Offset bottomCenter, double size) {
    final tp = TextPainter(text: TextSpan(text: e, style: TextStyle(fontSize: size)), textDirection: TextDirection.ltr)
      ..layout();
    tp.paint(c, bottomCenter - Offset(tp.width / 2, tp.height));
  }

  @override
  void paint(Canvas c, Size s) {
    final ground = s.height * .78;
    final cx = s.width / 2;
    final span = math.min(s.width * .38, 170.0);
    c.drawRect(Rect.fromLTWH(0, ground, s.width, s.height - ground), Paint()..color = const Color(0xFF9CCC65));
    c.drawLine(Offset(0, ground), Offset(s.width, ground), Paint()
      ..color = const Color(0xFF7CB342)
      ..strokeWidth = 3);
    final hands = ground - 62;
    final theta = 2 * math.pi * (r?.phase ?? .5);
    final d = 62 * math.cos(theta);
    final a = Offset(cx - span + 22, hands);
    final b = Offset(cx + span - 22, hands);
    final path = Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(cx, hands + 2 * d, b.dx, b.dy);
    final ropePaint = Paint()
      ..color = const Color(0xFFD84315)
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final front = math.sin(theta) > 0;
    if (!front) c.drawPath(path, ropePaint);
    _emoji(c, '👧', Offset(cx - span, ground), 54);
    _emoji(c, '👦', Offset(cx + span, ground), 54);
    final lift = (r?.lift ?? 0) * 46;
    _emoji(c, r?.failed == true ? '😵' : '🧒', Offset(cx, ground - lift), 58);
    if (front) c.drawPath(path, ropePaint);
  }

  @override
  bool shouldRepaint(_RopePainter old) => true;
}
