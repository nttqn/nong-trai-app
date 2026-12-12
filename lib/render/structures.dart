// Draws every placed object: plots, pens, ponds, workshops, the house,
// village projects, decorations and obstacles.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import '../core/calendar.dart' show festivalDecos;
import '../core/daynight.dart';
import '../core/defs.dart';
import '../core/farm.dart';
import 'animals.dart';
import 'decos.dart';
import 'ground.dart' show hash2;
import 'iso.dart';
import 'moving.dart';
import 'plants.dart';
import 'sprites.dart';

const mudWall = Color(0xFFD9C29A), plaster = Color(0xFFF3DC8E), brick = Color(0xFFB5523B);
const wood = Color(0xFF8A5A33), woodDark = Color(0xFF6B4226);
const doorCol = Color(0xFF6D4126), windowCol = Color(0xFF3E5566);

void drawObj(Canvas c, Iso iso, Farm farm, Obj o, double t) => withFlip(c, iso, o, () => _drawObj(c, iso, farm, o, t));

/// Runs [draw] for [o] as it stands unturned, mirrored left-right onto
/// its turned footprint (Xoay). Mirroring a tile grid about a vertical
/// screen line swaps x and y, so the turned footprint (w and h swapped)
/// is exactly the mirror image of the unturned one about their centres.
void withFlip(Canvas c, Iso iso, Obj o, void Function() draw) {
  if (!o.flip) return draw();
  final real = iso.p(o.x + o.w / 2, o.y + o.h / 2).dx;
  o.flip = false;
  final s = real + iso.p(o.x + o.w / 2, o.y + o.h / 2).dx;
  final was = Sprites.mirror;
  c.save();
  c.translate(s, 0);
  c.scale(-1, 1);
  Sprites.mirror = s;
  try {
    draw();
  } finally {
    Sprites.mirror = was;
    c.restore();
    o.flip = true;
  }
}

void _drawObj(Canvas c, Iso iso, Farm farm, Obj o, double t) {
  final x = o.x.toDouble(), y = o.y.toDouble();
  final foot = iso.p(x + o.w / 2, y + o.h / 2);
  final w = o.w.toDouble(), h = o.h.toDouble();
  bool sprite(String key) => Sprites.foot(c, iso, key, x, y, w, h);
  switch (o.def.kind) {
    case BKind.paddy:
      _paddy(c, iso, farm, o, t);
    case BKind.bed:
      _bed(c, iso, farm, o, t);
    case BKind.pen:
      _pen(c, iso, farm, o, t);
    case BKind.pond:
      _pond(c, iso, farm, o, t);
    case BKind.tree:
      final fruit = farm.progress(o);
      if (!(farm.isReady(o) && sprite('${o.type}_qua')) && !sprite(o.type)) {
        drawTree(c, o.type, foot, fruit >= 1 ? 1 : fruit * .7, t, o.id);
      }
    case BKind.factory:
      if (sprite(o.type)) {
        if (o.jobs.isNotEmpty && farm.now() < o.jobs.last.end) _smoke(c, iso.p(x + 1, y + .8, 52), t);
      } else {
        _factory(c, iso, farm, o, t);
      }
    case BKind.house:
      // styles added later (1.10: nhà thờ họ) show the top painted one
      // until their own art is in (PROMPTS.md đợt 17)
      if (!sprite('nha_${o.level}') && !(o.level > 4 && sprite('nha_4'))) drawHouse(c, iso, x, y, o.level, t);
    case BKind.storage:
      // levels without art of their own look like the highest that has
      if (!sprite('nha_kho_${o.level}') && !(o.level > 4 && sprite('nha_kho_4')) && !(o.level > 2 && sprite('nha_kho_2')) && !sprite('nha_kho')) {
        _warehouse(c, iso, x, y, o.level);
      }
    case BKind.project:
      if (!sprite(o.type)) _project(c, iso, o.type, x, y, t);
    case BKind.deco:
      if (o.type == 'cho') {
        if (!sprite('cho')) _kennel(c, foot);
        // in front of the kennel (its front corner is foot + (0, 16)), on the ground
        _dog(c, foot + const Offset(-6, 15.5), t, o.end > farm.now(), o.id);
      } else if (o.type == 'san_phoi') {
        // art per state when there is some (art/PROMPTS.md batch 9)
        final key = farm.yard.isEmpty
            ? 'san_phoi'
            : farm.yardDone
                ? 'san_phoi_kho'
                : farm.yardCover
                    ? 'san_phoi_bat'
                    : 'san_phoi_thoc';
        if (!sprite(key)) {
          if (!sprite('san_phoi')) _yardBase(c, iso, x, y);
          _yardGrain(c, iso, farm, x, y, t);
        }
      } else if (o.type == 'bu_nhin') {
        // the scarecrow sways on its pole in the breeze, with a gust now and then
        final gust = math.max(0.0, math.sin(t * .45 + o.id)) * math.sin(t * 5.5 + o.id);
        c.save();
        c.translate(foot.dx, foot.dy);
        c.rotate(math.sin(t * 1.3 + o.id * 1.7) * .03 + gust * .05);
        c.translate(-foot.dx, -foot.dy);
        if (!sprite(o.type)) _deco(c, iso, o.type, x, y, foot, t, o.id);
        c.restore();
      } else if (o.type == 'duong_gach') {
        drawBrickPath(c, iso, x, y);
      } else if (o.type == 'ham_chua') {
        // its own art when there is some (PROMPTS.md batch 14), else the
        // brick warehouse's, else a laterite-stone cellar drawn in code
        if (!sprite('ham_chua') && !sprite('nha_kho_1')) _cellar(c, iso, x, y);
      } else if (o.type == 'vua_lua') {
        // its own art when there is some (PROMPTS.md đợt 19)
        if (!sprite('vua_lua')) _granary(c, iso, x, y);
      } else if (!drawMovingDeco(c, iso, o.type, x, y, t, o.id) && !sprite(o.type)) {
        _deco(c, iso, o.type, x, y, foot, t, o.id);
      }
    case BKind.obstacle:
      if (!sprite(o.type)) _obstacle(c, o.type, foot, o.id);
  }
}

/// Code-drawn Hầm chứa: a low laterite-stone cellar half sunk in a grassy
/// mound, a dark arched door on the front and a tiled hood over it.
void _cellar(Canvas c, Iso iso, double x, double y) {
  const stone = Color(0xFFB5652F), mound = Color(0xFF7FAE4A);
  fillPoly(c, diamond(iso, x + .05, y + .05, 1.9, 1.9), const Color(0xFFC9B48A));
  wallBox(c, iso, x + .2, y + .2, 1.6, 1.6, 0, 22, stone);
  // grass on the roof, a rounded mound
  fillPoly(c, diamond(iso, x + .15, y + .15, 1.7, 1.7, 22), mound);
  oval(c, iso.p(x + 1, y + 1, 30), 30, 12, shade(mound, .1));
  // laterite blocks
  for (var i = 1; i < 4; i++) {
    line(c, iso.p(x + .2, y + 1.8, i * 5.5), iso.p(x + 1.8, y + 1.8, i * 5.5), shade(stone, -.25), .8);
    line(c, iso.p(x + 1.8, y + .2, i * 5.5), iso.p(x + 1.8, y + 1.8, i * 5.5), shade(stone, -.25), .8);
  }
  // the arched door on the lower-left face
  final d0 = iso.p(x + .75, y + 1.8, 0), d1 = iso.p(x + 1.25, y + 1.8, 0);
  final top = iso.p(x + 1, y + 1.8, 17);
  final door = Path()
    ..moveTo(d0.dx, d0.dy)
    ..lineTo(d0.dx, d0.dy - 10)
    ..quadraticBezierTo(top.dx, top.dy - 4, d1.dx, d1.dy - 10)
    ..lineTo(d1.dx, d1.dy)
    ..close();
  pathFill(c, door, const Color(0xFF3B2A1C));
  pathStroke(c, door, const Color(0xFF7A4A24), 1.5);
  // a few jars and sacks by the door
  oval(c, iso.p(x + .5, y + 2.05, 4), 4, 5, const Color(0xFF8D5A3A));
  oval(c, iso.p(x + 1.55, y + 2.05, 4), 5, 4, const Color(0xFFE8D9A8));
}

/// Code-drawn Vựa lúa: a raised wooden granary on stilts, a big woven
/// bamboo bin (cót) of paddy with a conical thatch hat, sacks by the ladder.
void _granary(Canvas c, Iso iso, double x, double y) {
  const post = Color(0xFF6D4C30), floor = Color(0xFFA67C52), cot = Color(0xFFD9B97A);
  fillPoly(c, diamond(iso, x + .05, y + .05, 1.9, 1.9), const Color(0xFFC9B48A));
  shadow(c, iso.p(x + 1, y + 1), 38, 16);
  // stilts on flat stones
  for (final (px, py) in [(.25, .25), (1.75, .25), (1.75, 1.75), (.25, 1.75)]) {
    final f = iso.p(x + px, y + py);
    oval(c, f, 5, 2.4, const Color(0xFF9E9E9E));
    line(c, f, f - const Offset(0, 14), post, 3.2);
  }
  // wooden floor
  box(c, iso, x + .15, y + .15, 1.7, 1.7, 14, 18, floor, shade(floor, -.1), shade(floor, -.22));
  // the woven bin (cót): a tall cylinder of plaited bamboo under a
  // conical thatch hat, the way paddy is kept in the countryside
  const r = 30.0, h = 36.0;
  final m = iso.p(x + 1, y + 1, 18);
  c.drawRect(Rect.fromLTWH(m.dx - r, m.dy - h, r * 2, h), Paint()..color = cot);
  oval(c, m, r, r * .45, cot);
  // shading on the right half
  c.drawRect(Rect.fromLTWH(m.dx + r * .35, m.dy - h, r * .65, h), Paint()..color = const Color(0x22000000));
  for (var i = 1; i < 7; i++) {
    final yy = m.dy - i * h / 7;
    line(c, Offset(m.dx - r, yy), Offset(m.dx + r, yy), shade(cot, -.2), .9);
  }
  for (var i = -4; i <= 4; i++) {
    final dx = i * r / 4.6;
    line(c, Offset(m.dx + dx, m.dy - h), Offset(m.dx + dx, m.dy + r * .45 * math.sqrt(1 - (dx / r) * (dx / r))),
        shade(cot, -.12), .6);
  }
  // a rope band
  line(c, Offset(m.dx - r, m.dy - h * .55), Offset(m.dx + r, m.dy - h * .55), const Color(0xFF8D6E4C), 2);
  // conical thatch hat
  final top = m - Offset(0, h);
  final apex = top - const Offset(0, 34);
  const thatch = Color(0xFFD4A94F);
  final hat = Path()
    ..moveTo(top.dx - r - 6, top.dy + 2)
    ..quadraticBezierTo(top.dx, top.dy + r * .55 + 6, top.dx + r + 6, top.dy + 2)
    ..lineTo(apex.dx, apex.dy)
    ..close();
  pathFill(c, hat, thatch);
  final shadeHat = Path()
    ..moveTo(apex.dx, apex.dy)
    ..lineTo(top.dx + r + 6, top.dy + 2)
    ..quadraticBezierTo(top.dx + r * .5, top.dy + r * .5, top.dx + 4, top.dy + r * .55 + 5)
    ..close();
  pathFill(c, shadeHat, shade(thatch, -.15));
  for (var i = -3; i <= 3; i++) {
    final e = Offset(top.dx + i * (r + 6) / 3.4, top.dy + 2 + (r * .5) * (1 - (i * i) / 12));
    line(c, apex, Offset.lerp(apex, e, .96)!, shade(thatch, -.25), .7);
  }
  oval(c, apex + const Offset(0, 2), 3, 2, shade(thatch, -.3));
  // ladder and sacks in front
  final l0 = iso.p(x + .8, y + 2.15), l1 = iso.p(x + .8, y + 1.85, 16);
  line(c, l0 + const Offset(-4, 0), l1 + const Offset(-4, 0), post, 1.6);
  line(c, l0 + const Offset(4, 0), l1 + const Offset(4, 0), post, 1.6);
  for (var i = 1; i < 4; i++) {
    final q = Offset.lerp(l0, l1, i / 4)!;
    line(c, q + const Offset(-4, 0), q + const Offset(4, 0), post, 1.2);
  }
  oval(c, iso.p(x + 1.45, y + 2.1, 4), 5.5, 4.5, const Color(0xFFF5E6C4));
  oval(c, iso.p(x + 1.7, y + 2.0, 4), 5, 4, const Color(0xFFEBD9AE));
}

/// Code-drawn warehouse: wooden barn, brick walls from level 1, a bigger
/// tiled roof at level 2; sacks by the door.
void _warehouse(Canvas c, Iso iso, double x, double y, int lv) {
  fillPoly(c, diamond(iso, x + .05, y + .05, 1.9, 1.9), const Color(0xFFC9B48A));
  final wall = lv == 0 ? const Color(0xFFA9774A) : const Color(0xFFC1603F);
  final zTop = lv == 2 ? 40.0 : 32.0;
  wallBox(c, iso, x + .25, y + .3, 1.5, 1.35, 0, zTop, wall);
  if (lv == 0) {
    for (var i = 1; i < 6; i++) {
      final k = i / 6;
      line(c, iso.p(x + .25 + 1.5 * k, y + 1.65, 0), iso.p(x + .25 + 1.5 * k, y + 1.65, zTop), shade(wall, -.2), 1);
    }
  }
  // big double door on the front-left face
  leftWallRect(c, iso, x + .6, y + 1.65, x + 1.4, 0, zTop * .7, const Color(0xFF6D4C2F));
  line(c, iso.p(x + 1.0, y + 1.65, 0), iso.p(x + 1.0, y + 1.65, zTop * .7), const Color(0xFF4E342E), 1.2);
  hipRoof(c, iso, x + .25, y + .3, 1.5, 1.35, zTop, lv == 2 ? 24 : 20,
      lv == 0 ? RoofStyle.thatch : (lv == 1 ? RoofStyle.tile : RoofStyle.darkTile));
  // sacks
  for (final (dx, dy) in [(.2, 1.75), (.38, 1.82)]) {
    final p = iso.p(x + dx, y + dy, 0);
    oval(c, p + const Offset(0, -5), 6, 7, const Color(0xFFE8D7A9));
  }
}

