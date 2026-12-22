import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/localization/common_strings.dart';
import 'package:kiray_bet/features/area_stats/domain/area_stat.dart';
import 'package:kiray_bet/features/area_stats/presentation/area_stats_strings.dart';
import 'package:kiray_bet/features/area_stats/presentation/widgets/area_average_card.dart';
import 'package:kiray_bet/features/listings/data/in_memory_listing_repository.dart';

final _stat = AreaStat(
  subCity: 'Bole',
  neighbourhood: 'Bole Atlas',
  bedrooms: 2,
  averageRentBirr: 32500,
  sampleCount: 14,
  updatedAt: DateTime.utc(2026, 12, 1),
);

Widget _host(
  AsyncValue<AreaStat?> value, {
  int rent = 32500,
  VoidCallback? onRetry,
}) => MaterialApp(
  home: Scaffold(
    body: AreaAverageView(
      value: value,
      listingRentBirr: rent,
      onRetry: onRetry,
    ),
  ),
);

void main() {
  testWidgets('shows a progress bar while loading', (tester) async {
    await tester.pumpWidget(_host(const AsyncLoading<AreaStat?>()));

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text(AreaStatsStrings.title), findsOneWidget);
  });

  testWidgets('shows an error with a retry button', (tester) async {
    var retries = 0;

    await tester.pumpWidget(
      _host(
        AsyncError<AreaStat?>(Exception('offline'), StackTrace.empty),
        onRetry: () => retries++,
      ),
    );

    expect(find.text(AreaStatsStrings.loadError), findsOneWidget);

    await tester.tap(find.text(CommonStrings.tryAgain));

    expect(retries, 1);
  });

  testWidgets('says so when there is no data for the area', (tester) async {
    await tester.pumpWidget(_host(const AsyncData<AreaStat?>(null)));

    expect(find.text(AreaStatsStrings.noData), findsOneWidget);
  });

  testWidgets('shows the average, the sample size and "in line"', (
    tester,
  ) async {
    await tester.pumpWidget(_host(AsyncData<AreaStat?>(_stat)));

    expect(find.textContaining('32,500'), findsOneWidget);
    expect(find.text(AreaStatsStrings.basedOn(14)), findsOneWidget);
    expect(find.text(AreaStatsStrings.inLine), findsOneWidget);
  });

  testWidgets('says when the home is above the average', (tester) async {
    await tester.pumpWidget(_host(AsyncData<AreaStat?>(_stat), rent: 39000));

    expect(find.text(AreaStatsStrings.above(20)), findsOneWidget);
  });

  testWidgets('says when the home is below the average', (tester) async {
    await tester.pumpWidget(_host(AsyncData<AreaStat?>(_stat), rent: 26000));

    expect(find.text(AreaStatsStrings.below(20)), findsOneWidget);
  });

  testWidgets('the card loads the average of the listing from its provider', (
    tester,
  ) async {
    // bole-01 is a 2-bedroom home in Bole Atlas, which has a sample statistic.
    final listing = demoListings.firstWhere((item) => item.id == 'bole-01');

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(body: AreaAverageCard(listing: listing)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AreaStatsStrings.basedOn(14)), findsOneWidget);
  });
}
