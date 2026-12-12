// ignore_for_file: avoid_print
// Takes the Đèn kéo quân picture apart so its shadow riders can run round
// and its fan can turn (lib/render/moving.dart):
//
//   dart run tool/lantern.dart
//
// art_src/den_keo_quan.png -> assets/sprites/
//   den_keo_quan        the lantern with blank paper walls and no fan
//   den_keo_quan_bong   the shadow rider of the front wall
//
// The measurements below are pixels of that one picture.
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

/// Where a wall's rider is (clear of the red scallops and orange clouds).
bool rider(int x, int y) {
  if (x >= 357 && x <= 646) return (y > 590 || (x > 505 && y >= 534)) && y <= (x < 405 ? 816 : x < 440 ? 820 : x > 609 ? 780 : 806);
  if (x >= 202 && x <= 310) return y >= 514 && y <= (x < 240 ? 750 : 771);
  if (x >= 704 && x <= 823) return y >= 518 && (y > 562 || x > 740) && y <= (x > 800 ? 748 : 769);
  return false;
}

/// The fan under the roof with its hub and shaft, clear of the two posts.
const _fan = [
  [(362, 353), (400, 348), (440, 346), (580, 346), (620, 348), (658, 353), (552, 395), (556, 432), (538, 478), (482, 478), (466, 432), (468, 395)], // hub, shaft, back blades
  [(297, 398), (308, 386), (326, 382), (326, 446), (312, 444), (299, 428)], // left blade, beyond the post
  [(355, 381), (480, 360), (480, 412), (355, 442)],
  [(541, 360), (670, 381), (670, 444), (541, 412)], // right blade
  [(702, 383), (718, 386), (728, 398), (726, 428), (713, 444), (702, 446)],
  [(492, 392), (532, 392), (538, 478), (440, 478), (440, 450)], // front blade
];

bool fan(int x, int y) {
  for (final p in _fan) {
    var inside = false;
    for (var i = 0, j = p.length - 1; i < p.length; j = i++) {
      final (xi, yi) = p[i];
      final (xj, yj) = p[j];
      if ((yi > y) != (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi) inside = !inside;
    }
    if (inside) return true;
  }
  return false;
}

/// The fan's place filled in from the lit paper round it; wood and roof
/// edges beside it are left out of the sum.
void wipeFan(img.Image base) {
  const x0 = 290, y0 = 340, w = 446, h = 142;
  final hole = List<bool>.generate(w * h, (i) => fan(x0 + i % w, y0 + i ~/ w));
  final paper = List<bool>.generate(w * h, (i) {
    final p = base.getPixel(x0 + i % w, y0 + i ~/ w);
    return !hole[i] && p.r > 225 && p.g > (i ~/ w > 85 ? 210 : 150) && p.r - p.b > 90;
  });
  final near = <int, List<int>>{
    for (var i = 0; i < w * h; i++)
      if (hole[i])
        i: [
          for (final (d, ok) in [(-1, i % w > 0), (1, i % w < w - 1), (-w, i >= w), (w, i < w * (h - 1))])
            if (ok && (hole[i + d] || paper[i + d])) i + d,
        ],
  };
  final ch = [
    for (var k = 0; k < 3; k++)
      List<double>.generate(w * h, (i) => hole[i] ? const [253.0, 205.0, 40.0][k] : base.getPixel(x0 + i % w, y0 + i ~/ w)[k].toDouble()),
  ];
  for (var n = 0; n < 3000; n++) {
    for (final c in ch) {
      near.forEach((i, ns) {
        if (ns.isEmpty) return;
        var sum = 0.0;
        for (final j in ns) {
          sum += c[j];
        }
        c[i] += (sum / ns.length - c[i]) * 1.7;
      });
    }
  }
  for (final i in near.keys) {
    base.setPixelRgba(x0 + i % w, y0 + i ~/ w, ch[0][i].clamp(0, 255), ch[1][i].clamp(0, 255), ch[2][i].clamp(0, 255), 255);
  }
}

/// How much of the shadow a pixel holds: the paper is yellow (much green).
double dark(img.Pixel p) => ((172 - p.g) / 50).clamp(0, 1).toDouble();

void main() {
  final src = img.decodeImage(File('art_src/den_keo_quan.png').readAsBytesSync())!.convert(numChannels: 4, format: img.Format.uint8);
  final w = src.width, h = src.height;

  // the rider alone, one flat colour, from the front wall
  const rx = 354, ry = 532, rw = 292, rh = 292;
  final shadow = img.Image(width: rw, height: rh, numChannels: 4);
  for (var y = 0; y < rh; y++) {
    for (var x = 0; x < rw; x++) {
      final a = rider(rx + x, ry + y) ? dark(src.getPixel(rx + x, ry + y)) : 0.0;
      shadow.setPixelRgba(x, y, 140, 58, 18, 225 * a);
    }
  }

  // blank walls: the riders (and a little round them) filled in smoothly
  // from the paper about them
  final hole = List<bool>.filled(w * h, false);
  const grow = 5;
  for (var y = 500; y < 830; y++) {
    for (var x = 195; x < 830; x++) {
      if (!rider(x, y) || src.getPixel(x, y).g > 182) continue;
      for (var dy = -grow; dy <= grow; dy++) {
        for (var dx = -grow; dx <= grow; dx++) {
          if (rider(x + dx, y + dy)) hole[(y + dy) * w + x + dx] = true;
        }
      }
    }
  }
  final base = src.clone();
  final cells = [for (var i = 0; i < hole.length; i++) if (hole[i]) i];
  final ch = [for (var k = 0; k < 3; k++) List<double>.generate(w * h, (i) => const [250.0, 205.0, 85.0][k])];
  for (var y = 495; y < 835; y++) {
    for (var x = 190; x < 835; x++) {
      final i = y * w + x;
      if (hole[i]) continue;
      final p = src.getPixel(x, y);
      // a frame, scallop or cloud beside the hole must not bleed into it
      if (p.g < 170) continue;
      ch[0][i] = p.r.toDouble();
      ch[1][i] = p.g.toDouble();
      ch[2][i] = p.b.toDouble();
    }
  }
  for (var n = 0; n < 2500; n++) {
    for (final c in ch) {
      for (final i in cells) {
        final avg = (c[i - 1] + c[i + 1] + c[i - w] + c[i + w]) / 4;
        c[i] += (avg - c[i]) * 1.8;
      }
    }
  }
  for (final i in cells) {
    base.setPixelRgba(i % w, i ~/ w, ch[0][i].clamp(0, 255), ch[1][i].clamp(0, 255), ch[2][i].clamp(0, 255), 255);
  }

  wipeFan(base);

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
  void save(String key, img.Image im, int width) {
    final out = img.copyResize(im, width: width, interpolation: img.Interpolation.average);
    File('assets/sprites/$key.png').writeAsBytesSync(img.encodePng(out, level: 9));
    print('ok $key  ${out.width}x${out.height}');
  }

  save('den_keo_quan', img.copyCrop(base, x: x0, y: y0, width: x1 - x0 + 1, height: y1 - y0 + 1), 256);
  save('den_keo_quan_bong', shadow, 128);
  print('frame: x0 $x0  y0 $y0  width ${x1 - x0 + 1}  height ${y1 - y0 + 1}');
}
