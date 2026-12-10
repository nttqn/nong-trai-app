import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/demo.dart';
import 'package:nong_trai/render/farm_painter.dart';
import 'package:nong_trai/render/sprites.dart';

// 1.18.1: plots drawn from art live in the recorded ground layer, and the
// terrain is no longer recorded again on every harvest (lag on big farms).
void main() {
  testWidgets('plots go into the ground picture; terrain survives a harvest', (tester) async {
    await tester.runAsync(() => Sprites.load());
    final f = demoFarm(5);
    demoRiceFarm(f);
    final view = ViewState();
    final clock = ValueNotifier(1.0);
    final cache = GroundCache();
    final p = FarmPainter(f, view, clock, cache);
    void frame() {
      final rec = ui.PictureRecorder();
      p.paint(Canvas(rec), const Size(400, 860));
      rec.endRecording().dispose();
    }

    frame();
    final paddies = f.objs.where((o) => o.type == 'ruong').length;
    expect(cache.based.length, greaterThanOrEqualTo(paddies));
    // most plots stand in open fields: their crop is recorded too
    expect(cache.whole.length, greaterThan(paddies * 3 ~/ 4));
    // a crop changes picture at the next stage: re-recorded then
    expect(cache.stageAt, greaterThan(f.now()));
    // ...but not sooner than every 2 s: plots planted one by one change
    // at their own moments, and a re-record for each made big farms lag
    expect(cache.stageAt, greaterThanOrEqualTo(f.now() + 1900));

    final ground = cache.ground, pic = cache.pic;
    final o = f.objs.firstWhere((o) => o.type == 'ruong' && f.isReady(o));
    expect(f.harvest(o), isNull);
    frame();
    expect(cache.ground, same(ground), reason: 'terrain kept');
    expect(cache.pic, isNot(same(pic)), reason: 'plots recorded again');
    expect(cache.whole, contains(o.id)); // now empty: the bare paddy is in the picture

    // the plots are tappable from the recorded sprite rectangles
    final hits = view.drawn.values.where((h) => h.isNotEmpty).length;
    expect(hits, greaterThan(0));
  });
}
