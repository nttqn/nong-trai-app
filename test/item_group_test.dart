import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/defs.dart';

void main() {
  test('kho groups', () {
    expect(itemGroup('thoc'), ItemGroup.crop);
    expect(itemGroup('nepcam'), ItemGroup.crop);
    expect(itemGroup('hatsen'), ItemGroup.crop);
    expect(itemGroup('trung'), ItemGroup.animal);
    expect(itemGroup('ken'), ItemGroup.animal);
    expect(itemGroup('cachep'), ItemGroup.fish);
    expect(itemGroup('luon'), ItemGroup.fish);
    expect(itemGroup('xoai'), ItemGroup.fruit);
    expect(itemGroup('thanhlong'), ItemGroup.fruit);
    expect(itemGroup('banhchung'), ItemGroup.food);
    expect(itemGroup('trungmuoi'), ItemGroup.food);
    expect(itemGroup('chesen'), ItemGroup.food);
    for (final g in ItemGroup.values) {
      expect(items.keys.where((k) => itemGroup(k) == g), isNotEmpty);
    }
  });
}
