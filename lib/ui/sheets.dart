// Full-height sheets: shop, storage/market, orders, village projects.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../core/bond.dart';
import '../core/calendar.dart' show festivalDecos;
import '../core/weekly.dart' show eventDecos, isGiftDeco, otherGiftDecos;
import '../services/ads.dart';
import '../services/sound.dart';
import '../core/defs.dart';
import '../core/farm.dart';
import '../render/farm_painter.dart';
import 'market_ui.dart';
import 'bond_sheet.dart' show Portrait;
import 'calendar_sheet.dart' show FestOrderCard;
import 'tidy_dialog.dart';
import 'widgets.dart';

typedef Report = void Function(String? err, {String? ok});

// ------------------------------------------------------------------ shop
class ShopSheet extends StatefulWidget {
  final Farm farm;
  const ShopSheet(this.farm, {super.key});
  @override
  State<ShopSheet> createState() => _ShopSheetState();
}

class _ShopSheetState extends State<ShopSheet> {
  /// The card last tapped while it could not be built: it shows why.
  String? _why;

  static const tabs = [
    ('Trồng trọt', ['ruong', 'luong', 'san_phoi', 'cay_chuoi', 'cay_xoai', 'cay_dua', 'cay_buoi', 'cay_vai', 'cay_nhan', 'cay_hong', 'cay_cam', 'cay_mit', 'cay_cau', 'cay_chomchom', 'cay_thanhlong', 'cay_mangcut', 'cay_saurieng']),
    ('Chăn nuôi', ['chuong_ga', 'chuong_vit', 'chuong_lon', 'chuong_trau', 'chuong_bo', 'chuong_de', 'vuon_ong', 'nha_tam', 'ao', 'be_ca']),
    ('Nhà cửa', ['nha_phu', 'nha_kho', 'ham_chua', 'vua_lua']),
    ('Chế biến', [ 'may_xay', 'lo_banh', 'xuong_mia', 'xuong_ca', 'xuong_dau', 'xuong_che', 'khung_cui', 'xuong_mut', 'gac_bep', 'lo_keo', 'bep_mv']),
    ('Trang trí', ['hang_rao', 'duong_gach', 'tre', 'rom_dong', 'chum', 'bu_nhin', 'cho', 'chong_tre', 'cong_ngo', 'hoa_dao',
      'gian_hoa', 'cay_da', 'cot_den', 'ao_sen', 'cay_mai', 'hon_non_bo']),
  ];

  @override
  Widget build(BuildContext context) {
    final f = widget.farm;
    return DefaultTabController(
      length: tabs.length,
      child: Column(children: [
        SheetHeader('Xây dựng', trailing: Coin(f.coins, size: 15)),
        TabBar(
          isScrollable: true,
          labelColor: brown,
          unselectedLabelColor: brownLight,
          indicatorColor: green,
          labelStyle: const TextStyle(fontWeight: FontWeight.w800),
          tabAlignment: TabAlignment.start,
          tabs: [for (final t in tabs) Tab(text: t.$1)],
        ),
        Expanded(
          child: TabBarView(children: [
            for (final t in tabs)
              GridView.count(
                padding: const EdgeInsets.all(12),
                crossAxisCount: 3,
                childAspectRatio: .68,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                children: [
                  for (final id in t.$2) _card(id),
                  // festival and weekly-event gifts waiting to be placed
                  if (t.$1 == 'Trang trí')
                    for (final id in [...festivalDecos, ...eventDecos, ...otherGiftDecos.keys])
                      if (f.giftCount(id) > 0) _card(id),
                ],
              ),
          ]),
        ),
      ]),
    );
  }

