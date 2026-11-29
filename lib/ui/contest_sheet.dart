// 🏅 Hội thi nông sản: this week's contest, the farm's best specimen, and
// the weekly board (services/week_board.dart, board 2). The rules are in
// core/farm_contest.dart.

import 'package:flutter/material.dart';

import '../core/farm.dart';
import '../core/weekly.dart';
import '../services/week_board.dart';
import 'board_view.dart';
import 'sheets.dart' show Report;
import 'week_sheet.dart' show fmtDays;
import 'widgets.dart';

class ContestSheet extends StatefulWidget {
  final Farm farm;
  final Report report;
  const ContestSheet(this.farm, this.report, {super.key});
  @override
  State<ContestSheet> createState() => _ContestSheetState();
}

class _ContestSheetState extends State<ContestSheet> {
  Farm get f => widget.farm;

  @override
  Widget build(BuildContext context) {
    f.rollContest();
    final c = f.contest;
    final next = contestOf(weekKeyOf(weekEndMs(f.now()) + 3600000));
    final best = f.contestBestNow;
    final lucky = f.luckyNow;
    return Column(children: [
      SheetHeader('🏅 Hội thi nông sản', trailing: Coin(f.coins, size: 15)),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(12, 0, 12, 16), children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: cardDeco(color: const Color(0xFFFFF0C9)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${c.icon} Tuần này thi: ${c.name}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: brown)),
              const SizedBox(height: 4),
              Text(
                  'Thu hoạch ${c.source.toLowerCase()} thỉnh thoảng được một ${c.unit == 'hạt' ? 'bông' : 'món'} đem đi thi. '
                  'Món to nhất trong tuần là điểm của bạn. Mỗi ngày tính tối đa ${FarmContest.contestPerDay} món dự thi.',
                  style: const TextStyle(color: brown, fontSize: 13, height: 1.35)),
              const SizedBox(height: 8),
              if (!f.contestCanEnter)
                Text('🔒 Cần đạt cấp ${c.level} để trồng ${c.source.toLowerCase()} và dự thi tuần này.',
                    style: const TextStyle(color: red, fontWeight: FontWeight.w800))
              else ...[
                Row(children: [
                  Expanded(
                    child: Text(best > 0 ? 'Kỷ lục của bạn: ${c.fmt(best)}' : 'Chưa có món dự thi nào',
                        style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900, color: Color(0xFFD84315))),
                  ),
                  Ticking(const Duration(minutes: 1),
                      builder: (_) => Text('Còn ${fmtDays(weekEndMs(f.now()) - f.now())}',
                          style: const TextStyle(fontSize: 12.5, color: brownLight, fontWeight: FontWeight.w800))),
                ]),
                const SizedBox(height: 2),
                Text('Hôm nay còn tính ${f.contestLeftToday}/${FarmContest.contestPerDay} món',
                    style: const TextStyle(fontSize: 12.5, color: brownLight, fontWeight: FontWeight.w700)),
              ],
              const SizedBox(height: 6),
              Text(
                  lucky
                      ? '✨ Đang giờ hoàng đạo: món dự thi to hơn!'
                      : '✨ Giờ hoàng đạo hôm nay: ${f.luckyToday}, món dự thi ra to hơn.',
                  style: TextStyle(
                      fontSize: 12.5, color: lucky ? const Color(0xFFB26A00) : brownLight, fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text('Tuần sau: ${next.icon} ${next.name}', style: const TextStyle(fontSize: 12, color: brownLight)),
            ]),
          ),
          const SizedBox(height: 10),
          RankPrizeList(f),
          const SizedBox(height: 10),
          const Text('🏆 Bảng xếp hạng hội thi', style: TextStyle(fontWeight: FontWeight.w900, color: brown, fontSize: 15.5)),
          const SizedBox(height: 4),
          BoardList(f, WeekBoard.contest, firstHint: 'Có món dự thi đầu tiên để có tên trên bảng.'),
        ]),
      ),
    ]);
  }
}
