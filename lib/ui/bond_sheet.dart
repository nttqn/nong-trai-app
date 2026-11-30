// ❤️ Tình làng nghĩa xóm: who is at the door today, the twelve villagers
// with their hearts, and each one's page (likes, help, stories). Rules in
// core/farm_bond.dart, stories in core/bond.dart.

import 'package:flutter/material.dart';

import '../core/bond.dart';
import '../core/defs.dart';
import '../core/farm.dart';
import '../render/sprites.dart';
import 'sheets.dart' show Report;
import 'widgets.dart';

/// A villager's portrait (assets/sprites/nv_{id}.png), or an emoji.
class Portrait extends StatelessWidget {
  final Villager v;
  final double size;
  const Portrait(this.v, {super.key, this.size = 52});

  /// Pictures are enlarged a little; this keeps off-centre faces in the middle.
  static const _faceX = {
    'anh_hai': .8, 'ba_tu': .2, 'chi_ba': .5, 'chu_bay': .8, 'co_hoa': .4, 'co_lan': .5,
    'ong_sau': .6, 'truong_thon': -1.0,
  };

  @override
  Widget build(BuildContext context) {
    final img = Sprites.image('nv_${v.id}');
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(color: Color(0xFFFFE9B8), shape: BoxShape.circle),
      foregroundDecoration:
          BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFFD9B97A), width: 2)),
      child: img != null
          ? Transform.scale(
              scale: 1.25,
              alignment: Alignment(_faceX[v.id] ?? 0, -1),
              child: RawImage(
                  image: img,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  filterQuality: FilterQuality.medium),
            )
          : Text(v.icon, style: TextStyle(fontSize: size * .56)),
    );
  }
}

class HeartRow extends StatelessWidget {
  final int n;
  final double size;
  const HeartRow(this.n, {super.key, this.size = 15});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < FarmBond.hearts.length; i++)
          Icon(i < n ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              size: size, color: i < n ? const Color(0xFFE53935) : const Color(0xFFC9B48C)),
      ]);
}

class BondSheet extends StatefulWidget {
  final Farm farm;
  final Report report;
  const BondSheet(this.farm, this.report, {super.key});
  @override
  State<BondSheet> createState() => _BondSheetState();
}

class _BondSheetState extends State<BondSheet> {
  Farm get f => widget.farm;

