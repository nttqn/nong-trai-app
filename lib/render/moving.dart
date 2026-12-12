// Painted decorations that move: the water wheel turns, the festival flags
// wave and the đèn kéo quân's shadow riders and fan go round. All use the painted
// art itself — the wheel's and the lantern's pictures are taken apart by
// tool/water_wheel.dart and tool/lantern.dart, the flags' is bent on a mesh.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import 'iso.dart';
import 'sprites.dart';

/// Draws [type] moving on its 1x1 tile; false when it has no moving art.
bool drawMovingDeco(Canvas c, Iso iso, String type, double x, double y, double t, int seed) => switch (type) {
      'guong_nuoc' => _waterWheel(c, iso, x, y, t, seed),
      'co_hoi' => _flags(c, iso, x, y, t, seed),
      'den_keo_quan' => _lantern(c, iso, x, y, t, seed),
      _ => false,
    };

final _paint = Paint()..filterQuality = FilterQuality.medium;

/// The wheels further back, in the shade of the front one.
final _shade = Paint()
  ..filterQuality = FilterQuality.medium
  ..colorFilter = const ColorFilter.mode(Color(0xFFB08A72), BlendMode.modulate);

void _image(Canvas c, ui.Image img, Rect dst, Paint p) =>
    c.drawImageRect(img, Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()), dst, p);

// ---------------------------------------------------------------- water wheel
// Measurements in pixels of art_src/guong_nuoc.png (see the tool), whose
// frame starts at (235, 0) and is 1059 wide.
const _frameX = 235.0, _frameW = 1059.0;
const _cx = 831.0, _cy = 478.0, _ex = 247.0, _skew = -43.0, _ey = 325.2;
const _back = Offset(-115, -25); // from the front wheel to the back one
const _pitch = math.pi / 6;

/// Circle -> picture, as a canvas matrix.
final _tilt = Float64List.fromList([_ex, _skew, 0, 0, 0, _ey, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]);

Offset _rim(double a, double r) =>
    Offset(_cx + _ex * r * math.cos(a), _cy + _skew * r * math.cos(a) + _ey * r * math.sin(a));

bool _waterWheel(Canvas c, Iso iso, double x, double y, double t, int seed) {
  final wheel = Sprites.image('guong_nuoc_banh'), cup = Sprites.image('guong_nuoc_gao');
  final front = Sprites.image('guong_nuoc_truoc');
  if (wheel == null || cup == null || front == null) return false;
  final r = Sprites.footRect(iso, 'guong_nuoc', x, y, 1, 1);
  if (r == null) return false;
  Sprites.foot(c, iso, 'guong_nuoc', x, y, 1, 1);
  final k = r.width / _frameW;
  Offset at(Offset p) => r.topLeft + Offset(p.dx - _frameX, p.dy) * k;
  // taps on the wheel count too
  Sprites.hit('guong_nuoc_banh', Rect.fromLTRB(at(const Offset(584, 0)).dx, at(const Offset(0, 150)).dy, at(const Offset(1078, 0)).dx, at(const Offset(0, 806)).dy));

  // the water comes down on the left, so the wheel turns anticlockwise
  final turn = -(t * .42 + seed * .7) % (2 * math.pi);

  c.save();
  c.translate(r.left - _frameX * k, r.top);
  c.scale(k);
  void disc(Offset by, Paint p) {
    c.save();
    c.translate(_cx + by.dx, _cy + by.dy);
    c.transform(_tilt);
    c.rotate(turn);
    _image(c, wheel, const Rect.fromLTRB(-1.05, -1.05, 1.05, 1.05), p);
    c.restore();
  }

  disc(_back, _shade);
  // a cup between the rims at every half spoke: full on the way down,
  // tipped over and empty (so seen from behind) on the way up
  final step = turn % _pitch;
  for (var i = 0; i < 12; i++) {
    final a = step + (i + .5) * _pitch;
    final p = _rim(a, .98) + const Offset(-57, -8);
    final up = math.cos(a) > .12;
    c.save();
    c.translate(p.dx, p.dy);
    if (up) c.scale(1, -1);
    _image(c, cup, const Rect.fromLTWH(-64, -54, 124, 104), up ? _shade : _paint);
    c.restore();
  }
  _falling(c, t);
  disc(Offset.zero, _paint);
  _image(c, front, Rect.fromLTWH(_frameX, 0, _frameW, _frameW * front.height / front.width), _paint);
  c.restore();
  return true;
}

final _water = Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round;

