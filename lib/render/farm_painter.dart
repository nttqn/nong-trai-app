// Paints the whole farm: cached ground picture + animated objects.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../core/defs.dart';
import '../core/farm.dart';
import '../core/weather.dart';
import 'animals.dart';
import 'far_land.dart';
import 'ground.dart';
import 'iso.dart';
import 'chatter.dart';
import 'life.dart';
import 'night.dart';
import 'sprites.dart';
import 'structures.dart';

const worldMarginX = 320.0, worldTop = 230.0, worldBottom = 210.0;
const worldW = worldMarginX * 2 + mapSize * 2 * Iso.hw;
const worldH = worldTop + mapSize * 2 * Iso.hh + worldBottom;
const worldIso = Iso(Offset(worldMarginX + mapSize * Iso.hw, worldTop));

/// The cù lao's tiles (y from [farY]) drawn in the middle of the same
/// canvas: its tile (0, farY) where home has (6, 6).
const farIso = Iso(Offset(worldMarginX + (mapSize + farY) * Iso.hw, worldTop + (12 - farY) * Iso.hh));

class FloatFx {
  final Fx fx;
  final double born;
  FloatFx(this.fx, this.born);
}

/// What the screen wants highlighted / previewed.
class ViewState {
  /// The bank shown: 0 home, 1 the cù lao.
  int land = 0;
  Iso get iso => land == 1 ? farIso : worldIso;
  Obj? selected;
  String? ghostType;
  int ghostX = 0, ghostY = 0;
  /// The placement preview is turned (Xoay).
  bool ghostFlip = false;
  Obj? moving;
  /// Visiting a neighbour: no "Mua đất" signs.
  bool visiting = false;
  /// Sprites each object was drawn with last frame (object id → where).
  final Map<int, List<SpriteHit>> drawn = {};
  final List<FloatFx> floats = [];
  /// How far the map is zoomed (speech bubbles keep one size on screen).
  double zoom = 1;
}

/// Two recorded layers under the objects: [ground] (terrain, river, roads;
/// only lots, village projects and the level change it, see [groundKey])
/// and [pic] (that ground plus the plots drawn from art, re-recorded on
/// each farm change). Before 1.18.1 the whole ground was recorded again on
/// every harvest: 13 ms a time on a 1000-paddy farm, so swipe-harvesting
/// stuttered.
class GroundCache {
  ui.Picture? pic, ground;
  String groundKey = '';
  int rev = -1, land = 0;

  /// Sprites loaded when it was recorded.
  int sprites = -1;

  /// The object being moved when it was recorded (-1 none).
  int moving = -1;

  /// When a recorded crop next changes picture (ms); re-recorded then.
  int stageAt = 0;

  /// Plots whose base is in [pic]; of those, [whole] have their crop
  /// there too. [hits]: the sprite rectangles drawn for them, for taps.
  final Set<int> based = {}, whole = {};
  final Map<int, List<SpriteHit>> hits = {};
}

double objHeight(Obj o) => switch (o.def.kind) {
      BKind.house => 90,
      BKind.factory => 58,
      BKind.storage => 60,
      BKind.project => 64,
      BKind.tree => 52,
      BKind.deco => switch (o.type) {
          'cay_da' || 'cay_neu' => 80,
          'cay_du' => 70,
          'san_phoi' => 10,
          'ham_chua' => 34,
          'vua_lua' => 50,
          _ => 40,
        },
      BKind.obstacle => 16,
      BKind.pen => 28,
      _ => 12,
    };

/// The object's body is its footprint pushed straight up by [objHeight]
/// (a prism), slightly inset: a point hits it when some point below it,
/// within that height, lies on the footprint. Unlike a bounding box this
/// leaves the tiles beside and behind a building's roof tappable.
bool _bodyHit(Obj o, Offset s, Iso iso) {
  // (x, y, w, h) of the tall part on the grid, and its height in px
  var (bx, by, bw, bh, hgt) = switch (o.type) {
    // code-drawn: a small pump house on a wide concrete pad
    'tram_bom' => (o.x + .25, o.y + .25, 1.2, 1.1, 30.0),
    // code-drawn houses (the art ones are tested by their pixels)
    'nha' || 'nha_phu' => switch (o.level) {
        0 => (o.x + .3, o.y + .3, 2.2, 1.3, 40.0),
        1 => (o.x + .3, o.y + .25, 2.3, 1.7, 42.0),
        2 => (o.x + .25, o.y + .25, 2.4, 1.6, 38.0),
        3 => (o.x + .5, o.y + .3, 2.0, 1.6, 68.0),
        _ => (o.x + .2, o.y + .2, 2.6, 1.6, 68.0),
      },
    _ => (o.x + .12, o.y + .12, o.w - .24, o.h - .24, objHeight(o)),
  };
  // turned (square ones only above): mirrored, x and y swap within the footprint
  if (o.flip && (o.type == 'tram_bom' || o.type == 'nha' || o.type == 'nha_phu')) {
    (bx, by, bw, bh) = (o.x + (by - o.y), o.y + (bx - o.x), bh, bw);
  }
  for (var h = 0.0; h <= hgt; h += 3) {
    final (gx, gy) = iso.toGrid(s + Offset(0, h));
    if (gx > bx && gx < bx + bw && gy > by && gy < by + bh) return true;
  }
  return false;
}

