import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freshlife_mobile/core/theme/app_theme.dart';
import 'package:freshlife_mobile/shared/widgets/brand_splash.dart';
import 'package:image/image.dart' as image;

void main() {
  testWidgets('Startup shows FreshLife branding instead of Flutter branding', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(theme: AppTheme.theme, home: const BrandSplash()),
      ),
    );
    await tester.pump();
    expect(find.text('FreshLife AI'), findsOneWidget);
    expect(find.text('FRESH INTELLIGENCE'), findsOneWidget);
    expect(find.byType(FlutterLogo), findsNothing);
    expect(find.bySemanticsLabel('Preparing FreshLife'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  test('Android 12 splash artwork stays within its circular mask', () {
    final splash = image.decodePng(
      File('assets/branding/splash-android12.png').readAsBytesSync(),
    );
    expect(splash, isNotNull);
    if (splash == null) return;
    expect(splash.width, 1152);
    expect(splash.height, 1152);
    const center = 575.5;
    const safeRadius = 384;
    var visible = 0;
    for (final pixel in splash) {
      if (pixel.a <= 20) continue;
      visible++;
      final dx = pixel.x - center;
      final dy = pixel.y - center;
      if (dx * dx + dy * dy > safeRadius * safeRadius) {
        fail('Splash artwork extends beyond the Android 12 icon mask.');
      }
    }
    expect(visible, greaterThan(1000));
  });
}
