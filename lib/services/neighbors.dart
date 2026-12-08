import 'dart:async';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../core/avatars.dart';
import '../core/defs.dart';
import '../core/farm.dart';
import '../core/village.dart';
import 'analytics.dart';
import 'cloud.dart';
import 'friends.dart';
import 'leaderboard.dart';
import 'market.dart';
import 'read_cache.dart';

/// A village on the region map.
class VillageInfo {
  final String uid, name;
  final int level, house;
  final String title;

  /// Place on the level board (the map's Top tab only).
  final int? rank;
  /// Ảnh đại diện id ('' = default).
  final String av;
  const VillageInfo(this.uid, this.name, this.level, this.house, [this.title = '', this.rank, this.av = '']);
}

/// The tabs of the region map.
enum VillageTab { active, level, top }

/// Some villages, and what the next page starts from (null at the end).
class VillagePage {
  const VillagePage(this.rows, this.next);
  final List<VillageInfo> rows;
  final Object? next;
}

/// Where the Cùng cấp tab goes on: the last (level, uid) seen upwards and
/// downwards, null once that way is empty.
class _LevelCursor {
  const _LevelCursor(this.up, this.down, {this.first = false});
  final List<Object>? up, down;
  final bool first;
}

/// The map's order: the player's own village first (always there when it is
/// public), the rest as they came, each once.
List<VillageInfo> mapOrder(List<VillageInfo> rows, VillageInfo? mine) {
  final seen = <String>{};
  VillageInfo? own = mine;
  final rest = <VillageInfo>[];
  for (final v in rows) {
    if (!seen.add(v.uid)) continue;
    if (mine != null && v.uid == mine.uid) {
      own = VillageInfo(mine.uid, mine.name, mine.level, mine.house, mine.title, v.rank, mine.av);
    } else {
      rest.add(v);
    }
  }
  return [?own, ...rest];
}

/// Neighbours: each signed-in player's farm is published (layout only) to
/// `villages/{uid}`; visitors write what they did to
/// `visits/{owner}/events/{visitor_obj_start_kind}` (create-only, so one
/// action per visitor per harvest), and the owner applies them later.
class Neighbors extends ChangeNotifier {
  Neighbors._();
  static final Neighbors instance = Neighbors._();

  CloudSave get _cloud => CloudSave.instance;
  bool get available => _cloud.available && _cloud.user != null;
  String? get myUid => _cloud.user?.uid;

  CollectionReference<Map<String, dynamic>> get _villages => FirebaseFirestore.instance.collection('villages');
  CollectionReference<Map<String, dynamic>> _events(String owner) =>
      FirebaseFirestore.instance.collection('visits').doc(owner).collection('events');

  /// Lines for the "Hàng xóm ghé thăm" note, shown then cleared by the UI.
  final List<String> inbox = [];

  void addInbox(List<String> lines) {
    if (lines.isEmpty) return;
    inbox.addAll(lines);
    notifyListeners();
  }

  // ------------------------------------------------------------ publish

  String? _sent;

  DateTime? _sentAt;

  /// Called with every cloud upload: the public copy of this farm, at most
  /// every [Leaderboard.quiet] unless [force]d (1.10.0: crops change it on
  /// every upload, which was a write each time).
  Future<void> publish(Farm f, {bool force = false}) async {
    final uid = myUid;
    if (!available || uid == null) return;
    // no name yet: just don't publish (an unnamed fresh farm used to
    // delete the player's village here)
    if (f.name.trim().isEmpty) return;
    if (Leaderboard.instance.hidden) {
      if (_sent != '') {
        _sent = '';
        try {
          await _villages.doc(uid).delete();
        } catch (_) {}
      }
      return;
    }
    final at = _sentAt;
    if (!force && _sent != null && _sent != '' && at != null && DateTime.now().difference(at) < Leaderboard.quiet) {
      return;
    }
    final snap = villageSnapshot(f);
    final key = snap.toString();
    if (key == _sent) return;
    try {
      await _villages.doc(uid).set({...snap, 'updated': FieldValue.serverTimestamp()}).timeout(const Duration(seconds: 12));
      _sent = key;
      _sentAt = DateTime.now();
    } catch (e) {
      debugPrint('village publish failed: $e');
    }
  }

  Future<void> withdraw() async {
    final uid = myUid;
    _sent = null;
    if (!available || uid == null) return;
    await Friends.instance.withdraw();
    try {
      await _villages.doc(uid).delete();
    } catch (_) {}
    // visits other players left on this farm (help, steal, caught)
    try {
      final ev = await FirebaseFirestore.instance.collection('visits').doc(uid).collection('events').get();
      for (final d in ev.docs) {
        await d.reference.delete();
      }
    } catch (_) {}
  }