int depthOf(Obj o) => (o.x + o.w) + (o.y + o.h);

/// Frontmost object under a screen point (footprint or its tall body).
/// The item shown in the "ready" bubble over [o], or null.
String? bubbleItem(Farm farm, Obj o) => switch (o.def.kind) {
      BKind.pen when farm.isReady(o) => animalForPen(o.type)!.product,
      BKind.pond when o.crop != null && farm.isReady(o) => fishes[o.crop]!.product,
      BKind.tree when farm.isReady(o) => trees[o.type]!.product,
      BKind.factory when farm.readyJobs(o) > 0 => recipes[o.jobs.first.recipe]!.product,
      BKind.deco when o.type == 'san_phoi' && farm.yardDone => farm.yard.keys.first,
      _ => null,
    };

/// The icon of the "ready" bubble floating over [o], or null.
String? bubbleIcon(Farm farm, Obj o) {
  switch (o.def.kind) {
    case BKind.pen:
      if (farm.isReady(o)) return item(animalForPen(o.type)!.product).icon;
      if (o.end == 0 && o.count > 0) return '🍽️';
    case BKind.pond:
      if (o.crop != null && farm.isReady(o)) return item(fishes[o.crop]!.product).icon;
    case BKind.tree:
      if (farm.isReady(o)) return item(trees[o.type]!.product).icon;
    case BKind.factory:
      final n = farm.readyJobs(o);
      if (n > 0) return item(recipes[o.jobs.first.recipe]!.product).icon;
    case BKind.deco when o.type == 'san_phoi':
      if (farm.yardDone) return item(farm.yard.keys.first).icon;
      if (farm.yardRainSoon) return '☔';
      if (farm.yardCover && farm.yard.isNotEmpty && farm.weather != Weather.rain) return '☀️';
    default:
  }
  return null;
}

/// Centre of [o]'s bubble (without the bob).
Offset bubbleAt(Iso iso, Obj o) => iso.p(o.x + o.w / 2, o.y + o.h / 2, objHeight(o) + 10);

Obj? hitTest(Farm farm, Offset s, [ViewState? view]) {
  final iso = view?.iso ?? worldIso;
  final far = view?.land == 1;
  // Bubbles are drawn above everything, so a tap on one wins even when a
  // building stands in front of its owner.
  Obj? bub;
  var bubD = 20.0 * 20.0;
  for (final o in farm.objs) {
    if (FarmFar.isFar(o.y) != far || bubbleIcon(farm, o) == null) continue;
    final d = (bubbleAt(iso, o) - s).distanceSquared;
    if (d < bubD) {
      bub = o;
      bubD = d;
    }
  }
  if (bub != null) return bub;
  final (gx, gy) = iso.toGrid(s);
  Obj? best;
  var bestDepth = -1;
  for (final o in farm.objs) {
    if (FarmFar.isFar(o.y) != far) continue;
    // its tile, or what is drawn above it: the sprite's real pixels when
    // it was drawn from art, else a box shaped like the code-drawn model
    final sprites = view?.drawn[o.id];
    var hit = o.contains(gx.floor(), gy.floor()) ||
        (sprites != null && sprites.isNotEmpty ? sprites.any((h) => Sprites.solidAt(h, s)) : _bodyHit(o, s, iso));
    if (hit && depthOf(o) > bestDepth) {
      best = o;
      bestDepth = depthOf(o);
    }
  }
  return best;
}

class FarmPainter extends CustomPainter {
  final Farm farm;
  final ViewState view;
  final ValueNotifier<double> clock;
  final GroundCache cache;
  FarmPainter(this.farm, this.view, this.clock, this.cache) : super(repaint: clock);

