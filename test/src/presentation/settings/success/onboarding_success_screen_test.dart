import 'dart:convert';

import 'package:ambush_app/src/core/settings/const.dart';
import 'package:ambush_app/src/core/settings/theme/app_theme.dart';
import 'package:ambush_app/src/core/settings/theme/default_theme.dart';
import 'package:ambush_app/src/presentation/settings/success/onboarding_success_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// The default test font renders every glyph a full em wide, which would
// overflow the button row on its own; load the real font so layout is genuine.
Future<void> loadPoppins() async {
  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json'));
  final family = (manifest as List).firstWhere((f) => f['family'] == 'Poppins');
  final loader = FontLoader('Poppins');
  for (final font in family['fonts'] as List) {
    loader.addFont(rootBundle.load(font['asset'] as String));
  }
  await loader.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadPoppins);

  Future<void> pumpPage(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Builder(
        builder: (context) => MaterialApp(
          theme: getLightTheme(defaultLightScheme, context),
          home: const OnboardingSuccessPage(),
        ),
      ),
    );
  }

  void expectTextWithin(WidgetTester tester, double left, double right) {
    for (final finder in [
      find.text('Success!'),
      find.textContaining('All set!'),
    ]) {
      final rect = tester.getRect(finder);
      expect(rect.left, greaterThanOrEqualTo(left));
      expect(rect.right, lessThanOrEqualTo(right));
    }
  }

  group('OnboardingSuccessPage', () {
    for (final size in const [Size(320, 640), Size(360, 800)]) {
      testWidgets(
        'text keeps the default margin on a ${size.width} wide phone',
        (tester) async {
          // When
          await pumpPage(tester, size);
          // Then
          expectTextWithin(tester, regularMargin, size.width - regularMargin);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('text keeps the default margin inside the centered column', (
      tester,
    ) async {
      // Given
      const size = Size(1280, 800);
      const columnLeft = (1280 - defaultPageMaxWidth) / 2;
      // When
      await pumpPage(tester, size);
      // Then
      expectTextWithin(
        tester,
        columnLeft + regularMargin,
        columnLeft + defaultPageMaxWidth - regularMargin,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
