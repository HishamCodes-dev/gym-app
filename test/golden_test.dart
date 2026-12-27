import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/data/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> loadFonts() async {
  final loader = FontLoader('Almarai');
  for (final path in <String>[
    'assets/fonts/Almarai-Regular.ttf',
    'assets/fonts/Almarai-Bold.ttf',
    'assets/fonts/Almarai-ExtraBold.ttf',
  ]) {
    final data = await rootBundle.load(path);
    loader.addFont(Future<ByteData>.value(data));
  }
  await loader.load();
}

Future<void> loadIconFont() async {
  final root = Platform.environment['FLUTTER_ROOT'] ?? '';
  final file = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (!await file.exists()) return;
  final loader = FontLoader('MaterialIcons');
  loader.addFont(Future<ByteData>.value(ByteData.sublistView(await file.readAsBytes())));
  await loader.load();
}

void setPhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(720, 1560);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
}

Future<GymStore> freshStore() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  return GymStore.load();
}

void main() {
  setUpAll(() async {
    await loadFonts();
    await loadIconFont();
  });

  testWidgets('dashboard light', (WidgetTester tester) async {
    setPhoneViewport(tester);
    final store = await freshStore();
    await tester.pumpWidget(GymApp(store: store));
    await tester.pumpAndSettle();
    await expectLater(find.byType(GymApp), matchesGoldenFile('goldens/dashboard_light.png'));
  });

  testWidgets('add meal light', (WidgetTester tester) async {
    setPhoneViewport(tester);
    final store = await freshStore();
    await tester.pumpWidget(GymApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('وجبة')),
    );
    await tester.pumpAndSettle();
    await expectLater(find.byType(GymApp), matchesGoldenFile('goldens/add_meal_light.png'));
  });

  testWidgets('water dark', (WidgetTester tester) async {
    setPhoneViewport(tester);
    final store = await freshStore();
    await store.toggleTheme();
    await tester.pumpWidget(GymApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('الماء')),
    );
    await tester.pumpAndSettle();
    await expectLater(find.byType(GymApp), matchesGoldenFile('goldens/water_dark.png'));
  });

  testWidgets('week dark', (WidgetTester tester) async {
    setPhoneViewport(tester);
    final store = await freshStore();
    await store.toggleTheme();
    await tester.pumpWidget(GymApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('الأسبوع')),
    );
    await tester.pumpAndSettle();
    await expectLater(find.byType(GymApp), matchesGoldenFile('goldens/week_dark.png'));
  });
}