  @override
  void paint(Canvas c, Size size) {
    final t = clock.value;
    final iso = view.iso;
    final far = view.land == 1;
    c.drawRect(Offset.zero & size, Paint()..color = far ? waterDeep : const Color(0xFF9FCB63));
    // Recorded again when the farm changes, or when sprites finish loading
    // after the first frame (the ground uses some); the terrain only when
    // what it shows changes.
    final groundKey = '${view.land}|${Sprites.count}|${farm.lots.length}|${farm.farLots.length}|'
        '${farm.projects.length}|${farm.farOpen}|${farm.level >= farOpenLevel - 10}|${farm.level >= farOpenLevel}';
    if (cache.ground == null || cache.groundKey != groundKey) {
      final rec = ui.PictureRecorder();
      final g = Canvas(rec);
      if (far) {
        drawFarGround(g, iso, farm);
      } else {
        drawGround(g, iso, farm);
        drawHomeDock(g, iso, farm);
      }
      cache.ground?.dispose();
      cache.ground = rec.endRecording();
      cache.groundKey = groundKey;
      cache.pic?.dispose();
      cache.pic = null;
    }
    if (cache.land != view.land ||
        cache.rev != farm.rev ||
        cache.pic == null ||
        cache.sprites != Sprites.count ||
        cache.moving != (view.moving?.id ?? -1) ||
        farm.now() >= cache.stageAt) {
      final rec = ui.PictureRecorder();
      final g = Canvas(rec);
      g.drawPicture(cache.ground!);
      _recordPlots(g, iso, far);
      cache.pic?.dispose();
      cache.pic = rec.endRecording();
      cache.rev = farm.rev;
      cache.land = view.land;
      cache.sprites = Sprites.count;
      cache.moving = view.moving?.id ?? -1;
    }
    c.drawPicture(cache.pic!);
    if (!far) drawWaterAnim(c, iso, t);
    final night = nightOf(farm);
    final rain = weatherAt(farm.now()) == Weather.rain;
    chatterFrame(farm);
    if (far) {
      drawFarWater(c, iso, t, night: night);
    } else {
      drawWaterLife(c, iso, t, night: night, docked: farm.traderHere);
      drawStreetLamps(c, iso, farm, night);
    }

    // selection footprint under the object
    final sel = view.selected;
    if (sel != null && view.moving == null) {
      final pulse = (math.sin(t * 5) + 1) / 2;
      strokePoly(c, diamond(iso, sel.x.toDouble(), sel.y.toDouble(), sel.w.toDouble(), sel.h.toDouble()),
          Color.fromRGBO(255, 235, 59, .6 + .4 * pulse), 2.5);
    }

    final list = farm.objs.where((o) => o != view.moving && FarmFar.isFar(o.y) == far).toList()
      ..sort((a, b) {
        final d = depthOf(a).compareTo(depthOf(b));
        return d != 0 ? d : a.x.compareTo(b.x);
      });
    view.drawn.clear();
    // only what is on screen (the map is big; zoomed in most of it is not)
    final shown = c.getLocalClipBounds().inflate(160);
    // villagers and free-range animals, slotted in by depth among the objects
    final life = [
      for (final a in villageLife(farm, iso, t, night: night, rain: rain, far: far))
        if (shown.contains(a.at)) a,
    ]..sort((a, b) => a.depth.compareTo(b.depth));
    for (final o in list) {
      if (isFlatObj(o) && shown.contains(iso.p(o.x + .5, o.y + .5))) drawObj(c, iso, farm, o, t);
    }
    var li = 0;
    // the cù lao's landing: in front of what stands on its last row of land
    var dock = !far;
    for (final o in list) {
      final d = depthOf(o);
      Sprites.rec = null;
      while (li < life.length && life[li].depth < d) {
        life[li++].draw(c);
      }
      if (!dock && d > farDockDepth) {
        dock = true;
        drawDock(c, iso, farDockX, farDockY);
      }
      if (isFlatObj(o) || !shown.contains(iso.p(o.x + o.w / 2, o.y + o.h / 2))) continue;
      if (cache.based.contains(o.id)) {
        // in the ground picture: the whole plot, or its base with the crop
        // drawn here in depth order (something tall stands behind it)
        if (cache.whole.contains(o.id)) {
          view.drawn[o.id] = cache.hits[o.id] ?? const [];
        } else {
          Sprites.rec = view.drawn[o.id] = [...?cache.hits[o.id]];
          drawPlotCrop(c, iso, farm, o);
        }
        continue;
      }
      Sprites.rec = view.drawn[o.id] = [];
      drawObj(c, iso, farm, o, t);
      if (o.level > 0) _levelStars(c, iso, o);
    }
    Sprites.rec = null;
    if (!dock) drawDock(c, iso, farDockX, farDockY);
    while (li < life.length) {
      life[li++].draw(c);
    }
    if (night < .5 && !rain) _sparrows(c, iso, t, list);
    if (night < .5) _egrets(c, iso, t);
    if (night < .4) _butterflies(c, iso, t, list);

    // night falls over the farm; bubbles, signs and the UI stay bright
    if (night > .01) {
      // a margin past the clip: on web the reported bounds can fall short
      final area = c.getLocalClipBounds().inflate(300);
      final lit = moonLitOf(farm);
      final onScreen = list.where((o) => view.drawn.containsKey(o.id));
      drawNightTint(c, area, night, lit);
      final glow = glowOf(night);
      if (!rain && !far) drawWaterSky(c, iso, t, glow, lit);
      drawNightLights(c, iso, farm, onScreen, t, glow, roads: !far);
      if (!rain) drawFireflies(c, iso, onScreen, t, glow);
    }

    // villagers talking: over the night tint so it can be read
    drawChatter(c, view.zoom);
    _ghost(c, iso, t);
    if (!view.visiting) _lotSigns(c, iso);
    _readyBubbles(c, iso, t, list);
    if (sel != null && view.moving == null && FarmFar.isFar(sel.y) == far) _progressBar(c, iso, sel);
    _petals(c, (Offset.zero & size).intersect(c.getLocalClipBounds()), t);
    if (!view.visiting) _tutArrow(c, iso, t);
    _floats(c, iso, t);
    _weather(c, (Offset.zero & size).intersect(c.getLocalClipBounds()), t);
  }

