import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/defs.dart';
import 'package:nong_trai/core/farm.dart';
import 'package:nong_trai/services/leaderboard.dart';

void main() {
  test('wealth = base price of barn goods and stall goods', () {
    final f = Farm.fresh(seed: 3)..inv.clear();
    expect(f.wealth, 0);
    f.inv['thoc'] = 10;
    f.inv['ngo'] = 2;
    expect(f.wealth, 10 * items['thoc']!.price + 2 * items['ngo']!.price);
    f.inv['khong_co'] = 99; // unknown items count for nothing
    expect(f.wealth, 10 * items['thoc']!.price + 2 * items['ngo']!.price);
    expect(f.wealthAfter({'thoc': 4}), f.wealth - 4 * items['thoc']!.price);
  });

  test('board row carries wealth, capped by level as the rules are', () {
    final f = Farm.fresh(seed: 3)..name = 'A';
    f.inv['thoc'] = 5;
    expect(lbRow(f)['wealth'], f.wealth);
    f.inv['thoc'] = 100000000;
    expect(lbRow(f)['wealth'], f.level * wealthPerLevel);
    final e = LbEntry.fromDoc('u', {...lbRow(f), 'score': f.level * 1000000})!;
    expect(e.valueOf(LbBoard.wealth), f.level * wealthPerLevel);
    expect(LbEntry.fromDoc('u', {'name': 'B', 'level': 3, 'score': 3000000})!.wealth, 0);
  });
}
