// 👥 Bạn bè và Đổi công: this farm's đổi công (asking friends for goods an
// order is short of), people who added it, and the friend list with a
// daily gift, a visit, and the goods they ask for
// (core/farm_friends.dart, services/friends.dart).

import 'package:flutter/material.dart';

import '../core/defs.dart';
import '../core/farm.dart';
import '../services/friends.dart';
import '../services/sound.dart';
import 'avatar.dart';
import 'sheets.dart' show Report;
import 'visit_screen.dart' show visitFromBoard;
import 'widgets.dart';

class FriendsSheet extends StatefulWidget {
  final Farm farm;
  final Report report;
  /// Signed in (dev screenshots pass true with no server).
  final bool online;
  const FriendsSheet(this.farm, this.report, {super.key, required this.online});
  @override
  State<FriendsSheet> createState() => _FriendsSheetState();
}

class _FriendsSheetState extends State<FriendsSheet> {
  Farm get f => widget.farm;
  Friends get svc => Friends.instance;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    svc.addListener(_changed);
    if (widget.online) svc.refresh(f).then((_) => _changed());
  }

  @override
  void dispose() {
    svc.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _run(Future<String?> Function() job, String ok) async {
    if (_busy) return;
    setState(() => _busy = true);
    final err = await job();
    if (!mounted) return;
    setState(() => _busy = false);
    widget.report(err, ok: ok);
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        SheetHeader('👥 Bạn bè · ${f.friends.length}/${FarmFriends.maxFriends}', trailing: Coin(f.coins, size: 15)),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
            children: !widget.online
                ? [_note('Đăng nhập (Menu ☰ → Lưu đám mây) để kết bạn, tặng quà và đổi công với bà con.')]
                : [
                    _askCard(),
                    if (f.hasMentor || f.level < FarmMentor.discipleBelow || f.mentorOpen || f.disciples.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _mentorCard(),
                    ],
                    if (f.friendInvites.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _title('👋 Đã kết bạn với bạn'),
                      for (final i in f.friendInvites.reversed) _invite(i),
                    ],
                    const SizedBox(height: 12),
                    _title('Bạn bè'),
                    if (f.friends.isEmpty)
                      _note('Chưa có bạn nào. Ghé thăm nông trại khác (Bản đồ, Xếp hạng) rồi bấm ➕ Kết bạn.\n\n'
                          '• Mỗi ngày tặng mỗi bạn một món quà\n'
                          '• Đổi công: nhờ bạn góp hàng còn thiếu, góp hàng cho bạn được ${(FarmFriends.helpPay * 100).round()}% giá bán\n'
                          '• Gia đình: chọn vai ông, bà, ba, mẹ… cho người thân, quà và đổi công được thưởng thêm')
                    else
                      for (final x in f.friendList) _friend(x),
                  ],
          ),
        ),
      ]);

  Widget _title(String s) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(s, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: brown)),
      );

  Widget _note(String s) => Container(
        padding: const EdgeInsets.all(12),
        decoration: cardDeco(color: const Color(0xFFE3F0F7)),
        child: Text(s, style: const TextStyle(color: brown, fontSize: 13, height: 1.35)),
      );

  // ---------------------------------------------------------------- my ask
  Widget _askCard() {
    final a = f.friendAsk;
    final open = a != null && (f.askOpen || a.full);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: cardDeco(color: const Color(0xFFFFF8E7)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('🤝 Đổi công', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: brown)),
        const SizedBox(height: 4),
        if (open) ...[
          Row(children: [
            ItemIcon(a.item, size: 38),
            const SizedBox(width: 8),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Nhờ ${a.qty} ${item(a.item).name.toLowerCase()}',
                    style: const TextStyle(fontWeight: FontWeight.w800, color: brown)),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                      value: (a.got / a.qty).clamp(0, 1).toDouble(), minHeight: 8, color: green, backgroundColor: const Color(0xFFE9E1CF)),
                ),
                const SizedBox(height: 3),
                Text(a.full ? 'Đã đủ ${a.qty}/${a.qty}: hàng đã vào kho' : 'Đã có ${a.got}/${a.qty} · còn ${fmtTime(f.askLeftMs)}',
                    style: const TextStyle(fontSize: 12, color: brownLight)),
              ]),
            ),
            const SizedBox(width: 6),
            PillButton(a.full ? 'Xong' : 'Hủy', dense: true, color: a.full ? gold : brownLight, onTap: () async {
              await svc.closeAsk(f);
              _changed();
            }),
          ]),
        ] else ...[
          Text(
              'Nhờ bạn bè góp hàng đơn hàng còn thiếu (tối đa ${FarmFriends.askMax}, mở ${FarmFriends.askHours} giờ). '
              'Bạn bè góp hàng sẽ được thưởng xu.',
              style: const TextStyle(fontSize: 12.5, color: brownLight)),
          const SizedBox(height: 8),
          if (f.shortages.isEmpty)
            const Text('Đơn hàng đang không thiếu gì.', style: TextStyle(fontWeight: FontWeight.w700, color: greenDark))
          else
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final e in f.shortages.entries.take(6))
                GestureDetector(
                  onTap: () => _ask(e.key, e.value),
                  child: Container(
                    width: 74,
                    padding: const EdgeInsets.all(5),
                    decoration: cardDeco(),
                    child: Column(children: [
                      ItemIcon(e.key, size: 30),
                      Text('Thiếu ${e.value}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: red)),
                    ]),
                  ),
                ),
            ]),
        ],
      ]),
    );
  }

  Future<void> _ask(String id, int short) async {
    final qty = short.clamp(1, FarmFriends.askMax);
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        backgroundColor: cream,
        title: const Text('Nhờ bạn bè góp hàng'),
        content: Row(children: [
          ItemIcon(id, size: 40),
          const SizedBox(width: 10),
          Expanded(
            child: Text('$qty ${item(id).name.toLowerCase()}, trong ${FarmFriends.askHours} giờ. Bạn bè thấy lời nhờ khi mở mục Bạn bè.',
                style: const TextStyle(color: brown)),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Thôi')),
          TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Gửi lời nhờ')),
        ],
      ),
    );
    if (ok != true) return;
    await _run(() => svc.postAsk(f, id, qty), 'Đã gửi lời nhờ tới bạn bè');
  }

  // ---------------------------------------------------------------- invites
  Widget _invite(FriendInvite i) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
        decoration: cardDeco(),
        child: Row(children: [
          Avatar(i.av, size: 36),
          const SizedBox(width: 8),
          Expanded(
            child: Text('${i.name} · cấp ${i.level}',
                maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, color: brown)),
          ),
          IconButton(
            tooltip: 'Bỏ qua',
            onPressed: () {
              f.dropInvite(i.uid);
              _changed();
            },
            icon: const Icon(Icons.close_rounded, color: brownLight),
          ),
          PillButton('Kết bạn', dense: true, onTap: () => _run(() => svc.add(f, i.uid, i.name, av: i.av, level: i.level), 'Đã kết bạn với ${i.name}')),
        ]),
      );

  // ---------------------------------------------------------------- friends
  Widget _friend(Friend x) {
    final ask = svc.asks[x.uid];
    final sent = f.giftSent(x.uid);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
      decoration: cardDeco(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          GestureDetector(onLongPress: () => _remove(x), child: Avatar(x.av, size: 40)),
          const SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              onLongPress: () => _remove(x),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${x.back ? '❤️ ' : ''}${x.name}',
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, color: brown)),
                Text('Cấp ${x.level} · bạn góp ${x.gave} · được góp ${x.got}',
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: brownLight)),
                GestureDetector(
                  onTap: () => _role(x),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      [
                        x.family ? '👪 ${familyRoles[x.role]} ▾' : '👪 Chọn vai gia đình',
                        if (x.theirRole.isNotEmpty) 'gọi bạn là ${familyRoles[x.theirRole]}',
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w800, color: x.family ? const Color(0xFFD84315) : greenDark),
                    ),
                  ),
                ),
              ]),
            ),
          ),
          IconButton(
            tooltip: 'Ghé thăm',
            onPressed: () => visitFromBoard(context, f, x.uid, x.name),
            icon: const Text('🏡', style: TextStyle(fontSize: 20)),
          ),
          PillButton(sent ? '✓ Đã tặng' : '🎁 Tặng',
              dense: true,
              color: sent ? brownLight : gold,
              onTap: sent ? null : () => _run(() => svc.gift(f, x.uid), 'Đã tặng quà ${x.name}')),
          // review (Nhi Van, 2026-12-08): the long-press was never found
          SizedBox(
            width: 30,
            child: PopupMenuButton<String>(
              tooltip: 'Thêm',
              padding: EdgeInsets.zero,
              color: cream,
              icon: const Icon(Icons.more_vert_rounded, color: brownLight, size: 22),
              onSelected: (v) => switch (v) {
                'role' => _role(x),
                'mentor' => _askMentor(x),
                _ => _remove(x),
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'role', child: Text('👪 Chọn vai gia đình')),
                if (f.level < FarmMentor.discipleBelow && !f.hasMentor)
                  const PopupMenuItem(value: 'mentor', child: Text('🎓 Xin làm đệ tử')),
                const PopupMenuItem(value: 'remove', child: Text('❌ Bỏ kết bạn', style: TextStyle(color: red))),
              ],
            ),
          ),
        ]),
        if (ask != null && ask.left > 0)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(children: [
              const SizedBox(width: 4),
              ItemIcon(ask.item, size: 26),
              const SizedBox(width: 6),
              Expanded(
                child: Text('Đang nhờ ${ask.qty} ${item(ask.item).name.toLowerCase()} · còn thiếu ${ask.left} · bạn có ${f.countOf(ask.item)}',
                    style: const TextStyle(fontSize: 12, color: brown, fontWeight: FontWeight.w700)),
              ),
              PillButton('Góp', dense: true, onTap: () => _help(x, ask)),
            ]),
          ),
      ]),
    );
  }

  // ---------------------------------------------------------------- kèm cặp
  String _gift((int, int) g) => '${fmtNum(g.$1)} xu + ${g.$2} vé';

  Widget _mentorCard() {
    final rows = <Widget>[];
    if (f.hasMentor) {
      final next = f.mentorNext;
      rows.add(Row(children: [
        Expanded(
          child: Text(
            !f.mentorAccepted
                ? 'Đã xin làm đệ tử của ${f.mentorName}, đang chờ nhận lời.'
                : next == null
                    ? 'Sư phụ: ${f.mentorName}. Bạn đã xuất sư 🎉'
                    : 'Sư phụ: ${f.mentorName}. Lên cấp $next: bạn được ${_gift(FarmMentor.discipleGift[next]!)}.',
            style: const TextStyle(color: brown, fontSize: 13, fontWeight: FontWeight.w700, height: 1.3),
          ),
        ),
        TextButton(
          onPressed: _busy ? null : () => _run(() async {
                await svc.endMentor(f);
                return null;
              }, f.mentorAccepted ? 'Đã thôi học' : 'Đã rút lời xin'),
          child: Text(f.mentorAccepted ? 'Thôi học' : 'Rút lời xin', style: const TextStyle(color: red)),
        ),
      ]));
    } else if (f.level < FarmMentor.discipleBelow) {
      rows.add(Text(
        'Người mới dưới cấp ${FarmMentor.discipleBelow}: chọn một người bạn từ cấp ${FarmMentor.mentorLevel} làm sư phụ '
        '(⋮ bên cạnh bạn ấy → 🎓 Xin làm đệ tử). Lên cấp ${FarmMentor.milestones.join(', ')} cả hai cùng có quà: '
        'bạn được tới ${_gift(FarmMentor.discipleGift[30]!)}.',
        style: const TextStyle(color: brown, fontSize: 13, height: 1.35),
      ));
    }
    if (f.mentorOpen) {
      if (f.disciples.isEmpty) {
        rows.add(Text(
          'Bạn đã đủ cấp làm sư phụ. Người mới dưới cấp ${FarmMentor.discipleBelow} kết bạn rồi xin làm đệ tử của bạn; '
          'đệ tử lên cấp ${FarmMentor.milestones.join(', ')} thì bạn được tới ${_gift(FarmMentor.mentorGift[30]!)}. '
          'Kèm tối đa ${FarmMentor.maxDisciples} người một lúc.',
          style: const TextStyle(color: brown, fontSize: 13, height: 1.35),
        ));
      }
      for (final d in f.discipleList) {
        rows.add(Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(children: [
            Avatar(d.av, size: 32),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                !d.ok
                    ? '${d.name} (cấp ${d.level}) xin làm đệ tử'
                    : d.graduated
                        ? '${d.name} · đã xuất sư 🎓'
                        : '${d.name} · cấp ${d.level} · mốc ${d.paid.length}/${FarmMentor.milestones.length}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800, color: brown, fontSize: 13),
              ),
            ),
            if (!d.ok) ...[
              IconButton(
                tooltip: 'Từ chối',
                onPressed: _busy ? null : () => _run(() async {
                      await svc.dropDisciple(f, d.uid);
                      return null;
                    }, 'Đã từ chối'),
                icon: const Icon(Icons.close_rounded, color: brownLight),
              ),
              PillButton('Nhận', dense: true, onTap: () => _run(() => svc.acceptDisciple(f, d.uid), 'Đã nhận ${d.name} làm đệ tử')),
            ] else if (!d.graduated)
              IconButton(
                tooltip: 'Thôi kèm',
                onPressed: _busy ? null : () => _confirmDrop(d),
                icon: const Icon(Icons.person_remove_rounded, color: brownLight, size: 20),
              ),
          ]),
        ));
      }
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: cardDeco(color: const Color(0xFFF3E9FB)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(f.mentorOpen ? '🎓 Kèm cặp · đệ tử ${f.activeDisciples}/${FarmMentor.maxDisciples}' : '🎓 Kèm cặp',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF6A1B9A))),
        const SizedBox(height: 6),
        ...rows,
      ]),
    );
  }

  Future<void> _askMentor(Friend x) async {
    final err = f.canAskMentor(x);
    if (err != null) {
      widget.report(err);
      return;
    }
    await _run(() => svc.askMentor(f, x), 'Đã gửi lời xin làm đệ tử tới ${x.name}');
  }

  Future<void> _confirmDrop(Disciple d) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: cream,
        title: Text('Thôi kèm ${d.name}?', maxLines: 2, overflow: TextOverflow.ellipsis),
        content: const Text('Các mốc sau bạn sẽ không nhận quà nữa.', style: TextStyle(color: brownLight, fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Thôi')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Thôi kèm')),
        ],
      ),
    );
    if (ok != true) return;
    await _run(() async {
      await svc.dropDisciple(f, d.uid);
      return null;
    }, 'Đã thôi kèm ${d.name}');
  }

  /// Gia đình: what to call [x].
  Future<void> _role(Friend x) async {
    SoundService.instance.play('tap');
    final pick = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        backgroundColor: cream,
        title: Text('${x.name} là gì của bạn?', maxLines: 2, overflow: TextOverflow.ellipsis),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            'Người nhà tặng quà được thêm ${(FarmFriends.familyGift * 100).round()}%, góp hàng cho người nhà được thêm '
            '${(FarmFriends.familyHelp * 100).round()}% xu. Gia đình tối đa ${FarmFriends.maxFamily} người (đang có ${f.familyCount}).',
            style: const TextStyle(color: brownLight, fontSize: 12.5),
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final e in familyRoles.entries)
              ChoiceChip(
                label: Text(e.value),
                selected: x.role == e.key,
                onSelected: (_) => Navigator.pop(d, e.key),
              ),
          ]),
        ]),
        actions: [
          if (x.family) TextButton(onPressed: () => Navigator.pop(d, ''), child: const Text('Bỏ vai')),
          TextButton(onPressed: () => Navigator.pop(d), child: const Text('Đóng')),
        ],
      ),
    );
    if (pick == null || pick == x.role) return;
    await _run(() => svc.setRole(f, x.uid, pick),
        pick.isEmpty ? 'Đã bỏ vai của ${x.name}' : '${x.name} là ${familyRoles[pick]} của bạn');
  }

  Future<void> _remove(Friend x) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        backgroundColor: cream,
        title: Text('Bỏ kết bạn ${x.name}?', maxLines: 2, overflow: TextOverflow.ellipsis),
        content: Text(
          'Bạn ấy sẽ không còn trong danh sách của bạn${x.family ? ', vai gia đình cũng mất' : ''}. '
          'Có thể kết bạn lại sau.',
          style: const TextStyle(color: brownLight, fontSize: 13),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Thôi')),
          TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Bỏ kết bạn')),
        ],
      ),
    );
    if (ok != true) return;
    f.removeFriend(x.uid);
    svc.asks.remove(x.uid);
    _changed();
    widget.report('Đã bỏ kết bạn ${x.name}');
  }

  Future<void> _help(Friend x, OpenAsk a) async {
    SoundService.instance.play('tap');
    final most = [FarmFriends.helpMax, a.left, f.countOf(a.item)].reduce((p, q) => p < q ? p : q);
    if (most < 1) {
      widget.report('Bạn không có ${item(a.item).name.toLowerCase()} để góp');
      return;
    }
    var n = most;
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, set) {
          final (c, xp) = f.helpPayOf(a.item, n, x.uid);
          return AlertDialog(
            backgroundColor: cream,
            title: Text('Góp cho ${x.name}', maxLines: 1, overflow: TextOverflow.ellipsis),
            content: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                IconButton(onPressed: n > 1 ? () => set(() => n--) : null, icon: const Icon(Icons.remove_circle_outline)),
                ItemIcon(a.item, size: 36),
                Text(' × $n', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: brown)),
                IconButton(onPressed: n < most ? () => set(() => n++) : null, icon: const Icon(Icons.add_circle_outline)),
              ]),
              const SizedBox(height: 6),
              Wrap(spacing: 10, alignment: WrapAlignment.center, children: [
                Coin(c, size: 14),
                Text('⭐ $xp', style: const TextStyle(color: Color(0xFF1E88E5), fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 6),
              Text('Mỗi lời nhờ góp một lần · hôm nay còn ${f.helpsLeft}/${FarmFriends.helpsPerDay} lần góp',
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: brownLight)),
            ]),
            actions: [
              TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Thôi')),
              TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Góp hàng')),
            ],
          );
        },
      ),
    );
    if (ok != true) return;
    final (c, _) = f.helpPayOf(a.item, n, x.uid);
    await _run(() => svc.help(f, a, n), 'Đã góp $n ${item(a.item).name.toLowerCase()} cho ${x.name}: +${fmtNum(c)} xu');
  }
}
