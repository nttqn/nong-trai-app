// 🧹 Dọn kho: pick how many of each item to keep, see what would be sold
// and for how much, then sell it all at once (core/farm_stock.dart).

import 'package:flutter/material.dart';

import '../core/defs.dart';
import '../core/farm.dart';
import 'widgets.dart';

/// Returns what to tell the player, or null when nothing was sold.
Future<String?> showTidyDialog(BuildContext context, Farm f) {
  var keep = tidyKeeps.contains(f.tidyKeep) ? f.tidyKeep : tidyKeeps[1];
  return showDialog<String>(
    context: context,
    builder: (d) => StatefulBuilder(builder: (d, set) {
      final plan = f.tidyPlan(keep);
      final n = plan.values.fold(0, (a, b) => a + b);
      final top = plan.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
      return AlertDialog(
        backgroundColor: cream,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        title: const Text('🧹 Dọn kho', style: TextStyle(fontWeight: FontWeight.w900, color: brown)),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Giữ lại mỗi món:', style: TextStyle(color: brown, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 6, children: [
              for (final k in tidyKeeps)
                PillButton('$k', dense: true, color: k == keep ? green : brownLight, onTap: () => set(() => keep = k)),
            ]),
            const SizedBox(height: 10),
            if (n == 0)
              const Text('Không có món nào nhiều hơn mức này.', style: TextStyle(color: brownLight))
            else ...[
              Text('Bán ${fmtNum(n)} nông sản, được', style: const TextStyle(color: brown, fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Coin(f.tidyCoins(plan), size: 18),
              const SizedBox(height: 6),
              // the Giàu có board counts what stays in the barn
              Text('💰 Giá trị kho: ${fmtNum(f.wealth)} → ${fmtNum(f.wealthAfter(plan))} xu',
                  style: const TextStyle(color: red, fontSize: 12.5, fontWeight: FontWeight.w800)),
              const Text('Bảng Giàu có xếp theo giá trị kho: giữ hàng để lên hạng.',
                  style: TextStyle(color: brownLight, fontSize: 12)),
              const SizedBox(height: 8),
              for (final e in top.take(6))
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Row(children: [
                    ItemIcon(e.key, size: 24),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(item(e.key).name,
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: brown, fontSize: 13)),
                    ),
                    Text('−${fmtNum(e.value)}', style: const TextStyle(color: red, fontSize: 13, fontWeight: FontWeight.w800)),
                  ]),
                ),
              if (top.length > 6)
                Text('… và ${top.length - 6} món nữa', style: const TextStyle(color: brownLight, fontSize: 12.5)),
            ],
            const SizedBox(height: 8),
            const Text('Món đã khóa 🔒, hàng cho đơn đang có và thức ăn vật nuôi luôn được giữ lại.',
                style: TextStyle(color: brownLight, fontSize: 12)),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: const Text('Thôi')),
          TextButton(
            onPressed: n == 0
                ? null
                : () {
                    final (sold, got) = f.tidy(keep);
                    Navigator.pop(d, '🧹 Đã bán ${fmtNum(sold)} nông sản: +${fmtNum(got)} xu');
                  },
            child: const Text('Bán', style: TextStyle(fontWeight: FontWeight.w900)),
          ),
        ],
      );
    }),
  );
}