  Widget _card(String id) {
    final f = widget.farm;
    final d = bdef(id);
    final err = f.canBuy(id);
    final locked = f.level < (id == 'nha_phu' ? extraHouseLevels[f.extraHouseCount.clamp(0, extraHouseLevels.length - 1)] : d.level);
    final owned = d.kind == BKind.pen || d.kind == BKind.factory || d.kind == BKind.pond || d.kind == BKind.storage ||
            id == 'nha_phu'
        ? f.objs.where((o) => o.type == id).length
        : null;
    // all that may be built is already built (3 nhà kho, one sân phơi or
    // chó...): say so on the card, a price there looked like a dead button
    final full = err != null && (err == 'Đã xây rồi' || err.startsWith('Tối đa'));
    return GestureDetector(
      onTap: err == null
          ? () => Navigator.pop(context, id)
          : () {
              HapticFeedback.lightImpact();
              SoundService.instance.play('error');
              setState(() => _why = id);
            },
      child: Container(
        decoration: cardDeco(color: locked ? const Color(0xFFE9E1CF) : Colors.white),
        padding: const EdgeInsets.all(6),
        child: Column(children: [
          Expanded(
            child: Opacity(
              opacity: locked ? .35 : 1,
              child: CustomPaint(painter: ObjPreviewPainter(id, f), size: Size.infinite),
            ),
          ),
          Text(d.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: brown)),
          const SizedBox(height: 2),
          if (id == 'ham_chua' && !f.hamChua)
            const Text('🛍️ Gói Cửa hàng', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFFC62828)))
          else if (id == 'ham_chua')
            Text(f.canBuy(id) == null ? '+$hamChuaStorage chỗ chứa' : 'Đã xây · ${f.hamChuaObj == null ? 0 : paidStoreLevel(f.hamChuaObj!).storage}',
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: greenDark))
          else if (id == 'vua_lua' && !f.vuaLua)
            const Text('🛍️ Gói Cửa hàng', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFFC62828)))
          else if (id == 'vua_lua')
            Text(f.canBuy(id) == null ? '+$vuaLuaStorage chỗ chứa' : 'Đã xây',
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: greenDark))
          else if (isGiftDeco(id))
            Text('🎁 ${festivalDecos.contains(id) ? 'Quà lễ hội' : otherGiftDecos[id] ?? 'Quà sự kiện'} ×${f.giftCount(id)}',
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFFC62828)))
          else if (locked)
            Text('🔒 Cấp ${id == 'nha_phu' ? extraHouseLevels[f.extraHouseCount.clamp(0, extraHouseLevels.length - 1)] : d.level}',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: red))
          else if (f.land == 0 && farOnlyBuildings.contains(id))
            const Text('⛵ Ở cù lao', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFF1565C0)))
          else if (f.land == 1 && !f.farAllowed(id))
            const Text('🏡 Ở bờ nhà', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFF1565C0)))
          else if (full)
            Text(err == 'Đã xây rồi' ? '✓ Đã xây (chỉ 1)' : '✓ ${err.replaceFirst('Tối đa', 'Đủ tối đa')}',
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: greenDark))
          else if (_why == id && err != null)
            Text(err,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: red))
          else
            Coin(f.buildCost(id), size: 12.5, color: f.coins >= f.buildCost(id) ? brown : red),
          if (owned != null && owned > 0)
            Text('Đang có: $owned', style: const TextStyle(fontSize: 10.5, color: brownLight)),
        ]),
      ),
    );
  }
}

// ------------------------------------------------------------------ storage & market
class StorageSheet extends StatefulWidget {
  final Farm farm;
  final Report report;
  /// Opens the shop (Hầm chứa, Vựa lúa) from the Mở rộng kho button.
  final VoidCallback? onShop;
  const StorageSheet(this.farm, this.report, {super.key, this.onShop});
  @override
  State<StorageSheet> createState() => _StorageSheetState();
}

class _StorageSheetState extends State<StorageSheet> {
  /// Rows keep the order they had when the sheet opened (or the sort was
  /// changed), so nothing jumps away under a finger selling.
  bool _byCount = true;

  /// The tab shown, null for all; kept while the game runs.
  static ItemGroup? _group;
  late List<String> _order = _sorted();

  List<String> _sorted() {
    final ids = items.keys.toList();
    final at = {for (final (i, id) in ids.indexed) id: i};
    final f = widget.farm;
    if (_byCount) {
      ids.sort((a, b) {
        final d = f.countOf(b).compareTo(f.countOf(a));
        return d != 0 ? d : at[a]!.compareTo(at[b]!);
      });
    }
    return ids;
  }

