// The cù lao's scenery: an island in the river with a canal down its
// middle (core/farm_far.dart), the ferry landings, and drifting sampans.

import 'dart:math' as math;
import 'dart:ui';

import '../core/defs.dart';
import '../core/farm.dart';
import 'ground.dart';
import 'iso.dart';
import 'sprites.dart';

const _bank = Color(0xFF9C7A4D);

/// Tiles of the ferry landing on the home bank (the river is y -1..1).
const dockX = 18.0, dockY = -.1;

/// The landing at the cù lao's front, all of it over the water in front of
/// the last row of land. Drawn among the objects by depth (FarmPainter): from
/// the ground layer, beds on that row were painted over its roof.
const farDockX = 7.0, farDockY = farY + farSize - .1;
const farDockDepth = farDockX + 2 + farDockY + 2;

void drawFarGround(Canvas c, Iso iso, Farm farm) {
  bool land(int x, int fy) => FarmFar.terrain(x, fy) == 'grass';
  // the river all around
  for (var x = -10; x < farSize + 10; x++) {
    for (var fy = -10; fy < farSize + 10; fy++) {
      if (land(x, fy)) continue;
      final canal = x == farCanalX && fy >= 0 && fy < farSize;
      final d = diamond(iso, x.toDouble(), (farY + fy).toDouble(), 1, 1);
      fillPoly(c, d, canal ? Color.lerp(waterDeep, waterLight, .55)! : Color.lerp(waterDeep, waterLight, hash2(x ~/ 2, fy ~/ 2, 8) * .18)!);
    }
  }
  // land
  for (var x = 0; x < farSize; x++) {
    for (var fy = 0; fy < farSize; fy++) {
      if (!land(x, fy)) continue;
      final y = farY + fy;
      final d = diamond(iso, x.toDouble(), y.toDouble(), 1, 1);
      final tex = Sprites.has('dat_phu_sa') ? 'dat_phu_sa' : groundTexture(Zone.flats, x, fy);
      if (tex == null || !Sprites.tile(c, tex, d)) {
        fillPoly(c, d, hash2(x, fy) < .5 ? const Color(0xFFA9C763) : const Color(0xFFA0BF5A));
      }
      if (Sprites.has('co_hoa') && hash2(x, fy, 3) < .05) {
        Sprites.at(c, 'co_hoa', iso.p(x + .3 + hash2(x, fy, 4) * .4, y + .3 + hash2(x, fy, 5) * .4), 24, flipX: hash2(x, fy, 6) < .5);
      }
      if (!farm.owned(x, y)) fillPoly(c, d, const Color(0x38223311));
      // muddy banks on the sides that face us
      for (final (nx, ny, a, b) in [
        (x, fy + 1, iso.p(x.toDouble(), y + 1.0), iso.p(x + 1.0, y + 1.0)),
        (x + 1, fy, iso.p(x + 1.0, y.toDouble()), iso.p(x + 1.0, y + 1.0)),
      ]) {
        if (!land(nx, ny)) fillPoly(c, [a, b, b + const Offset(0, 6), a + const Offset(0, 6)], _bank);
      }
    }
  }
  // lots for sale
  for (var lot = 0; lot < farLotsPerSide * farLotsPerSide; lot++) {
    if (farm.farLots.contains(lot)) continue;
    final lx = (lot % farLotsPerSide) * lotSize.toDouble(), ly = farY + (lot ~/ farLotsPerSide) * lotSize.toDouble();
    strokePoly(c, diamond(iso, lx + .06, ly + .06, lotSize - .12, lotSize - .12), const Color(0x55FFFFFF), 1.2);
  }
  // the edge of owned land
  for (var x = 0; x < farSize; x++) {
    for (var fy = 0; fy < farSize; fy++) {
      final y = farY + fy;
      if (!farm.owned(x, y) || !land(x, fy)) continue;
      for (final (nx, ny, a, b) in [
        (x, fy - 1, iso.p(x.toDouble(), y.toDouble()), iso.p(x + 1.0, y.toDouble())),
        (x - 1, fy, iso.p(x.toDouble(), y.toDouble()), iso.p(x.toDouble(), y + 1.0)),
        (x, fy + 1, iso.p(x.toDouble(), y + 1.0), iso.p(x + 1.0, y + 1.0)),
        (x + 1, fy, iso.p(x + 1.0, y.toDouble()), iso.p(x + 1.0, y + 1.0)),
      ]) {
        if (land(nx, ny) && !farm.owned(nx, farY + ny)) line(c, a, b, const Color(0xAAF5E6B8), 1.6);
      }
    }
  }
  if (farm.has('cau_be_tong')) {
    drawConcreteBridge(c, iso);
  } else {
    _monkeyBridge(c, iso);
  }
  // nipa palms and reeds in the shallows
  for (var x = -2; x < farSize + 2; x++) {
    for (var fy = -2; fy < farSize + 2; fy++) {
      if (land(x, fy) || x == farCanalX) continue;
      final shore = land(x - 1, fy) || land(x, fy - 1) || land(x + 1, fy) || land(x, fy + 1);
      // the landing in front stays clear
      if (!shore || (fy >= farSize && x >= 6 && x <= 10)) continue;
      if (hash2(x, fy, 61) > .42) continue;
      final at = iso.p(x + .5, farY + fy + .5);
      if (hash2(x, fy, 62) < .6) {
        _nipa(c, at, .8 + hash2(x, fy, 63) * .4, x * 7 + fy);
      } else if (!Sprites.at(c, 'lau', at + const Offset(0, 3), 30, flipX: hash2(x, fy, 64) < .5)) {
        for (var k = 0; k < 5; k++) {
          final dx = (k - 2) * 2.4;
          line(c, at + Offset(dx, 2), at + Offset(dx * 1.3, -10), const Color(0xFF5E8F2F), 1.4);
        }
      }
    }
  }
}

