import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('createAppRouter deep-link & fallback handling', () {
    testWidgets(
      'redirects SideStore custom URL scheme launch to recipes screen',
      (tester) async {
        final harness = TestAppHarness();
        await harness.pump(
          tester,
          initialLocation:
              'sidestore-com.scandaglio.scandaglioapp.n8ra2vx87b:///',
        );

        expect(find.text('Page Not Found'), findsNothing);
        expect(find.text('No recipes yet'), findsOneWidget);
      },
    );

    testWidgets(
      'redirects incoming platform custom-scheme deep link to recipes screen',
      (tester) async {
        final harness = TestAppHarness();
        await harness.pump(tester);

        final message = const JSONMethodCodec().encodeMethodCall(
          const MethodCall('pushRouteInformation', <String, Object?>{
            'location': 'sidestore-com.scandaglio.scandaglioapp.n8ra2vx87b:///',
            'state': null,
          }),
        );
        await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          SystemChannels.navigation.name,
          message,
          (_) {},
        );
        await tester.pumpAndSettle();

        expect(find.text('Page Not Found'), findsNothing);
        expect(find.text('No recipes yet'), findsOneWidget);
      },
    );

    testWidgets('redirects root path and unknown paths to recipes screen', (
      tester,
    ) async {
      final rootHarness = TestAppHarness();
      await rootHarness.pump(tester, initialLocation: '/');
      expect(find.text('Page Not Found'), findsNothing);
      expect(find.text('No recipes yet'), findsOneWidget);

      final unknownHarness = TestAppHarness();
      await unknownHarness.pump(tester, initialLocation: '/nonexistent-route');
      expect(find.text('Page Not Found'), findsNothing);
      expect(find.text('No recipes yet'), findsOneWidget);
    });
  });
}