  // ------------------------------------------------------------ browse

  /// Villages per page of the map, and the most pages a tab goes to (each
  /// village read is a whole farm layout).
  static const pageSize = 20, maxPages = 4; // was 40 × 3 (Firestore bill, 2026-12)

  /// Map pages read in the last few minutes (not the Cùng cấp tab, which
  /// starts at a random spot on purpose).
  final _cache = ReadCache();

  /// This player's own village, when it is public.
  VillageInfo? mine(Farm f) {
    final uid = myUid;
    if (uid == null || f.name.trim().isEmpty || Leaderboard.instance.hidden) return null;
    return VillageInfo(uid, f.name, f.level, f.houseLevel, f.title, null, f.avatarTag);
  }

  static VillageInfo? _info(String id, Map<String, dynamic> m) {
    final name = m['name'];
    if (name is! String || name.isEmpty) return null;
    final level = (m['level'] as num?)?.toInt() ?? 1;
    // edited saves (two cấp 1001 villages, 2026-12-02): same cap as the boards
    if (level < 1 || level > 300) return null;
    return VillageInfo(id, name, level, (m['house'] as num?)?.toInt() ?? 0,
        m['title'] is String ? m['title'] as String : '', null, avatarOf(m['av']));
  }

  /// One page of a map tab; [after] is the [VillagePage.next] before.
  Future<VillagePage> page(VillageTab tab, Farm me, {Object? after}) async {
    const wait = Duration(seconds: 12);
    switch (tab) {
      case VillageTab.active:
        return _cache.get('active|${cursorKey(after)}', () async {
          Query<Map<String, dynamic>> q = _villages.orderBy('updated', descending: true);
          if (after is DocumentSnapshot) q = q.startAfterDocument(after);
          final s = await q.limit(pageSize).get().timeout(wait);
          return VillagePage(
              [for (final d in s.docs) ?_info(d.id, d.data())], s.docs.length == pageSize ? s.docs.last : null);
        });
      case VillageTab.level:
        // Starts at a random spot among the player's own level, so it is not
        // always the same few, and goes both ways from there.
        const abc = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
        final rng = math.Random();
        final start = <Object>[me.level, [for (var i = 0; i < 6; i++) abc[rng.nextInt(abc.length)]].join()];
        final cur = after is _LevelCursor ? after : _LevelCursor(start, start, first: true);
        const half = pageSize ~/ 2;
        Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> part(List<Object>? from, bool down) async {
          if (from == null) return const [];
          final q = _villages.orderBy('level', descending: down).orderBy(FieldPath.documentId, descending: down);
          final s = await (cur.first && !down ? q.startAt(from) : q.startAfter(from)).limit(half).get().timeout(wait);
          return s.docs;
        }
        final [up, down] = await Future.wait([part(cur.up, false), part(cur.down, true)]);
        List<Object>? end(List<QueryDocumentSnapshot<Map<String, dynamic>>> l) =>
            l.length == half ? [l.last.data()['level'] as Object, l.last.id] : null;
        final next = _LevelCursor(end(up), end(down));
        return VillagePage(byLevel([for (final d in [...up, ...down]) ?_info(d.id, d.data())], me.level),
            next.up == null && next.down == null ? null : next);
      case VillageTab.top:
        // the level board: small rows, in the order players know
        final (cursor, n) = after is (Object, int) ? after : (null, 0);
        final p = await Leaderboard.instance.top(LbBoard.level, after: cursor, limit: pageSize);
        final next = p.next;
        return VillagePage([
          for (final (i, e) in p.rows.indexed) VillageInfo(e.uid, e.name, e.level, e.house, '', n + i + 1, e.av),
        ], next == null ? null : (next, n + p.rows.length));
    }
  }

  /// Nearest to [level] first.
  @visibleForTesting
  static List<VillageInfo> byLevel(List<VillageInfo> l, int level) {
    final at = [for (final (i, v) in l.indexed) ((v.level - level).abs(), i, v)];
    at.sort((a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2));
    return [for (final e in at) e.$3];
  }

  Future<Farm?> load(String uid) async {
    final d = await _villages.doc(uid).get().timeout(const Duration(seconds: 12));
    final m = d.data();
    if (m == null) return null;
    try {
      return farmFromVillage(m);
    } catch (e) {
      debugPrint('village unreadable: $e');
      return null;
    }
  }

  // ------------------------------------------------------------ act

