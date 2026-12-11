// Display settings kept on the phone: how dark the night scene gets.

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/daynight.dart';
import '../core/weather.dart';

class DisplayService {
  DisplayService._();
  static final instance = DisplayService._();

  /// 0 = no night look, 1 = soft (default), 2 = deep (the 1.1.0 look).
  final ValueNotifier<int> nightMode = ValueNotifier<int>(1);

  /// Rain streaks on screen (off for weak phones; the weather still counts).
  final ValueNotifier<bool> rainOn = ValueNotifier<bool>(true);

  static const names = ['Tắt', 'Dịu', 'Đậm'];

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _apply(prefs.getInt('night_mode') ?? 1);
      _rain(prefs.getBool('rain_fx') ?? true);
    } catch (_) {}
  }

  Future<void> setNightMode(int m) async {
    _apply(m);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('night_mode', m);
    } catch (_) {}
  }

  Future<void> setRain(bool on) async {
    _rain(on);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('rain_fx', on);
    } catch (_) {}
  }

  void _rain(bool on) {
    rainOn.value = on;
    rainLook = on;
  }

  void _apply(int m) {
    m = m.clamp(0, 2);
    nightMode.value = m;
    nightLook = const [0.0, .45, 1.0][m];
  }
}
