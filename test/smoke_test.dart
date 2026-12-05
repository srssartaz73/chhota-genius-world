import 'dart:io';

import 'package:chhota_genius/data/syllabus.dart';
import 'package:chhota_genius/screens/level_screen.dart';
import 'package:chhota_genius/screens/map_screen.dart';
import 'package:chhota_genius/screens/parent_corner.dart';
import 'package:chhota_genius/screens/sleepy_screen.dart';
import 'package:chhota_genius/services/progress_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    Hive.init(Directory.systemTemp.createTempSync('cg').path);
    await ProgressService.I.initForTest();
    await Syllabus.load();
  });

  Future<void> pumpScreen(WidgetTester t, Widget w, Size size) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    await t.pumpWidget(MaterialApp(home: w));
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 250));
    }
    expect(t.takeException(), isNull);
  }

  testWidgets('map, parent corner and sleepy screens render', (t) async {
    for (final size in const [Size(720, 1520), Size(1520, 720)]) {
      await pumpScreen(t, const MapScreen(), size);
      await pumpScreen(t, const ParentCorner(), size);
      await pumpScreen(t, const SleepyScreen(), size);
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
  });

  testWidgets('one level of every game type renders in portrait and landscape', (t) async {
    final seen = <String>{};
    for (final lv in Syllabus.levels) {
      if (!seen.add(lv.gen)) continue;
      for (final size in const [Size(720, 1520), Size(1520, 720)]) {
        await pumpScreen(t, LevelScreen(key: UniqueKey(), level: lv), size);
      }
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
  });
}
