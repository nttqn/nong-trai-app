import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/clock.dart';
import 'package:nong_trai/core/farm.dart';

void main() {
  const h = 3600 * 1000, day = 24 * h;
  late int phone, boot; // the phone's clock (player can set) and boot clock
  setUp(() {
    phone = 1800000000000;
    boot = 5 * day; // up five days
    GameClock.device = () => phone;
    GameClock.boot = () => boot;
  });
  tearDown(GameClock.reset);

  void pass(int ms) {
    phone += ms;
    boot += ms;
  }

  test('setting the phone clock forward mid-game does nothing', () {
    GameClock.restore(null);
    final t0 = GameClock.now();
    phone += day; // player winds the clock a day ahead
    expect(GameClock.now(), t0);
    pass(10000);
    expect(GameClock.now(), t0 + 10000);
  });

  test('a farm crop does not ripen by winding the clock', () {
    GameClock.restore(null);
    final f = Farm(); // default clock = game clock
    final t0 = f.now();
    phone += 3 * day;
    expect(f.now(), t0);
  });

  test('closing the game, winding the clock, reopening (same boot): no gain', () {
    GameClock.restore(null);
    final kept = GameClock.state;
    pass(h); // an hour away
    phone += 2 * day; // and the clock wound two days ahead
    GameClock.restore(kept);
    expect(GameClock.now(), kept![0] + h);
  });

  test('clock set back: time still runs forward', () {
    GameClock.restore(null);
    final kept = GameClock.state;
    pass(h);
    phone -= 3 * day;
    GameClock.restore(kept);
    expect(GameClock.now(), kept![0] + h);
  });

  test('after a reboot the phone clock counts, never before the last known time', () {
    GameClock.restore(null);
    final kept = GameClock.state!;
    phone += 3 * day; // away three days…
    boot = 10 * 60000; // …rebooted ten minutes ago
    GameClock.restore(kept);
    expect(GameClock.now(), phone);
    // reboot with the clock set back: held at the last known time
    final kept2 = GameClock.state!;
    phone -= 5 * day;
    boot = 60000;
    GameClock.restore(kept2);
    expect(GameClock.now(), kept2[0]);
  });

  test('a reboot where the new uptime is longer is still seen as a reboot', () {
    boot = 5 * 60000; // saved five minutes after a boot
    GameClock.restore(null);
    final kept = GameClock.state!;
    phone += 2 * day; // two days later, phone rebooted 20 minutes ago
    boot = 20 * 60000;
    GameClock.restore(kept);
    expect(GameClock.now(), phone);
  });

  test('server time wins and then runs on the boot clock', () {
    phone += day; // phone a day ahead of the real time
    GameClock.restore(null);
    final real = phone - day;
    GameClock.serverTime(real);
    expect(GameClock.fromServer, isTrue);
    expect(GameClock.now(), real);
    expect(GameClock.skew, day);
    pass(5000);
    phone += h;
    expect(GameClock.now(), real + 5000);
  });

  test('without a boot clock it follows the phone, offset by the server', () {
    GameClock.boot = () => null;
    GameClock.restore(null);
    expect(GameClock.now(), phone);
    GameClock.serverTime(phone - h);
    phone += 1000;
    expect(GameClock.now(), phone - h);
    expect(GameClock.state, isNull);
  });
}