  @override
  Widget build(BuildContext context) {
    final call = f.caller;
    return Column(children: [
      SheetHeader('❤️ Tình làng nghĩa xóm', trailing: Coin(f.coins, size: 15)),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(12, 4, 12, 12), children: [
          if (call != null) _callerCard(call),
          Container(
            padding: const EdgeInsets.all(10),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: cardDeco(color: const Color(0xFFFFF0C9)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Giao đơn và biếu món bà con thích để thêm thân thiết. Đủ tim được nghe chuyện, nhận quà; '
                  'từ 3 tim bà con giúp nhà mình lâu dài.',
                  style: TextStyle(color: brown, fontSize: 12.5, height: 1.35)),
              const SizedBox(height: 4),
              Text('❤️ ${f.bondTotal}/${villagerList.length * FarmBond.hearts.length} · 🎁 Hôm nay còn ${f.giftsLeft}/${FarmBond.giftsPerDay} lượt biếu quà',
                  style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFD84315), fontSize: 13)),
            ]),
          ),
          for (final v in villagerList) _card(v),
        ]),
      ),
    ]);
  }

  Widget _callerCard(Caller c) {
    final have = f.countOf(c.item);
    final (p, x) = f.callerPay(c);
    final ok = c.brings || have >= c.qty;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6D6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: gold, width: 2),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Portrait(c.v, size: 56),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('👋 ${c.v.name} ghé nhà chơi', style: const TextStyle(fontWeight: FontWeight.w900, color: brown, fontSize: 15)),
              const SizedBox(height: 2),
              Text('"${c.brings ? c.v.bring : c.v.ask}"', style: const TextStyle(color: brown, fontSize: 13, height: 1.3)),
            ]),
          ),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          if (c.brings) ...[
            ItemIcon(c.item, size: 34),
            const SizedBox(width: 6),
            Expanded(
              child: Text('Biếu ${c.qty} ${item(c.item).name.toLowerCase()}',
                  style: const TextStyle(fontWeight: FontWeight.w800, color: greenDark)),
            ),
          ] else ...[
            NeedChip(c.item, c.qty, have, size: 34),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Xin ${c.qty} ${item(c.item).name.toLowerCase()}',
                    style: const TextStyle(fontWeight: FontWeight.w800, color: brown, fontSize: 13)),
                Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Coin(p, size: 12.5),
                  Text('⭐ $x', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Color(0xFF1E88E5))),
                  const Text('❤️ +${FarmBond.ptsAsked}', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: red)),
                ]),
              ]),
            ),
          ],
        ]),
        const SizedBox(height: 6),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          if (!c.brings)
            TextButton(
              onPressed: () {
                f.dismissCaller();
                setState(() {});
              },
              child: const Text('Hẹn lần khác', style: TextStyle(color: brownLight)),
            ),
          const SizedBox(width: 6),
          PillButton(c.brings ? 'Nhận và cảm ơn' : 'Biếu luôn',
              onTap: ok
                  ? () {
                      final err = f.answerCaller();
                      widget.report(err,
                          ok: c.brings
                              ? '🎁 ${c.v.name} biếu ${c.qty} ${item(c.item).name.toLowerCase()}'
                              : '${c.v.name} cảm ơn: +${fmtNum(p)} xu, +$x kinh nghiệm');
                      setState(() {});
                    }
                  : null),
        ]),
      ]),
    );
  }

  Widget _card(Villager v) {
    final h = f.bondHearts(v);
    final ready = f.bondReady(v);
    return GestureDetector(
      onTap: () => _open(v),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        decoration: cardDeco(color: ready ? const Color(0xFFFFECEC) : Colors.white),
        child: Row(children: [
          Portrait(v),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(v.name, style: const TextStyle(fontWeight: FontWeight.w900, color: brown, fontSize: 15)),
              Text(v.job, style: const TextStyle(color: brownLight, fontSize: 12)),
              const SizedBox(height: 2),
              Wrap(spacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                HeartRow(h),
                Text(h >= 5 ? 'Thân như ruột thịt' : '${f.bondPts(v)}/${FarmBond.hearts[h]}',
                    style: const TextStyle(fontSize: 11.5, color: brownLight, fontWeight: FontWeight.w700)),
              ]),
              if (h >= 3)
                Text(v.perkLine(h), style: const TextStyle(fontSize: 11.5, color: greenDark, fontWeight: FontWeight.w700)),
            ]),
          ),
          if (ready)
            const Text('📖 Chuyện\nmới', textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFFD84315)))
          else if (f.giftBlocked(v) == null && v.likes.any((id) => f.canGift(v, id) == null))
            const Text('🎁', style: TextStyle(fontSize: 20))
          else
            const Icon(Icons.chevron_right_rounded, color: brownLight),
        ]),
      ),
    );
  }

  Future<void> _open(Villager v) async {
    await showFarmSheet<void>(context, (_) => VillagerSheet(f, v, widget.report), height: .86);
    if (mounted) setState(() {});
  }
}

class VillagerSheet extends StatefulWidget {
  final Farm farm;
  final Villager v;
  final Report report;
  const VillagerSheet(this.farm, this.v, this.report, {super.key});
  @override
  State<VillagerSheet> createState() => _VillagerSheetState();
}

class _VillagerSheetState extends State<VillagerSheet> {
  Farm get f => widget.farm;
  Villager get v => widget.v;

  void _say(String? err, {String? ok}) {
    widget.report(err, ok: ok);
    if (mounted) setState(() {});
  }