void _smoke(Canvas c, Offset top, double t) {
  for (var i = 0; i < 3; i++) {
    final k = (t * .5 + i / 3) % 1;
    circle(c, top + Offset(math.sin(k * 6 + i) * 4, -k * 22), 3 + k * 5, Color.fromRGBO(240, 240, 240, .55 * (1 - k)));
  }
}

/// Crop growth stage for sprites: 1 seedling, 2 growing, 3 ripe.
int cropStage(Farm farm, Obj o) => farm.isReady(o) ? 3 : (farm.progress(o) < .4 ? 1 : 2);

/// One crop sprite filling the plot; false when missing.
bool _cropSprite(Canvas c, Iso iso, Farm farm, Obj o, double z) =>
    Sprites.foot(c, iso, '${o.crop}_${cropStage(farm, o)}', o.x + .1, o.y + .1, .8, .8, z: z);

// ------------------------------------------------------------------ plots
/// A paddy or bed drawn wholly from art: nothing on it moves, so its base
/// (and its crop, when nothing tall stands right behind) is recorded into
/// the ground picture instead of being drawn every frame (FarmPainter;
/// all-rice farms of 1000 plots lagged, 2026-12-07).
bool plotFromArt(Obj o) {
  final k = o.def.kind;
  if (k != BKind.paddy && k != BKind.bed) return false;
  if (!Sprites.has(k == BKind.paddy ? 'ruong' : 'luong')) return false;
  final c = o.crop;
  return c == null || (Sprites.has('${c}_1') && Sprites.has('${c}_2') && Sprites.has('${c}_3'));
}

/// The plot's base sprite (see [plotFromArt]).
void drawPlotBase(Canvas c, Iso iso, Obj o) =>
    Sprites.foot(c, iso, o.def.kind == BKind.paddy ? 'ruong' : 'luong', o.x.toDouble(), o.y.toDouble(), 1, 1);

/// The crop sprite on a [plotFromArt] plot, as [drawObj] draws it.
void drawPlotCrop(Canvas c, Iso iso, Farm farm, Obj o) {
  if (o.crop != null) _cropSprite(c, iso, farm, o, 0);
}

/// When the crop on [o] next changes picture (seedling → growing → ripe),
/// ms; null when it no longer will.
int? plotStageChange(Farm farm, Obj o) {
  if (o.crop == null || o.end == 0) return null;
  final t = farm.now();
  final mid = o.start + ((o.end - o.start) * .4).ceil();
  if (t < mid) return mid;
  if (t < o.end) return o.end;
  return null;
}

void _paddy(Canvas c, Iso iso, Farm farm, Obj o, double t) {
  final x = o.x.toDouble(), y = o.y.toDouble();
  if (Sprites.foot(c, iso, 'ruong', x, y, 1, 1)) {
    if (o.crop != null && !_cropSprite(c, iso, farm, o, 0)) _paddyCrops(c, iso, farm, o, t);
    return;
  }
  fillPoly(c, diamond(iso, x, y, 1, 1), const Color(0xFF9C7A4D)); // dike
  final inner = diamond(iso, x + .1, y + .1, .8, .8, -1);
  fillPoly(c, inner, const Color(0xFF6FA9A0));
  // sky reflection
  final r = (math.sin(t * .8 + o.id) + 1) / 2;
  line(c, iso.p(x + .25, y + .3, -1), iso.p(x + .5, y + .3, -1), Color.fromRGBO(255, 255, 255, .25 + .2 * r), 1.2);
  strokePoly(c, diamond(iso, x, y, 1, 1), const Color(0xFF8A6A40), 1);
  if (o.crop == null || _cropSprite(c, iso, farm, o, -1)) return;
  _paddyCrops(c, iso, farm, o, t);
}

void _paddyCrops(Canvas c, Iso iso, Farm farm, Obj o, double t) {
  final x = o.x.toDouble(), y = o.y.toDouble();
  final g = farm.progress(o);
  final ripe = farm.isReady(o);
  for (var j = 0; j < 3; j++) {
    for (var i = 0; i < 3; i++) {
      drawRice(c, iso.p(x + .22 + i * .28, y + .22 + j * .28, -1), g, ripe, t, o.id * 9 + i + j * 3, crop: o.crop);
    }
  }
}

void _bed(Canvas c, Iso iso, Farm farm, Obj o, double t) {
  final x = o.x.toDouble(), y = o.y.toDouble();
  if (Sprites.foot(c, iso, 'luong', x, y, 1, 1)) {
    if (o.crop != null && !_cropSprite(c, iso, farm, o, 0)) _bedCrops(c, iso, farm, o, t);
    return;
  }
  fillPoly(c, diamond(iso, x + .04, y + .04, .92, .92), const Color(0xFF8B5E3C));
  for (var k = 0; k < 3; k++) {
    final yy = y + .2 + k * .3;
    fillPoly(c, [iso.p(x + .1, yy - .08, 1.5), iso.p(x + .9, yy - .08, 1.5), iso.p(x + .9, yy + .08, 1.5), iso.p(x + .1, yy + .08, 1.5)],
        const Color(0xFFA0714A));
    line(c, iso.p(x + .1, yy + .08, 1.5), iso.p(x + .9, yy + .08, 1.5), const Color(0xFF6E4A2C), 1);
  }
  if (o.crop == null || _cropSprite(c, iso, farm, o, 1.5)) return;
  _bedCrops(c, iso, farm, o, t);
}

void _bedCrops(Canvas c, Iso iso, Farm farm, Obj o, double t) {
  final x = o.x.toDouble(), y = o.y.toDouble();
  final g = farm.progress(o);
  final ripe = farm.isReady(o);
  for (var k = 0; k < 3; k++) {
    for (var i = 0; i < 2; i++) {
      drawBedCrop(c, o.crop!, iso.p(x + .3 + i * .4, y + .2 + k * .3, 1.5), g, ripe, t, o.id * 7 + k * 2 + i);
    }
  }
}

// ------------------------------------------------------------------ pens
void _pen(Canvas c, Iso iso, Farm farm, Obj o, double t) {
  final x = o.x.toDouble(), y = o.y.toDouble();
  final a = animalForPen(o.type)!;
  final penSprite = Sprites.foot(c, iso, o.type, x, y, 2, 2);
  if (!penSprite) _penBack(c, iso, farm, o, a);
  _penAnimals(c, iso, farm, o, a, t);
  if (!penSprite) _fence(c, iso, x, y, 2, 2, gateFront: true, back: false);
}

/// Animal sprite widths (px at zoom 1; a tile is 64 wide).
const _animalWidth = {'ga': 15.0, 'vit': 16.0, 'lon': 24.0, 'trau': 31.0, 'bo': 30.0, 'de': 22.0, 'ong': 14.0};

void _penBack(Canvas c, Iso iso, Farm farm, Obj o, AnimalDef a) {
  final x = o.x.toDouble(), y = o.y.toDouble();
  final ground = switch (a.id) {
    'lon' => const Color(0xFF9E7B57),
    'vit' => const Color(0xFFA9B76A),
    'trau' || 'bo' => const Color(0xFFB59B62),
    'de' => const Color(0xFFA9B76A),
    'ong' => const Color(0xFF9CC25A),
    'tamto' => const Color(0xFFCDB58A),
    _ => const Color(0xFFD7BE7E),
  };
  fillPoly(c, diamond(iso, x + .05, y + .05, 1.9, 1.9), ground);
  for (var i = 0; i < 14; i++) {
    final p = iso.p(x + .2 + hash2(o.id, i) * 1.6, y + .2 + hash2(i, o.id) * 1.6);
    line(c, p, p + const Offset(3, -1), shade(ground, .12), 1);
  }
  if (a.id == 'ong') {
    // wooden hives among the flowers
    for (var i = 0; i < 3; i++) {
      final hx = x + .45 + (i % 2) * .8, hy = y + .45 + i * .4;
      box(c, iso, hx, hy, .32, .32, 0, 12, const Color(0xFFE0B26A), const Color(0xFFB98543), const Color(0xFF9C6E35));
      box(c, iso, hx - .03, hy - .03, .38, .38, 12, 14, const Color(0xFF8D6E4C), const Color(0xFF6D543A), const Color(0xFF5B4530));
    }
    for (var i = 0; i < 10; i++) {
      final p = iso.p(x + .2 + hash2(o.id + 3, i) * 1.6, y + .2 + hash2(i + 5, o.id) * 1.6);
      circle(c, p + const Offset(0, -2), 1.6, i.isEven ? const Color(0xFFFFD54F) : const Color(0xFFFFFFFF));
    }
  }
  if (a.id == 'tamto') {
    for (var i = 0; i < 4; i++) {
      final p = iso.p(x + .75 + (i % 2) * .7, y + .75 + (i ~/ 2) * .6);
      line(c, p + const Offset(-8, 0), p + const Offset(-8, -6), const Color(0xFF7A5230), 1.2);
      line(c, p + const Offset(8, 0), p + const Offset(8, -6), const Color(0xFF7A5230), 1.2);
      oval(c, p + const Offset(0, -7), 11, 5, const Color(0xFFC9A66B));
      ovalStroke(c, p + const Offset(0, -7), 11, 5, const Color(0xFF9C7A4D), 1);
      oval(c, p + const Offset(0, -7.5), 8, 3.4, const Color(0xFF7CB342)); // mulberry leaves
    }
  }
  if (a.id == 'vit' || a.id == 'trau') {
    // small pool / mud wallow
    final pc = iso.p(x + .55, y + 1.4);
    oval(c, pc, 16, 7, a.id == 'vit' ? const Color(0xFF5DA9CF) : const Color(0xFF7A6247));
    ovalStroke(c, pc, 16, 7, const Color(0x55FFFFFF), 1);
  }
  _fence(c, iso, x, y, 2, 2, back: true);
  // shed at the back corner
  final roof = a.id == 'ga' || a.id == 'vit' ? RoofStyle.thatch : RoofStyle.tile;
  wallBox(c, iso, x + .15, y + .15, .9, .75, 0, 16, const Color(0xFFC8A777));
  leftWallRect(c, iso, x + .4, y + .9, x + .75, 0, 11, const Color(0xFF4A3424));
  gableRoof(c, iso, x + .15, y + .15, .9, .75, 16, 11, roof, alongX: false, gableWall: const Color(0xFFC8A777));
  // trough
  {
    box(c, iso, x + 1.2, y + .2, .6, .25, 0, 4, const Color(0xFF7D5A3A), const Color(0xFF6B4A2E), const Color(0xFF5A3D25));
    if (o.end != 0 && !farm.isReady(o)) {
      fillPoly(c, diamond(iso, x + 1.25, y + .23, .5, .19, 4), a.feed == 'cam' ? const Color(0xFFBCAAA4) : const Color(0xFFE8C766));
    }
  }
}

void _penAnimals(Canvas c, Iso iso, Farm farm, Obj o, AnimalDef a, double t) {
  final x = o.x.toDouble(), y = o.y.toDouble();
  final n = o.count;
  // at night the bees are in their hives and the others sleep
  final asleep = nightAt(farm.now()) > .55;
  if (a.id == 'tamto') {
    // silkworms nibbling on the trays (they do not wander or sleep)
    for (var i = 0; i < n; i++) {
      final p = iso.p(x + .75 + (i % 2) * .7, y + .75 + (i ~/ 2) * (n > 4 ? .42 : .6)) + const Offset(0, -8);
      for (var k = 0; k < 3; k++) {
        final w = p + Offset(-5 + k * 5.0, (k % 2) * 1.5 - .5);
        final wig = math.sin(t * 2 + i + k) * .8;
        line(c, w, w + Offset(3, wig), const Color(0xFFF5F0E1), 1.8);
      }
    }
  } else if (a.id == 'ong') {
    if (asleep) return;
    // bees just buzz around the hives
    for (var i = 0; i < n; i++) {
      final px = x + 1 + math.cos(t * .35 + i * 2.1) * .55;
      final py = y + 1.15 + math.sin(t * .28 + i * 1.3) * .5;
      final pos = iso.p(px, py);
      if (!Sprites.at(c, a.id, pos, _animalWidth[a.id] ?? 14)) drawAnimal(c, a.id, pos, 1, t, i.toDouble());
    }
  } else {
    final hungry = o.end == 0;
    final fedAgo = hungry ? 1e9 : (farm.now() - o.start) / 1000;
    // draw back to front so nearer animals overlap farther ones
    final beats = [for (var i = 0; i < n; i++) asleep ? _sleepBeat(iso, o, a.id, i, n) : _beat(iso, o, i, n, t, hungry)]..sort((p, q) => p.pos.dy.compareTo(q.pos.dy));
    for (final b in beats) {
      _drawAnimalBeat(c, a.id, b, t, (hungry || asleep) && b.i == beats.first.i);
      if (fedAgo < 4) _heart(c, b, fedAgo);
    }
  }
  // products on the ground
  if (farm.isReady(o)) {
    for (var i = 0; i < math.min(n, 6); i++) {
      final p = iso.p(x + .4 + (i % 3) * .5, y + 1.75 - (i ~/ 3) * .3);
      if (a.product == 'ken') {
        oval(c, p, 2.4, 1.6, const Color(0xFFFFF59D));
      }
      if (a.product == 'trung' || a.product == 'trungvit') {
        oval(c, p, 2.6, 3.2, a.product == 'trung' ? const Color(0xFFF3E3C3) : const Color(0xFFCFE8DF));
      }
    }
  }
}

