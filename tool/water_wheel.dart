// ignore_for_file: avoid_print
// Takes the Guồng nước picture apart so the wheel can turn in the game
// (lib/render/moving.dart):
//
//   dart run tool/water_wheel.dart
//
// art_src/guong_nuoc.png -> assets/sprites/
//   guong_nuoc        the spout, posts and trough, no wheel
//   guong_nuoc_banh   the wheel seen face-on (a circle), 12 equal spokes
//   guong_nuoc_gao    one bamboo cup
//   guong_nuoc_truoc  hub, axle and front post, same frame as the first
//
// The measurements below are pixels of that one picture.
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

// the front wheel's rim: centre, and half sizes of its tilted ellipse
const cx = 831.0, cy = 478.0, ex = 247.0, ey = 328.0, skew = -43.0;

/// Circle (unit, y down) -> picture, relative to the centre.
(double, double) toPic(double u, double v) => (ex * u, skew * u + math.sqrt(ey * ey - skew * skew) * v);
(double, double) toCircle(double x, double y) {
  final u = x / ex;
  return (u, (y - skew * u) / math.sqrt(ey * ey - skew * skew));
}

bool inPoly(List<(double, double)> p, double x, double y) {
  var hit = false;
  for (var i = 0, j = p.length - 1; i < p.length; j = i++) {
    final (xi, yi) = p[i];
    final (xj, yj) = p[j];
    if ((yi > y) != (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi) hit = !hit;
  }
  return hit;
}

void main() {
  final src = img.decodeImage(File('art_src/guong_nuoc.png').readAsBytesSync())!.convert(numChannels: 4, format: img.Format.uint8);
  final w = src.width, h = src.height;

  // what stands in front of the wheel
  const post = [(903.0, 500.0), (925.0, 484.0), (990.0, 484.0), (1014.0, 500.0), (1016.0, 556.0), (1062.0, 566.0), (1060.0, 592.0),
    (1020.0, 604.0), (1022.0, 650.0), (1016.0, 662.0), (1016.0, 880.0), (903.0, 880.0), (903.0, 655.0), (897.0, 640.0), (897.0, 585.0), (903.0, 575.0)];
  const axle = [(850.0, 462.0), (905.0, 478.0), (930.0, 484.0), (915.0, 545.0), (870.0, 542.0)];
  bool front(double x, double y) {
    final dx = (x - 850) / 52, dy = (y - 499) / 69;
    return dx * dx + dy * dy <= 1 || inPoly(axle, x, y) || inPoly(post, x, y);
  }

  final over = img.Image(width: w, height: h, numChannels: 4);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      if (front(x.toDouble(), y.toDouble())) over.setPixel(x, y, src.getPixel(x, y));
    }
  }

  // everything that belongs to the two rims and the cups
  bool wheel(double x, double y) {
    for (final (dx, dy, k) in [(0.0, 0.0, 1.025), (-115.0, -25.0, 1.03), (-57.0, -12.0, 1.09)]) {
      final (u, v) = toCircle(x - cx - dx, y - cy - dy);
      if (u * u + v * v <= k * k) return true;
    }
    return false;
  }

  // the trough's back rim and the top of its front board
  double back(double x) => 825 + (x - 300) * -.2329;
  double board(double x) => 887 + (x - 490) * -.272;
  const spout = [(780.0, 60.0), (870.0, 0.0), (1300.0, 0.0), (1300.0, 90.0), (1010.0, 105.0), (845.0, 130.0), (835.0, 132.0), (812.0, 160.0), (770.0, 160.0)];
  const leftPost = [(405.0, 520.0), (462.0, 520.0), (486.0, 640.0), (499.0, 700.0), (499.0, 780.0), (405.0, 800.0)];
  final base = src.clone();
  for (var yy = 0; yy < h; yy++) {
    for (var xx = 0; xx < w; xx++) {
      final x = xx.toDouble(), y = yy.toDouble();
      if (!wheel(x, y) || inPoly(spout, x, y) || inPoly(leftPost, x, y)) continue;
      if (y > board(x) + 4 || (x > 1060 && y > 520)) continue;
      if (x > 1084 && y < 620) continue; // the spout's posts
      final b = back(x);
      if (y >= b - 12) {
        // inside the trough: the clean stretch at its left end, repeated
        // along it (the two falling streams stay where they are)
        if (x < 575 && y > 705) continue;
        final span = 46.0, m = (x - 345) % (2 * span);
        final sx = 345 + (m < span ? m : 2 * span - m);
        final depth = (y - b) / math.max(30, board(x) - b) * (board(sx) - back(sx));
        base.setPixel(xx, yy, src.getPixelInterpolate(sx, (back(sx) + depth).clamp(0, h - 1), interpolation: img.Interpolation.linear));
      } else if (x > 692 && x < 768 && y > 455) {
        // the back post: the front one's timber, in the shade
        final p = src.getPixel((908 + (x - 692) / 76 * 102).round(), (665 + (y - 455) * .6).round());
        base.setPixelRgba(xx, yy, p.r * .6, p.g * .6, p.b * .6, p.a);
      } else {
        base.setPixelRgba(xx, yy, 0, 0, 0, 0);
      }
    }
  }

  // the wheel face-on: one clean spoke with its piece of rim, twelve times
  const size = 512, pitch = math.pi / 6;
  final (ku, kv) = toCircle(960 - cx, 200 - cy);
  final at = math.atan2(kv, ku);
  final face = img.Image(width: size, height: size, numChannels: 4);
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final u = (x + .5) / size * 2.1 - 1.05, v = (y + .5) / size * 2.1 - 1.05;
      final r = math.sqrt(u * u + v * v);
      if (r > 1.03) continue;
      var a = (math.atan2(v, u) + pitch / 2) % pitch - pitch / 2;
      final side = r * math.sin(a);
      final rim = r > .885;
      if (!rim && side.abs() > .052) continue;
      a += at;
      var (px, py) = toPic(r * math.cos(a), r * math.sin(a));
      if (!rim) {
        // the spokes meet a little below the rim's own centre
        px += (1 - r) * 10;
        py += (1 - r) * 14;
      }
      final p = src.getPixelInterpolate(cx + px, cy + py, interpolation: img.Interpolation.linear);
      face.setPixelRgba(x, y, p.r, p.g, p.b, p.a);
    }
  }

  // one cup, without the water spilling out of it
  const cup = [(484.0, 630.0), (492.0, 612.0), (530.0, 602.0), (580.0, 598.0), (604.0, 610.0), (604.0, 688.0), (575.0, 694.0), (535.0, 697.0), (505.0, 686.0), (488.0, 664.0)];
  final gao = img.Image(width: 124, height: 104, numChannels: 4);
  for (var y = 0; y < 104; y++) {
    for (var x = 0; x < 124; x++) {
      if (inPoly(cup, 482.0 + x, 596.0 + y)) gao.setPixel(x, y, src.getPixel(482 + x, 596 + y));
    }
  }

  // the same frame as the whole picture had (tool/sprites.dart trims it)
  var x0 = w, y0 = h, x1 = -1, y1 = -1;
  for (final p in src) {
    if (p.a <= 10) continue;
    x0 = math.min(x0, p.x);
    y0 = math.min(y0, p.y);
    x1 = math.max(x1, p.x);
    y1 = math.max(y1, p.y);
  }
  x0 = math.max(0, x0 - 2);
  y0 = math.max(0, y0 - 2);
  x1 = math.min(w - 1, x1 + 2);
  y1 = math.min(h - 1, y1 + 2);
  final fw = x1 - x0 + 1;
  void save(String key, img.Image im, int width) {
    final out = img.copyResize(im, width: width, interpolation: img.Interpolation.average);
    File('assets/sprites/$key.png').writeAsBytesSync(img.encodePng(out, level: 9));
    print('ok $key  ${out.width}x${out.height}');
  }

  img.Image frame(img.Image im) => img.copyCrop(im, x: x0, y: y0, width: fw, height: y1 - y0 + 1);
  save('guong_nuoc', frame(base), 256);
  save('guong_nuoc_truoc', frame(over), 256);
  save('guong_nuoc_banh', face, 160);
  save('guong_nuoc_gao', gao, 32);
  print('frame: x0 $x0  y0 $y0  width $fw  height ${y1 - y0 + 1}');
}
