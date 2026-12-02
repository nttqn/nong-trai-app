import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/services/review.dart';

void main() {
  const day = 24 * 3600 * 1000;
  bool due(int level, int days, int asks, int lastDays) =>
      ReviewService.due(level: level, now: days * day, first: 0, asks: asks, last: lastDays * day);

  test('asks from cấp 10 after two days, then 45 days apart, three times', () {
    expect(due(9, 30, 0, 0), isFalse);
    expect(due(10, 1, 0, 0), isFalse);
    expect(due(10, 2, 0, 0), isTrue);
    expect(due(20, 40, 1, 10), isFalse);
    expect(due(20, 55, 1, 10), isTrue);
    expect(due(30, 400, 3, 100), isFalse);
  });
}