void _fence(Canvas c, Iso iso, double x, double y, double w, double h, {bool gateFront = false, required bool back}) {
  const post = Color(0xFF7A5230), rail = Color(0xFFA67A4A);
  void run(double x0, double y0, double x1, double y1, int n, {bool front = false}) {
    for (var i = 0; i <= n; i++) {
      final f = i / n;
      final p = iso.p(x0 + (x1 - x0) * f, y0 + (y1 - y0) * f);
      if (front && gateFront && i > n / 2 - 1 && i < n / 2 + 1) continue;
      line(c, p, p - const Offset(0, 9), post, 2);
    }
    for (final z in [4.0, 8.0]) {
      if (front && gateFront) {
        line(c, iso.p(x0, y0, z), iso.p(x0 + (x1 - x0) * .38, y0 + (y1 - y0) * .38, z), rail, 1.4);
        line(c, iso.p(x0 + (x1 - x0) * .62, y0 + (y1 - y0) * .62, z), iso.p(x1, y1, z), rail, 1.4);
      } else {
        line(c, iso.p(x0, y0, z), iso.p(x1, y1, z), rail, 1.4);
      }
    }
  }
  if (back) {
    run(x, y, x + w, y, 6);
    run(x, y, x, y + h, 6);
  } else {
    run(x + w, y, x + w, y + h, 6);
    run(x, y + h, x + w, y + h, 6, front: true);
  }
}

// ------------------------------------------------------------------ pond
void _pond(Canvas c, Iso iso, Farm farm, Obj o, double t) {
  if (FarmFar.isRaft(o.type)) return _raft(c, iso, farm, o, t);
  final x = o.x.toDouble(), y = o.y.toDouble();
  final cx = iso.p(x + 1, y + 1);
  if (!Sprites.foot(c, iso, 'ao', x, y, 2, 2)) _pondBase(c, iso, x, y, cx, t);
  _pondFish(c, farm, o, cx, t);
}

void _pondBase(Canvas c, Iso iso, double x, double y, Offset cx, double t) {
  oval(c, cx, 54, 27, const Color(0xFF8A6A42));
  oval(c, cx + const Offset(0, 2), 50, 24, const Color(0xFF3B86B0));
  oval(c, cx + const Offset(0, 4), 44, 20, const Color(0xFF4A9CC6));
  for (var i = 0; i < 3; i++) {
    final r = ((t * .4 + i / 3) % 1);
    ovalStroke(c, cx + Offset(-14 + i * 14.0, 4), 4 + r * 14, 2 + r * 6, Color.fromRGBO(255, 255, 255, .35 * (1 - r)), 1);
  }
  // lotus pads
  for (final (dx, dy) in [(-30.0, 8.0), (-24.0, 14.0), (26.0, 0.0)]) {
    oval(c, cx + Offset(dx, dy), 5, 2.6, const Color(0xFF5E9E3A));
  }
  circle(c, cx + const Offset(-27, 6), 2.4, const Color(0xFFF48FB1));
  // little wooden jetty
  box(c, iso, x + 1.55, y + 1.6, .4, .35, 2, 4, const Color(0xFFB08455), wood, woodDark);
}

void _pondFish(Canvas c, Farm farm, Obj o, Offset cx, double t) {
  if (o.crop != null) {
    final ready = farm.isReady(o);
    final n = ready ? 5 : 3;
    for (var i = 0; i < n; i++) {
      final a = t * (ready ? 1.2 : .6) + i * 2.4;
      final p = cx + Offset(math.cos(a) * 26, 4 + math.sin(a) * 10);
      oval(c, p, 5, 2, const Color(0x6623465A));
    }
    if (ready) {
      final j = (t * 1.3) % 2;
      if (j < 1) {
        final p = cx + Offset(10, -math.sin(j * math.pi) * 16);
        oval(c, p, 4.5, 2.2, switch (o.crop) {
          'cachep' => const Color(0xFFF0A040),
          'luon' => const Color(0xFF6D5A3A),
          'caqua' => const Color(0xFF546E7A),
          _ => const Color(0xFF8FB8D0),
        });
      }
    }
  }
}

/// Bè cá on the canal (1x2): a plank deck on blue floats, a net cage in
/// the middle and a nipa hut at the back, bobbing on the water. Its own
/// art when there is some (PROMPTS.md đợt 25).
void _raft(Canvas c, Iso iso, Farm farm, Obj o, double t) {
  final x = o.x.toDouble(), y = o.y.toDouble();
  final bob = math.sin(t * 1.4 + o.id) * .8;
  c.save();
  c.translate(0, bob);
  if (!Sprites.foot(c, iso, 'be_ca', x, y, 1, 2)) {
    for (final fy in [y + .3, y + 1.0, y + 1.7]) {
      for (final fx in [x + .1, x + .9]) {
        oval(c, iso.p(fx, fy, 1), 4.5, 2.6, const Color(0xFF1E4E79));
      }
    }
    box(c, iso, x + .02, y + .02, .96, 1.96, 1, 3.5, const Color(0xFFB08455), wood, woodDark);
    fillPoly(c, diamond(iso, x + .18, y + .72, .64, 1.08, 3.6), const Color(0xFF2F6E8E));
    for (var i = 1; i < 4; i++) {
      line(c, iso.p(x + .18, y + .72 + i * .27, 3.7), iso.p(x + .82, y + .72 + i * .27, 3.7), const Color(0x55FFFFFF), .7);
    }
    line(c, iso.p(x + .5, y + .72, 3.7), iso.p(x + .5, y + 1.8, 3.7), const Color(0x55FFFFFF), .7);
    wallBox(c, iso, x + .18, y + .1, .64, .48, 3.5, 13, const Color(0xFFC9A75A));
    gableRoof(c, iso, x + .14, y + .08, .72, .52, 13, 8, RoofStyle.thatch, gableWall: const Color(0xFFC9A75A));
  }
  c.restore();
  if (o.crop == null) return;
  final cx = iso.p(x + .5, y + 1.26, 3.6);
  final ready = farm.isReady(o);
  for (var i = 0; i < (ready ? 4 : 2); i++) {
    final a = t * (ready ? 1.4 : .7) + i * 2.1;
    oval(c, cx + Offset(math.cos(a) * 8, bob + math.sin(a) * 4), 3.2, 1.3, const Color(0x6623465A));
  }
  if (ready && (t * 1.3) % 2 < 1) {
    final j = (t * 1.3) % 1;
    oval(c, cx + Offset(3, bob - math.sin(j * math.pi) * 12), 3.6, 1.8,
        o.crop == 'dieuhong' ? const Color(0xFFFF7961) : const Color(0xFFB0BEC5));
  }
}

// ------------------------------------------------------------------ workshops
void _factory(Canvas c, Iso iso, Farm farm, Obj o, double t) {
  final x = o.x.toDouble(), y = o.y.toDouble();
  fillPoly(c, diamond(iso, x + .05, y + .05, 1.9, 1.9), const Color(0xFFCDB58A));
  final working = o.jobs.isNotEmpty && farm.now() < o.jobs.last.end;
  switch (o.type) {
    case 'may_xay':
      wallBox(c, iso, x + .25, y + .2, 1.5, 1.2, 0, 24, const Color(0xFFD9C7A0));
      leftWallRect(c, iso, x + .6, y + 1.4, x + 1.1, 0, 16, doorCol);
      rightWallRect(c, iso, x + 1.75, y + .5, y + .9, 9, 17, windowCol, frame: woodDark);
      gableRoof(c, iso, x + .25, y + .2, 1.5, 1.2, 24, 12, RoofStyle.tin, gableWall: const Color(0xFFD9C7A0));
      // hopper
      fillPoly(c, [iso.p(x + 1.3, y + .4, 44), iso.p(x + 1.7, y + .4, 44), iso.p(x + 1.55, y + .55, 34), iso.p(x + 1.45, y + .55, 34)], const Color(0xFF8E9BA3));
      // sacks
      for (var i = 0; i < 3; i++) {
        final p = iso.p(x + 1.6, y + 1.55 + i * .13);
        oval(c, p + const Offset(0, -5), 5, 6, const Color(0xFFEDE3C8));
        line(c, p + const Offset(-3, -10), p + const Offset(3, -10), const Color(0xFFB09A6A), 1);
      }
    case 'lo_banh':
      wallBox(c, iso, x + .3, y + .25, 1.4, 1.1, 0, 22, mudWall);
      leftWallRect(c, iso, x + .55, y + 1.35, x + .95, 0, 15, doorCol);
      gableRoof(c, iso, x + .3, y + .25, 1.4, 1.1, 22, 13, RoofStyle.tile, gableWall: mudWall);
      wallBox(c, iso, x + 1.3, y + .35, .2, .2, 30, 46, const Color(0xFF9E5B45));
      // pot of bánh chưng simmering outside
      final pot = iso.p(x + 1.6, y + 1.55);
      for (final dx in [-6.0, 0.0, 6.0]) {
        line(c, pot + Offset(dx, 0), pot + Offset(dx * .6, -6), const Color(0xFF555555), 1.4);
      }
      oval(c, pot + const Offset(0, 1), 5, 2, const Color(0xFFFF7043));
      oval(c, pot + const Offset(0, -10), 9, 4, const Color(0xFF4A4A4A));
      c.drawRect(Rect.fromLTWH(pot.dx - 9, pot.dy - 10, 18, 9), Paint()..color = const Color(0xFF3B3B3B));
      oval(c, pot + const Offset(0, -19), 9, 3.5, const Color(0xFF5A5A5A));
    case 'xuong_mia':
      wallBox(c, iso, x + .2, y + .25, 1.3, 1.1, 0, 20, const Color(0xFFE3D3B0));
      leftWallRect(c, iso, x + .5, y + 1.35, x + 1.0, 0, 14, doorCol);
      gableRoof(c, iso, x + .2, y + .25, 1.3, 1.1, 20, 12, RoofStyle.tin, alongX: false,
          gableWall: const Color(0xFFE3D3B0));
      for (var i = 0; i < 6; i++) {
        final a = iso.p(x + 1.55, y + .5 + i * .12, 2 + (i % 2) * 2);
        line(c, a, a + const Offset(18, 6), const Color(0xFF7B3F8C), 2.4);
      }
      // press wheel
      final w = iso.p(x + 1.5, y + 1.55, 10);
      ovalStroke(c, w, 7, 7, woodDark, 2);
      final ang = working ? t * 3 : 0.0;
      line(c, w, w + Offset(math.cos(ang) * 7, math.sin(ang) * 7), woodDark, 1.6);
    case 'xuong_dau':
      wallBox(c, iso, x + .25, y + .25, 1.4, 1.1, 0, 22, const Color(0xFFEDE3CF));
      leftWallRect(c, iso, x + .5, y + 1.35, x + 1.0, 0, 15, doorCol);
      gableRoof(c, iso, x + .25, y + .25, 1.4, 1.1, 22, 11, RoofStyle.tile, gableWall: const Color(0xFFEDE3CF));
      // soy-milk pots and tofu trays
      for (var i = 0; i < 2; i++) {
        final p = iso.p(x + 1.55, y + .6 + i * .55);
        oval(c, p + const Offset(0, -6), 6, 6, const Color(0xFF9E9E9E));
        oval(c, p + const Offset(0, -11), 5, 1.8, const Color(0xFFFFF8E1));
      }
    case 'khung_cui':
      wallBox(c, iso, x + .2, y + .25, 1.4, 1.1, 0, 22, const Color(0xFFE8D9B8));
      leftWallRect(c, iso, x + .5, y + 1.35, x + 1.0, 0, 15, doorCol);
      gableRoof(c, iso, x + .2, y + .25, 1.4, 1.1, 22, 11, RoofStyle.tile, gableWall: const Color(0xFFE8D9B8));
      // a loom in the yard with cloth on it, a basket of cocoons
      {
        final p = iso.p(x + 1.65, y + .7);
        line(c, p + const Offset(-9, 0), p + const Offset(-9, -16), woodDark, 1.6);
        line(c, p + const Offset(9, 4), p + const Offset(9, -12), woodDark, 1.6);
        line(c, p + const Offset(-9, -16), p + const Offset(9, -12), woodDark, 1.6);
        final cloth = Path()
          ..moveTo(p.dx - 8, p.dy - 14)
          ..lineTo(p.dx + 8, p.dy - 10)
          ..lineTo(p.dx + 8, p.dy - 2)
          ..lineTo(p.dx - 8, p.dy - 6)
          ..close();
        pathFill(c, cloth, working ? const Color(0xFFE57373) : const Color(0xFFF3E5C8));
        final b = iso.p(x + 1.6, y + 1.5);
        oval(c, b + const Offset(0, -3), 6, 3.5, const Color(0xFFB08A55));
        for (var i = 0; i < 4; i++) {
          oval(c, b + Offset(-3 + i * 2.0, -5), 1.6, 1.1, const Color(0xFFFFF59D));
        }
      }
    case 'lo_keo':
      wallBox(c, iso, x + .2, y + .25, 1.4, 1.1, 0, 20, const Color(0xFFE9D8A6));
      leftWallRect(c, iso, x + .5, y + 1.35, x + 1.0, 0, 14, doorCol);
      gableRoof(c, iso, x + .2, y + .25, 1.4, 1.1, 20, 12, RoofStyle.thatch, gableWall: const Color(0xFFE9D8A6));
      // a pan of coconut candy on the stove, coconuts beside it
      {
        final p = iso.p(x + 1.6, y + .75);
        box(c, iso, x + 1.4, y + .55, .45, .45, 0, 8, const Color(0xFFB0643A), const Color(0xFF8E4E2C), const Color(0xFF7A4224));
        oval(c, p + const Offset(0, -9), 9, 4, const Color(0xFF6D6D6D));
        oval(c, p + const Offset(0, -9.5), 7, 2.8, working ? const Color(0xFFFFF3D6) : const Color(0xFF8D7A5B));
        for (var i = 0; i < 3; i++) {
          circle(c, iso.p(x + 1.4 + i * .18, y + 1.5) - const Offset(0, 4), 4, i.isEven ? const Color(0xFF7CB342) : const Color(0xFF8D6E4C));
        }
      }
    case 'bep_mv':
      // a Mekong garden kitchen: plank walls, nipa roof, a clay stove with a
      // pot of hotpot, a durian and mangosteens in a basket
      wallBox(c, iso, x + .2, y + .25, 1.35, 1.1, 0, 19, const Color(0xFFB98A55));
      leftWallRect(c, iso, x + .45, y + 1.35, x + .95, 0, 13, doorCol);
      gableRoof(c, iso, x + .2, y + .25, 1.35, 1.1, 19, 12, RoofStyle.thatch, gableWall: const Color(0xFFB98A55));
      {
        final p = iso.p(x + 1.62, y + .78);
        box(c, iso, x + 1.42, y + .58, .42, .42, 0, 7, const Color(0xFFB0643A), const Color(0xFF8E4E2C), const Color(0xFF7A4224));
        oval(c, p + const Offset(0, -9), 7.5, 4.5, const Color(0xFF4E4E4E));
        oval(c, p + const Offset(0, -10.5), 6, 2.4, working ? const Color(0xFFE57373) : const Color(0xFF6D5A4A));
        final b = iso.p(x + 1.55, y + 1.55);
        oval(c, b + const Offset(0, -3), 7, 3.5, const Color(0xFFC9A75A));
        circle(c, b + const Offset(-2, -7), 4, const Color(0xFF9E9D24));
        for (var i = 0; i < 2; i++) {
          circle(c, b + Offset(3 + i * 3.0, -5), 2.2, const Color(0xFF6A1B9A));
        }
      }
    case 'gac_bep':
      // a smoky kitchen: dark plank walls, thatched roof, strips of meat and
      // sausages hung on a bamboo rack over a low hearth
      wallBox(c, iso, x + .2, y + .25, 1.3, 1.1, 0, 19, const Color(0xFF8A6440));
      leftWallRect(c, iso, x + .45, y + 1.35, x + .9, 0, 13, doorCol);
      gableRoof(c, iso, x + .2, y + .25, 1.3, 1.1, 19, 12, RoofStyle.thatch, gableWall: const Color(0xFF8A6440));
      {
        final a = iso.p(x + 1.55, y + .5);
        final b = iso.p(x + 1.55, y + 1.5);
        line(c, a + const Offset(0, -16), a, woodDark, 1.4);
        line(c, b + const Offset(0, -16), b, woodDark, 1.4);
        line(c, a + const Offset(0, -16), b + const Offset(0, -16), const Color(0xFFC9A66B), 1.8);
        for (var i = 0; i < 5; i++) {
          final p = Offset.lerp(a, b, (i + .7) / 5.6)! + const Offset(0, -15);
          final col = i.isEven ? const Color(0xFF7B2E22) : const Color(0xFFB23A2E);
          line(c, p, p + Offset(0, i.isEven ? 8 : 6), col, i.isEven ? 2.6 : 2.0);
        }
        final h = iso.p(x + 1.7, y + 1.0);
        oval(c, h + const Offset(0, -1.5), 6, 2.6, const Color(0xFF5D4037));
        oval(c, h + const Offset(0, -2), 3.6, 1.5, working ? const Color(0xFFFF7043) : const Color(0xFF4E342E));
      }
    case 'xuong_mut':
      wallBox(c, iso, x + .25, y + .25, 1.3, 1.1, 0, 20, mudWall);
      leftWallRect(c, iso, x + .5, y + 1.35, x + .95, 0, 13, doorCol);
      gableRoof(c, iso, x + .25, y + .25, 1.3, 1.1, 20, 11, RoofStyle.thatch, gableWall: mudWall);
      // a clay stove with a big copper pan of jam, jars beside it
      {
        final p = iso.p(x + 1.6, y + .75);
        box(c, iso, x + 1.4, y + .55, .45, .45, 0, 8, const Color(0xFFB0643A), const Color(0xFF8E4E2C), const Color(0xFF7A4224));
        oval(c, p + const Offset(0, -9), 9, 4, const Color(0xFFB87333));
        oval(c, p + const Offset(0, -9.5), 7, 2.8, working ? const Color(0xFFFF9800) : const Color(0xFF8D5A2B));
        for (var i = 0; i < 3; i++) {
          final j = iso.p(x + 1.45 + i * .15, y + 1.45);
          oval(c, j + const Offset(0, -4), 2.6, 4, const Color(0xFFD7A54B));
        }
      }
    case 'xuong_che':
      wallBox(c, iso, x + .2, y + .3, 1.3, 1.1, 0, 20, mudWall);
      leftWallRect(c, iso, x + .45, y + 1.4, x + .9, 0, 13, doorCol);
      gableRoof(c, iso, x + .2, y + .3, 1.3, 1.1, 20, 11, RoofStyle.thatch, gableWall: mudWall);
      // drying trays on trestles
      for (var i = 0; i < 2; i++) {
        final p = iso.p(x + 1.6, y + .55 + i * .6);
        line(c, p + const Offset(-6, 0), p + const Offset(-6, -7), woodDark, 1.2);
        line(c, p + const Offset(6, 0), p + const Offset(6, -7), woodDark, 1.2);
        oval(c, p + const Offset(0, -8), 9, 3.5, const Color(0xFFC9A66B));
        oval(c, p + const Offset(0, -8.5), 7, 2.4, i == 0 ? const Color(0xFF6B8E3A) : const Color(0xFFE67E22));
      }
    case 'xuong_ca':
      wallBox(c, iso, x + .2, y + .2, 1.1, 1.0, 0, 18, const Color(0xFFDCCFB0));
      gableRoof(c, iso, x + .2, y + .2, 1.1, 1.0, 18, 11, RoofStyle.thatch, gableWall: const Color(0xFFDCCFB0));
      leftWallRect(c, iso, x + .45, y + 1.2, x + .85, 0, 12, doorCol);
      for (var i = 0; i < 4; i++) {
        final p = iso.p(x + 1.45 + (i % 2) * .3, y + .55 + (i ~/ 2) * .55 + (i % 2) * .15);
        oval(c, p + const Offset(0, -7), 7, 8, const Color(0xFF8D5A35));
        oval(c, p + const Offset(0, -14), 5.5, 2, const Color(0xFF5B3A22));
        oval(c, p + const Offset(-2, -8), 2, 4, const Color(0x33FFFFFF));
      }
  }
  if (working) _smoke(c, iso.p(x + 1, y + .8, 48), t);
}

