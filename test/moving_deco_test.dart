// The painted water wheel and festival flags move (render/moving.dart).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/render/iso.dart';
import 'package:nong_trai/render/moving.dart';
import 'package:nong_trai/render/sprites.dart';

void main() {
  testWidgets('the wheel turns, flags wave, shadow riders run; taps still find them', (tester) async {
    await tester.runAsync(() async {
      await Sprites.load();
      const iso = Iso(Offset.zero);
      Future<List<int>> shot(String type, double t) async {
        final rec = ui.PictureRecorder();
        final c = Canvas(rec);
        final r = Sprites.footRect(iso, type, 0, 0, 1, 1)!.inflate(4);
        c.scale(3);
        c.translate(-r.left, -r.top);
        expect(drawMovingDeco(c, iso, type, 0, 0, t, 1), isTrue);
        final im = await rec.endRecording().toImage((r.width * 3).ceil(), (r.height * 3).ceil());
        return (await im.toByteData())!.buffer.asUint8List();
      }

      for (final type in ['guong_nuoc', 'co_hoi', 'den_keo_quan']) {
        Sprites.rec = [];
        final a = await shot(type, 1), b = await shot(type, 1.5);
        expect(Sprites.rec!.map((h) => h.key), contains(type));
        Sprites.rec = null;
        var changed = 0;
        for (var i = 3; i < a.length; i += 4) {
          if (a[i] != b[i] || a[i - 1] != b[i - 1]) changed++;
        }
        expect(changed, greaterThan(300), reason: type);
      }
      expect(drawMovingDeco(Canvas(ui.PictureRecorder()), iso, 'trong_hoi', 0, 0, 0, 1), isFalse);

      // MOVING_OUT=file.png: a sheet of frames to look at
      final out = Platform.environment['MOVING_OUT'];
      if (out != null) {
        final rec = ui.PictureRecorder();
        final c = Canvas(rec)..drawColor(const Color(0xFF7DB84A), BlendMode.src);
        c.scale(5);
        for (var i = 0; i < 5; i++) {
          for (final (j, type) in ['guong_nuoc', 'co_hoi', 'den_keo_quan'].indexed) {
            final r = Sprites.footRect(iso, type, 0, 0, 1, 1)!;
            c.save();
            c.translate(8 + i * 66 - r.left + j * 14, 8 + (j == 0 ? 0 : 70 + (j - 1) * 85) - r.top);
            drawMovingDeco(c, iso, type, 0, 0, i * .6, 0);
            c.restore();
          }
        }
        final im = await rec.endRecording().toImage(1680, 1120);
        File(out).writeAsBytesSync((await im.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
      }
    });
  });
}
