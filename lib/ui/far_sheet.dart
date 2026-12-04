// ⛵ Bến đò: what the cù lao across the river is, building the landing,
// crossing, and the first errands there (core/farm_far.dart).

import 'package:flutter/material.dart';

import '../core/farm.dart';
import 'sheets.dart' show Report;
import 'widgets.dart';

class FarSheet extends StatefulWidget {
  final Farm farm;
  final Report report;

  /// Closes the sheet and crosses the river.
  final VoidCallback onCross;
  const FarSheet(this.farm, this.report, this.onCross, {super.key});
  @override
  State<FarSheet> createState() => _FarSheetState();
}

class _FarSheetState extends State<FarSheet> {
  Farm get f => widget.farm;

  @override
  Widget build(BuildContext context) => Column(children: [
        SheetHeader('⛵ Cù lao bên sông', trailing: Coin(f.coins, size: 15)),
        Expanded(
          child: ListView(padding: const EdgeInsets.fromLTRB(12, 4, 12, 12), children: f.farOpen ? _open() : _closed()),
        ),
      ]);

  Widget _note(String s) => Container(
        padding: const EdgeInsets.all(12),
        decoration: cardDeco(color: const Color(0xFFE3F0F7)),
        child: Text(s, style: const TextStyle(color: brown, fontSize: 13, height: 1.35)),
      );

  List<Widget> _closed() {
    final low = f.level < farOpenLevel;
    return [
      _note('Bên kia sông có một cù lao đất phù sa còn hoang. Dựng Bến đò, chú Tám sẽ chở bạn sang.\n\n'
          '• Được tặng mảnh đất đầu tiên và 2 cây chôm chôm\n'
          '• Cây ăn quả trên cù lao ra quả nhanh hơn ${(farTreeSpeed * 100).round()}%\n'
          '• Sen, chôm chôm, thanh long, măng cụt, sầu riêng, bè cá, Lò kẹo và Bếp miệt vườn chỉ có ở cù lao\n'
          '• Kho, xu và đơn hàng dùng chung hai bờ'),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: cardDeco(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Dựng Bến đò', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: brown)),
          const SizedBox(height: 6),
          Text(low ? '🔒 Cần đạt cấp $farOpenLevel' : 'Cấp $farOpenLevel ✓',
              style: TextStyle(fontWeight: FontWeight.w800, color: low ? red : greenDark)),
          const SizedBox(height: 6),
          Coin(farOpenCoins, size: 15, color: f.coins >= farOpenCoins ? brown : red),
          const SizedBox(height: 8),
          Wrap(runSpacing: 6, children: [
            for (final e in farOpenGoods.entries) NeedChip(e.key, e.value, f.countOf(e.key), size: 36),
          ]),
          const SizedBox(height: 10),
          Center(
            child: PillButton('⛵ Dựng Bến đò', onTap: () {
              final err = f.openFar();
              widget.report(err, ok: 'Bến đò đã xong! Chú Tám đang chờ bạn');
              setState(() {});
            }),
          ),
        ]),
      ),
    ];
  }

  List<Widget> _open() {
    final n = f.otherReady, away = f.land == 1;
    return [
      Center(
        child: PillButton(
            '${away ? '🏡 Về bờ nhà' : '⛵ Sang cù lao'}${n > 0 ? ' ($n)' : ''}',
            onTap: widget.onCross),
      ),
      const SizedBox(height: 10),
      _note('Đất cù lao: ${f.farLots.length}/${farLotsPerSide * farLotsPerSide} mảnh. '
          'Cây ăn quả ở đây ra quả nhanh hơn ${(farTreeSpeed * 100).round()}%. Bè cá thả trên con rạch giữa cù lao (tối đa $raftMax bè). '
          'Hàng xóm chưa sang được, nên không lo hái trộm.'),
      const SizedBox(height: 10),
      const Text('Việc ở cù lao', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: brown)),
      const SizedBox(height: 6),
      for (var i = 0; i < farTasks.length; i++) _task(i),
    ];
  }

  Widget _task(int i) {
    final t = farTasks[i];
    final got = f.farClaimed.contains(i), done = f.farTaskDone(i), locked = f.level < t.level;
    final have = (f.stats[t.key] ?? 0).clamp(0, t.target);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      decoration: cardDeco(color: got ? const Color(0xFFEFF5E4) : Colors.white),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${t.text} ($have/${t.target})', style: const TextStyle(fontWeight: FontWeight.w800, color: brown)),
            const SizedBox(height: 3),
            Wrap(spacing: 8, children: [
              Coin(t.coins, size: 12),
              Text('⭐ ${t.xp}', style: const TextStyle(fontSize: 12, color: Color(0xFF1E88E5), fontWeight: FontWeight.w800)),
            ]),
          ]),
        ),
        if (got)
          const Text('✅', style: TextStyle(fontSize: 20))
        else if (locked)
          Text('🔒 Cấp ${t.level}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: red))
        else
          PillButton('Nhận', dense: true, color: done ? gold : brownLight, onTap: done
              ? () {
                  if (f.claimFarTask(i)) widget.report(null, ok: '+${fmtNum(t.coins)} xu, +${t.xp} kinh nghiệm');
                  setState(() {});
                }
              : null),
      ]),
    );
  }
}