// ------------------------------------------------------------------ house
void drawHouse(Canvas c, Iso iso, double x, double y, int level, double t) {
  // yard
  final yard = switch (level) {
    0 => const Color(0xFFC9A877),
    1 => const Color(0xFFC0705A),
    _ => const Color(0xFFCFCBC0),
  };
  fillPoly(c, diamond(iso, x + .1, y + .1, 2.8, 2.8), yard);
  if (level == 1) {
    for (var i = 1; i < 6; i++) {
      line(c, iso.p(x + .1 + i * .47, y + .1), iso.p(x + .1 + i * .47, y + 2.9), const Color(0x44FFFFFF), .8);
      line(c, iso.p(x + .1, y + .1 + i * .47), iso.p(x + 2.9, y + .1 + i * .47), const Color(0x44FFFFFF), .8);
    }
  }
  switch (level) {
    case 0: // nhà tranh vách đất
      wallBox(c, iso, x + .3, y + .3, 2.2, 1.3, 0, 20, mudWall);
      leftWallRect(c, iso, x + 1.1, y + 1.6, x + 1.6, 0, 15, doorCol);
      leftWallRect(c, iso, x + .5, y + 1.6, x + .85, 7, 14, const Color(0xFF4A3424));
      for (var i = 0; i < 3; i++) {
        line(c, iso.p(x + .53 + i * .12, y + 1.6, 7), iso.p(x + .53 + i * .12, y + 1.6, 14), wood, 1);
      }
      gableRoof(c, iso, x + .3, y + .3, 2.2, 1.3, 20, 20, RoofStyle.thatch, over: .22, gableWall: mudWall);
      // haystack + clothesline vibe: a chum by the door
      oval(c, iso.p(x + 2.3, y + 2.1) + const Offset(0, -6), 6, 7, const Color(0xFF7B4B2A));
      oval(c, iso.p(x + 2.3, y + 2.1) + const Offset(0, -13), 5, 2, const Color(0xFF4E2E18));
    case 1: // nhà gạch mái ngói
      wallBox(c, iso, x + .3, y + .25, 2.3, 1.4, 0, 24, plaster);
      // verandah columns
      for (var i = 0; i < 4; i++) {
        final p = iso.p(x + .4 + i * .7, y + 1.85);
        line(c, p, p - const Offset(0, 24), const Color(0xFFE9E1D0), 3);
      }
      fillPoly(c, diamond(iso, x + .3, y + 1.65, 2.3, .3), const Color(0xFFD8CBB0));
      for (var i = 0; i < 3; i++) {
        leftWallRect(c, iso, x + .5 + i * .7, y + 1.65, x + .85 + i * .7, 0, 17, i == 1 ? doorCol : const Color(0xFF7A4A2A), frame: woodDark);
      }
      gableRoof(c, iso, x + .3, y + .25, 2.3, 1.7, 24, 18, RoofStyle.tile, over: .14, gableWall: plaster);
    case 2: // nhà mái bằng
      wallBox(c, iso, x + .3, y + .3, 2.3, 1.5, 0, 34, const Color(0xFFEDEFE6));
      leftWallRect(c, iso, x + 1.15, y + 1.8, x + 1.65, 0, 20, const Color(0xFF8D5A3B), frame: woodDark);
      for (final xx in [.5, 1.95]) {
        leftWallRect(c, iso, x + xx, y + 1.8, x + xx + .4, 9, 22, windowCol, frame: const Color(0xFF9AA5AE));
      }
      rightWallRect(c, iso, x + 2.6, y + .6, y + 1.1, 9, 22, windowCol, frame: const Color(0xFF9AA5AE));
      // parapet + water tank
      box(c, iso, x + .25, y + .25, 2.4, 1.6, 34, 38, const Color(0xFFDCDDD3), const Color(0xFFC9CBC0), const Color(0xFFB5B7AC));
      fillPoly(c, diamond(iso, x + .35, y + .35, 2.2, 1.4, 38), const Color(0xFFB4B2A6));
      final tank = iso.p(x + .8, y + .7, 38);
      c.drawRect(Rect.fromLTWH(tank.dx - 7, tank.dy - 14, 14, 14), Paint()..color = const Color(0xFF90A4AE));
      oval(c, tank + const Offset(0, -14), 7, 2.5, const Color(0xFFB0BEC5));
    case 3: // nhà ống hai tầng
      wallBox(c, iso, x + .5, y + .3, 2.0, 1.6, 0, 52, const Color(0xFFF6E7A9));
      leftWallRect(c, iso, x + 1.1, y + 1.9, x + 1.9, 0, 20, const Color(0xFF90A4AE), frame: const Color(0xFF607D8B));
      // balcony
      box(c, iso, x + .5, y + 1.9, 2.0, .3, 24, 26, const Color(0xFFE0E0E0), const Color(0xFFBDBDBD), const Color(0xFF9E9E9E));
      for (var i = 0; i <= 8; i++) {
        final p = iso.p(x + .5 + i * .25, y + 2.2, 26);
        line(c, p, p - const Offset(0, 8), const Color(0xFF8D6E63), 1);
      }
      line(c, iso.p(x + .5, y + 2.2, 34), iso.p(x + 2.5, y + 2.2, 34), const Color(0xFF8D6E63), 1.5);
      leftWallRect(c, iso, x + 1.0, y + 1.9, x + 2.0, 28, 44, windowCol, frame: const Color(0xFF9AA5AE));
      rightWallRect(c, iso, x + 2.5, y + .6, y + 1.2, 30, 44, windowCol, frame: const Color(0xFF9AA5AE));
      hipRoof(c, iso, x + .5, y + .3, 2.0, 1.6, 52, 16, RoofStyle.tile);
      // potted plants
      for (final xx in [.7, 2.3]) {
        final p = iso.p(x + xx, y + 2.6);
        box(c, iso, x + xx - .1, y + 2.5, .2, .2, 0, 5, const Color(0xFFB0563A), const Color(0xFF9A4A32), const Color(0xFF833E2A));
        circle(c, p + const Offset(0, -10), 5, const Color(0xFF4E9A2E));
      }
    default: // biệt thự nhà vườn
      wallBox(c, iso, x + .2, y + .2, 2.6, 1.6, 0, 46, const Color(0xFFFFFBF0));
      wallBox(c, iso, x + 1.6, y + 1.8, 1.0, .7, 0, 30, const Color(0xFFFFFBF0));
      leftWallRect(c, iso, x + .5, y + 1.8, x + 1.3, 0, 18, const Color(0xFF8D5A3B), frame: const Color(0xFFD4AF37));
      leftWallRect(c, iso, x + .4, y + 1.8, x + 1.4, 25, 40, windowCol, frame: const Color(0xFFD4AF37));
      leftWallRect(c, iso, x + 1.8, y + 2.5, x + 2.4, 8, 22, windowCol, frame: const Color(0xFFD4AF37));
      rightWallRect(c, iso, x + 2.8, y + .5, y + 1.4, 22, 38, windowCol, frame: const Color(0xFFD4AF37));
      hipRoof(c, iso, x + .2, y + .2, 2.6, 1.6, 46, 22, RoofStyle.darkTile, curl: false);
      hipRoof(c, iso, x + 1.6, y + 1.8, 1.0, .7, 30, 12, RoofStyle.darkTile);
      for (final (xx, yy) in [(.35, 2.6), (2.85, .3)]) {
        circle(c, iso.p(x + xx, y + yy) + const Offset(0, -6), 6, const Color(0xFF66BB6A));
        circle(c, iso.p(x + xx, y + yy) + const Offset(-2, -9), 1.5, const Color(0xFFE91E63));
      }
  }
  // smoke from the kitchen
  for (var i = 0; i < 3; i++) {
    final k = (t * .3 + i / 3) % 1;
    final base = iso.p(x + .6, y + .4, level >= 3 ? 70 : 45);
    circle(c, base + Offset(math.sin(k * 5 + i) * 3, -k * 20), 2.5 + k * 4, Color.fromRGBO(235, 235, 235, .45 * (1 - k)));
  }
}

