// Short-lived memory cache for board pages and places (2026-12, Firestore
// bill: the weekly board alone was opened ~1,600 times a day, 51 reads each;
// players flip between tabs and reopen the same sheet within minutes).

import 'package:cloud_firestore/cloud_firestore.dart';

/// Remembers what [get] loaded for [ttl]; null results are not kept (they
/// mean "offline, try again").
class ReadCache {
  ReadCache([this.ttl = const Duration(minutes: 3)]);
  final Duration ttl;
  final _m = <String, (DateTime, Object)>{};

  Future<T> get<T>(String key, Future<T> Function() load) async {
    final hit = _m[key];
    if (hit != null && DateTime.now().difference(hit.$1) < ttl) return hit.$2 as T;
    final v = await load();
    if (v != null) {
      if (_m.length > 200) _m.clear();
      _m[key] = (DateTime.now(), v);
    }
    return v;
  }

  void clear() => _m.clear();
}

/// A cursor's part of a cache key.
String cursorKey(Object? after) => switch (after) {
      null => '',
      DocumentSnapshot d => d.id,
      _ => after.toString(),
    };
