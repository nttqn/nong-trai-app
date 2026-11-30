// 🎖️ Nông sản OCOP: every product with its stars, how much more it takes
// to the next one, and the rewards waiting. Rules in core/farm_ocop.dart.

import 'package:flutter/material.dart';

import '../core/defs.dart';
import '../core/farm.dart';
import 'sheets.dart' show Report;
import 'widgets.dart';

class OcopSheet extends StatefulWidget {
  final Farm farm;
  final Report report;
  const OcopSheet(this.farm, this.report, {super.key});
  @override
  State<OcopSheet> createState() => _OcopSheetState();
}

class _OcopSheetState extends State<OcopSheet> {
  Farm get f => widget.farm;

  @override
  Widget build(BuildContext context) {
    final ready = f.ocopReady;
    return Column(children: [
      SheetHeader('🎖️ Nông sản OCOP', trailing: Coin(f.coins, size: 15)),
      Expanded(
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: cardDeco(color: const Color(0xFFFFF0C9)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text(
                      'Làm càng nhiều một món, món đó càng lên sao. Mỗi sao: bán đắt hơn 2% (chợ, đơn hàng, thương lái, '
                      'chuyến hàng) và làm ra nhanh hơn 1%. Hàng mua hay hái trộm không được tính.',
                      style: TextStyle(color: brown, fontSize: 13, height: 1.35)),
                  const SizedBox(height: 8),
                  Text('⭐ ${f.ocopTotal} sao · 🎖️ ${f.ocopTop}/${ocopItems.length} món 5 sao',
                      style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFD84315), fontSize: 15)),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: PillButton(ready > 0 ? 'Nhận thưởng $ready sao' : 'Chưa có thưởng mới',
                        color: gold,
                        onTap: ready > 0
                            ? () {
                                final (n, c, x) = f.claimOcop();
                                widget.report(null, ok: '🎖️ $n sao: +${fmtNum(c)} xu, +${fmtNum(x)} kinh nghiệm');
                                setState(() {});
                              }
                            : null),
                  ),
                ]),
              ),
            ),
          ),
          for (final k in OcopKind.values) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                child: Text(ocopKindNames[k]!, style: const TextStyle(fontWeight: FontWeight.w900, color: brown, fontSize: 15.5)),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 116, mainAxisSpacing: 8, crossAxisSpacing: 8, mainAxisExtent: 128),
                delegate: SliverChildListDelegate([
                  for (final e in ocopItems.entries)
                    if (e.value.$1 == k) _tile(e.key, e.value.$2),
                ]),
              ),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
        ]),
      ),
    ]);
  }

  Widget _tile(String id, List<int> steps) {
    final s = f.ocopStars(id), n = f.made(id);
    final top = s >= FarmOcop.maxStars;
    final from = s == 0 ? 0 : steps[s - 1];
    final p = top ? 1.0 : ((n - from) / (steps[s] - from)).clamp(0.0, 1.0);
    return GestureDetector(
      onTap: () => _detail(id, steps),
      child: Container(
        padding: const EdgeInsets.fromLTRB(6, 7, 6, 6),
        decoration: BoxDecoration(
          color: top ? const Color(0xFFFFF3C4) : (n > 0 ? Colors.white : const Color(0xFFF1EADA)),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: top ? gold : const Color(0xFFD9B97A), width: top ? 3 : 1.5),
        ),
        child: Column(children: [
          Opacity(opacity: n > 0 ? 1 : .45, child: ItemIcon(id, size: 40)),
          const SizedBox(height: 3),
          Expanded(
            child: Center(
              child: Text(item(id).name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11.5, height: 1.1, fontWeight: FontWeight.w800, color: brown)),
            ),
          ),
          OcopStars(s, size: 11, all: true),
          const SizedBox(height: 3),
          if (top)
            const Text('OCOP 5 SAO', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, color: Color(0xFFD84315)))
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: p, minHeight: 6, color: green, backgroundColor: creamDark),
            ),
        ]),
      ),
    );
  }

  void _detail(String id, List<int> steps) {
    final s = f.ocopStars(id), n = f.made(id);
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: cream,
        title: Row(children: [
          ItemIcon(id, size: 38),
          const SizedBox(width: 8),
          Expanded(child: Text(item(id).name, style: const TextStyle(fontWeight: FontWeight.w900, color: brown))),
        ]),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Đã làm ra ${fmtNum(n)}', style: const TextStyle(color: brown, fontWeight: FontWeight.w800)),
            if (s > 0)
              Text('Bán đắt hơn ${(s * FarmOcop.priceStep * 100).round()}%, làm nhanh hơn ${(s * FarmOcop.speedStep * 100).round()}%',
                  style: const TextStyle(color: greenDark, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            for (var k = 1; k <= steps.length; k++)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  OcopStars(k, size: 12),
                  Text('${fmtNum(steps[k - 1])} món', style: TextStyle(color: n >= steps[k - 1] ? greenDark : brownLight, fontWeight: FontWeight.w700)),
                  Coin(FarmOcop.starCoins(id, k), size: 12),
                  Text('⭐ ${FarmOcop.starXp(id, k)}',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF1E88E5), fontWeight: FontWeight.w800)),
                  if (f.ocopClaimed(id) >= k) const Text('✅'),
                ]),
              ),
          ]),
        ),
        actions: [Center(child: PillButton('Đóng', onTap: () => Navigator.pop(c)))],
      ),
    );
  }
}