// ------------------------------------------------------------------ projects
void _project(Canvas c, Iso iso, String type, double x, double y, double t) {
  switch (type) {
    case 'gieng':
      final f = iso.p(x + .5, y + .5);
      oval(c, f, 18, 9, const Color(0xFFBDB6A6));
      c.drawRect(Rect.fromLTWH(f.dx - 12, f.dy - 14, 24, 14), Paint()..color = const Color(0xFF9E9585));
      oval(c, f, 12, 5, const Color(0xFF9E9585));
      for (var i = 0; i < 3; i++) {
        line(c, f + Offset(-12, -4.0 - i * 4), f + Offset(12, -4.0 - i * 4), const Color(0x33000000), .8);
      }
      oval(c, f + const Offset(0, -14), 12, 5, const Color(0xFFB2AA9A));
      oval(c, f + const Offset(0, -14), 9, 3.6, const Color(0xFF2F5F7A));
      line(c, f + const Offset(-11, -14), f + const Offset(-11, -34), woodDark, 2.2);
      line(c, f + const Offset(11, -14), f + const Offset(11, -34), woodDark, 2.2);
      line(c, f + const Offset(-13, -34), f + const Offset(13, -34), wood, 2.6);
      line(c, f + const Offset(0, -34), f + const Offset(0, -22), const Color(0xFF6D6D6D), .8);
      c.drawRect(Rect.fromLTWH(f.dx - 3, f.dy - 24, 6, 5), Paint()..color = const Color(0xFF8D6E63));
    case 'cong_lang':
      // pillars on the grass either side, the arch over the road between
      for (final xx in [0.0, 2.0]) {
        fillPoly(c, diamond(iso, x + xx + .1, y + .1, .8, .8), const Color(0xFFCFCBC0));
      }
      for (final xx in [.45, 2.35]) {
        wallBox(c, iso, x + xx, y + .3, .2, .4, 0, 44, const Color(0xFFEAE0C8));
      }
      box(c, iso, x + .3, y + .25, 2.4, .5, 44, 54, const Color(0xFFEAE0C8), const Color(0xFFE0D3B5), const Color(0xFFC9BC9E));
      hipRoof(c, iso, x + .3, y + .25, 2.4, .5, 54, 10, RoofStyle.tile, curl: true, over: .1);
      final sign = iso.p(x + 1.5, y + .75, 49);
      final tp = textPainter('LÀNG QUÊ', 6.5, color: const Color(0xFFB71C1C), weight: FontWeight.w900);
      c.save();
      c.translate(sign.dx, sign.dy);
      c.transform(Float64List.fromList([1, .5, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]));
      tp.paint(c, Offset(-tp.width / 2, -tp.height / 2 - 6));
      c.restore();
    case 'tram_bom':
      fillPoly(c, diamond(iso, x + .05, y + .05, 1.9, 1.9), const Color(0xFFBFC3C0));
      wallBox(c, iso, x + .3, y + .3, 1.1, 1.0, 0, 26, const Color(0xFFE6E8E3));
      box(c, iso, x + .25, y + .25, 1.2, 1.1, 26, 29, const Color(0xFFCFD2CC), const Color(0xFFBDC0BA), const Color(0xFFA7AAA4));
      leftWallRect(c, iso, x + .55, y + 1.3, x + .95, 0, 17, const Color(0xFF546E7A));
      final s = iso.p(x + .6, y + .7, 29);
      final tp = textPainter('TRẠM BƠM', 6, color: const Color(0xFF1565C0));
      tp.paint(c, s - Offset(tp.width / 2, 12));
      // pipes into a channel
      box(c, iso, x + 1.4, y + .55, .55, .18, 4, 9, const Color(0xFF1E88E5), const Color(0xFF1565C0), const Color(0xFF0D47A1));
      fillPoly(c, diamond(iso, x + 1.5, y + 1.0, .45, .95, 0), const Color(0xFF5DA9CF));
      final drip = (t * 2) % 1;
      circle(c, iso.p(x + 1.95, y + .65, 6 - drip * 6), 1.6, const Color(0xFFBBDEFB));
    case 'tram_dien':
      final f = iso.p(x + .5, y + .5);
      shadow(c, f, 12, 5);
      for (final dx in [-8.0, 8.0]) {
        line(c, f + Offset(dx, 0), f + Offset(dx * .6, -62), const Color(0xFF9E9E9E), 3);
      }
      line(c, f + const Offset(-14, -56), f + const Offset(14, -56), const Color(0xFF757575), 2);
      for (final dx in [-12.0, 0.0, 12.0]) {
        circle(c, f + Offset(dx, -58), 1.8, const Color(0xFFECEFF1));
      }
      c.drawRect(Rect.fromLTWH(f.dx - 9, f.dy - 40, 18, 14), Paint()..color = const Color(0xFF78909C));
      c.drawRect(Rect.fromLTWH(f.dx - 9, f.dy - 40, 18, 3), Paint()..color = const Color(0xFF546E7A));
      text(c, '⚡', f + const Offset(0, -32), 7, color: const Color(0xFFFFEB3B));
      // wires sagging off-map
      final wire = Path()
        ..moveTo(f.dx - 12, f.dy - 58)
        ..quadraticBezierTo(f.dx - 60, f.dy - 40, f.dx - 110, f.dy - 70);
      pathStroke(c, wire, const Color(0x99333333), .8);
    case 'truong':
      fillPoly(c, diamond(iso, x + .05, y + .05, 2.9, 1.9), const Color(0xFFD9CDB0));
      wallBox(c, iso, x + .2, y + .2, 2.6, 1.0, 0, 26, const Color(0xFFF6D25B));
      for (var i = 0; i < 4; i++) {
        leftWallRect(c, iso, x + .4 + i * .6, y + 1.2, x + .75 + i * .6, 7, 19, i == 1 ? doorCol : const Color(0xFF4FC3F7),
            frame: const Color(0xFFFFFFFF));
      }
      gableRoof(c, iso, x + .2, y + .2, 2.6, 1.0, 26, 12, RoofStyle.tile, gableWall: const Color(0xFFF6D25B));
      final sign = iso.p(x + 1.5, y + 1.2, 33);
      final tp = textPainter('TRƯỜNG MẦM NON', 5.5, color: const Color(0xFFB71C1C), weight: FontWeight.w900);
      c.save();
      c.translate(sign.dx, sign.dy);
      c.transform(Float64List.fromList([1, .5, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]));
      tp.paint(c, Offset(-tp.width / 2, -tp.height / 2));
      c.restore();
      // flag pole with red flag + yellow star
      final pole = iso.p(x + 2.6, y + 1.6);
      line(c, pole, pole - const Offset(0, 50), const Color(0xFFBDBDBD), 1.6);
      final wave = math.sin(t * 3) * 1.5;
      final flag = Path()
        ..moveTo(pole.dx, pole.dy - 50)
        ..quadraticBezierTo(pole.dx + 8, pole.dy - 50 + wave, pole.dx + 16, pole.dy - 49)
        ..lineTo(pole.dx + 16, pole.dy - 39)
        ..quadraticBezierTo(pole.dx + 8, pole.dy - 40 + wave, pole.dx, pole.dy - 40)
        ..close();
      pathFill(c, flag, const Color(0xFFDA251D));
      _star(c, pole + Offset(8, -45 + wave * .5), 2.8, const Color(0xFFFFEB3B));
      // swing set
      final sw = iso.p(x + .6, y + 1.65);
      line(c, sw + const Offset(-10, 0), sw + const Offset(-6, -18), const Color(0xFFE53935), 1.8);
      line(c, sw + const Offset(10, 0), sw + const Offset(6, -18), const Color(0xFFE53935), 1.8);
      line(c, sw + const Offset(-6, -18), sw + const Offset(6, -18), const Color(0xFFE53935), 1.8);
      final sx = math.sin(t * 2) * 3;
      line(c, sw + const Offset(0, -18), sw + Offset(sx, -5), const Color(0xFF555555), .8);
      c.drawRect(Rect.fromLTWH(sw.dx + sx - 3, sw.dy - 5, 6, 2), Paint()..color = const Color(0xFF1E88E5));
    case 'tram_y_te':
      fillPoly(c, diamond(iso, x + .05, y + .05, 1.9, 1.9), const Color(0xFFD7DCD5));
      wallBox(c, iso, x + .25, y + .25, 1.5, 1.2, 0, 28, const Color(0xFFF5F7F2));
      leftWallRect(c, iso, x + .7, y + 1.45, x + 1.2, 0, 18, const Color(0xFF80CBC4), frame: const Color(0xFF26A69A));
      rightWallRect(c, iso, x + 1.75, y + .5, y + 1.0, 10, 20, windowCol, frame: const Color(0xFF26A69A));
      hipRoof(c, iso, x + .25, y + .25, 1.5, 1.2, 28, 12, RoofStyle.tin);
      final s = iso.p(x + 1.0, y + 1.45, 24);
      c.drawRect(Rect.fromCenter(center: s, width: 10, height: 3.2), Paint()..color = const Color(0xFF2E7D32));
      c.drawRect(Rect.fromCenter(center: s, width: 3.2, height: 10), Paint()..color = const Color(0xFF2E7D32));
    case 'cho_que':
      fillPoly(c, diamond(iso, x + .05, y + .05, 2.9, 2.9), const Color(0xFFC9B48C));
      for (var i = 0; i < 2; i++) {
        for (var j = 0; j < 2; j++) {
          final sx = x + .3 + i * 1.35, sy = y + .3 + j * 1.35;
          for (final (dx, dy) in [(0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0)]) {
            final p = iso.p(sx + dx, sy + dy);
            line(c, p, p - const Offset(0, 18), woodDark, 2);
          }
          box(c, iso, sx + .1, sy + .2, .8, .6, 6, 9, const Color(0xFFB08455), wood, woodDark);
          final goods = [const Color(0xFFFFB300), const Color(0xFF66BB6A), const Color(0xFFE53935), const Color(0xFFF5DEB3)];
          for (var k = 0; k < 4; k++) {
            circle(c, iso.p(sx + .25 + k * .17, sy + .5, 11), 2.4, goods[(k + i + j) % 4]);
          }
          gableRoof(c, iso, sx, sy, 1, 1, 18, 9, j == 0 ? RoofStyle.tile : RoofStyle.thatch,
              alongX: i == 0, gableWall: const Color(0x00000000));
        }
      }
    case 'nha_van_hoa':
      fillPoly(c, diamond(iso, x + .05, y + .05, 2.9, 1.9), const Color(0xFFCFCBC0));
      wallBox(c, iso, x + .2, y + .2, 2.6, 1.1, 0, 30, const Color(0xFFFFF3D6));
      for (var i = 0; i < 6; i++) {
        final p = iso.p(x + .3 + i * .48, y + 1.55);
        line(c, p, p - const Offset(0, 30), const Color(0xFFFFFFFF), 3);
      }
      fillPoly(c, diamond(iso, x + .2, y + 1.3, 2.6, .3), const Color(0xFFE0D8C4));
      leftWallRect(c, iso, x + 1.2, y + 1.3, x + 1.8, 0, 20, doorCol);
      gableRoof(c, iso, x + .2, y + .2, 2.6, 1.4, 30, 14, RoofStyle.tile, gableWall: const Color(0xFFFFF3D6));
      final sign = iso.p(x + 1.5, y + 1.6, 36);
      final tp = textPainter('NHÀ VĂN HÓA', 6, color: const Color(0xFFFFEB3B), weight: FontWeight.w900);
      c.save();
      c.translate(sign.dx, sign.dy);
      c.transform(Float64List.fromList([1, .5, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]));
      c.drawRect(Rect.fromCenter(center: Offset.zero, width: tp.width + 6, height: tp.height + 2), Paint()..color = const Color(0xFFC62828));
      tp.paint(c, Offset(-tp.width / 2, -tp.height / 2));
      c.restore();
    case 'dinh_lang':
      fillPoly(c, diamond(iso, x + .05, y + .05, 2.9, 2.9), const Color(0xFFBDB6A6));
      box(c, iso, x + .3, y + .3, 2.4, 1.8, 0, 6, const Color(0xFFD6CEBC), const Color(0xFFBDB6A6), const Color(0xFFA59E8E));
      wallBox(c, iso, x + .55, y + .5, 1.9, 1.3, 6, 30, const Color(0xFF8E3B2A));
      for (var i = 0; i < 6; i++) {
        final p = iso.p(x + .5 + i * .4, y + 2.0, 6);
        line(c, p, p - const Offset(0, 26), const Color(0xFF7A2E1F), 3);
      }
      hipRoof(c, iso, x + .3, y + .3, 2.4, 1.8, 30, 22, RoofStyle.darkTile, curl: true, over: .2);
      // incense smoke
      final pot = iso.p(x + 1.5, y + 2.55);
      oval(c, pot + const Offset(0, -4), 5, 4, const Color(0xFFB8860B));
      for (var i = 0; i < 2; i++) {
        final k = (t * .4 + i / 2) % 1;
        circle(c, pot + Offset(math.sin(k * 7) * 3, -10 - k * 18), 1.5 + k * 3, Color.fromRGBO(220, 220, 220, .5 * (1 - k)));
      }
    // ---- second wave; placeholders until art đợt 18 is in
    case 'tram_nuoc':
      fillPoly(c, diamond(iso, x + .05, y + .05, 1.9, 1.9), const Color(0xFFC5CBC6));
      // pump house
      wallBox(c, iso, x + .2, y + .9, 1.0, .9, 0, 20, const Color(0xFFE3F2FD));
      leftWallRect(c, iso, x + .45, y + 1.8, x + .8, 0, 14, const Color(0xFF64B5F6), frame: const Color(0xFF1E88E5));
      gableRoof(c, iso, x + .2, y + .9, 1.0, .9, 20, 8, RoofStyle.tin, gableWall: const Color(0xFFE3F2FD));
      // water tower on four legs
      final tw = iso.p(x + 1.35, y + .6);
      shadow(c, tw, 14, 6);
      for (final (dx, dy) in [(-9.0, 0.0), (9.0, 0.0), (-5.0, -4.0), (5.0, 4.0)]) {
        line(c, tw + Offset(dx, dy), tw + Offset(dx * .6, -44 + dy * .5), const Color(0xFF90A4AE), 2);
      }
      oval(c, tw + const Offset(0, -46), 13, 5.5, const Color(0xFF1976D2));
      c.drawRect(Rect.fromLTWH(tw.dx - 13, tw.dy - 66, 26, 20), Paint()..color = const Color(0xFF2196F3));
      oval(c, tw + const Offset(0, -66), 13, 5.5, const Color(0xFF64B5F6));
      text(c, '💧', tw + const Offset(0, -56), 8);
      final drop = (t * .8) % 1;
      circle(c, iso.p(x + .3, y + 1.85, 4 - drop * 4), 1.5, const Color(0xFFBBDEFB));
    case 'khuyen_nong':
      fillPoly(c, diamond(iso, x + .05, y + .05, 1.9, 1.9), const Color(0xFFD6CBB0));
      // demonstration plot in front: rows of seedlings
      fillPoly(c, diamond(iso, x + .1, y + 1.15, 1.8, .75), const Color(0xFF8D6E4C));
      for (var i = 0; i < 6; i++) {
        for (var j = 0; j < 2; j++) {
          circle(c, iso.p(x + .3 + i * .28, y + 1.35 + j * .35, 3), 2.4, const Color(0xFF7CB342));
        }
      }
      wallBox(c, iso, x + .2, y + .15, 1.6, .85, 0, 22, const Color(0xFFF1F8E9));
      leftWallRect(c, iso, x + .4, y + 1.0, x + .75, 0, 14, doorCol);
      leftWallRect(c, iso, x + 1.0, y + 1.0, x + 1.5, 7, 16, windowCol, frame: const Color(0xFF558B2F));
      hipRoof(c, iso, x + .2, y + .15, 1.6, .85, 22, 10, RoofStyle.tile);
      _sign(c, iso.p(x + 1.0, y + 1.0, 27), 'KHUYẾN NÔNG', const Color(0xFFFFFFFF), const Color(0xFF2E7D32));
    case 'htx':
      fillPoly(c, diamond(iso, x + .05, y + .05, 2.9, 1.9), const Color(0xFFCFC6B2));
      // long warehouse with a sliding door, office at the end
      wallBox(c, iso, x + .2, y + .2, 1.8, 1.3, 0, 26, const Color(0xFFEDE3CF));
      leftWallRect(c, iso, x + .5, y + 1.5, x + 1.4, 0, 18, const Color(0xFF8D6E63), frame: const Color(0xFF5D4037));
      gableRoof(c, iso, x + .2, y + .2, 1.8, 1.3, 26, 12, RoofStyle.tin, gableWall: const Color(0xFFEDE3CF));
      wallBox(c, iso, x + 2.05, y + .5, .8, 1.0, 0, 22, const Color(0xFFFFF3D6));
      leftWallRect(c, iso, x + 2.25, y + 1.5, x + 2.6, 0, 14, doorCol);
      hipRoof(c, iso, x + 2.05, y + .5, .8, 1.0, 22, 9, RoofStyle.tile);
      // sacks of rice by the door
      for (var i = 0; i < 3; i++) {
        oval(c, iso.p(x + .5 + i * .3, y + 1.75, 4), 5, 4, const Color(0xFFF5E6C4));
      }
      _sign(c, iso.p(x + 1.1, y + 1.5, 23), 'HỢP TÁC XÃ', const Color(0xFFFFEB3B), const Color(0xFFC62828));
    case 'san_bong':
      // pitch with white lines, two goals, a little stand
      fillPoly(c, diamond(iso, x + .05, y + .05, 2.9, 2.9), const Color(0xFF43A047));
      for (var i = 0; i < 6; i++) {
        if (i.isOdd) fillPoly(c, diamond(iso, x + .2 + i * .43, y + .2, .43, 2.6), const Color(0xFF4CAF50));
      }
      const white = Color(0xEEFFFFFF);
      final l = [iso.p(x + .2, y + .2), iso.p(x + 2.8, y + .2), iso.p(x + 2.8, y + 2.8), iso.p(x + .2, y + 2.8)];
      for (var i = 0; i < 4; i++) {
        line(c, l[i], l[(i + 1) % 4], white, 1.2);
      }
      line(c, iso.p(x + 1.5, y + .2), iso.p(x + 1.5, y + 2.8), white, 1);
      final mid = iso.p(x + 1.5, y + 1.5);
      c.drawOval(Rect.fromCenter(center: mid, width: 30, height: 15), Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = white);
      for (final gx in [.2, 2.8]) {
        final p0 = iso.p(x + gx, y + 1.15), p1 = iso.p(x + gx, y + 1.85);
        line(c, p0, p0 - const Offset(0, 12), white, 1.6);
        line(c, p1, p1 - const Offset(0, 12), white, 1.6);
        line(c, p0 - const Offset(0, 12), p1 - const Offset(0, 12), white, 1.6);
      }
      // ball rolling about the centre
      final bt = t * .7;
      circle(c, mid + Offset(math.sin(bt) * 14, math.sin(bt * 2) * 4 - 2), 2.2, const Color(0xFFFFFFFF));
      // flag
      final pole = iso.p(x + .3, y + 2.75);
      line(c, pole, pole - const Offset(0, 34), const Color(0xFFBDBDBD), 1.4);
      final wave = math.sin(t * 3) * 1.2;
      final flag = Path()
        ..moveTo(pole.dx, pole.dy - 34)
        ..quadraticBezierTo(pole.dx + 6, pole.dy - 34 + wave, pole.dx + 12, pole.dy - 33)
        ..lineTo(pole.dx + 12, pole.dy - 26)
        ..quadraticBezierTo(pole.dx + 6, pole.dy - 27 + wave, pole.dx, pole.dy - 27)
        ..close();
      pathFill(c, flag, const Color(0xFFDA251D));
      _star(c, pole + Offset(6, -30 + wave * .5), 2, const Color(0xFFFFEB3B));
    case 'buu_dien':
      fillPoly(c, diamond(iso, x + .05, y + .05, 1.9, 1.9), const Color(0xFFD5CFC2));
      wallBox(c, iso, x + .2, y + .2, 1.6, 1.2, 0, 28, const Color(0xFFFFE082));
      leftWallRect(c, iso, x + .7, y + 1.4, x + 1.2, 0, 18, const Color(0xFF90CAF9), frame: const Color(0xFF1565C0));
      rightWallRect(c, iso, x + 1.8, y + .45, y + 1.0, 10, 20, windowCol, frame: const Color(0xFF1565C0));
      hipRoof(c, iso, x + .2, y + .2, 1.6, 1.2, 28, 11, RoofStyle.tile);
      _sign(c, iso.p(x + 1.0, y + 1.4, 24), 'BƯU ĐIỆN', const Color(0xFFFFFFFF), const Color(0xFF1565C0));
      // yellow post box by the door
      final pb = iso.p(x + .4, y + 1.75);
      c.drawRect(Rect.fromLTWH(pb.dx - 3.5, pb.dy - 14, 7, 14), Paint()..color = const Color(0xFFF9A825));
      c.drawRect(Rect.fromLTWH(pb.dx - 2.5, pb.dy - 11, 5, 1.4), Paint()..color = const Color(0xFF5D4037));
    // ---- third wave (1.19); drawn only while a sprite is missing
    case 'kho_lanh':
      fillPoly(c, diamond(iso, x + .05, y + .05, 1.9, 1.9), const Color(0xFFCFD3D6));
      wallBox(c, iso, x + .15, y + .3, 1.7, 1.4, 0, 24, const Color(0xFFE8F1F8));
      // two roll-up doors and a loading step
      for (final dx in [.3, 1.05]) {
        leftWallRect(c, iso, x + dx, y + 1.7, x + dx + .55, 0, 16, const Color(0xFFB0BEC5), frame: const Color(0xFF78909C));
      }
      gableRoof(c, iso, x + .15, y + .3, 1.7, 1.4, 24, 9, RoofStyle.tin, gableWall: const Color(0xFFE8F1F8));
      _sign(c, iso.p(x + 1.0, y + 1.7, 20), 'KHO LẠNH', const Color(0xFFFFFFFF), const Color(0xFF1E88E5));
      // the cooling unit on the side, its fan turning
      wallBox(c, iso, x + 1.86, y + .5, .12, .5, 4, 16, const Color(0xFF90A4AE));
      final fan = iso.p(x + 1.98, y + .75, 10);
      for (var i = 0; i < 3; i++) {
        final a = t * 6 + i * 2.1;
        line(c, fan, fan + Offset(math.cos(a) * 3.5, math.sin(a) * 3.5), const Color(0xFF455A64), 1.2);
      }
      text(c, '❄️', iso.p(x + .5, y + .3, 30), 8);
    case 'thu_gom_rac':
      fillPoly(c, diamond(iso, x + .05, y + .05, 1.9, 1.9), const Color(0xFFC9C3B6));
      // compost shed at the back
      wallBox(c, iso, x + .15, y + .15, 1.1, .9, 0, 16, const Color(0xFF8D6E63));
      gableRoof(c, iso, x + .15, y + .15, 1.1, .9, 16, 7, RoofStyle.tin, gableWall: const Color(0xFF8D6E63));
      fillPoly(c, diamond(iso, x + .3, y + 1.1, .8, .4, 2), const Color(0xFF5D4037)); // a heap of compost
      // three sorting bins: green, yellow, blue
      final bins = [const Color(0xFF43A047), const Color(0xFFFBC02D), const Color(0xFF1E88E5)];
      for (var i = 0; i < 3; i++) {
        final bx = x + .3 + i * .5;
        wallBox(c, iso, bx, y + 1.45, .36, .32, 0, 10, bins[i]);
        fillPoly(c, diamond(iso, bx - .02, y + 1.43, .4, .36, 10.5), shade(bins[i], -.2));
      }
      _sign(c, iso.p(x + 1.55, y + .75, 18), 'THU GOM RÁC', const Color(0xFFFFFFFF), const Color(0xFF2E7D32));
      text(c, '♻️', iso.p(x + 1.6, y + 1.2, 26), 8);
    case 'du_lich':
      fillPoly(c, diamond(iso, x + .05, y + .05, 2.9, 1.9), const Color(0xFF9CCC65));
      // a lotus pond on one side
      fillPoly(c, diamond(iso, x + 2.0, y + .25, .85, 1.5), const Color(0xFF4FC3F7));
      for (final (px, py) in [(2.25, .6), (2.55, 1.0), (2.3, 1.4)]) {
        oval(c, iso.p(x + px, y + py, 1), 4, 2, const Color(0xFF66BB6A));
      }
      circle(c, iso.p(x + 2.55, y + 1.0, 4), 1.8, const Color(0xFFF48FB1));
      // the homestay: bamboo walls under a thatch roof
      wallBox(c, iso, x + .2, y + .3, 1.5, 1.1, 0, 20, const Color(0xFFD7B47A));
      leftWallRect(c, iso, x + .7, y + 1.4, x + 1.1, 0, 14, doorCol);
      rightWallRect(c, iso, x + 1.7, y + .55, y + .95, 8, 16, windowCol);
      gableRoof(c, iso, x + .2, y + .3, 1.5, 1.1, 20, 12, RoofStyle.thatch, gableWall: const Color(0xFFD7B47A));
      // a hammock between two posts by the door
      final h0 = iso.p(x + .3, y + 1.75), h1 = iso.p(x + 1.4, y + 1.75);
      line(c, h0, h0 - const Offset(0, 12), const Color(0xFF6D4C41), 1.6);
      line(c, h1, h1 - const Offset(0, 12), const Color(0xFF6D4C41), 1.6);
      final sway = math.sin(t * 1.5) * 1.5;
      final ham = Path()
        ..moveTo(h0.dx, h0.dy - 10)
        ..quadraticBezierTo((h0.dx + h1.dx) / 2 + sway, (h0.dy + h1.dy) / 2 - 1, h1.dx, h1.dy - 10);
      c.drawPath(ham, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = const Color(0xFFE53935));
      _sign(c, iso.p(x + 1.0, y + 1.4, 22), 'DU LỊCH SINH THÁI', const Color(0xFFFFFFFF), const Color(0xFF2E7D32));
    case 'tram_khi_tuong':
      fillPoly(c, diamond(iso, x + .05, y + .05, .9, .9), const Color(0xFFA5D6A7));
      // the white louvred box on its legs
      final st = iso.p(x + .35, y + .55);
      for (final dx in [-5.0, 5.0]) {
        line(c, st + Offset(dx, 0), st + Offset(dx, -12), const Color(0xFFECEFF1), 1.4);
      }
      wallBox(c, iso, x + .2, y + .4, .32, .32, 12, 22, const Color(0xFFFAFAFA));
      // the mast with the wind cups spinning and a vane
      final m = iso.p(x + .7, y + .4);
      shadow(c, m, 4, 2);
      line(c, m, m - const Offset(0, 46), const Color(0xFFB0BEC5), 1.6);
      final top = m - const Offset(0, 46);
      for (var i = 0; i < 3; i++) {
        final a = t * 5 + i * 2.09;
        final cup = top + Offset(math.cos(a) * 6, math.sin(a) * 2.2);
        line(c, top, cup, const Color(0xFF90A4AE), 1);
        circle(c, cup, 1.6, const Color(0xFFE53935));
      }
      line(c, top - const Offset(0, 5), top - const Offset(-7, 5), const Color(0xFF546E7A), 1.4);
      text(c, '🌤️', iso.p(x + .3, y + .3, 34), 7);
    case 'thu_vien':
      fillPoly(c, diamond(iso, x + .05, y + .05, 1.9, 1.9), const Color(0xFFD5CFC2));
      wallBox(c, iso, x + .2, y + .25, 1.6, 1.3, 0, 26, const Color(0xFFFFF3E0));
      // columns along the front and tall windows
      for (var i = 0; i < 4; i++) {
        final cx = x + .3 + i * .45;
        line(c, iso.p(cx, y + 1.6, 0), iso.p(cx, y + 1.6, 22), const Color(0xFFFFFFFF), 2.2);
      }
      for (final dx in [.45, 1.35]) {
        leftWallRect(c, iso, x + dx, y + 1.55, x + dx + .2, 6, 18, windowCol);
      }
      leftWallRect(c, iso, x + .85, y + 1.55, x + 1.15, 0, 16, doorCol);
      rightWallRect(c, iso, x + 1.8, y + .5, y + .8, 8, 20, windowCol);
      rightWallRect(c, iso, x + 1.8, y + 1.0, y + 1.3, 8, 20, windowCol);
      hipRoof(c, iso, x + .2, y + .25, 1.6, 1.3, 26, 11, RoofStyle.tile);
      _sign(c, iso.p(x + 1.0, y + 1.55, 25), 'THƯ VIỆN', const Color(0xFFFFFFFF), const Color(0xFF6D4C41));
      text(c, '📚', iso.p(x + .35, y + 1.8, 6), 8);
  }
}

