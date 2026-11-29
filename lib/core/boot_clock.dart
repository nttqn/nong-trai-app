// Milliseconds since the phone booted, counting deep sleep: a clock the
// player cannot set. Null on the web and wherever it can't be read.
export 'boot_clock_stub.dart' if (dart.library.ffi) 'boot_clock_ffi.dart';