  Future<void> _tidy() async {
    final said = await showTidyDialog(context, widget.farm);
    if (!mounted) return;
    if (said != null) widget.report(null, ok: said);
    setState(() => _order = _sorted());
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.farm;
    final all = _order.where((k) => f.countOf(k) > 0).toList();
    final g = _group;
    final ids = g == null ? all : all.where((k) => itemGroup(k) == g).toList();
    return Column(children: [
      SheetHeader('Kho & Chợ', trailing: Coin(f.coins, size: 15)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(children: [
          Text('📦 ${f.stored}/${f.storageCap}',
              style: const TextStyle(fontWeight: FontWeight.w800, color: brown)),
          const SizedBox(width: 10),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (f.stored / f.storageCap).clamp(0.0, 1.0),
                minHeight: 9,
                color: f.stored >= f.storageCap ? red : green,
                backgroundColor: creamDark,
              ),
            ),
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text('💰 Giá trị kho: ${fmtNum(f.wealth)} xu · Bảng Giàu có 🏆',
              style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFFB7791F), fontSize: 13)),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Align(alignment: Alignment.centerLeft, child: Wrap(spacing: 8, runSpacing: 6, children: [
          if (widget.onShop != null)
            PillButton('🛍️ Mở rộng kho', dense: true, color: f.stockTight ? red : green, onTap: widget.onShop),
          PillButton('🧹 Dọn kho', dense: true, color: brownLight, onTap: _tidy),
          PillButton(_byCount ? '↕ Nhiều nhất' : '↕ Theo loại', dense: true, color: brownLight, onTap: () => setState(() {
                _byCount = !_byCount;
                _order = _sorted();
              })),
        ])),
      ),
      const Padding(
        padding: EdgeInsets.fromLTRB(16, 6, 16, 0),
        child: Text('Giữ nút "Bán 1" để bán liên tục. Chạm hình nông sản để khóa 🔒, không bị dọn hay bán hết. Giao đơn cho bà con lãi hơn nhiều!',
            style: TextStyle(fontSize: 12, color: brownLight)),
      ),
      _tabs(all),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 12),
          children: [
            if (g == null)
              MyStalls(f, (m, {error = false}) {
                widget.report(error ? m : null, ok: error ? null : m);
                if (mounted) setState(() {});
              }),
            if (ids.isEmpty)
              Padding(
                padding: const EdgeInsets.all(30),
                child: Center(
                    child: Text(g == null ? 'Kho đang trống' : 'Chưa có món nào loại này',
                        style: const TextStyle(color: brownLight))),
              ),
            for (final id in ids) Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 0), child: _row(id)),
          ],
        ),
      ),
    ]);
  }

  /// Tất cả, then one chip per group with how many goods it holds.
  Widget _tabs(List<String> all) {
    final f = widget.farm;
    final n = {for (final g in ItemGroup.values) g: 0};
    for (final id in all) {
      n[itemGroup(id)] = n[itemGroup(id)]! + f.countOf(id);
    }
    Widget chip(String label, ItemGroup? g) {
      final on = _group == g;
      return Padding(
        padding: const EdgeInsets.only(right: 6),
        child: ChoiceChip(
          label: Text(label),
          selected: on,
          showCheckmark: false,
          visualDensity: VisualDensity.compact,
          selectedColor: green,
          backgroundColor: Colors.white,
          side: BorderSide(color: on ? green : const Color(0xFFD9B97A)),
          labelStyle: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: on ? Colors.white : brown),
          onSelected: (_) => setState(() => _group = g),
        ),
      );
    }

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 6, 6, 0),
        children: [
          chip('Tất cả', null),
          for (final g in ItemGroup.values) chip('${g.label} ${fmtNum(n[g]!)}', g),
        ],
      ),
    );
  }

  Widget _row(String id) {
    final f = widget.farm;
    final n = f.countOf(id);
    void sell(int k) {
      widget.report(f.sell(id, k));
      setState(() {});
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: cardDeco(color: Colors.white),
      child: Row(children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => f.toggleLock(id)),
          child: Stack(clipBehavior: Clip.none, children: [
            ItemIcon(id),
            if (f.lockedItems.contains(id))
              const Positioned(right: -6, bottom: -4, child: Text('🔒', style: TextStyle(fontSize: 14))),
          ]),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${item(id).name}  ×$n',
                style: const TextStyle(fontWeight: FontWeight.w800, color: brown)),
            Row(children: [
              const Text('Giá: ', style: TextStyle(fontSize: 12, color: brownLight)),
              Coin(f.sellPrice(id), size: 12),
              if (f.ocopStars(id) > 0) ...[
                const SizedBox(width: 6),
                OcopStars(f.ocopStars(id), size: 11),
              ],
            ]),
          ]),
        ),
        // tap: sell one; hold: keep selling one at a time
        HoldRepeat(
          onFire: () {
            if (f.countOf(id) < 1) return false;
            sell(1);
            return f.countOf(id) > 0;
          },
          builder: (tap) => PillButton('Bán 1', dense: true, color: gold, onTap: tap),
        ),
        const SizedBox(width: 6),
        if (n > 1 && !f.lockedItems.contains(id)) PillButton('Bán hết', dense: true, color: const Color(0xFFE08A2E), onTap: () => sell(n)),
        if (f.level >= FarmMore.marketLevel)
          IconButton(
            tooltip: 'Bày lên sạp chợ phiên',
            visualDensity: VisualDensity.compact,
            onPressed: () async {
              if (await showListStall(context, f, id)) {
                widget.report(null, ok: 'Đã bày lên sạp chợ phiên');
                if (mounted) setState(() {});
              }
            },
            icon: const Text('🛒', style: TextStyle(fontSize: 20)),
          ),
      ]),
    );
  }
}

