// 🛶 Chợ nổi (cù lao bản C): this session's boats, goods for goods. The
// rules are in core/farm_cho_noi.dart.

import 'package:flutter/material.dart';

import '../core/defs.dart';
import '../core/farm.dart';
import 'sheets.dart' show Report;
import 'widgets.dart';

class ChoNoiSheet extends StatefulWidget {
  final Farm farm;
  final Report report;
  const ChoNoiSheet(this.farm, this.report, {super.key});
  @override
  State<ChoNoiSheet> createState() => _ChoNoiSheetState();
}

class _ChoNoiSheetState extends State<ChoNoiSheet> {
  Farm get f => widget.farm;

  @override
  Widget build(BuildContext context) {
    f.rollChoNoi();
    final open = f.choNoiOpen;
    final count = f.choNoiMonthCount;
    final deco = f.choNoiMonthDeco;
    return Column(children: [
      const SheetHeader('🛶 Chợ nổi cù lao'),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(12, 4, 12, 12), children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: cardDeco(color: const Color(0xFFE3F0F7)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  'Chợ nổi họp trên sông cù lao lúc ${_hours()}. Ở đây đổi hàng lấy hàng, không dùng xu: '
                  'mang hàng nhà làm ra đổi lấy món khác giá trị hơn. Mỗi ngày có thể đổi được 1 Vé Xong ngay bằng cá bè.',
                  style: const TextStyle(color: brown, fontSize: 13, height: 1.35)),
              const SizedBox(height: 6),
              Ticking(const Duration(seconds: 1), builder: (_) {
                final ms = f.choNoiMs;
                if (ms <= 0 || f.choNoiOpen != open) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) setState(() {});
                  });
                }
                return Text(open ? '⏳ Chợ tan sau ${fmtTime(ms)}' : '🛶 Phiên sau họp sau ${fmtTime(ms)}',
                    style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF1565C0)));
              }),
              const SizedBox(height: 8),
              Text('Tháng này đã đi $count/${FarmChoNoi.monthGoal} phiên (phiên có đổi ít nhất 1 món). '
                  '${count >= FarmChoNoi.monthGoal ? 'Đã nhận quà tháng này 🎁' : 'Đủ ${FarmChoNoi.monthGoal} phiên nhận: ${bdef(deco).name}'}',
                  style: const TextStyle(color: greenDark, fontSize: 12.5, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: (count / FarmChoNoi.monthGoal).clamp(0, 1).toDouble(),
                  minHeight: 7,
                  color: green,
                  backgroundColor: const Color(0x22000000),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 10),
          if (!f.farOpen)
            _note('Dựng Bến đò sang cù lao để đi chợ nổi.')
          else if (!open)
            _note('Sông đang vắng. Chuẩn bị sẵn hàng chờ phiên chợ sau nhé!')
          else if (f.choNoi.isEmpty)
            _note('Phiên này chưa có ghe nào ghé. Nhà mình làm ra thêm nhiều món thì ghe sẽ tới đổi.')
          else
            for (final b in f.choNoi) _boat(b),
        ]),
      ),
    ]);
  }

  String _hours() => [for (final (a, b) in FarmChoNoi.sessions) '${a}h–${b}h'].join(' và ');

  Widget _note(String s) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(s, textAlign: TextAlign.center, style: const TextStyle(color: brownLight, fontWeight: FontWeight.w700)),
      );

  Widget _boat(Barter b) {
    final err = f.canBarter(b);
    final ok = err == null;
    final e = b.give.entries.first;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: b.done ? const Color(0xFFEFF5E4) : (ok ? const Color(0xFFFFF6D6) : const Color(0xFFFFFCF2)),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: b.done ? const Color(0xFFB5D69A) : const Color(0xFF64A5D8), width: 2),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('🛶 ${b.boat}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF1565C0), fontSize: 13)),
        const SizedBox(height: 6),
        Row(children: [
          NeedChip(e.key, e.value, f.countOf(e.key), size: 40),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Text('➜', style: TextStyle(fontSize: 20, color: brown))),
          if (b.ticket)
            const Text('🎟️', style: TextStyle(fontSize: 30))
          else
            ItemIcon(b.get, size: 40),
          const SizedBox(width: 6),
          Expanded(
            child: Text(b.ticket ? '1 Vé Xong ngay' : '${b.getQty} ${item(b.get).name.toLowerCase()}',
                maxLines: 2, style: const TextStyle(fontWeight: FontWeight.w900, color: brown, fontSize: 14)),
          ),
          if (b.done)
            const Text('✅ Đã đổi', style: TextStyle(fontWeight: FontWeight.w800, color: greenDark))
          else
            PillButton('Đổi',
                color: const Color(0xFF1E88E5),
                onTap: ok
                    ? () {
                        final (e, note) = f.barter(b);
                        widget.report(e, ok: note ?? (b.ticket ? '+1 Vé Xong ngay' : '+${b.getQty} ${item(b.get).name.toLowerCase()}'));
                        setState(() {});
                      }
                    : null),
        ]),
        if (!b.done && err != null && !err.startsWith('Chưa đủ'))
          Padding(padding: const EdgeInsets.only(top: 4), child: Text(err, style: const TextStyle(color: red, fontSize: 12))),
      ]),
    );
  }
}
