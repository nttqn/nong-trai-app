// 🌗 Mùa vụ (cấp 60+): this season's theme, points and six milestones.
// The rules are in core/farm_mua_vu.dart.

import 'package:flutter/material.dart';

import '../core/defs.dart';
import '../core/farm.dart';
import 'sheets.dart' show Report;
import 'widgets.dart';

class MuaVuSheet extends StatefulWidget {
  final Farm farm;
  final Report report;
  const MuaVuSheet(this.farm, this.report, {super.key});
  @override
  State<MuaVuSheet> createState() => _MuaVuSheetState();
}

class _MuaVuSheetState extends State<MuaVuSheet> {
  Farm get f => widget.farm;

  @override
  Widget build(BuildContext context) {
    if (f.muaVuOpen) f.rollMuaVu();
    final t = f.muaVu;
    final next = muaVuOf(f.muaVuNow + 1);
    return Column(children: [
      SheetHeader('${t.icon} ${t.name}', trailing: Coin(f.coins, size: 15)),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(12, 4, 12, 12), children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: cardDeco(color: const Color(0xFFFFF3E0)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  f.muaVuOpen
                      ? 'Mỗi mùa vụ kéo dài $muaVuWeeks tuần, cả làng cùng một mùa. ${t.desc} '
                          'Điểm tính cùng lúc với sự kiện tuần.'
                      : 'Mùa vụ mở từ cấp ${FarmMuaVu.openLevel}: mỗi $muaVuWeeks tuần một mùa, '
                          'đạt mốc nhận xu, Vé Xong ngay và một món trang trí chỉ có ở mùa đó.',
                  style: const TextStyle(color: brown, fontSize: 13, height: 1.35)),
              const SizedBox(height: 6),
              Ticking(const Duration(seconds: 1), builder: (_) {
                return Text('⏳ Mùa này còn ${fmtTime(f.muaVuEndsIn)} · mùa sau: ${next.icon} ${next.name}',
                    style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFE65100)));
              }),
              if (f.muaVuOpen) ...[
                const SizedBox(height: 8),
                Text('Điểm mùa này: ${fmtNum(f.muaVuPts)}',
                    style: const TextStyle(fontWeight: FontWeight.w900, color: brown, fontSize: 16)),
              ],
            ]),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < t.targets.length; i++) _tier(t, i),
        ]),
      ),
    ]);
  }

  Widget _tier(MuaVu t, int i) {
    final done = i < f.muaVuClaimed;
    final reached = f.muaVuOpen && f.muaVuPts >= t.targets[i];
    final claimable = !done && reached && i == f.muaVuClaimed;
    final last = i == t.targets.length - 1;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: done ? const Color(0xFFEFF5E4) : (claimable ? const Color(0xFFFFF6D6) : Colors.white),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: done ? const Color(0xFFB5D69A) : const Color(0xFFE0B97A), width: 1.5),
      ),
      child: Row(children: [
        SizedBox(
          width: 34,
          child: Text('${i + 1}', textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFFE65100))),
        ),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${fmtNum(t.targets[i])} điểm',
                style: const TextStyle(fontWeight: FontWeight.w900, color: brown, fontSize: 14)),
            const SizedBox(height: 2),
            Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Coin(muaVuCoins(i, f.level), size: 13),
              Text('🎟️ ${muaVuTickets[i]}', style: const TextStyle(fontWeight: FontWeight.w800, color: brown, fontSize: 12.5)),
              if (last)
                Text('🎁 ${bdef(t.deco).name}',
                    style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFFC62828), fontSize: 12.5)),
            ]),
            if (!done && !reached && f.muaVuOpen)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (f.muaVuPts / t.targets[i]).clamp(0, 1).toDouble(),
                    minHeight: 5,
                    color: const Color(0xFFFB8C00),
                    backgroundColor: const Color(0x22000000),
                  ),
                ),
              ),
          ]),
        ),
        if (done)
          const Text('✅', style: TextStyle(fontSize: 20))
        else
          PillButton('Nhận',
              dense: true,
              onTap: claimable
                  ? () {
                      widget.report(f.claimMuaVu(), ok: 'Đã nhận quà mốc ${i + 1}');
                      setState(() {});
                    }
                  : null),
      ]),
    );
  }
}
