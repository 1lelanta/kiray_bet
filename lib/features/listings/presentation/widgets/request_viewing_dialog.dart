import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/state_strings.dart';
import '../../domain/listing.dart';
import '../../domain/viewing_request.dart';
import '../listing_strings.dart';
import '../providers/listing_data_providers.dart';
import '../providers/viewing_request_providers.dart';

/// Opens a single dialog to choose a date/time, add an optional note, and
/// submit a viewing request for [listing].
///
/// Shows a brief green success [SnackBar] when submitted.
Future<void> showRequestViewingDialog(
  BuildContext context,
  WidgetRef ref,
  Listing listing,
) async {
  final tenantId = ref.read(currentTenantIdProvider);
  if (tenantId == null) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(ListingStrings.signInRequired)));
    return;
  }
  if (listing.status != ListingStatus.available ||
      listing.ownerId == tenantId ||
      listing.ownerId == ref.read(currentOwnerIdProvider)) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ListingStrings.requestUnavailable)),
    );
    return;
  }

  final result = await showDialog<({DateTime proposed, String? message})>(
    context: context,
    builder: (_) => const _RequestViewingDialog(),
  );
  if (result == null || !context.mounted) return;

  final request = ViewingRequest(
    id: 'viewing-${DateTime.now().microsecondsSinceEpoch}',
    listingId: listing.id,
    tenantId: tenantId,
    ownerId: listing.ownerId,
    proposedDateTime: result.proposed,
    message: result.message,
    createdAt: DateTime.now(),
  );

  try {
    await ref.read(viewingRequestRepositoryProvider).create(request);
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(StateStrings.saveError)),
      );
    }
    return;
  }

  if (!context.mounted) return;
  ref.invalidate(tenantViewingRequestsProvider);
  ref.invalidate(ownerViewingRequestsProvider);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          ListingStrings.requestSubmitted,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.green.shade700,
        duration: const Duration(milliseconds: 1500),
      ),
    );
}

class _RequestViewingDialog extends StatefulWidget {
  const _RequestViewingDialog();

  @override
  State<_RequestViewingDialog> createState() => _RequestViewingDialogState();
}

class _RequestViewingDialogState extends State<_RequestViewingDialog> {
  final _messageController = TextEditingController();
  late DateTime _selectedDate;
  TimeOfDay _selectedTime = const TimeOfDay(hour: 10, minute: 0);
  String? _error;

  @override
  void initState() {
    super.initState();
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    _selectedDate = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day + 1),
      lastDate: now.add(const Duration(days: 365)),
      initialDate: _selectedDate,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedDate = picked;
      _error = null;
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedTime = picked;
      _error = null;
    });
  }

  void _submit() {
    final proposed = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
    if (!proposed.isAfter(DateTime.now())) {
      setState(() => _error = ListingStrings.futureDateRequired);
      return;
    }
    final trimmed = _messageController.text.trim();
    Navigator.pop(context, (
      proposed: proposed,
      message: trimmed.isEmpty ? null : trimmed,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final dateText = localizations.formatMediumDate(_selectedDate);
    final timeText = localizations.formatTimeOfDay(_selectedTime);

    return AlertDialog(
      title: Text(ListingStrings.requestViewing),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: Text(dateText),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.access_time, size: 18),
                  label: Text(timeText),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _messageController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: ListingStrings.optionalMessage,
                hintText: ListingStrings.messageHint,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(ListingStrings.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(ListingStrings.submit),
        ),
      ],
    );
  }
}