/// A sign painted along a left (front) wall.
void _sign(Canvas c, Offset at, String s, Color fg, Color bg) {
  final tp = textPainter(s, 5.5, color: fg, weight: FontWeight.w900);
  c.save();
  c.translate(at.dx, at.dy);
  c.transform(Float64List.fromList([1, .5, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]));
  c.drawRect(Rect.fromCenter(center: Offset.zero, width: tp.width + 6, height: tp.height + 2), Paint()..color = bg);
  tp.paint(c, Offset(-tp.width / 2, -tp.height / 2));
  c.restore();
}

void _star(Canvas c, Offset p, double r, Color col) {
  final path = Path();
  for (var i = 0; i < 10; i++) {
    final a = -math.pi / 2 + i * math.pi / 5;
    final rr = i.isEven ? r : r * .42;
    final q = p + Offset(math.cos(a) * rr, math.sin(a) * rr);
    if (i == 0) {
      path.moveTo(q.dx, q.dy);
    } else {
      path.lineTo(q.dx, q.dy);
    }
  }
  pathFill(c, path..close(), col);
}

// ------------------------------------------------------------------ sân phơi
/// Code-drawn drying yard: a square of red bricks with a low rim.
void _yardBase(Canvas c, Iso iso, double x, double y) {
  const tile = Color(0xFFC77B5C);
  fillPoly(c, diamond(iso, x + .04, y + .04, 1.92, 1.92), shade(tile, -.25));
  fillPoly(c, diamond(iso, x + .1, y + .1, 1.8, 1.8, 1.5), tile);
  for (var i = 1; i < 6; i++) {
    final k = .1 + 1.8 * i / 6;
    line(c, iso.p(x + k, y + .1, 1.5), iso.p(x + k, y + 1.9, 1.5), shade(tile, -.12), .8);
    line(c, iso.p(x + .1, y + k, 1.5), iso.p(x + 1.9, y + k, 1.5), shade(tile, -.12), .8);
  }
}

