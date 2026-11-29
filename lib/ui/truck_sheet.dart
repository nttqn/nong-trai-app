// 🚚 Chuyến hàng lên phố: today's truck and its crates, loaded one by one.
// The rules are in core/farm_truck.dart.

import 'package:flutter/material.dart';

import '../core/defs.dart';
import '../core/farm.dart';
import 'sheets.dart' show Report;
import 'widgets.dart';

class TruckSheet extends StatefulWidget {
  final Farm farm;
  final Report report;
  const TruckSheet(this.farm, this.report, {super.key});
  @override
  State<TruckSheet> createState() => _TruckSheetState();
}

class _TruckSheetState extends State<TruckSheet> {
  Farm get f => widget.farm;

  @override
  Widget build(BuildContext context) {
    f.rollTruck();
    final full = f.truckFull;
    final n = f.truck.length, done = f.truckLoaded;
    return Column(children: [
      SheetHeader('🚚 Chuyến hàng lên phố', trailing: Coin(f.coins, size: 15)),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(12, 4, 12, 12), children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: cardDeco(color: full ? const Color(0xFFE8F5E1) : const Color(0xFFFFF0C9)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  full
                      ? 'Xe đã đầy hàng và nổ máy lên phố. Cảm ơn bà con! Sáng mai xe lại về.'
                      : 'Mỗi ngày một chuyến xe tải từ phố về đầu làng lấy hàng. Xếp thùng nào được trả tiền thùng đó; '
                          'xếp đầy cả xe được thưởng thêm.',
                  style: const TextStyle(color: brown, fontSize: 13, height: 1.35)),
              const SizedBox(height: 8),
              Row(children: [
                Text('📦 $done/$n thùng', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFD84315), fontSize: 16)),
                const Spacer(),
                Ticking(const Duration(minutes: 1),
                    builder: (_) => Text('${full ? 'Xe mới sau' : 'Xe đi sau'} ${fmtTime(f.truckNextMs)}',
                        style: const TextStyle(fontSize: 12.5, color: brownLight, fontWeight: FontWeight.w800))),
              ]),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: LinearProgressIndicator(value: n == 0 ? 0 : done / n, minHeight: 8, color: green, backgroundColor: creamDark),
              ),
              const SizedBox(height: 8),
              Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text(full ? '🎉 Đã nhận thưởng đầy xe:' : '🎁 Đầy xe thưởng thêm:',
                    style: const TextStyle(fontSize: 12.5, color: brown, fontWeight: FontWeight.w800)),
                Coin(f.truckBonus, size: 12.5),
                Text('⭐ ${f.truckBonusXp}', style: const TextStyle(fontSize: 12.5, color: Color(0xFF1E88E5), fontWeight: FontWeight.w800)),
                const Text('⚡ ${FarmTruck.truckTickets} Vé Xong ngay',
                    style: TextStyle(fontSize: 12.5, color: brown, fontWeight: FontWeight.w700)),
              ]),
            ]),
          ),
          const SizedBox(height: 10),
          for (final o in f.truck) _crate(o),
        ]),
      ),
    ]);
  }

  Widget _crate(Order o) {
    final loaded = o.waitUntil < 0;
    final e = o.need.entries.first;
    final have = f.countOf(e.key);
    final ok = !loaded && have >= e.value;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: loaded ? const Color(0xFFEFF5E4) : (ok ? const Color(0xFFFFF6D6) : const Color(0xFFFFFCF2)),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: loaded ? const Color(0xFFB5D69A) : const Color(0xFFC8A165), width: 2),
      ),
      child: Row(children: [
        NeedChip(e.key, e.value, have, size: 38),
        const SizedBox(width: 6),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${e.value} ${item(e.key).name.toLowerCase()}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w900, color: brown, fontSize: 14.5)),
            const SizedBox(height: 2),
            Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
              Coin(o.coins, size: 13.5),
              Text('⭐ ${o.xp}', style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF1E88E5))),
            ]),
          ]),
        ),
        if (loaded)
          const Text('✅ Đã xếp', style: TextStyle(fontWeight: FontWeight.w800, color: greenDark))
        else
          PillButton('Xếp lên xe',
              dense: true,
              color: const Color(0xFF8D6E3F),
              onTap: ok
                  ? () {
                      final wasFull = f.truckFull;
                      final err = f.loadTruck(o);
                      widget.report(err,
                          ok: !wasFull && f.truckFull
                              ? '🚚 Đầy xe! +${fmtNum(o.coins + f.truckBonus)} xu, +${FarmTruck.truckTickets} Vé Xong ngay'
                              : '+${fmtNum(o.coins)} xu');
                      setState(() {});
                    }
                  : null),
      ]),
    );
  }
}
