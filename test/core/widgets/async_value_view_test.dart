import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/localization/common_strings.dart';
import 'package:kiray_bet/core/widgets/async_value_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  group('AsyncValueView', () {
    testWidgets('shows loading indicator when value is loading', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AsyncValueView<List<String>>(
              value: const AsyncValue.loading(),
              onRetry: () {},
              dataBuilder: (data) => Text(data.join(', ')),
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows error message when value has an error', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AsyncValueView<List<String>>(
              value: AsyncValue.error(
                Exception('Network error'),
                StackTrace.empty,
              ),
              onRetry: () {},
              dataBuilder: (data) => Text(data.join(', ')),
              errorMessage: 'Failed to load listings',
            ),
          ),
        ),
      );

      expect(find.text('Failed to load listings'), findsOneWidget);
    });

    testWidgets('calls onRetry when retry button is pressed', (tester) async {
      var retryCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AsyncValueView<List<String>>(
              value: AsyncValue.error(
                Exception('Network error'),
                StackTrace.empty,
              ),
              onRetry: () {
                retryCalled = true;
              },
              dataBuilder: (data) => Text(data.join(', ')),
            ),
          ),
        ),
      );

      await tester.tap(find.text(CommonStrings.tryAgain));

      expect(retryCalled, isTrue);
    });

    testWidgets('shows empty state when data is empty', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AsyncValueView<List<String>>(
              value: const AsyncValue.data([]),
              onRetry: () {},
              isEmpty: (data) => data.isEmpty,
              dataBuilder: (data) => Text(data.join(', ')),
            ),
          ),
        ),
      );

      expect(find.text(CommonStrings.noDataAvailable), findsOneWidget);
    });

    testWidgets('displays data when value is successful', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AsyncValueView<List<String>>(
              value: const AsyncValue.data(['House A', 'House B']),
              onRetry: () {},
              isEmpty: (data) => data.isEmpty,
              dataBuilder: (data) =>
                  Column(children: data.map(Text.new).toList()),
            ),
          ),
        ),
      );

      expect(find.text('House A'), findsOneWidget);
      expect(find.text('House B'), findsOneWidget);
    });
  });
}