// ------------------------------------------------------------------ orders
class OrdersSheet extends StatefulWidget {
  final Farm farm;
  final Report report;
  const OrdersSheet(this.farm, this.report, {super.key});
  @override
  State<OrdersSheet> createState() => _OrdersSheetState();
}

class _OrdersSheetState extends State<OrdersSheet> {
  @override
  Widget build(BuildContext context) {
    final f = widget.farm;
    f.tickOrders();
    return Column(children: [
      SheetHeader('Đơn hàng của bà con', trailing: Coin(f.coins, size: 15)),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            if (f.activeFestival != null) ...[
              Text('${f.activeFestival!.def.icon} Đơn ${f.activeFestival!.def.name}',
                  style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFC62828), fontSize: 15.5)),
              const SizedBox(height: 6),
              for (final o in f.fest) FestOrderCard(f, o, widget.report, () => setState(() {})),
            ],
            ..._dailyBlock(),
            for (final o in f.orders) _order(o),
          ],
        ),
      ),
    ]);
  }

  /// Portrait, name and hearts of whoever ordered.
  Widget _who(String who) {
    final v = villagerByName(who);
    return Row(children: [
      if (v != null) ...[Portrait(v, size: 34), const SizedBox(width: 7)],
      Expanded(
          child: Text('$who${_hearts(who)}',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w900, color: brown, fontSize: 15))),
    ]);
  }

  /// " ❤️2" after a villager's name, once thân thiết is open.
  String _hearts(String who) {
    final v = villagerByName(who);
    if (v == null || !widget.farm.bondOpen) return '';
    final h = widget.farm.bondHearts(v);
    return h > 0 ? '  ❤️$h' : '';
  }

  List<Widget> _dailyBlock() {
    final f = widget.farm;
    if (f.level < Farm.dailyLevel) {
      return [
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: cardDeco(color: const Color(0xFFF7F1E3)),
          child: const Text('⭐ Đơn đặc biệt hằng ngày mở ở cấp ${Farm.dailyLevel}',
              style: TextStyle(color: brownLight, fontWeight: FontWeight.w800)),
        ),
      ];
    }
    final done = f.daily.where((o) => o.waitUntil < 0).length;
    return [
      Row(children: [
        const Expanded(
          child: Text('⭐ Đơn đặc biệt hôm nay',
              style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFB7791F), fontSize: 15.5)),
        ),
        Ticking(const Duration(seconds: 30), builder: (_) => Text('Đổi sau ${fmtTime(f.dailyResetMs)}',
              style: const TextStyle(fontSize: 12, color: brownLight, fontWeight: FontWeight.w700)),
        ),
      ]),
      Padding(
        padding: const EdgeInsets.only(top: 2, bottom: 6),
        child: Row(children: [
          Flexible(
              child: Text('Giao đủ 3 đơn ($done/3) thưởng thêm ',
                  style: const TextStyle(fontSize: 12.5, color: brown))),
          Coin(f.dailyAllBonus, size: 12.5),
          if (f.dailyAllDone) const Text('  ✅', style: TextStyle(fontSize: 12.5)),
        ]),
      ),
      for (final o in f.daily) _dailyOrder(o),
      const Padding(
        padding: EdgeInsets.only(top: 4, bottom: 8),
        child: Text('Đơn thường', style: TextStyle(fontWeight: FontWeight.w900, color: brown, fontSize: 15.5)),
      ),
    ];
  }

  Widget _dailyOrder(Order o) {
    final f = widget.farm;
    final delivered = o.waitUntil < 0;
    final ok = !delivered && o.need.entries.every((e) => f.countOf(e.key) >= e.value);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: delivered ? const Color(0xFFEFF5E4) : (ok ? const Color(0xFFFFF6D6) : const Color(0xFFFFFCF2)),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: delivered ? const Color(0xFFB5D69A) : gold, width: 2),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: _who(o.who)),
          Coin(o.coins, size: 14),
          const SizedBox(width: 8),
          Text('⭐ ${o.xp}', style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF1E88E5))),
        ]),
        const SizedBox(height: 6),
        if (delivered)
          const Text('✅ Đã giao', style: TextStyle(fontWeight: FontWeight.w800, color: greenDark))
        else ...[
          Wrap(children: [
            for (final e in o.need.entries) NeedChip(e.key, e.value, f.countOf(e.key), size: 36),
          ]),
          const SizedBox(height: 6),
          Wrap(alignment: WrapAlignment.end, spacing: 8, runSpacing: 6, children: [
            // a rewarded ad swaps the order for another (3 a day)
            if (f.dailyRerollsLeft > 0)
              ValueListenableBuilder<bool>(
                valueListenable: AdsService.instance.rewardedReady,
                builder: (_, ready, _) => ready
                    ? PillButton('📺 Đổi đơn (${f.dailyRerollsLeft})', color: brownLight, onTap: () async {
                        if (await AdsService.instance.showRewarded('daily_reroll')) {
                          widget.report(f.rerollDaily(o), ok: 'Đã đổi đơn mới');
                          if (mounted) setState(() {});
                        }
                      })
                    : const SizedBox.shrink(),
              ),
            PillButton('Giao hàng',
                color: gold,
                onTap: ok
                    ? () {
                        final all = f.daily.where((d) => d.waitUntil >= 0).length == 1;
                        widget.report(f.deliverDaily(o),
                            ok: all
                                ? '+${fmtNum(o.coins + f.dailyAllBonus)} xu (đủ 3 đơn!)'
                                : '+${fmtNum(o.coins)} xu');
                        setState(() {});
                      }
                    : null),
          ]),
        ],
      ]),
    );
  }

  Widget _order(Order o) {
    final f = widget.farm;
    if (o.waitUntil > 0) {
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: cardDeco(color: const Color(0xFFEFE6D2)),
        child: Ticking(const Duration(seconds: 1), builder: (_) {
            final left = o.waitUntil - f.now();
            if (left <= 0) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) setState(() {});
              });
            }
            return Row(children: [
              Expanded(
                child: Text('🚲 Đơn mới sẽ tới sau ${fmtTime(left)}',
                    style: const TextStyle(color: brownLight, fontWeight: FontWeight.w700)),
              ),
              // a rewarded ad brings the next customer right away
              ValueListenableBuilder<bool>(
                valueListenable: AdsService.instance.rewardedReady,
                builder: (_, ready, _) => ready && left > 5000
                    ? PillButton('📺 Gọi ngay', dense: true, color: gold, onTap: () async {
                        if (await AdsService.instance.showRewarded('call_order')) {
                          f.callOrder(o);
                          if (mounted) setState(() {});
                        }
                      })
                    : const SizedBox.shrink(),
              ),
            ]);
          },
        ),
      );
    }
    final ok = f.canDeliver(o);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: cardDeco(color: ok ? const Color(0xFFF1F8E4) : Colors.white),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: _who(o.who)),
          Coin(o.coins, size: 14),
          const SizedBox(width: 8),
          Text('⭐ ${o.xp}', style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF1E88E5))),
        ]),
        const SizedBox(height: 6),
        Wrap(children: [
          for (final e in o.need.entries) NeedChip(e.key, e.value, f.countOf(e.key), size: 36),
        ]),
        const SizedBox(height: 6),
        Row(children: [
          TextButton(
            onPressed: () {
              f.discard(o);
              setState(() {});
            },
            child: const Text('Bỏ đơn', style: TextStyle(color: brownLight)),
          ),
          const Spacer(),
          PillButton('Giao hàng', onTap: ok
              ? () {
                  widget.report(f.deliver(o), ok: '+${fmtNum(o.coins)} xu');
                  setState(() {});
                }
              : null),
        ]),
      ]),
    );
  }
}

