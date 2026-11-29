import 'dart:ffi';
import 'dart:io' show Platform;

import 'package:ffi/ffi.dart';

final class _Timespec extends Struct {
  @Long()
  external int sec;
  @Long()
  external int nsec;
}

typedef _ClockNative = Int32 Function(Int32, Pointer<_Timespec>);
typedef _ClockDart = int Function(int, Pointer<_Timespec>);

_ClockDart? _clock;
bool _looked = false;

/// clock_gettime(CLOCK_BOOTTIME) on Android, CLOCK_MONOTONIC on iOS (on
/// Darwin it keeps running while the phone sleeps). Neither moves when
/// the date and time are changed in Settings.
int? bootMillis() {
  if (!Platform.isAndroid && !Platform.isIOS) return null;
  try {
    if (!_looked) {
      _looked = true;
      final lib = Platform.isAndroid ? DynamicLibrary.open('libc.so') : DynamicLibrary.process();
      _clock = lib.lookupFunction<_ClockNative, _ClockDart>('clock_gettime');
    }
    final f = _clock;
    if (f == null) return null;
    final ts = calloc<_Timespec>();
    try {
      if (f(Platform.isAndroid ? 7 : 6, ts) != 0) return null;
      return ts.ref.sec * 1000 + ts.ref.nsec ~/ 1000000;
    } finally {
      calloc.free(ts);
    }
  } catch (_) {
    return null;
  }
}
