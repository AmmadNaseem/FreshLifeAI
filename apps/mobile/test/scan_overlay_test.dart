import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freshlife_mobile/shared/widgets/scan_overlay.dart';

void main() {
  testWidgets(
    'Scanning overlay identifies live camera and disposes animation',
    (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: SizedBox(width: 350, height: 450, child: ScanOverlay()),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('LIVE PREVIEW'), findsOneWidget);
      expect(find.text('FRESHLIFE / VISION STUDIO'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Still-photo analysis does not claim to be a live camera', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: ScanOverlay(label: 'ANALYZING PHOTO'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ANALYZING PHOTO'), findsOneWidget);
    expect(find.text('LIVE PREVIEW'), findsNothing);
  });
}