// ------------------------------------------------------------------ village projects
class ProjectsSheet extends StatefulWidget {
  final Farm farm;
  final Report report;
  const ProjectsSheet(this.farm, this.report, {super.key});
  @override
  State<ProjectsSheet> createState() => _ProjectsSheetState();
}

class _ProjectsSheetState extends State<ProjectsSheet> {
  @override
  Widget build(BuildContext context) {
    final f = widget.farm;
    final done = f.projects.length;
    return Column(children: [
      SheetHeader('Xây dựng nông thôn mới', trailing: Coin(f.coins, size: 15)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: cardDeco(color: const Color(0xFFFFF0C9)),
          child: Row(children: [
            const Text('🏅', style: TextStyle(fontSize: 26)),
            const SizedBox(width: 8),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(villageTitle(done),
                    style: const TextStyle(fontWeight: FontWeight.w900, color: brown, fontSize: 16)),
                Text('Đã hoàn thành $done/${projectOrder.length} công trình',
                    style: const TextStyle(color: brownLight, fontSize: 12.5)),
                if (f.speedSummary.any((e) => e.$2 > 0))
                  Text(
                    'Đang nhanh hơn: ${[for (final (n, v) in f.speedSummary) if (v > 0) '$n ${(v * 100).round()}%'].join(' · ')}',
                    style: const TextStyle(color: greenDark, fontSize: 12, fontWeight: FontWeight.w700),
                  ),
              ]),
            ),
          ]),
        ),
      ),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [for (final id in projectOrder) _project(id)],
        ),
      ),
    ]);
  }

  /// "Đã hoàn thành" plus the next upgrade: its new effect, cost and button.
  List<Widget> _upgrade(String id) {
    final f = widget.farm;
    final u = f.nextProjectUpgrade(id);
    final lv = f.projectLevel(id);
    if (u == null) {
      return [Text(lv >= 3 ? '🏆 Đã nâng cấp tối đa' : '✅ Đã hoàn thành',
          style: const TextStyle(fontWeight: FontWeight.w800, color: greenDark))];
    }
    final err = f.canUpgradeProject(id);
    return [
      const Text('✅ Đã hoàn thành', style: TextStyle(fontWeight: FontWeight.w800, color: greenDark)),
      const SizedBox(height: 6),
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: const Color(0xFFFFF6DD), borderRadius: BorderRadius.circular(10)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('⬆️ Nâng cấp lên cấp ${lv + 1}: ${projectEffect(id, lv + 1)}',
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: brown)),
          const SizedBox(height: 4),
          if (f.level < u.level)
            Text('🔒 Mở ở cấp ${u.level}', style: const TextStyle(fontWeight: FontWeight.w800, color: red))
          else ...[
            Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Coin(u.coins, size: 14, color: f.coins >= u.coins ? brown : red),
              ),
              for (final e in u.goods.entries) NeedChip(e.key, e.value, f.countOf(e.key), size: 36),
            ]),
            Align(
              alignment: Alignment.centerRight,
              child: PillButton('Nâng cấp',
                  color: gold,
                  onTap: err == null
                      ? () {
                          widget.report(f.upgradeProject(id), ok: '${bdef(id).name} lên cấp ${lv + 1}!');
                          setState(() {});
                        }
                      : null),
            ),
          ],
        ]),
      ),
    ];
  }

  Widget _project(String id) {
    final f = widget.farm;
    final d = bdef(id);
    final done = f.has(id);
    final locked = f.level < d.level;
    final err = f.canBuy(id);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: cardDeco(color: done ? const Color(0xFFE8F5E1) : Colors.white),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 78,
          height: 78,
          child: Opacity(
            opacity: locked ? .35 : 1,
            child: CustomPaint(painter: ObjPreviewPainter(id, f)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(d.name, style: const TextStyle(fontWeight: FontWeight.w900, color: brown, fontSize: 15)),
              ),
              if (done)
                Text('Cấp ${f.projectLevel(id)}',
                    style: const TextStyle(fontWeight: FontWeight.w900, color: greenDark, fontSize: 12.5)),
            ]),
            const SizedBox(height: 2),
            Text(done ? '${projectEffect(id, f.projectLevel(id))}.' : d.desc,
                style: const TextStyle(fontSize: 12.5, color: brownLight)),
            const SizedBox(height: 6),
            if (done)
              ..._upgrade(id)
            else if (locked)
              Text('🔒 Mở ở cấp ${d.level}', style: const TextStyle(fontWeight: FontWeight.w800, color: red))
            else ...[
              Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Coin(d.cost, size: 14, color: f.coins >= d.cost ? brown : red),
                ),
                for (final e in d.goods.entries) NeedChip(e.key, e.value, f.countOf(e.key), size: 36),
              ]),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: PillButton(d.w == 0 ? 'Khởi công' : 'Chọn chỗ xây',
                    onTap: err == null
                        ? () {
                            if (d.w == 0) {
                              widget.report(f.build(id, 0, 0), ok: 'Hoàn thành ${d.name}!');
                              setState(() {});
                            } else {
                              Navigator.pop(context, id);
                            }
                          }
                        : null),
              ),
            ],
          ]),
        ),
      ]),
    );
  }
}