  Future<void> _hear() async {
    final h = f.claimHeart(v);
    if (h == 0) return;
    setState(() {});
    final (c, x, t) = f.heartReward(h);
    await showDialog<void>(
      context: context,
      builder: (d) => AlertDialog(
        backgroundColor: cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(mainAxisSize: MainAxisSize.min, children: [
          Portrait(v, size: 72),
          const SizedBox(height: 6),
          Text(v.name, style: const TextStyle(fontWeight: FontWeight.w900, color: brown)),
          HeartRow(h, size: 18),
        ]),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(v.stories[h - 1], style: const TextStyle(color: brown, height: 1.45, fontSize: 14.5)),
            const SizedBox(height: 10),
            Wrap(alignment: WrapAlignment.center, spacing: 10, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Coin(c, size: 14),
              Text('⭐ ${fmtNum(x)}', style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF1E88E5))),
              if (t > 0) Text('⚡ $t Vé Xong ngay', style: const TextStyle(fontWeight: FontWeight.w800, color: brown)),
            ]),
            if (h == 3 || h == 5)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('🤝 ${v.name} giúp nhà mình: ${v.perkLine(h)}',
                    textAlign: TextAlign.center, style: const TextStyle(color: greenDark, fontWeight: FontWeight.w800)),
              ),
          ]),
        ),
        actions: [Center(child: PillButton('Cảm ơn!', onTap: () => Navigator.pop(d)))],
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final h = f.bondHearts(v), got = f.bondClaimed(v);
    final blocked = f.giftBlocked(v);
    return Column(children: [
      SheetHeader(v.name),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(12, 0, 12, 14), children: [
          Row(children: [
            Portrait(v, size: 76),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(v.job, style: const TextStyle(color: brownLight, fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                HeartRow(h, size: 20),
                const SizedBox(height: 3),
                Text(h >= 5 ? 'Thân như ruột thịt' : 'Thân thiết ${f.bondPts(v)}/${FarmBond.hearts[h]}',
                    style: const TextStyle(color: brown, fontWeight: FontWeight.w800, fontSize: 12.5)),
              ]),
            ),
          ]),
          const SizedBox(height: 10),
          if (f.bondReady(v))
            Center(child: PillButton('📖 Nghe chuyện, nhận quà', color: const Color(0xFFE65100), onTap: _hear)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: cardDeco(color: h >= 3 ? const Color(0xFFEFF5E4) : const Color(0xFFF1EADA)),
            child: Text(
                h >= 5
                    ? '🤝 Đang giúp: ${v.perkLine(h)}'
                    : h >= 3
                        ? '🤝 Đang giúp: ${v.perkLine(h)} (5 tim: ${v.pct * 2}%)'
                        : '🔒 Từ 3 tim: ${v.perkLine(3)} (5 tim: ${v.pct * 2}%)',
                style: TextStyle(color: h >= 3 ? greenDark : brownLight, fontWeight: FontWeight.w800, fontSize: 13)),
          ),
          const SizedBox(height: 12),
          const Text('🎁 Món ưa thích', style: TextStyle(fontWeight: FontWeight.w900, color: brown, fontSize: 15)),
          Text(blocked ?? 'Biếu một món được ❤️ +${FarmBond.ptsGift}. Hôm nay còn ${f.giftsLeft} lượt.',
              style: const TextStyle(color: brownLight, fontSize: 12.5)),
          const SizedBox(height: 6),
          for (final id in v.likes) _like(id, blocked == null),
          const SizedBox(height: 12),
          const Text('📖 Chuyện kể', style: TextStyle(fontWeight: FontWeight.w900, color: brown, fontSize: 15)),
          const SizedBox(height: 6),
          for (var i = 0; i < v.stories.length; i++)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              width: double.infinity,
              decoration: cardDeco(color: i < got ? Colors.white : const Color(0xFFF1EADA)),
              child: Text(i < got ? v.stories[i] : '🔒 ${i + 1} tim (${FarmBond.hearts[i]} điểm thân thiết)',
                  style: TextStyle(color: i < got ? brown : brownLight, height: 1.4, fontSize: 13.5)),
            ),
        ]),
      ),
    ]);
  }

  Widget _like(String id, bool open) {
    final need = f.likeQty(id), have = f.countOf(id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(children: [
        NeedChip(id, need, have, size: 32),
        Expanded(
          child: Text('$need × ${item(id).name}',
              style: const TextStyle(fontWeight: FontWeight.w700, color: brown, fontSize: 13.5)),
        ),
        PillButton('Biếu',
            dense: true,
            color: const Color(0xFFD9534F),
            onTap: open && have >= need ? () => _say(f.gift(v, id), ok: '❤️ ${v.name} vui lắm! Thân thiết +${FarmBond.ptsGift}') : null),
      ]),
    );
  }
}
