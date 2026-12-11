// The public face of a farm: what neighbours see when they visit. Only the
// layout and what is growing (no coins, storage, orders or stats).

import 'defs.dart';
import 'farm.dart';

Map<String, dynamic> villageSnapshot(Farm f) => {
      'v': 1,
      'map': mapSize,
      'name': f.name.length > 24 ? f.name.substring(0, 24) : f.name,
      'level': f.level,
      'house': f.houseLevel,
      if (f.title.isNotEmpty) 'title': f.title,
      if (f.avatar.isNotEmpty) 'av': f.avatar,
      'lots': f.lots.toList(),
      'projects': f.projects.toList(),
      if (f.projectLv.isNotEmpty) 'projectLv': f.projectLv,
      'objs': [
        for (final o in f.objs)
          if (o.y < farY) {...o.toJson()}..remove('j'),
      ],
      // 1.19.0 (cù lao bản C): neighbours may cross to it too. Its own field,
      // so the home list keeps its 1400 limit; older games ignore it.
      if (f.farOpen && f.farRaw == null)
        'far': {
          'l': f.farLots.toList(),
          'o': [
            for (final o in f.objs)
              if (o.y >= farY) {...o.toJson()}..remove('j'),
          ],
        },
    };

/// The cù lao part of a snapshot, as Farm.fromJson reads it, or null.
Map<String, dynamic>? _farOfVillage(Object? far) {
  if (far is! Map || far['l'] is! List || far['o'] is! List) return null;
  return {'l': far['l'], 'o': far['o'], 'q': const []};
}

/// A read-only farm built from a neighbour's snapshot.
Farm farmFromVillage(Map<String, dynamic> m, {NowFn? now}) => Farm.fromJson({
      'coins': 0,
      'xp': 0,
      'level': m['level'] ?? 1,
      'nextId': 1 << 30,
      'seed': 7,
      'lots': m['lots'] ?? const [],
      'map': m['map'] ?? legacyMapSize,
      'inv': const <String, int>{},
      'objs': m['objs'] ?? const [],
      'projects': m['projects'] ?? const [],
      if (m['projectLv'] != null) 'projectLv': m['projectLv'],
      'orders': const [],
      'stats': const <String, int>{},
      'name': m['name'] ?? '',
      if (m['title'] is String) 'title': m['title'],
      if (m['av'] is String) 'av': m['av'],
      'far': ?_farOfVillage(m['far']),
    }, now: now);

/// One thing a neighbour did on this farm, waiting in the owner's inbox.
class VisitEvent {
  final String id, kind, fromName; // kind: help | steal | caught
  final int objId, start, fine;
  final String product;
  const VisitEvent(this.id, this.kind, this.fromName, this.objId, this.start, this.product, this.fine);

  static VisitEvent? fromDoc(String id, Map<String, dynamic> m) {
    try {
      return VisitEvent(id, m['kind'] as String, m['name'] as String? ?? 'Hàng xóm', (m['obj'] as num).toInt(),
          (m['start'] as num).toInt(), m['item'] as String? ?? '', (m['fine'] as num?)?.toInt() ?? 0);
    } catch (_) {
      return null;
    }
  }
}
