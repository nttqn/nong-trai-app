import 'dart:math' as math;

import 'boot_clock.dart';

/// The game's time, which moving the phone's date and time does not change.
///
/// Online it is the server's time (services/game_time.dart). In between,
/// and offline, it runs on the boot clock, which the player cannot set, so
/// winding the phone's clock forward ripens nothing. Only after a reboot,
/// offline, does the phone's clock count again, and then never earlier than
/// the last time the game knew.
class GameClock {
  GameClock._();

  // swapped in tests
  static int Function() device = () => DateTime.now().millisecondsSinceEpoch;
  static int? Function() boot = bootMillis;

  static int? _t; // trusted time…
  static int? _b; // …at this boot clock reading
  static int _dev = 0; // …and this phone time (no boot clock: drift by it)

  /// Set once the server's time has been taken this session.
  static bool fromServer = false;

  static int now() {
    final t = _t;
    if (t == null) return device();
    final b0 = _b, b = b0 == null ? null : boot();
    if (b0 != null && b != null && b >= b0) return t + (b - b0);
    return t + (device() - _dev);
  }

  /// Phone time minus game time: add it to a game time to schedule an
  /// alarm on the phone's clock.
  static int get skew => device() - now();

  static void _anchor(int t) {
    _t = t;
    _b = boot();
    _dev = device();
  }

  /// The server says it is [serverNow].
  static void serverTime(int serverNow) {
    _anchor(serverNow);
    fromServer = true;
  }

  /// What to keep between launches: game time, boot clock, and the phone
  /// time the boot happened at. Null without a boot clock.
  static List<int>? get state {
    final b = boot();
    if (_t == null || b == null) return null;
    return [now(), b, device() - b];
  }

  /// At launch, from [state] as last kept.
  static void restore(List<int>? s) {
    fromServer = false;
    final b = boot(), d = device();
    if (s != null && s.length == 3 && b != null) {
      final t0 = s[0], b0 = s[1], e0 = s[2];
      // Same boot unless the boot clock went back (a reboot) or the phone's
      // boot moment moved later by more than the phone had then been up
      // (only a reboot can do that, or a clock jump bigger than the uptime).
      final sameBoot = b >= b0 && (d - b) - e0 < b0;
      if (sameBoot) {
        _t = t0 + (b - b0);
        _b = b;
        _dev = d;
        return;
      }
      _anchor(math.max(d, t0));
      return;
    }
    _anchor(d);
  }

  /// Tests: back to the phone's clock.
  static void reset() {
    _t = _b = null;
    _dev = 0;
    fromServer = false;
    device = () => DateTime.now().millisecondsSinceEpoch;
    boot = bootMillis;
  }
}