/// The grain spread on the yard: raked rows, darker while wet; a blue
/// tarp held down by bricks when covered; sacks when dry.
void _yardGrain(Canvas c, Iso iso, Farm farm, double x, double y, double t) {
  final n = farm.yardTotal;
  if (n == 0) {
    // the rake left leaning on the yard
    line(c, iso.p(x + 1.6, y + 1.5, 2), iso.p(x + 1.05, y + .55, 16), woodDark, 1.6);
    line(c, iso.p(x + 1.75, y + 1.35, 2), iso.p(x + 1.45, y + 1.65, 2), woodDark, 2.2);
    return;
  }
  final k = .5 + .45 * math.min(1.0, n / FarmSeason.yardCap);
  final s = 1.8 * k, o = (1.8 - s) / 2 + .1;
  final dry = farm.yardProgress;
  final grain = Color.lerp(const Color(0xFFB8913F), const Color(0xFFF0CB55), dry)!;
  fillPoly(c, diamond(iso, x + o, y + o, s, s, 2.2), grain);
  for (var i = 1; i < 7; i++) {
    final v = o + s * i / 7;
    line(c, iso.p(x + o + .05, y + v, 2.4), iso.p(x + o + s - .05, y + v, 2.4), shade(grain, -.18), 1.1);
  }
  // single grains catching the light
  for (var i = 0; i < 70; i++) {
    final p = iso.p(x + o + s * hash2(i, 11), y + o + s * hash2(i, 12), 2.6);
    oval(c, p, .8, .5, shade(grain, hash2(i, 13) < .5 ? .12 : -.14));
  }
  if (farm.yardCover && !farm.yardDone) {
    fillPoly(c, diamond(iso, x + o - .06, y + o - .06, s + .12, s + .12, 4.5), const Color(0xFF2F6FB5));
    for (var i = 1; i < 4; i++) {
      final v = o + s * i / 4;
      line(c, iso.p(x + v, y + o - .06, 4.6), iso.p(x + v, y + o + s + .06, 4.6), const Color(0xFF5B92D1), 1.2);
    }
    for (final (u, w) in [(0.0, 0.0), (1.0, 0.0), (0.0, 1.0), (1.0, 1.0)]) {
      final p = iso.p(x + o - .06 + (s + .12) * u, y + o - .06 + (s + .12) * w, 5.5);
      oval(c, p, 3.4, 2.2, const Color(0xFFA0522D));
    }
  }
  if (farm.yardDone) {
    // filled sacks waiting by the edge
    final bags = math.min(4, 1 + n ~/ 10);
    for (var i = 0; i < bags; i++) {
      final p = iso.p(x + .45 + i * .32, y + 1.55, 0);
      shadow(c, p, 6, 2.5);
      oval(c, p + const Offset(0, -6), 5.5, 7, const Color(0xFFE6D7B0));
      oval(c, p + const Offset(-1.5, -7), 1.6, 4, const Color(0x33FFFFFF));
      line(c, p + const Offset(-2.5, -12.5), p + const Offset(2.5, -12.5), const Color(0xFF8D6E4C), 1.4);
      oval(c, p + const Offset(0, -14.5), 2.6, 2, const Color(0xFFD9C79A));
    }
  }
}

// ------------------------------------------------------------------ festival gifts
void _festDeco(Canvas c, Iso iso, String type, double x, double y, Offset f, double t, int seed) {
  const red = Color(0xFFD32F2F), gold = Color(0xFFFFC107), bamboo = Color(0xFFB9A35A);
  final sway = math.sin(t * 1.6 + seed) * 1.5;
  void lantern(Offset p, double r) {
    circle(c, p, r * 1.9, const Color(0x33FFB300));
    oval(c, p, r, r * 1.15, red);
    oval(c, p + Offset(-r * .35, -r * .2), r * .3, r * .6, const Color(0x40FFFFFF));
    line(c, p + Offset(-r * .6, -r * 1.1), p + Offset(r * .6, -r * 1.1), gold, 1.6);
    line(c, p + Offset(-r * .6, r * 1.1), p + Offset(r * .6, r * 1.1), gold, 1.6);
    line(c, p + Offset(0, r * 1.15), p + Offset(0, r * 1.9), gold, 1.2);
  }

  switch (type) {
    case 'cay_neu':
      shadow(c, f, 8, 3);
      final top = f + Offset(sway, -82);
      line(c, f, top, bamboo, 3);
      for (var i = 0; i < 4; i++) {
        line(c, f + Offset(0, -12.0 - i * 16), f + Offset(2.5, -12.0 - i * 16), shade(bamboo, -.3), 1.5);
      }
      for (var i = 0; i < 6; i++) {
        final a = -math.pi / 2 + (i - 2.5) * .45;
        oval(c, top + Offset(math.cos(a) * 9, math.sin(a) * 6 + 3), 6, 2.4, const Color(0xFF6BAA45));
      }
      // hanging charms: a red cloth and a little gold disc
      final h = top + const Offset(4, 6);
      line(c, h, h + Offset(2 + sway, 18), const Color(0xFF795548), .8);
      fillPoly(c, [h + Offset(sway, 18), h + Offset(6 + sway, 18), h + Offset(3 + sway, 28)], red);
      line(c, top + const Offset(-4, 6), top + Offset(-5 + sway, 22), const Color(0xFF795548), .8);
      circle(c, top + Offset(-5 + sway, 24), 3, gold);
    case 'den_long':
      shadow(c, f, 14, 4);
      final l = f + const Offset(-13, 0), r = f + const Offset(13, 0);
      line(c, l, l + const Offset(0, -46), woodDark, 2.6);
      line(c, r, r + const Offset(0, -46), woodDark, 2.6);
      line(c, l + const Offset(-3, -45), r + const Offset(3, -45), wood, 3);
      for (var i = 0; i < 3; i++) {
        final p = f + Offset(-9.0 + i * 9 + sway * .6, -32 + (i == 1 ? 3 : 0));
        line(c, Offset(p.dx, f.dy - 45), p + const Offset(0, -6), const Color(0xFF5D4037), .8);
        lantern(p, 4.6);
      }
    case 'cay_du':
      final a = iso.p(x + .25, y + .5), b = iso.p(x + 1.75, y + .5);
      shadow(c, (a + b) / 2, 26, 6);
      for (final p in [a, b]) {
        line(c, p + const Offset(-5, 0), p + const Offset(0, -68), bamboo, 2.6);
        line(c, p + const Offset(5, 0), p + const Offset(0, -68), bamboo, 2.6);
      }
      line(c, a + const Offset(0, -68), b + const Offset(0, -68), shade(bamboo, -.15), 3);
      final swing = math.sin(t * 1.8 + seed) * 7;
      final ta = Offset.lerp(a, b, .38)! + const Offset(0, -68), tb = Offset.lerp(a, b, .62)! + const Offset(0, -68);
      final seat = (ta + tb) / 2 + Offset(swing, 50);
      line(c, ta, seat + const Offset(-6, 0), const Color(0xFF8D6E4C), 1);
      line(c, tb, seat + const Offset(6, 0), const Color(0xFF8D6E4C), 1);
      line(c, seat + const Offset(-8, 0), seat + const Offset(8, 0), woodDark, 3);
      // red ribbons on the top bar
      for (final p in [ta, tb]) {
        fillPoly(c, [p, p + const Offset(4, 0), p + Offset(2 + sway, 12)], red);
      }
    case 'gio_qua':
      shadow(c, f, 12, 4);
      final b = f + const Offset(0, -7);
      oval(c, b, 12, 7, const Color(0xFF9C6B3C));
      for (var i = 0; i < 4; i++) {
        line(c, b + Offset(-10 + i * 6.5, -4), b + Offset(-9 + i * 6.5, 5), const Color(0xFF7A4F28), .9);
      }
      const fruit = [Color(0xFFE53935), Color(0xFFFFB300), Color(0xFF7CB342), Color(0xFFD81B60), Color(0xFFFF7043)];
      for (var i = 0; i < 7; i++) {
        final p = b + Offset(-8 + (i % 4) * 5.3, -5.0 - (i ~/ 4) * 4.5 - (i % 2) * 1.2);
        circle(c, p, 3.4, fruit[i % fruit.length]);
        circle(c, p + const Offset(-1, -1), 1, const Color(0x55FFFFFF));
      }
    case 'chau_sen':
      shadow(c, f, 12, 4);
      final pot = f + const Offset(0, -7);
      oval(c, pot, 11, 8, const Color(0xFF3F6E9E));
      line(c, pot + const Offset(-9, -2), pot + const Offset(9, -2), const Color(0xFFE3EEF7), 1.2);
      oval(c, pot + const Offset(0, -7), 10, 3, const Color(0xFF4E7FB0));
      for (final (dx, dy) in [(-8.0, -11.0), (7.0, -12.0), (0.0, -9.0)]) {
        oval(c, pot + Offset(dx, dy), 6, 2.6, const Color(0xFF5E9E3E));
      }
      final fl = pot + Offset(sway * .5, -24);
      line(c, pot + const Offset(0, -8), fl, const Color(0xFF4E8B32), 1.4);
      for (var i = 0; i < 5; i++) {
        final a = -math.pi / 2 + (i - 2) * .5;
        oval(c, fl + Offset(math.cos(a) * 3.5, math.sin(a) * 3.5 + 1), 2.4, 4.4, const Color(0xFFF48FB1));
      }
      circle(c, fl + const Offset(0, 1), 1.8, gold);
    case 'den_ong_sao':
      shadow(c, f, 6, 2.5);
      final top = f + Offset(sway, -58);
      line(c, f, top + const Offset(0, 12), bamboo, 2.2);
      circle(c, top, 17, const Color(0x30FFB300));
      _star(c, top, 13, red);
      _star(c, top, 7, gold);
      for (var i = 0; i < 2; i++) {
        line(c, top + Offset(-4.0 + i * 8, 10), top + Offset(-5.0 + i * 10 + sway, 22), const Color(0xFFFF7043), 1.4);
      }
    case 'coi_gia':
      shadow(c, f, 11, 4);
      final m = f + const Offset(0, -2);
      fillPoly(c, [m + const Offset(-10, 0), m + const Offset(10, 0), m + const Offset(12, -16), m + const Offset(-12, -16)],
          const Color(0xFF9E9E9E));
      oval(c, m + const Offset(0, -16), 12, 4, const Color(0xFF757575));
      oval(c, m + const Offset(0, -16), 8, 2.6, const Color(0xFFFFFDF5));
      oval(c, m + const Offset(-3, -8), 3, 6, const Color(0x22FFFFFF));
      // the pestle, leaning
      line(c, m + const Offset(2, -17), m + const Offset(16, -44), woodDark, 3.6);
      oval(c, m + const Offset(2, -18), 3, 2, wood);
  }
}