  /// Records the plots drawn from art into the ground picture [g]: every
  /// base, then (back to front) each crop with nothing tall right behind
  /// it, where an object drawn later could cover the ears sticking up.
  /// The rest keep their crop in the depth-ordered pass.
  void _recordPlots(Canvas g, Iso iso, bool far) {
    cache.based.clear();
    cache.whole.clear();
    cache.hits.clear();
    var stageAt = 8640000000000000; // never (not 1 << 52: 0 on the web)
    final plots = <Obj>[];
    final tall = <int>{};
    for (final o in farm.objs) {
      if (o == view.moving || FarmFar.isFar(o.y) != far) continue;
      if (plotFromArt(o)) {
        plots.add(o);
      } else if (!isFlatObj(o)) {
        for (var y = o.y; y < o.y + o.h; y++) {
          for (var x = o.x; x < o.x + o.w; x++) {
            tall.add(y * 4096 + x);
          }
        }
      }
    }
    plots.sort((a, b) {
      final d = depthOf(a).compareTo(depthOf(b));
      return d != 0 ? d : a.x.compareTo(b.x);
    });
    for (final o in plots) {
      Sprites.rec = cache.hits[o.id] = [];
      drawPlotBase(g, iso, o);
      cache.based.add(o.id);
    }
    bool clear(int x, int y) => !tall.contains(y * 4096 + x);
    for (final o in plots) {
      if (o.crop == null) {
        cache.whole.add(o.id);
        continue;
      }
      final next = plotStageChange(farm, o);
      if (next != null && next < stageAt) stageAt = next;
      if (clear(o.x - 1, o.y) && clear(o.x, o.y - 1) && clear(o.x - 1, o.y - 1)) {
        Sprites.rec = cache.hits[o.id];
        drawPlotCrop(g, iso, farm, o);
        cache.whole.add(o.id);
      }
    }
    Sprites.rec = null;
    // At most one stage re-record per [_stageGap]: plots planted one by one
    // each change at their own moment, and recording the whole map for
    // every one of them made big farms lag (review Tram Tran, 1.18.1). A
    // crop turning ripe up to that much later is not seen.
    cache.stageAt = math.max(stageAt, farm.now() + _stageGap);
  }

  static const _stageGap = 2000;

  /// A little wooden plaque with gold stars at the front corner of an
  /// upgraded workshop or pen.
  void _levelStars(Canvas c, Iso iso, Obj o) {
    final k = farm.workLevel(o);
    if (k == 0) return;
    final at = iso.p(o.x + o.w.toDouble(), o.y + o.h.toDouble()) - const Offset(0, 7);
    final r = RRect.fromRectAndRadius(Rect.fromCenter(center: at, width: 6 + k * 8.0, height: 11), const Radius.circular(4));
    c.drawRRect(r, Paint()..color = const Color(0xFF6B4423));
    c.drawRRect(r,
        Paint()
          ..color = const Color(0xFF3E2712)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1);
    for (var i = 0; i < k; i++) {
      final m = at + Offset((i - (k - 1) / 2) * 8, 0);
      fillPoly(c, [
        for (var j = 0; j < 10; j++)
          m + Offset(math.sin(j * math.pi / 5), -math.cos(j * math.pi / 5)) * (j.isEven ? 4.0 : 1.8),
      ], const Color(0xFFFFD54F));
    }
  }

  /// Bouncing arrow over what the tutorial asks the player to tap.
  void _tutArrow(Canvas c, Iso iso, double t) {
    final o = farm.tutTarget;
    if (o == null) return;
    final bob = (math.sin(t * 5) + 1) * 5;
    final tip = iso.p(o.x + o.w / 2, o.y + o.h / 2, objHeight(o) + 8 + bob);
    final pts = [
      tip,
      tip + const Offset(-13, -14),
      tip + const Offset(-5, -14),
      tip + const Offset(-5, -30),
      tip + const Offset(5, -30),
      tip + const Offset(5, -14),
      tip + const Offset(13, -14),
    ];
    fillPoly(c, [for (final p in pts) p + const Offset(1.5, 2)], const Color(0x55000000));
    fillPoly(c, pts, const Color(0xFFFFD54F));
    strokePoly(c, pts, const Color(0xFFE65100), 2);
  }