/// Water spilling from cup to cup down the left side and into the trough.
void _falling(Canvas c, double t) {
  final path = [
    const Offset(790, 120),
    for (var i = 0; i <= 8; i++) _rim(-math.pi * (.62 + i * .06), 1) + const Offset(-40, 14),
    const Offset(535, 690),
    const Offset(528, 815),
  ];
  final line = Path()..moveTo(path.first.dx, path.first.dy);
  for (final p in path.skip(1)) {
    line.lineTo(p.dx, p.dy);
  }
  c.drawPath(
      line,
      _water
        ..color = const Color(0x9981C6E8)
        ..strokeWidth = 26);
  // brighter beads running down it
  for (final m in line.computeMetrics()) {
    const gap = 92.0;
    for (var d = t * 230 % gap; d < m.length; d += gap) {
      c.drawPath(
          m.extractPath(d, math.min(d + 44, m.length)),
          _water
            ..color = const Color(0xDDF2FBFF)
            ..strokeWidth = 12);
    }
  }
}

// ---------------------------------------------------------------- đèn kéo quân
// Pixels of art_src/den_keo_quan.png (see tool/lantern.dart), framed from
// (150, 16) and 721 wide. The three walls in view: left and right edge, and
// how far the wall drops from its left edge to its right one.
const _walls = [(202.0, 326.0, 78.0), (353.0, 674.0, 0.0), (701.0, 824.0, -78.0)];

bool _lantern(Canvas c, Iso iso, double x, double y, double t, int seed) {
  final rider = Sprites.image('den_keo_quan_bong');
  final r = Sprites.footRect(iso, 'den_keo_quan', x, y, 1, 1);
  if (rider == null || r == null) return false;
  Sprites.foot(c, iso, 'den_keo_quan', x, y, 1, 1);
  // the candle's warmth turns the drum inside: one rider follows another
  // along the paper walls, left to right, a wall every three seconds
  final run = (t / 3 + seed * .37) % 1;
  c.save();
  final k = r.width / 721;
  c.translate(r.left - 150 * k, r.top - 16 * k);
  c.scale(k);
  for (final (x0, x1, drop) in _walls) {
    c.save();
    c.clipRect(Rect.fromLTRB(x0, 400, x1, 880));
    // wall units: 0..1 across, picture pixels down (678 = the rider's middle
    // on the front wall; the side walls stand higher at their far edge)
    final far = drop > 0 ? -drop : 0.0;
    c.transform(Float64List.fromList([x1 - x0, drop, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, x0, 678 + far, 0, 1]));
    for (final at in [run - .5, run + .5]) {
      _image(c, rider, Rect.fromCenter(center: Offset(at, 0), width: .91, height: 292), _paint);
    }
    c.restore();
  }
  // the fan sits on the same drum: a sixth of a turn while a rider crosses
  // a wall, its near side going right as the riders do
  _fan(c, -(t / 18 + seed * .062) % 1 * 2 * math.pi);
  c.restore();
  return true;
}

/// What can be seen of the fan: between roof, posts and the front rails.
final _fanGap = Path()
  ..addPolygon(const [Offset(206, 385), Offset(310, 347), Offset(326, 352), Offset(326, 467), Offset(213, 397)], true)
  ..addPolygon(const [Offset(355, 352), Offset(400, 346), Offset(510, 343), Offset(625, 345), Offset(670, 352), Offset(670, 476), Offset(355, 476)], true)
  ..addPolygon(const [Offset(702, 352), Offset(718, 347), Offset(816, 385), Offset(810, 396), Offset(702, 467)], true);

final _fanFill = Paint();
final _fanLine = Paint()
  ..style = PaintingStyle.stroke
  ..strokeJoin = StrokeJoin.round
  ..strokeWidth = 3.5
  ..color = const Color(0xFF7A2410);
final _shaftPaint = Paint()..shader = ui.Gradient.linear(const Offset(487, 0), const Offset(534, 0), const [Color(0xFF6E3210), Color(0xFFB5691F), Color(0xFF9A5218), Color(0xFF5E280C)], const [0, .35, .65, 1]);
final _hubPaint = Paint()..shader = ui.Gradient.linear(const Offset(474, 0), const Offset(547, 0), const [Color(0xFFB5691A), Color(0xFFE09A34), Color(0xFFC27A20), Color(0xFF8A4A10)], const [0, .35, .65, 1]);

