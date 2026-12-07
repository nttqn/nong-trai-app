import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nong_trai/app_version.dart';

void main() {
  test('appVersion and appBuild match pubspec.yaml', () {
    final line = File('pubspec.yaml').readAsLinesSync().firstWhere((l) => l.startsWith('version:'));
    final v = line.split(':')[1].trim().split('+');
    expect(v.first, appVersion);
    expect(int.parse(v.last), appBuild);
  });
}