// ------------------------------------------------------------------ deco & obstacles
void _deco(Canvas c, Iso iso, String type, double x, double y, Offset f, double t, int seed) {
  if (festivalDecos.contains(type)) return _festDeco(c, iso, type, x, y, f, t, seed);
  switch (type) {
    case 'rom_dong':
      shadow(c, f, 14, 6);
      final path = Path()
        ..moveTo(f.dx - 13, f.dy)
        ..quadraticBezierTo(f.dx - 14, f.dy - 20, f.dx, f.dy - 32)
        ..quadraticBezierTo(f.dx + 14, f.dy - 20, f.dx + 13, f.dy)
        ..close();
      pathFill(c, path, const Color(0xFFE0B654));
      for (var i = 0; i < 5; i++) {
        line(c, f + Offset(-11 + i * 1.5, -4.0 - i * 5), f + Offset(11 - i * 1.5, -4.0 - i * 5), const Color(0x55A0782A), 1);
      }
      line(c, f + const Offset(0, -32), f + const Offset(0, -40), woodDark, 1.8);
      oval(c, f + const Offset(0, -40), 3.5, 2, const Color(0xFF7B4B2A));
    case 'chum':
      shadow(c, f, 9, 3.5);
      oval(c, f + const Offset(0, -9), 8, 10, const Color(0xFF7B4B2A));
      oval(c, f + const Offset(-2.5, -11), 2, 5, const Color(0x33FFFFFF));
      oval(c, f + const Offset(0, -18), 6.5, 2.4, const Color(0xFF4E2E18));
      oval(c, f + const Offset(0, -19), 6, 2, const Color(0xFFC8A777));
    case 'bu_nhin':
      line(c, f, f + const Offset(0, -26), woodDark, 2);
      line(c, f + const Offset(-11, -18), f + const Offset(11, -18), woodDark, 2);
      fillPoly(c, [f + const Offset(-7, -20), f + const Offset(7, -20), f + const Offset(5, -8), f + const Offset(-5, -8)], const Color(0xFF5C6BC0));
      circle(c, f + const Offset(0, -25), 4, const Color(0xFFE6C987));
      // nón lá
      fillPoly(c, [f + const Offset(-9, -26), f + const Offset(9, -26), f + const Offset(0, -35)], const Color(0xFFF1E3B5));
      line(c, f + const Offset(-9, -26), f + const Offset(9, -26), const Color(0xFFC9B27A), 1);
      line(c, f + const Offset(-11, -18), f + Offset(-15, -14 + math.sin(t * 2) * 2), const Color(0xFFE0B654), 1.5);
    case 'hoa_dao':
      drawPeach(c, f, t);
    case 'tre':
      drawBamboo(c, f, .55, seed: seed, t: t);
    case 'cay_da':
      drawBanyan(c, f, t);
    default:
      drawMoreDeco(c, iso, type, x, y, f, t, seed);
  }
}

/// Ngõ lát gạch lies flat on the ground: drawn before every standing
/// object (FarmPainter's flat pass), from the middle of its art so
/// neighbouring tiles join up, never as a standing sprite that would cover
/// what is behind it.
bool isFlatObj(Obj o) => o.type == 'duong_gach';

void drawBrickPath(Canvas c, Iso iso, double x, double y) {
  final d = diamond(iso, x, y, 1, 1);
  if (Sprites.tileInner(c, 'duong_gach', d)) return;
  drawMoreDeco(c, iso, 'duong_gach', x, y, iso.p(x + .5, y + .5), 0, 0);
}

/// A small wooden kennel (chuồng chó) with a thatched roof.
void _kennel(Canvas c, Offset f) {
  final b = f + const Offset(5, -3);
  shadow(c, b, 17, 8);
  fillPoly(c, [b + const Offset(-14, -2), b + const Offset(0, 5), b + const Offset(0, -10), b + const Offset(-14, -17)], wood);
  fillPoly(c, [b + const Offset(0, 5), b + const Offset(13, -1), b + const Offset(13, -16), b + const Offset(0, -10)], woodDark);
  // gable over the right (door) face
  fillPoly(c, [b + const Offset(0, -10), b + const Offset(13, -16), b + const Offset(7, -25)], woodDark);
  // roof planes
  fillPoly(c, [b + const Offset(-16, -16), b + const Offset(-1, -9), b + const Offset(6, -26), b + const Offset(-9, -33)],
      const Color(0xFFD9B35B));
  fillPoly(c, [b + const Offset(-1, -9), b + const Offset(15, -17), b + const Offset(6, -26)], const Color(0xFFC29A45));
  line(c, b + const Offset(-9, -33), b + const Offset(6, -26), const Color(0xFF9C7A33), 1.5);
  // door
  fillPoly(c, [b + const Offset(4, 1), b + const Offset(10, -2), b + const Offset(10, -10), b + const Offset(7, -13), b + const Offset(4, -10)],
      const Color(0xFF2E1E10));
}

void _obstacle(Canvas c, String type, Offset f, int seed) {
  switch (type) {
    case 'bui':
      drawBush(c, f);
    case 'da':
      shadow(c, f, 12, 4);
      final path = Path()
        ..moveTo(f.dx - 12, f.dy)
        ..lineTo(f.dx - 10, f.dy - 9)
        ..lineTo(f.dx - 2, f.dy - 14)
        ..lineTo(f.dx + 8, f.dy - 11)
        ..lineTo(f.dx + 12, f.dy - 2)
        ..lineTo(f.dx + 4, f.dy + 2)
        ..close();
      pathFill(c, path, const Color(0xFF9E9E9E));
      fillPoly(c, [f + const Offset(-10, -9), f + const Offset(-2, -14), f + const Offset(8, -11), f + const Offset(0, -7)], const Color(0xFFBDBDBD));
      oval(c, f + const Offset(6, -1), 3, 1.5, const Color(0xFF7CB342));
    case 'goc_cay':
      shadow(c, f, 10, 4);
      c.drawRect(Rect.fromLTWH(f.dx - 7, f.dy - 9, 14, 9), Paint()..color = const Color(0xFF7A5230));
      oval(c, f, 7, 3, const Color(0xFF7A5230));
      oval(c, f + const Offset(0, -9), 7, 3, const Color(0xFFD7B98A));
      ovalStroke(c, f + const Offset(0, -9), 4, 1.6, const Color(0xFFA6814F), .8);
      line(c, f + const Offset(-7, -1), f + const Offset(-12, 2), const Color(0xFF7A5230), 2);
  }
}

// ---------------------------------------------------------------- animal life
// Each animal follows its own loop worked out from the clock alone (no saved
// state): walk to a random spot in the pen, then stay there a while eating,
// looking about or hopping; hungry animals lie down instead. One sprite per
// animal is enough (it is tilted / squashed), and the optional pose sprites
// `<id>_an` (head down eating) and `<id>_nam` (lying down) replace it.

enum _Act { walk, eat, idle, hop, rest }

class _Beat {
  final int i;
  final Offset pos;
  final bool flip;
  final _Act act;
  final double k; // walk: 0..1 progress; others: seconds into the stay
  final double ph; // per-animal phase
  const _Beat(this.i, this.pos, this.flip, this.act, this.k, this.ph);
}

double _rnd(int a, int b) {
  final v = math.sin(a * 127.1 + b * 311.7) * 43758.5453;
  return v - v.floorToDouble();
}

/// Where animal [i] sleeps: chickens and ducks huddle by the shed door,
/// the big animals lie down in their own patch.
_Beat _sleepBeat(Iso iso, Obj o, String id, int i, int n) {
  final x = o.x.toDouble(), y = o.y.toDouble();
  final seed = o.id * 37 + i * 101;
  final flip = _rnd(seed, 9) > .5;
  if (id == 'ga' || id == 'vit') {
    final p = iso.p(x + .42 + (i % 3) * .2 + _rnd(seed, 7) * .05, y + 1.08 + (i ~/ 3) * .16);
    return _Beat(i, p, flip, _Act.rest, 0, seed.toDouble());
  }
  // the spot of a fixed beat, so each one keeps its own place all night
  final b = _beat(iso, o, i, n, 0, false);
  return _Beat(i, b.pos, flip, _Act.rest, 0, seed.toDouble());
}

_Beat _beat(Iso iso, Obj o, int i, int n, double t, bool hungry) {
  final x = o.x.toDouble(), y = o.y.toDouble();
  final seed = o.id * 37 + i * 101;
  final walkDur = hungry ? 3.6 : 2.4 + _rnd(seed, 1) * .8;
  final stay = hungry ? 9.0 : 3.0 + _rnd(seed, 2) * 2;
  final cycle = walkDur + stay;
  final lt = t + _rnd(seed, 3) * cycle + 1000; // stagger the animals
  final m = (lt / cycle).floor();
  final u = lt - m * cycle;
  // Each animal keeps to its own patch of the open middle of the pen
  // (shed and trough stand at the back): patches sit side by side across
  // the screen, in one row (two for big flocks), so they don't pile up.
  // Worked in a = u - v (screen across) and b = u + v (screen depth).
  final rows = n <= 3 ? 1 : 2;
  final cols = (n / rows).ceil();
  final col = i % cols, row = i ~/ cols;
  const lo = .3, hi = 1.78; // inside the fence
  const b0 = 1.65, b1 = 2.75; // middle band: clear of the shed behind and of a pen right in front
  Offset spot(int k) {
    final bb = b0 + (row + .15 + _rnd(seed, k * 2 + 12) * .7) * (b1 - b0) / rows;
    final aMin = math.max(2 * lo - bb, bb - 2 * hi), aMax = math.min(2 * hi - bb, bb - 2 * lo);
    final aa = aMin + (col + .15 + _rnd(seed, k * 2 + 11) * .7) * (aMax - aMin) / cols;
    return iso.p(x + (bb + aa) / 2, y + (bb - aa) / 2);
  }
  final from = spot(m - 1), to = spot(m);
  final dx = to.dx - from.dx;
  final flip = dx.abs() > 1 ? dx > 0 : _rnd(seed, m) > .5;
  if (u < walkDur) {
    final k = u / walkDur;
    final e = k * k * (3 - 2 * k);
    return _Beat(i, Offset.lerp(from, to, e)!, flip, _Act.walk, k, seed.toDouble());
  }
  final r = _rnd(seed, m + 500);
  final act = hungry
      ? _Act.rest
      : r < .5
          ? _Act.eat
          : r < .8
              ? _Act.idle
              : _Act.hop;
  return _Beat(i, to, flip, act, u - walkDur, seed.toDouble());
}

void _drawAnimalBeat(Canvas c, String id, _Beat b, double t, bool zzz) {
  final w = _animalWidth[id] ?? 24;
  final small = id == 'ga' || id == 'vit';
  // head side: sprites face lower-left, so the head is on the left unless
  // flipped; a negative turn dips the left side
  final headDown = b.flip ? 1.0 : -1.0;
  var key = id;
  var rot = 0.0, sx = 1.0, sy = 1.0, lift = 0.0;
  switch (b.act) {
    case _Act.walk:
      final step = math.sin(b.k * (small ? 26 : 14) + b.ph);
      lift = step.abs() * w * (small ? .09 : .045);
      rot = step * (small ? .07 : .035);
      sy = 1 - (1 - step.abs()) * .03;
    case _Act.eat:
      if (Sprites.has('${id}_an')) {
        key = '${id}_an';
        sy = 1 + math.sin(t * 3 + b.ph) * .015;
      } else if (small) {
        // quick pecks
        final p = math.pow(math.max(0, math.sin(b.k * 6 + b.ph)), 6).toDouble();
        rot = headDown * (.12 + p * .38);
      } else {
        // head slowly down to graze, with a little chewing nod
        final down = math.min(1.0, b.k / .8);
        rot = headDown * (.13 * down + math.sin(t * 4 + b.ph) * .015 * down);
      }
    case _Act.idle:
      sy = 1 + math.sin(t * 2.4 + b.ph) * .025;
      sx = 1 - math.sin(t * 2.4 + b.ph) * .012;
      // now and then look up
      if (math.sin(t * .9 + b.ph) > .7) rot = -headDown * .06;
    case _Act.hop:
      if (small && b.k < .5) {
        lift = math.sin(math.pi * b.k / .5) * w * .45;
        sy = 1 + math.sin(math.pi * b.k / .5) * .08;
        sx = 2 - sy;
      } else if (!small && b.k < .8) {
        // big animals: shake the head instead of jumping
        rot = math.sin(b.k * 30) * .05 * (1 - b.k / .8);
      }
    case _Act.rest:
      if (Sprites.has('${id}_nam')) {
        key = '${id}_nam';
        sy = 1 + math.sin(t * 1.6 + b.ph) * .02;
      } else {
        sx = 1.1;
        sy = .8 + math.sin(t * 1.6 + b.ph) * .015;
      }
  }
  if (lift > .5) shadow(c, b.pos, w * .3, w * .09, .18);
  if (!Sprites.has(key)) {
    drawAnimal(c, id, b.pos - Offset(0, lift), b.flip ? 1 : -1, t, b.ph);
  } else {
    // tap tests use the pen itself, so leave these transformed draws out
    final rec = Sprites.rec;
    Sprites.rec = null;
    c.save();
    c.translate(b.pos.dx, b.pos.dy - lift);
    if (rot != 0) c.rotate(rot);
    c.scale(sx, sy);
    Sprites.at(c, key, Offset.zero, w, flipX: b.flip);
    c.restore();
    Sprites.rec = rec;
  }
  if (zzz) {
    final z = (t * .6 + b.ph) % 1;
    text(c, 'z', b.pos + Offset(w * .2 + z * 5, -w * .7 - z * 9), 6 + z * 3,
        color: Color.fromRGBO(255, 255, 255, 1 - z));
  }
}

/// Little hearts rising for a few seconds after the animals are fed.
void _heart(Canvas c, _Beat b, double ago) {
  final k = ago / 4;
  final rise = ((ago * .9 + _rnd(b.i, 9)) % 1);
  text(c, '♥', b.pos + Offset((_rnd(b.i, 8) - .5) * 8, -18 - rise * 14), 6 + rise * 3,
      color: Color.fromRGBO(232, 70, 90, (1 - rise) * (1 - k)));
}


/// The guard dog: art (cho_thuc awake / cho_ngu asleep) when there is some,
/// else the code-drawn one. Awake it trots in place and now and then turns
/// round; asleep it breathes under rising z's.
void _dog(Canvas c, Offset at, double t, bool awake, int id) {
  final key = awake ? 'cho_thuc' : 'cho_ngu';
  if (!Sprites.has(key)) {
    drawDog(c, at, t, awake: awake);
    return;
  }
  if (awake) {
    final turn = math.sin(t * .45 + id) > 0; // looks the other way for a while
    final bob = math.sin(t * 9 + id).abs() * (math.sin(t * .9 + id) > .3 ? 1.6 : 0);
    Sprites.at(c, key, at - Offset(0, bob), 21, flipX: turn);
  } else {
    Sprites.at(c, key, at, 23);
    final z = (t * .8) % 1;
    text(c, 'z', at + Offset(-6 + z * 6, -16 - z * 10), 7 + z * 3, color: Color.fromRGBO(255, 255, 255, 1 - z));
  }
}
