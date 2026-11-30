import 'dart:async';

import 'package:flutter/material.dart';

import '../core/defs.dart';
import '../core/farm.dart';
import '../render/sprites.dart';

const cream = Color(0xFFFFF8E7), creamDark = Color(0xFFF3E6C4);
const brown = Color(0xFF5A3D1E), brownLight = Color(0xFF8A6A40);
const green = Color(0xFF5E9E2F), greenDark = Color(0xFF3F7A1C);
const gold = Color(0xFFF2B630), red = Color(0xFFD9534F);

class ItemIcon extends StatelessWidget {
  final String id;
  final double size;
  const ItemIcon(this.id, {super.key, this.size = 34});
  @override
  Widget build(BuildContext context) {
    final d = item(id);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: d.color.withValues(alpha: .55),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      // drawn icon (art/PROMPTS.md batch 7) when there is one, else emoji
      child: Sprites.image('item_$id') != null
          ? RawImage(image: Sprites.image('item_$id'), width: size * .78, height: size * .78, fit: BoxFit.contain, filterQuality: FilterQuality.medium)
          : Text(d.icon, style: TextStyle(fontSize: size * .55)),
    );
  }
}

/// "icon ×n" with the player's stock, red when short.
class NeedChip extends StatelessWidget {
  final String id;
  final int need, have;
  final double size;
  const NeedChip(this.id, this.need, this.have, {super.key, this.size = 30});
  @override
  Widget build(BuildContext context) {
    final ok = have >= need;
    // Tap (or long-press) shows the item's name: small emoji can be hard to tell apart.
    return Tooltip(
      message: '${item(id).name}: có $have, cần $need',
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 2),
      preferBelow: false,
      child: Padding(
        padding: const EdgeInsets.only(right: 6),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ItemIcon(id, size: size),
          Text('$have/$need',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: ok ? greenDark : red)),
        ]),
      ),
    );
  }
}

class Coin extends StatelessWidget {
  final int n;
  final double size;
  final Color? color;
  /// Big amounts as 2,97tr / 296k (HUD).
  final bool short;
  const Coin(this.n, {super.key, this.size = 14, this.color, this.short = false});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Text('🪙', style: TextStyle(fontSize: size)),
        const SizedBox(width: 2),
        Text(short ? fmtShort(n) : fmtNum(n),
            style: TextStyle(fontSize: size, fontWeight: FontWeight.w800, color: color ?? brown)),
      ]);
}

class PillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final Widget? leading;
  final bool dense;
  const PillButton(this.label,
      {super.key, this.onTap, this.color = green, this.leading, this.dense = false});
  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: enabled ? color : Colors.grey.shade400,
      borderRadius: BorderRadius.circular(20),
      elevation: enabled ? 2 : 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: dense ? 10 : 16, vertical: dense ? 6 : 9),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (leading != null) ...[leading!, const SizedBox(width: 4)],
            Text(label,
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: dense ? 12.5 : 14)),
          ]),
        ),
      ),
    );
  }
}

/// Rounded cream card used by panels and sheets.
BoxDecoration cardDeco({Color color = cream}) => BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFD9B97A), width: 2),
      boxShadow: const [BoxShadow(color: Color(0x44000000), blurRadius: 8, offset: Offset(0, 3))],
    );

class SheetHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const SheetHeader(this.title, {super.key, this.trailing});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 4),
        child: Row(children: [
          Expanded(
              child: Text(title,
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: brown))),
          ?trailing,
          IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close_rounded, color: brownLight)),
        ]),
      );
}

/// OCOP stars: the earned ones gold, the rest grey.
class OcopStars extends StatelessWidget {
  final int n;
  final double size;
  final bool all;
  const OcopStars(this.n, {super.key, this.size = 12, this.all = false});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < (all ? 5 : n); i++)
          Icon(Icons.star_rounded, size: size + 2, color: i < n ? const Color(0xFFF2A900) : const Color(0xFFD8CBB0)),
      ]);
}

Future<T?> showFarmSheet<T>(BuildContext context, Widget Function(BuildContext) builder,
    {double height = .72}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      height: MediaQuery.of(ctx).size.height * height,
      decoration: const BoxDecoration(
        color: cream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        border: Border(top: BorderSide(color: Color(0xFFD9B97A), width: 3)),
      ),
      child: SafeArea(top: false, child: builder(ctx)),
    ),
  );
}

/// Rebuilds [builder] every [every]. Unlike StreamBuilder(Stream.periodic),
/// it can be unmounted and mounted again (e.g. scrolled out of a ListView
/// and back), which made release builds show a grey error box.
class Ticking extends StatefulWidget {
  final Duration every;
  final WidgetBuilder builder;
  const Ticking(this.every, {required this.builder, super.key});
  @override
  State<Ticking> createState() => _TickingState();
}

class _TickingState extends State<Ticking> {
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.every, (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}

/// Wraps a button: a tap does [onFire] once (the child's own onTap should
/// call [HoldRepeatState.tap]), holding it repeats [onFire], faster and
/// faster, until the finger lifts or [onFire] returns false.
class HoldRepeat extends StatefulWidget {
  final bool Function() onFire;
  final Widget Function(VoidCallback tap) builder;
  const HoldRepeat({super.key, required this.onFire, required this.builder});
  @override
  State<HoldRepeat> createState() => _HoldRepeatState();
}

class _HoldRepeatState extends State<HoldRepeat> {
  Timer? _timer;
  bool _repeated = false;
  int _n = 0;
  Offset _at = Offset.zero;

  void _down(PointerDownEvent e) {
    _at = e.position;
    _repeated = false;
    _n = 0;
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 380), _step);
  }

  void _step() {
    if (!mounted) return;
    _repeated = true;
    if (!widget.onFire()) return _stop();
    _n++;
    // 220 ms at first, down to 45 ms after a dozen
    final ms = (220 - _n * 15).clamp(45, 220);
    _timer = Timer(Duration(milliseconds: ms), _step);
  }

  void _stop([Object? _]) {
    _timer?.cancel();
    _timer = null;
  }

  void _tap() {
    if (_repeated) return; // the hold already sold
    widget.onFire();
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
        onPointerDown: _down,
        onPointerUp: _stop,
        // the finger slid away (scrolling the list): stop selling
        onPointerMove: (e) {
          if ((e.position - _at).distance > 14) {
            _stop();
            _repeated = true; // and no tap on release either
          }
        },
        onPointerCancel: _stop,
        child: widget.builder(_tap),
      );
}

/// An item's drawn icon inline with text (no badge), or its emoji.
class ItemGlyph extends StatelessWidget {
  final String id;
  final double size;
  const ItemGlyph(this.id, {super.key, this.size = 16});
  @override
  Widget build(BuildContext context) {
    final img = Sprites.image('item_$id');
    return img != null
        ? RawImage(image: img, width: size, height: size, fit: BoxFit.contain, filterQuality: FilterQuality.medium)
        : Text(item(id).icon, style: TextStyle(fontSize: size * .8));
  }
}