  static const _rainN = 220;
  static final _rainPts = Float32List(_rainN * 4);
  static final _rainPaint = Paint()
    ..color = const Color(0x66E3F2FD)
    ..strokeWidth = 1.4
    ..strokeCap = StrokeCap.round;

  /// Rain streaks, or a warm haze in a dry spell (the same for everyone).
  void _weather(Canvas c, Rect area, double t) {
    switch (weatherAt(farm.now())) {
      case Weather.rain:
        if (!rainLook) return;
        c.drawRect(area, Paint()..color = const Color(0x1A33506A));
        // streaks are laid out over the visible area, so the rain stays put
        // on screen while panning and nothing off screen is drawn; all in
        // one drawRawPoints call (320 drawLine calls lagged weak phones)
        final pts = _rainPts;
        for (var i = 0; i < _rainN; i++) {
          final x0 = (i * 97.31) % area.width;
          final y = (i * 53.17 + t * (380 + (i % 5) * 40)) % area.height;
          final x = (x0 - (y * .18)) % area.width;
          pts[i * 4] = area.left + x;
          pts[i * 4 + 1] = area.top + y;
          pts[i * 4 + 2] = area.left + x - 3;
          pts[i * 4 + 3] = area.top + y + 13;
        }
        c.drawRawPoints(ui.PointMode.lines, pts, _rainPaint);
      case Weather.drought:
        c.drawRect(area, Paint()..color = Color.fromRGBO(255, 160, 40, (.10 + .02 * math.sin(t * 1.5)) * (1 - nightOf(farm))));
      case Weather.sunny:
    }
  }

  void _ghost(Canvas c, Iso iso, double t) {
    final type = view.ghostType ?? view.moving?.type;
    if (type == null) return;
    final d = bdef(type);
    final gx = view.ghostX, gy = view.ghostY;
    final flip = view.ghostFlip && Farm.canFlip(type);
    final ok = farm.canPlace(type, gx, gy, ignore: view.moving?.id, flip: flip);
    final fw = (flip ? d.h : d.w).toDouble(), fh = (flip ? d.w : d.h).toDouble();
    fillPoly(c, diamond(iso, gx.toDouble(), gy.toDouble(), fw, fh), ok ? const Color(0x6633DD55) : const Color(0x77EE3333));
    c.saveLayer(null, Paint()..color = const Color(0xC8FFFFFF));
    final o = view.moving ?? (Obj(-1, type, gx, gy)..level = 0);
    // drawn where the ghost is and as it would be turned; the moved
    // object keeps its real place and facing until confirmed
    final ox = o.x, oy = o.y, of = o.flip;
    o.x = gx;
    o.y = gy;
    o.flip = flip;
    if (d.kind == BKind.pen && view.moving == null) o.count = 2;
    drawObj(c, iso, farm, o, t);
    o.x = ox;
    o.y = oy;
    o.flip = of;
    c.restore();
    strokePoly(c, diamond(iso, gx.toDouble(), gy.toDouble(), fw, fh), ok ? const Color(0xFF2E7D32) : const Color(0xFFC62828), 2);
  }

