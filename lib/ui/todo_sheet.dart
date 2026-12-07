// Việc nhà: what wants doing now on both banks, what comes next, and how
// many of each building there are against the limit. A line closes the
// sheet with its place, and the farm screen flies the camera there.

import 'package:flutter/material.dart';

import '../core/farm.dart';
import 'widgets.dart';

class TodoSheet extends StatelessWidget {
  final Farm farm;
  const TodoSheet(this.farm, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      const SheetHeader('📋 Việc nhà'),
      Expanded(
        child: Ticking(const Duration(seconds: 1), builder: (context) {
          final now = farm.todoNow, next = farm.todoNext, tally = farm.buildTally;
          return ListView(padding: const EdgeInsets.fromLTRB(12, 0, 12, 16), children: [
            _title('Cần làm'),
            if (now.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: Text('Xong hết việc rồi, nghỉ tay uống bát nước chè!',
                    style: TextStyle(fontSize: 13, color: brownLight, fontWeight: FontWeight.w700)),
              ),
            for (final l in now) _line(context, l, null),
            if (next.isNotEmpty) ...[
              _title('Sắp xong'),
              for (final l in next) _line(context, l, fmtTime(l.at! - farm.now())),
            ],
            _title('Công trình'),
            Wrap(spacing: 6, runSpacing: 6, children: [for (final t in tally) _tally(t)]),
          ]);
        }),
      ),
    ]);
  }

  Widget _title(String s) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 12, 2, 6),
        child: Text(s, style: const TextStyle(fontWeight: FontWeight.w900, color: brown, fontSize: 15)),
      );

  Widget _line(BuildContext context, TodoLine l, String? left) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: GestureDetector(
        onTap: l.obj == null ? null : () => Navigator.pop(context, l.obj),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: cardDeco(color: l.urgent ? const Color(0xFFFFEBE5) : Colors.white),
          child: Row(children: [
            Text(l.icon, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(l.text,
                  style: TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w800, color: l.urgent ? red : brown)),
            ),
            if (left != null)
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Text(left, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: greenDark)),
              ),
            if (l.obj != null)
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(l.far ? '⛵' : '📍', style: const TextStyle(fontSize: 14)),
              ),
          ]),
        ),
      ),
    );
  }

  Widget _tally(BuildTally t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: cardDeco(color: t.full ? const Color(0xFFE8F5E1) : Colors.white),
        child: Text(
          '${t.icon} ${t.name}: ${t.have}${t.max == null ? '' : '/${t.max}'}${t.full ? ' · đủ' : ''}',
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: t.full ? greenDark : brown),
        ),
      );
}
