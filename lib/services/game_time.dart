import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/clock.dart';
import 'cloud.dart';

/// Keeps [GameClock] between launches and sets it to the server's time
/// each time the Realtime Database connects.
class GameTime {
  GameTime._();
  static const _key = 'clk';
  static const _url = 'https://nong-trai-26f99-default-rtdb.asia-southeast1.firebasedatabase.app';
  static SharedPreferences? _prefs;
  static StreamSubscription<DatabaseEvent>? _sub;

  /// Before the farm loads.
  static Future<void> init() async {
    List<int>? s;
    try {
      _prefs = await SharedPreferences.getInstance().timeout(const Duration(seconds: 5));
      s = _prefs!.getString(_key)?.split(',').map(int.parse).toList();
    } catch (_) {}
    GameClock.restore(s);
    keep();
  }

  /// When the game is left, and after each sync.
  static void keep() {
    final s = GameClock.state;
    if (s != null) unawaited(_prefs?.setString(_key, s.join(',')));
  }

  /// After Firebase is up.
  static void watchServer() {
    if (kIsWeb || _sub != null || !CloudSave.instance.available) return;
    try {
      final db = FirebaseDatabase.instanceFor(app: Firebase.app(), databaseURL: _url);
      _sub = db.ref('.info/connected').onValue.listen((e) async {
        if (e.snapshot.value != true) return;
        try {
          // the offset is measured on connecting; give it a moment to land
          await Future<void>.delayed(const Duration(seconds: 1));
          final off = await db.ref('.info/serverTimeOffset').once().timeout(const Duration(seconds: 10));
          final ms = (off.snapshot.value as num?)?.toInt();
          if (ms == null) return;
          final before = GameClock.now();
          GameClock.serverTime(DateTime.now().millisecondsSinceEpoch + ms);
          keep();
          debugPrint('game time synced, moved ${GameClock.now() - before} ms');
        } catch (e) {
          debugPrint('game time sync failed: $e');
        }
      }, onError: (Object e) => debugPrint('game time: $e'));
    } catch (e) {
      debugPrint('game time off: $e');
    }
  }
}