  void _lotSigns(Canvas c, Iso iso) {
    final far = view.land == 1, side = far ? farLotsPerSide : lotsPerSide;
    for (var i = 0; i < side * side; i++) {
      final lot = far ? farLotBase + i : i;
      if ((far ? farm.farLots : farm.lots).contains(i) || !farm.lotAdjacent(lot)) continue;
      final lx = (i % side) * lotSize, ly = (far ? farY : 0) + (i ~/ side) * lotSize;
      final cy = ly == 0 ? 4.0 : ly + lotSize / 2;
      final f = iso.p(lx + lotSize / 2, cy);
      line(c, f, f - const Offset(0, 22), woodDark, 2.5);
      final r = Rect.fromCenter(center: f - const Offset(0, 30), width: 62, height: 24);
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(4)), Paint()..color = const Color(0xFFB98A55));
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(4)),
          Paint()
            ..color = woodDark
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5);
      final lvl = farm.lotLevelOf(lot);
      final label = farm.level < lvl ? '🔒 Cấp $lvl' : '${fmtNum(farm.lotPriceOf(lot))} xu';
      text(c, 'MUA ĐẤT', r.center - const Offset(0, 5), 7, color: const Color(0xFFFFF3D6), weight: FontWeight.w900);
      text(c, label, r.center + const Offset(0, 5.5), 7.5, color: const Color(0xFFFFFFFF), weight: FontWeight.w800);
    }
  }

  void _readyBubbles(Canvas c, Iso iso, double t, List<Obj> list) {
    for (final o in list) {
      final icon = bubbleIcon(farm, o);
      if (icon == null) continue;
      final bob = math.sin(t * 3 + o.id) * 3;
      final at = bubbleAt(iso, o) - Offset(0, bob);
      c.drawCircle(at + const Offset(0, 1.5), 13, Paint()..color = const Color(0x33000000));
      c.drawCircle(at, 13, Paint()..color = const Color(0xFFFFFDF5));
      c.drawCircle(at, 13,
          Paint()
            ..color = const Color(0xFF8BC34A)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2);
      fillPoly(c, [at + const Offset(-4, 11), at + const Offset(4, 11), at + const Offset(0, 17)], const Color(0xFFFFFDF5));
      final it = bubbleItem(farm, o);
      if (it == null || !Sprites.at(c, 'item_$it', at + const Offset(0, 9.5), 19)) text(c, icon, at, 14);
    }
  }

  void _progressBar(Canvas c, Iso iso, Obj o) {
    int end = o.end, start = o.start;
    if (o.def.kind == BKind.factory) {
      if (o.jobs.isEmpty) return;
      final now = farm.now();
      final j = o.jobs.firstWhere((j) => j.end > now, orElse: () => o.jobs.last);
      final i = o.jobs.indexOf(j);
      end = j.end;
      start = i == 0 ? end - farm.recipeMs(recipes[j.recipe]!, o) : o.jobs[i - 1].end;
    }
    if (end == 0) return;
    final now = farm.now();
    if (now >= end) return;
    final p = ((now - start) / (end - start)).clamp(0.0, 1.0);
    final at = iso.p(o.x + o.w / 2, o.y + o.h / 2, objHeight(o) + 14);
    final r = Rect.fromCenter(center: at, width: 64, height: 18);
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(9)), Paint()..color = const Color(0xDD3E2C17));
    final inner = Rect.fromLTWH(r.left + 3, r.top + 3, (r.width - 6) * p, r.height - 6);
    c.drawRRect(RRect.fromRectAndRadius(inner, const Radius.circular(6)), Paint()..color = const Color(0xFF8BC34A));
    text(c, fmtTime(end - now), r.center, 8.5, color: const Color(0xFFFFFFFF), weight: FontWeight.w800);
  }

  void _egrets(Canvas c, Iso iso, double t) {
    for (var i = 0; i < 3; i++) {
      final cyc = (t / 38 + i * .13) % 1;
      if (cyc > .55) continue;
      final k = cyc / .55;
      final p = Offset(-60 + k * (worldW + 120), worldTop + 120 + i * 18 + math.sin(k * 6 + i) * 10);
      drawEgret(c, p + Offset(i * 26.0, 0), t, i.toDouble());
    }
  }

  /// Now and then a few sparrows come for a growing field. A scarecrow
  /// within 3 tiles of it scares them off before they land; otherwise they
  /// hop about pecking for a while (just for show: they take nothing).
  void _sparrows(Canvas c, Iso iso, double t, List<Obj> list) {
    final fields = [
      for (final o in list)
        if (view.drawn.containsKey(o.id) && (o.def.kind == BKind.paddy || o.def.kind == BKind.bed) && o.crop != null) o,
    ];
    if (fields.isEmpty) return;
    const period = 24.0;
    final slot = (t / period).floor();
    final u = t - slot * period;
    if (u > 15) return;
    final o = fields[(hash2(slot, 91) * fields.length).floor() % fields.length];
    final guarded = list.any((s) => s.type == 'bu_nhin' && (s.x - o.x).abs() <= 3 && (s.y - o.y).abs() <= 3);
    final side = hash2(slot, 92) < .5 ? -1.0 : 1.0;
    final n = 3 + (hash2(slot, 93) * 3).floor();
    double ease(double k) => 1 - (1 - k) * (1 - k);
    for (var i = 0; i < n; i++) {
      final s = slot * 7 + i;
      final spot = iso.p(o.x + .2 + hash2(s, 94) * .6, o.y + .2 + hash2(s, 95) * .6);
      final from = spot + Offset(side * 240 + i * 12, -190 + i * 8);
      final lag = i * .12;
      final ui = u - lag;
      if (ui < 0) continue;
      if (guarded) {
        // swoop in, spot the scarecrow, scatter back up
        final turn = spot - Offset(side * 30, 46);
        if (ui < 2.0) {
          drawSparrow(c, Offset.lerp(from, turn, ease(ui / 2.0))!, t + i, flying: true, left: side > 0);
        } else if (ui < 4.6) {
          final k = (ui - 2.0) / 2.6;
          final p = Offset.lerp(turn, from + Offset(-side * 40 * hash2(s, 96), -40), k * k)!;
          drawSparrow(c, p, t * 1.6 + i, flying: true, left: side < 0);
          if (i == 0 && ui < 3.0) {
            text(c, '!', p - const Offset(0, 12), 11, color: const Color(0xFFFFFFFF), weight: FontWeight.w900);
          }
        }
      } else {
        final away = spot + Offset(-side * 260, -210 - i * 10);
        if (ui < 2.4) {
          drawSparrow(c, Offset.lerp(from, spot, ease(ui / 2.4))!, t + i, flying: true, left: side > 0);
        } else if (ui < 12.5) {
          // hop about and peck
          final ph = ui * (1.3 + hash2(s, 97) * .6) + i;
          final hop = math.max(0.0, math.sin(ph * 2.2)) * 2.5;
          final peck = math.sin(ph * 5) > .55;
          drawSparrow(c, spot + Offset(math.sin(ph * .7) * 5, -hop), t, flying: false, left: math.cos(ph * .7) < 0, peck: peck);
        } else {
          final k = (ui - 12.5) / 2.5;
          if (k < 1) drawSparrow(c, Offset.lerp(spot, away, k * k)!, t + i, flying: true, left: side < 0);
        }
      }
    }
  }

  /// Now and then a little flock of butterflies flutters around a tree or
  /// a flowering plant on screen, then flies off (not in the rain).
  void _butterflies(Canvas c, Iso iso, double t, List<Obj> list) {
    if (weatherAt(farm.now()) == Weather.rain) return;
    final trees = [
      for (final o in list)
        if (view.drawn.containsKey(o.id) &&
            (o.def.kind == BKind.tree || const {'hoa_dao', 'cay_da', 'tre', 'vuon_ong'}.contains(o.type)))
          o,
    ];
    if (trees.isEmpty) return;
    const period = 34.0, stay = 15.0;
    const colors = [Color(0xFFFFE066), Color(0xFFFFFFFF), Color(0xFFFFA94D), Color(0xFF74C0FC), Color(0xFFF783AC)];
    for (var flock = 0; flock < 2; flock++) {
      final lt = t + flock * period / 2;
      final slot = (lt / period).floor();
      final u = lt - slot * period; // seconds into this visit
      if (u > stay) continue;
      final o = trees[(hash2(slot, flock * 31 + 7) * trees.length).floor() % trees.length];
      final center = iso.p(o.x + o.w / 2, o.y + o.h / 2, objHeight(o) * .55);
      // fly in from one side, leave to the other
      final side = hash2(slot, 3) < .5 ? -1.0 : 1.0;
      final inK = math.min(1.0, u / 2.5), outK = math.max(0.0, (u - stay + 2.5) / 2.5);
      final away = Offset(side * 220, -140) * math.pow(1 - inK, 2).toDouble() + Offset(-side * 240, -160) * (outK * outK);
      final n = 3 + (hash2(slot, 5) * 3).floor();
      for (var i = 0; i < n; i++) {
        final ph = i * 2 * math.pi / n + hash2(slot, i) * 1.2;
        final ang = t * (1.1 + i * .13) + ph + math.sin(t * 1.7 + i) * .6;
        final rx = 16 + o.w * 8 + math.sin(t * .8 + i) * 6;
        final p = center +
            away +
            Offset(math.cos(ang) * rx, math.sin(ang) * rx * .45 + math.sin(t * 3.1 + i * 1.7) * 5);
        _butterfly(c, p, t * 19 + i * 2.3, colors[(i + slot) % colors.length], math.cos(ang) < 0);
      }
    }
  }

  /// Peach blossom petals drifting over the village in the spring
  /// festivals (Tết, Rằm tháng Giêng, hội làng).
  void _petals(Canvas c, Rect area, double t) {
    final f = farm.festival;
    if (f == null || !const {'tet', 'nguyen_tieu', 'hoi_lang'}.contains(f.def.id)) return;
    if (weatherAt(farm.now()) == Weather.rain) return;
    const cols = [Color(0xFFF8BBD0), Color(0xFFF48FB1), Color(0xFFFFFFFF)];
    // the same size on screen whatever the zoom
    final k = 1 / c.getTransform()[0].clamp(.3, 3.0);
    for (var i = 0; i < 26; i++) {
      final sp = 18 + hash2(i, 1) * 22;
      final fall = (t * sp + hash2(i, 2) * area.height) % (area.height + 40) - 20;
      final drift = (t * (10 + hash2(i, 4) * 12) + hash2(i, 3) * area.width) % (area.width + 40) - 20;
      final p = Offset(area.left + drift + math.sin(t * 1.3 + i) * 14, area.top + fall);
      final a = t * (1.5 + hash2(i, 5)) + i;
      c.save();
      c.translate(p.dx, p.dy);
      c.rotate(a);
      c.scale(k);
      oval(c, Offset.zero, 4.5, 2.6 + math.sin(a * 2).abs() * 1.1, cols[i % cols.length]);
      c.restore();
    }
  }

  void _butterfly(Canvas c, Offset p, double flapPhase, Color col, bool left) {
    final flap = .25 + .75 * math.sin(flapPhase).abs(); // wings open/close
    final dark = Color.lerp(col, const Color(0xFF3B2A14), .45)!;
    for (final s in [-1.0, 1.0]) {
      final w = 3.6 * flap;
      oval(c, p + Offset(s * (w * .55 + .4), -1.2), w * .6 + .3, 2.3, col); // forewing
      oval(c, p + Offset(s * (w * .45 + .3), 1.0), w * .45 + .25, 1.6, Color.lerp(col, dark, .25)!); // hindwing
    }
    line(c, p + const Offset(0, -2), p + const Offset(0, 2.2), dark, 1.1);
    final head = p + Offset(left ? -.4 : .4, -2.4);
    line(c, head, head + Offset(left ? -1.6 : 1.6, -1.8), dark, .6);
  }

  void _floats(Canvas c, Iso iso, double t) {
    view.floats.removeWhere((f) => t - f.born > 1.6);
    for (final f in view.floats) {
      final k = (t - f.born) / 1.6;
      if (k < 0) continue; // xp badge waits a moment
      final xp = f.fx.xp;
      final at = iso.p(f.fx.x, f.fx.y, 40 + k * 40) + (xp ? Offset(0, 22 - 22 * math.min(1.0, k * 4)) : Offset.zero);
      final a = (1 - k).clamp(0.0, 1.0);
      // "+2" and the item's drawn icon, when it has one; else the emoji text
      final id = f.fx.item;
      final icon = id != null && Sprites.has('item_$id');
      final label = icon ? f.fx.text.replaceAll(item(id).icon, '').trim() : f.fx.text;
      final tp = textPainter(xp ? '⭐ $label' : label, xp ? 13 : 15,
          color: const Color(0xFFFFFFFF), weight: FontWeight.w900);
      const iconW = 20.0;
      final w = tp.width + 14 + (icon ? iconW + 2 : 0);
      final r = Rect.fromCenter(center: at, width: w, height: math.max(tp.height, icon ? iconW : 0) + 6);
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)),
          Paint()..color = xp ? Color.fromRGBO(30, 136, 229, .85 * a) : Color.fromRGBO(62, 44, 23, .75 * a));
      c.saveLayer(r.inflate(4), Paint()..color = Color.fromRGBO(255, 255, 255, a));
      tp.paint(c, Offset(r.left + 7, at.dy - tp.height / 2));
      if (icon) {
        final rec = Sprites.rec;
        Sprites.rec = null;
        Sprites.at(c, 'item_$id', Offset(r.right - 7 - iconW / 2, at.dy + iconW / 2), iconW);
        Sprites.rec = rec;
      }
      c.restore();
    }
  }

  @override
  bool shouldRepaint(covariant FarmPainter old) => true;
}