/// The five red blades on their shaft, [turn] radians round.
void _fan(Canvas c, double turn) {
  c.save();
  c.clipPath(_fanGap);
  final blades = [for (var i = 0; i < 5; i++) turn + i * 2 * math.pi / 5]..sort((a, b) => math.sin(a).compareTo(math.sin(b)));
  c.drawRect(const Rect.fromLTRB(487, 400, 534, 480), _shaftPaint);
  for (final a in blades) {
    if (math.sin(a) < 0) _blade(c, a);
  }
  c.drawRect(const Rect.fromLTRB(487, 335, 534, 378), _shaftPaint);
  final hub = Path()
    ..moveTo(474, 378)
    ..lineTo(474, 410)
    ..arcToPoint(const Offset(547, 410), radius: const Radius.elliptical(36.5, 13), clockwise: false)
    ..lineTo(547, 378)
    ..arcToPoint(const Offset(474, 378), radius: const Radius.elliptical(36.5, 13), clockwise: false);
  c.drawPath(hub, _hubPaint);
  c.drawPath(hub, _fanLine);
  // the collar's top, with the shaft standing in it
  c.drawOval(const Rect.fromLTRB(474, 365, 547, 391), _fanFill..color = const Color(0xFFF0B048));
  c.drawRect(const Rect.fromLTRB(487, 360, 534, 378), _shaftPaint);
  c.drawOval(const Rect.fromLTRB(487, 370, 534, 386), _shaftPaint);
  for (final a in blades) {
    if (math.sin(a) >= 0) _blade(c, a);
  }
  c.restore();
}

/// One blade: a wooden wedge lying flat, pointing [a] (a quarter turn = at
/// the viewer), lit from above.
void _blade(Canvas c, double a) {
  final ca = math.cos(a), sa = math.sin(a);
  Offset at(double r, double side) => Offset(510 + 208 * (r * ca - side * sa), 390 + 66 * (r * sa + side * ca));
  final top = [at(.17, -.06), at(1, -.15), at(1, .15), at(.17, .06)];
  const thick = Offset(0, 18);
  for (var i = 0; i < 4; i++) {
    final p = top[i], q = top[(i + 1) % 4];
    // only faces turned to the viewer: their outside is below the edge
    if (p.dx <= q.dx) continue;
    final face = Path()..addPolygon([p, q, q + thick, p + thick], true);
    c.drawPath(face, _fanFill..color = i == 1 ? const Color(0xFFA8321E) : const Color(0xFFB9481F));
    c.drawPath(face, _fanLine);
  }
  final lid = Path()..addPolygon(top, true);
  c.drawPath(lid, _fanFill..color = const Color(0xFFE0694A));
  c.drawPath(lid, _fanLine);
}

// ---------------------------------------------------------------- flags
/// Where the cloth starts right of the pole, and the rows between the last
/// flag and the grass (shares of the picture's width and height).
const _poleU = .445, _clothV = .72, _grassV = .79;
const _cols = 12, _rows = 12;
final _us = [0.0, for (var i = 0; i <= _cols; i++) _poleU + (1 - _poleU) * i / _cols];
final _vs = [for (var i = 0; i <= _rows; i++) _clothV * i / _rows, _grassV, 1.0];
final _meshIdx = Uint16List.fromList([
  for (var j = 0; j < _vs.length - 1; j++)
    for (var i = 0; i < _us.length - 1; i++) ...[
      j * _us.length + i, j * _us.length + i + 1, (j + 1) * _us.length + i, //
      j * _us.length + i + 1, (j + 1) * _us.length + i + 1, (j + 1) * _us.length + i,
    ],
]);
final _pos = Float32List(_us.length * _vs.length * 2);
ui.Image? _flagImg;
Float32List? _flagTex;
Paint? _flagPaint;

bool _flags(Canvas c, Iso iso, double x, double y, double t, int seed) {
  final img = Sprites.image('co_hoi');
  final r = Sprites.footRect(iso, 'co_hoi', x, y, 1, 1);
  if (img == null || r == null) return false;
  if (!identical(img, _flagImg)) {
    _flagImg = img;
    _flagTex = Float32List.fromList([
      for (final v in _vs)
        for (final u in _us) ...[u * img.width, v * img.height],
    ]);
    _flagPaint = Paint()
      ..shader = ui.ImageShader(img, TileMode.clamp, TileMode.clamp, Float64List.fromList(const [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]), filterQuality: FilterQuality.medium);
  }
  Sprites.hit('co_hoi', r);
  // the breeze comes and goes
  final wind = .75 + .25 * math.sin(t * .6 + seed);
  var n = 0;
  for (final v in _vs) {
    for (final u in _us) {
      final s = v > _clothV + .001 ? 0.0 : math.max(0.0, (u - _poleU) / (1 - _poleU));
      // waves run out along the cloth, each flag a little behind the last
      final w = t * 4.2 - s * 5.2 - v * 5 + seed;
      _pos[n++] = r.left + (u - s * .05 * wind * (1 + math.sin(w + 1))) * r.width;
      _pos[n++] = r.top + v * r.height + math.sin(w) * math.pow(s, .8) * wind * r.width * .085;
    }
  }
  final cloth = ui.Vertices.raw(ui.VertexMode.triangles, _pos, textureCoordinates: _flagTex, indices: _meshIdx);
  c.drawVertices(cloth, BlendMode.srcOver, _flagPaint!);
  cloth.dispose();
  return true;
}
