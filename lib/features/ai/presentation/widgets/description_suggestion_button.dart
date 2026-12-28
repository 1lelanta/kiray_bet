import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../listings/presentation/screens/listing_form_screen.dart';
import '../../domain/description_generator.dart';
import '../ai_strings.dart';
import '../providers/ai_description_providers.dart';

/// Button that opens the AI description drafting bottom sheet.
///
/// Plugs directly into `ListingDescriptionField.builder` without modifying
/// `ListingFormScreen`:
/// ```dart
/// builder: (context, values, controller) => DescriptionSuggestionButton(
///   values: values,
///   controller: controller,
///   onApplied: () => setState(() {}),
/// ),
/// ```
///
/// Enforces three responsible-AI rules:
/// 1. Asks explicit consent before sending data off-device.
/// 2. Always labels generated output as machine-generated with disclosure.
/// 3. Never silently replaces the owner's existing description text.
class DescriptionSuggestionButton extends ConsumerWidget {
  const DescriptionSuggestionButton({
    super.key,
    required this.values,
    required this.controller,
    this.onApplied,
  });

  final ListingDraftValues values;
  final TextEditingController controller;
  final VoidCallback? onApplied;

  Future<void> _openSheet(BuildContext context) async {
    final languageCode = Localizations.localeOf(context).languageCode;
    final input = DescriptionInput(
      subCity: values.subCity,
      neighbourhood: values.neighbourhood,
      rentBirr: values.rentBirr,
      bedrooms: values.bedrooms,
      bathrooms: values.bathrooms,
      amenities: values.amenities,
      languageCode: languageCode,
    );

    final chosen = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _DescriptionSuggestionSheet(
        input: input,
        hasExistingText: controller.text.trim().isNotEmpty,
      ),
    );

    if (chosen == null || !context.mounted) return;
    controller.text = chosen;
    onApplied?.call();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        key: const Key('ai-draft-description-button'),
        onPressed: () => _openSheet(context),
        icon: const Icon(Icons.auto_awesome_outlined, size: 18),
        label: Text(AiStrings.draftButton),
      ),
    );
  }
}

class _DescriptionSuggestionSheet extends ConsumerStatefulWidget {
  const _DescriptionSuggestionSheet({
    required this.input,
    required this.hasExistingText,
  });

  final DescriptionInput input;
  final bool hasExistingText;

  @override
  ConsumerState<_DescriptionSuggestionSheet> createState() =>
      _DescriptionSuggestionSheetState();
}

class _DescriptionSuggestionSheetState
    extends ConsumerState<_DescriptionSuggestionSheet> {
  bool _consentGranted = false;
  bool _loading = false;
  GeneratedDescription? _result;
  String? _error;
  String? _notice;

  Future<void> _generate() async {
    final generator = ref.read(descriptionGeneratorProvider);

    if (generator.sendsDataOffDevice && !_consentGranted) {
      final accepted = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          key: const Key('ai-consent-dialog'),
          title: Text(AiStrings.consentTitle),
          content: Text(AiStrings.consentMessage),
          actions: [
            TextButton(
              key: const Key('ai-consent-decline'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(AiStrings.consentDecline),
            ),
            FilledButton(
              key: const Key('ai-consent-accept'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(AiStrings.consentAccept),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (accepted != true) {
        setState(() {
          _notice = AiStrings.consentDeclinedNotice;
          _error = null;
        });
        return;
      }
      _consentGranted = true;
    }

    setState(() {
      _loading = true;
      _error = null;
      _notice = null;
    });

    try {
      final generated = await generator.generate(widget.input);
      if (!mounted) return;
      if (generated.text.trim().isEmpty) {
        setState(() {
          _loading = false;
          _error = AiStrings.errorInvalidResponse;
        });
        return;
      }
      setState(() {
        _loading = false;
        _result = generated;
      });
    } on DescriptionGenerationException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AiStrings.errorMessage(error.failure);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AiStrings.errorInvalidResponse;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final result = _result;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(AiStrings.sheetTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(AiStrings.sheetIntro, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
            if (_loading) ...[
              const LinearProgressIndicator(),
              const SizedBox(height: 8),
              Text(AiStrings.generating, style: theme.textTheme.bodySmall),
              const SizedBox(height: 16),
            ],
            if (_notice != null) ...[
              _StatusCard(
                icon: Icons.info_outline,
                message: _notice!,
                color: theme.colorScheme.secondaryContainer,
                onColor: theme.colorScheme.onSecondaryContainer,
              ),
              const SizedBox(height: 12),
            ],
            if (_error != null) ...[
              _StatusCard(
                icon: Icons.error_outline,
                message: _error!,
                color: theme.colorScheme.errorContainer,
                onColor: theme.colorScheme.onErrorContainer,
              ),
              const SizedBox(height: 12),
            ],
            if (result != null) ...[
              Text(AiStrings.previewLabel, style: theme.textTheme.titleSmall),
              const SizedBox(height: 6),
              Container(
                key: const Key('ai-generated-preview'),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(result.text, style: theme.textTheme.bodyMedium),
              ),
              const SizedBox(height: 8),
              _StatusCard(
                key: const Key('ai-disclosure-banner'),
                icon: Icons.auto_awesome_outlined,
                message: AiStrings.disclosure(result),
                color: theme.colorScheme.primaryContainer,
                onColor: theme.colorScheme.onPrimaryContainer,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('ai-apply-button'),
                onPressed: _loading
                    ? null
                    : () => Navigator.of(context).pop(result.text),
                icon: const Icon(Icons.check),
                label: Text(
                  widget.hasExistingText
                      ? AiStrings.replaceDescription
                      : AiStrings.useDescription,
                ),
              ),
              const SizedBox(height: 8),
            ],
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                TextButton(
                  key: const Key('ai-close-button'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(AiStrings.close),
                ),
                if (!_loading)
                  result == null
                      ? FilledButton.icon(
                          key: const Key('ai-generate-button'),
                          onPressed: _generate,
                          icon: const Icon(Icons.auto_awesome),
                          label: Text(
                            _error == null
                                ? AiStrings.generate
                                : AiStrings.tryAgain,
                          ),
                        )
                      : OutlinedButton.icon(
                          key: const Key('ai-generate-button'),
                          onPressed: _generate,
                          icon: const Icon(Icons.refresh),
                          label: Text(AiStrings.regenerate),
                        ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    super.key,
    required this.icon,
    required this.message,
    required this.color,
    required this.onColor,
  });

  final IconData icon;
  final String message;
  final Color color;
  final Color onColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: onColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: onColor),
            ),
          ),
        ],
      ),
    );
  }
}