/// Small static preview of a building for shop cards.
class ObjPreviewPainter extends CustomPainter {
  final String type;
  final Farm farm;
  ObjPreviewPainter(this.type, this.farm);

  @override
  void paint(Canvas c, Size size) {
    final d = bdef(type);
    final w = math.max(d.w, 1), h = math.max(d.h, 1);
    final span = (w + h) * Iso.hw; // footprint width in px
    final height = (w + h) * Iso.hh + objHeight(Obj(-1, type, 0, 0)) + 10;
    final s = math.min(size.width / span, size.height / height) * .92;
    c.save();
    c.translate(size.width / 2, size.height - 4);
    c.scale(s);
    final iso = Iso(Offset(-(w - h) * Iso.hw / 2, -(w + h) * Iso.hh));
    if (type == 'den_duong') {
      fillPoly(c, diamond(iso, 0, 0, 1, 1), concrete);
      drawSolarLamp(c, iso.p(.5, .5), 0);
    } else if (type == 'cau_be_tong') {
      fillPoly(c, diamond(iso, -.2, -.2, 1.4, 1.4), const Color(0xFF5BA4C9));
      drawConcreteBridge(c, iso, cx: 0, cy: .5);
    } else if (type == 'duong_be_tong') {
      for (var i = 0; i < 3; i++) {
        fillPoly(c, diamond(iso, 0, i - 1.0, 1, 1), concrete);
      }
    } else {
      fillPoly(c, diamond(iso, 0, 0, w.toDouble(), h.toDouble()), const Color(0x558CC152));
      final o = Obj(-1, type, 0, 0);
      if (d.kind == BKind.pen) o.count = 3;
      if (d.kind == BKind.tree) {
        o.start = 0;
        o.end = 1;
      }
      drawObj(c, iso, farm, o, 0);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(covariant ObjPreviewPainter old) => old.type != type;
}