/// A clump of nipa palm (dừa nước): `dua_nuoc` art when there is some.
void _nipa(Canvas c, Offset at, double s, int seed) {
  if (Sprites.at(c, 'dua_nuoc', at + const Offset(0, 4), 44 * s, flipX: seed.isOdd)) return;
  oval(c, at + const Offset(0, 2), 9 * s, 3.5 * s, const Color(0x33103040));
  for (var i = 0; i < 7; i++) {
    final a = -math.pi / 2 + (i - 3) * .33;
    final tip = at + Offset(math.cos(a) * 20 * s, math.sin(a) * 30 * s);
    final mid = Offset.lerp(at, tip, .6)! + Offset((i - 3) * .8, -3 * s);
    line(c, at, mid, const Color(0xFF7A8B3A), 1.4);
    final leaf = Path()
      ..moveTo(at.dx, at.dy - 4 * s)
      ..quadraticBezierTo(mid.dx - 4 * s, mid.dy, tip.dx, tip.dy)
      ..quadraticBezierTo(mid.dx + 4 * s, mid.dy, at.dx, at.dy - 4 * s);
    pathFill(c, leaf, i.isEven ? const Color(0xFF4F8F3A) : const Color(0xFF63A548));
  }
}

/// The monkey bridge (cầu khỉ) over the canal.
void _monkeyBridge(Canvas c, Iso iso) {
  const x0 = farCanalX - .2, x1 = farCanalX + 1.2, y = farY + farBridgeY + .5;
  if (Sprites.has('cau_khi')) {
    final a = iso.p(x0, y), b = iso.p(x1, y);
    Sprites.at(c, 'cau_khi', Offset((a.dx + b.dx) / 2, math.max(a.dy, b.dy) + 4), (b.dx - a.dx).abs() * 1.4);
    return;
  }
  const bamboo = Color(0xFFC9A75A), dark = Color(0xFF8E7138);
  for (final x in [farCanalX + .25, farCanalX + .75]) {
    line(c, iso.p(x, y - .12, -4), iso.p(x, y + .12, 16), dark, 1.6);
    line(c, iso.p(x, y + .12, -4), iso.p(x, y - .12, 16), dark, 1.6);
  }
  line(c, iso.p(x0, y, 3), iso.p(x1, y, 3), bamboo, 3);
  line(c, iso.p(x0, y, 14), iso.p(x1, y, 14), bamboo, 1.6);
}

/// Cầu bê tông (1.19), in place of the monkey bridge: `cau_culao` art (not
/// `cau_be_tong`, which is the village road bridge over the river)
/// when there is some.
void drawConcreteBridge(Canvas c, Iso iso, {double cx = farCanalX + .0, double cy = farY + farBridgeY + .5}) {
  final x0 = cx - .25, x1 = cx + 1.25, y = cy;
  if (Sprites.has('cau_culao')) {
    final a = iso.p(x0, y), b = iso.p(x1, y);
    Sprites.at(c, 'cau_culao', Offset((a.dx + b.dx) / 2, math.max(a.dy, b.dy) + 4), (b.dx - a.dx).abs() * 1.4);
    return;
  }
  const deck = Color(0xFFCFCBC4), side = Color(0xFF9E9A93), rail = Color(0xFFE0DDD6);
  // two piers in the water
  for (final px in [cx + .3, cx + .7]) {
    box(c, iso, px - .06, y - .25, .12, .5, -6, 6, side, shade(side, -.05), shade(side, -.15));
  }
  // a slightly arched deck
  box(c, iso, x0, y - .3, x1 - x0, .6, 6, 9, deck, shade(deck, -.08), shade(deck, -.18));
  for (final ry in [y - .3, y + .3]) {
    line(c, iso.p(x0, ry, 9), iso.p(x1, ry, 9), rail, 1.2);
    line(c, iso.p(x0, ry, 15), iso.p(x1, ry, 15), rail, 1.6);
    for (var i = 0; i <= 5; i++) {
      final px = x0 + (x1 - x0) * i / 5;
      line(c, iso.p(px, ry, 9), iso.p(px, ry, 15), rail, 1);
    }
  }
}