  /// Records an action on [owner]'s farm. False when this visitor already
  /// did it to this harvest (the event id exists) or the write failed.
  Future<bool> send(String owner, String kind, Obj o, String product, {int fine = 0}) async {
    final me = myUid;
    if (!available || me == null || me == owner) return false;
    final id = '${me}_${o.id}_${o.start}_$kind';
    try {
      await _events(owner).doc(id).set({
        'from': me,
        'name': _myName,
        'kind': kind,
        'obj': o.id,
        'start': o.start,
        'item': product,
        'fine': fine,
        'at': FieldValue.serverTimestamp(),
      }).timeout(const Duration(seconds: 10));
      Analytics.instance.log('neighbor_$kind', {'item': product});
      return true;
    } catch (e) {
      debugPrint('visit event failed: $e');
      return false;
    }
  }

  String _myName = 'Hàng xóm';
  String get myName => _myName;
  void setMyName(String n) => _myName = n.isEmpty ? 'Hàng xóm' : n;

  // ------------------------------------------------------------ inbox

  DateTime _lastPull = DateTime.fromMillisecondsSinceEpoch(0);
  bool _stallsSwept = false;

  /// Owner side: applies neighbours' actions to [f] and fills [inbox].
  Future<void> pull(Farm f, {bool force = false}) async {
    final uid = myUid;
    if (!available || uid == null) return;
    // 5 min (was 2): each pull is three queries, a read each even when empty
    if (!force && DateTime.now().difference(_lastPull) < const Duration(minutes: 5)) return;
    _lastPull = DateTime.now();
    // no stalls: only once a session, for docs left over from a reset farm
    if (f.stalls.isNotEmpty || !_stallsSwept) {
      _stallsSwept = true;
      final sold = await Market.instance.collect(f);
      inbox.addAll(sold);
      if (sold.isNotEmpty) notifyListeners();
    }
    await Friends.instance.pull(f); // gifts, goods and invites from friends
    try {
      final snap = await _events(uid).limit(100).get().timeout(const Duration(seconds: 12));
      if (snap.docs.isEmpty) return;
      final helped = <String, int>{}, stole = <String, Map<String, int>>{};
      var fines = 0;
      final fined = <String>{};
      for (final d in snap.docs) {
        final e = VisitEvent.fromDoc(d.id, d.data());
        if (e != null && f.applyVisit(e.kind, e.objId, e.start, fine: e.fine)) {
          switch (e.kind) {
            case 'help':
              helped[e.fromName] = (helped[e.fromName] ?? 0) + 1;
            case 'steal':
              (stole[e.fromName] ??= {})[e.product] = (stole[e.fromName]![e.product] ?? 0) + 1;
            case 'caught':
              fines += e.fine;
              fined.add(e.fromName);
          }
        }
        unawaited(d.reference.delete().catchError((_) {}));
      }
      helped.forEach((who, n) => inbox.add('🤝 $who đã thu hoạch hộ $n chỗ'));
      stole.forEach((who, m) => inbox.add(
          '🧺 $who đã hái trộm ${m.entries.map((e) => '${e.value} ${items[e.key]?.name.toLowerCase() ?? e.key}').join(', ')}'));
      if (fines > 0) inbox.add('🪧 Bù nhìn bắt quả tang ${fined.join(', ')}: bạn nhận ${fmtNum(fines)} xu tiền phạt');
      if (inbox.isNotEmpty) notifyListeners();
    } catch (e) {
      debugPrint('visit inbox failed: $e');
    }
  }

  StreamSubscription<bool>? _stallSub;
  String? _stallUid;

  /// While the game is open: a stall bought by someone pays at once, with
  /// its line in [inbox] (the farm screen shows it).
  void watchStalls(Farm f) {
    final uid = myUid;
    // nothing on a stall: nothing to hear about (a listener costs reads on
    // every start; most players never use the market)
    if (!available || uid == null || f.stalls.isEmpty) return unwatchStalls();
    if (_stallSub != null && _stallUid == uid) return;
    unwatchStalls();
    _stallUid = uid;
    _stallSub = Market.instance.soldWatch(uid).listen((sold) async {
      if (!sold) return;
      final lines = await Market.instance.collect(f);
      if (lines.isEmpty) return;
      inbox.addAll(lines);
      notifyListeners();
    }, onError: (Object e) {
      debugPrint('stall watch failed: $e');
      _stallSub = null;
    });
  }

  void unwatchStalls() {
    _stallSub?.cancel();
    _stallSub = null;
    _stallUid = null;
  }

  /// A steal at a farm with [catchChance] gets caught.
  static bool caught(double catchChance, math.Random rng) => rng.nextDouble() < catchChance;
}
