import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/core/defs.dart';
import 'package:nong_trai/core/farm.dart';

// Review (Loan Nguyễn, 2026-12-08): Chợ quê and Nhà văn hóa at max level
// still gave 6 order slots and 5 stalls. Level 3 now adds one more each.
void main() {
  test('level 3 Chợ quê adds a stall, level 3 Nhà văn hóa adds an order slot', () {
    final f = Farm.fresh(now: () => DateTime(2026, 12, 8, 9).millisecondsSinceEpoch, seed: 3);
    f.projects.addAll(['cho_que', 'nha_van_hoa']);
    expect(f.orderSlots, 6);
    expect(f.stallSlots, 5);
    f.projectLv['cho_que'] = 2;
    f.projectLv['nha_van_hoa'] = 2;
    expect(f.orderSlots, 6);
    expect(f.stallSlots, 5);
    f.projectLv['cho_que'] = 3;
    f.projectLv['nha_van_hoa'] = 3;
    expect(f.orderSlots, 7);
    expect(f.stallSlots, 6);
  });

  test('the upgrade text says so', () {
    expect(projectEffect('cho_que', 2), isNot(contains('nữa')));
    expect(projectEffect('cho_que', 3), contains('thêm 1 sạp Chợ phiên nữa'));
    expect(projectEffect('nha_van_hoa', 3), contains('thêm 1 ô đơn hàng nữa'));
  });
}
