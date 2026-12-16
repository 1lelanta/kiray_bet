import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/localization/common_strings.dart';
import 'package:kiray_bet/core/widgets/offline_banner.dart';

void main() {
  group('OfflineBanner', () {
    testWidgets('displays the default offline message', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: OfflineBanner())),
      );

      expect(find.text(CommonStrings.offlineMessage), findsOneWidget);
    });

    testWidgets('displays a custom message when provided', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: OfflineBanner(message: 'No internet connection'),
          ),
        ),
      );

      expect(find.text('No internet connection'), findsOneWidget);
    });

    testWidgets('displays the offline icon', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: OfflineBanner())),
      );

      expect(find.byIcon(Icons.wifi_off), findsOneWidget);
    });
  });
}
