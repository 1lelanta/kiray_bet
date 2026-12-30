import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/ai/domain/description_generator.dart';
import 'package:kiray_bet/features/ai/presentation/ai_strings.dart';
import 'package:kiray_bet/features/ai/presentation/providers/ai_description_providers.dart';
import 'package:kiray_bet/features/ai/presentation/widgets/description_suggestion_button.dart';
import 'package:kiray_bet/features/listings/domain/listing_draft_values.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listing_form_screen.dart';

class _FakeDescriptionGenerator implements DescriptionGenerator {
  _FakeDescriptionGenerator({
    this.sendsDataOffDevice = false,
    required this.onGenerate,
  });

  @override
  final bool sendsDataOffDevice;

  final Future<GeneratedDescription> Function(DescriptionInput input)
  onGenerate;

  int callCount = 0;

  @override
  Future<GeneratedDescription> generate(DescriptionInput input) {
    callCount++;
    return onGenerate(input);
  }
}

Widget _host({
  required DescriptionGenerator generator,
  required TextEditingController controller,
  ListingDraftValues? values,
}) {
  return ProviderScope(
    overrides: [descriptionGeneratorProvider.overrideWithValue(generator)],
    child: MaterialApp(
      home: Scaffold(
        body: ListingDescriptionField(
          controller: controller,
          values:
              values ??
              ListingDraftValues(
                subCity: 'Bole',
                neighbourhood: 'Bole Atlas',
                rentBirr: 32000,
                bedrooms: 2,
                bathrooms: 1,
                amenities: const ['Water'],
              ),
          builder: (context, values, controller) => DescriptionSuggestionButton(
            values: values,
            controller: controller,
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'offline draft shows disclosure and never replaces text until confirmed',
    (tester) async {
      final controller = TextEditingController(text: 'Owner original text.');
      addTearDown(controller.dispose);

      final fake = _FakeDescriptionGenerator(
        sendsDataOffDevice: false,
        onGenerate: (_) async => GeneratedDescription(
          text: 'Drafted 2 bedroom home in Bole Atlas.',
          source: DescriptionSource.offlineTemplate,
          model: 'local-v1',
          generatedAt: DateTime.utc(2026, 12, 28),
        ),
      );

      await tester.pumpWidget(_host(generator: fake, controller: controller));

      await tester.tap(find.byKey(const Key('ai-draft-description-button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('ai-generate-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('ai-consent-dialog')), findsNothing);
      expect(find.byKey(const Key('ai-generated-preview')), findsOneWidget);
      expect(find.byKey(const Key('ai-disclosure-banner')), findsOneWidget);
      // Original text is untouched before confirmation.
      expect(controller.text, 'Owner original text.');

      await tester.tap(find.byKey(const Key('ai-apply-button')));
      await tester.pumpAndSettle();

      expect(controller.text, 'Drafted 2 bedroom home in Bole Atlas.');
    },
  );

  testWidgets('cloud generator asks consent once; declining sends nothing', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'My text');
    addTearDown(controller.dispose);

    final fake = _FakeDescriptionGenerator(
      sendsDataOffDevice: true,
      onGenerate: (_) async => GeneratedDescription(
        text: 'Cloud draft text.',
        source: DescriptionSource.cloudApi,
        model: 'proxy-v1',
        generatedAt: DateTime.utc(2026, 12, 28),
      ),
    );

    await tester.pumpWidget(_host(generator: fake, controller: controller));
    await tester.tap(find.byKey(const Key('ai-draft-description-button')));
    await tester.pumpAndSettle();

    // First attempt: decline consent.
    await tester.tap(find.byKey(const Key('ai-generate-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ai-consent-dialog')), findsOneWidget);

    await tester.tap(find.byKey(const Key('ai-consent-decline')));
    await tester.pumpAndSettle();

    expect(fake.callCount, 0);
    expect(find.text(AiStrings.consentDeclinedNotice), findsOneWidget);
    expect(controller.text, 'My text');

    // Second attempt: accept consent.
    await tester.tap(find.byKey(const Key('ai-generate-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ai-consent-accept')));
    await tester.pumpAndSettle();

    expect(fake.callCount, 1);
    expect(find.text('Cloud draft text.'), findsOneWidget);

    // Regenerating inside the same sheet does not re-prompt.
    await tester.tap(find.byKey(const Key('ai-generate-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ai-consent-dialog')), findsNothing);
    expect(fake.callCount, 2);
  });

  testWidgets('handles timeout, refused, and invalid responses gracefully', (
    tester,
  ) async {
    final cases = [
      (DescriptionGenerationFailure.timeout, AiStrings.errorTimeout),
      (DescriptionGenerationFailure.refused, AiStrings.errorRefused),
      (
        DescriptionGenerationFailure.invalidResponse,
        AiStrings.errorInvalidResponse,
      ),
    ];

    for (final (failure, expectedMessage) in cases) {
      final controller = TextEditingController(text: 'Keep me');
      addTearDown(controller.dispose);

      final fake = _FakeDescriptionGenerator(
        sendsDataOffDevice: false,
        onGenerate: (_) async => throw DescriptionGenerationException(failure),
      );

      await tester.pumpWidget(_host(generator: fake, controller: controller));
      await tester.tap(find.byKey(const Key('ai-draft-description-button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('ai-generate-button')));
      await tester.pumpAndSettle();

      expect(find.text(expectedMessage), findsOneWidget);
      expect(find.text(AiStrings.tryAgain), findsOneWidget);
      expect(controller.text, 'Keep me');

      await tester.tap(find.byKey(const Key('ai-close-button')));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}