/// A wooden ferry landing two tiles long over the water: `ben_do` art when
/// there is some.
void drawDock(Canvas c, Iso iso, double x, double y) {
  if (Sprites.foot(c, iso, 'ben_do', x, y, 2, 2)) return;
  for (final (px, py) in [(x + .1, y + 1.7), (x + 1.5, y + 1.7), (x + .1, y + .6), (x + 1.5, y + .6)]) {
    line(c, iso.p(px, py, -8), iso.p(px, py, 7), const Color(0xFF5A3D28), 2.4);
  }
  box(c, iso, x, y, 1.6, 1.8, 3, 6, const Color(0xFFB08455), const Color(0xFF8A6240), const Color(0xFF7A5230));
  for (var i = 1; i < 6; i++) {
    line(c, iso.p(x, y + i * .3, 6), iso.p(x + 1.6, y + i * .3, 6), const Color(0x668A6240), 1);
  }
  // a sign on a post
  final f = iso.p(x + 1.45, y + .2, 6);
  line(c, f, f - const Offset(0, 22), const Color(0xFF6B4423), 2);
  final r = RRect.fromRectAndRadius(Rect.fromCenter(center: f - const Offset(0, 26), width: 34, height: 13), const Radius.circular(3));
  c.drawRRect(r, Paint()..color = const Color(0xFFB98A55));
  text(c, 'BẾN ĐÒ', f - const Offset(0, 26), 7, color: const Color(0xFFFFF3D6), weight: FontWeight.w900);
}

/// On the home bank: the landing once built, before that a sign telling of
/// the cù lao (from a few levels before it opens).
void drawHomeDock(Canvas c, Iso iso, Farm farm) {
  if (farm.farOpen) return drawDock(c, iso, dockX, dockY);
  if (farm.level < farOpenLevel - 10) return;
  final f = iso.p(dockX + .8, 2.1);
  line(c, f, f - const Offset(0, 20), const Color(0xFF6B4423), 2.4);
  final r = RRect.fromRectAndRadius(Rect.fromCenter(center: f - const Offset(0, 27), width: 62, height: 22), const Radius.circular(4));
  c.drawRRect(r, Paint()..color = const Color(0xFFB98A55));
  text(c, 'SANG CÙ LAO', f - const Offset(0, 32), 7, color: const Color(0xFFFFF3D6), weight: FontWeight.w900);
  text(c, farm.level < farOpenLevel ? '🔒 Cấp $farOpenLevel' : '⛵ Dựng bến', f - const Offset(0, 22), 7.5,
      color: const Color(0xFFFFFFFF), weight: FontWeight.w800);
}

/// Glints on the river around the island, and two sampans going by.
void drawFarWater(Canvas c, Iso iso, double t, {required double night}) {
  for (var i = 0; i < 90; i++) {
    final x = -9 + hash2(i, 3) * (farSize + 18), fy = -9 + hash2(i, 4) * (farSize + 18);
    if (FarmFar.terrain(x.floor(), fy.floor()) != 'water') continue;
    final a = (math.sin(t * 2 + i) + 1) / 2;
    final p = iso.p(x + math.sin(t * .2 + i) * .4, farY + fy);
    line(c, p, p + const Offset(7, 0), Color.fromRGBO(255, 255, 255, (.2 + .35 * a) * (1 - night * .6)), 1.3);
  }
  if (night > .5 || !Sprites.has('thuyen_cheo')) return;
  for (final (lane, speed, off) in const [(farSize + 3.4, .30, 0.0), (farSize + 6.2, .22, 21.0)]) {
    // along the front of the island, in and out of the river's haze
    final span = farSize + 16.0;
    final k = (t * speed + off) % span;
    final bx = -8 + k;
    final a = math.min(1.0, math.min(k, span - k) / 2.5);
    final p = iso.p(bx, farY + lane);
    c.saveLayer(Rect.fromCenter(center: p, width: 160, height: 140), Paint()..color = Color.fromRGBO(255, 255, 255, a));
    Sprites.at(c, 'thuyen_cheo', p + Offset(0, 14 + math.sin(t * 1.6 + off) * .7), 58);
    c.restore();
  }
}
