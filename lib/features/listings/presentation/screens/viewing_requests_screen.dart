import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/state_strings.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/listing.dart';
import '../../domain/viewing_request.dart';
import '../listing_strings.dart';
import '../providers/listing_data_providers.dart';
import '../providers/listing_providers.dart';
import '../providers/viewing_request_providers.dart';
import '../../../../core/widgets/async_value_view.dart';

class ViewingRequestsScreen extends ConsumerWidget {
  const ViewingRequestsScreen({super.key, this.listingId});
  final String? listingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tenant = ref.watch(tenantViewingRequestsProvider);
    final owner = ref.watch(ownerViewingRequestsProvider);
    return AppScaffold(
      title: ListingStrings.viewingRequests,
      floatingActionButton: listingId == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _create(context, ref),
              icon: Icon(Icons.event_available),
              label: Text(ListingStrings.requestViewing),
            ),

      body: ListView(
        children: [
          // Tenant's viewing requests
          AsyncValueView<List<ViewingRequest>>(
            value: tenant,
            onRetry: () {
              ref.invalidate(tenantViewingRequestsProvider);
            },
            isEmpty: (items) => items.isEmpty,
            emptyBuilder: () => const SizedBox.shrink(),
            errorMessage: ListingStrings.error,
            dataBuilder: (items) => _section(
              context,
              ListingStrings.myRequests,
              items,
              (item) => item.status == ViewingRequestStatus.pending
                  ? TextButton(
                      onPressed: () => _update(
                        context,
                        ref,
                        item,
                        ViewingRequestStatus.cancelled,
                      ),
                      child: Text(ListingStrings.cancel),
                    )
                  : Text(ListingStrings.viewingRequestStatusLabel(item.status)),
            ),
          ),

          // Owner's viewing requests
          AsyncValueView<List<ViewingRequest>>(
            value: owner,
            onRetry: () {
              ref.invalidate(ownerViewingRequestsProvider);
            },
            isEmpty: (items) => items.isEmpty,
            emptyBuilder: () => const SizedBox.shrink(),
            errorMessage: ListingStrings.error,
            dataBuilder: (items) => _section(
              context,
              ListingStrings.requestsForMyListings,
              items,
              (item) => item.status == ViewingRequestStatus.pending
                  ? Wrap(
                      children: [
                        TextButton(
                          onPressed: () => _update(
                            context,
                            ref,
                            item,
                            ViewingRequestStatus.accepted,
                          ),
                          child: Text(ListingStrings.accept),
                        ),
                        TextButton(
                          onPressed: () => _update(
                            context,
                            ref,
                            item,
                            ViewingRequestStatus.declined,
                          ),
                          child: Text(ListingStrings.decline),
                        ),
                      ],
                    )
                  : Text(ListingStrings.viewingRequestStatusLabel(item.status)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(
    BuildContext context,
    String title,
    List<ViewingRequest> items,
    Widget Function(ViewingRequest) action,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: Text(title, style: TextStyle(fontSize: 18)),
      ),
      ...items.map(
        (item) => Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item.listingId} · ${item.proposedDateTime}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  ListingStrings.viewingRequestStatusLabel(item.status),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (item.message != null && item.message!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(item.message!),
                ],
                const SizedBox(height: 8),
                Align(alignment: Alignment.centerLeft, child: action(item)),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final tenantId = ref.read(currentTenantIdProvider);
    final listing = await ref.read(listingByIdProvider(listingId!).future);
    if (!context.mounted) return;
    if (tenantId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(ListingStrings.signInRequired)));
      return;
    }
    if (listing == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(ListingStrings.notFound)));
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
    final day = await showDatePicker(
      context: context,
      firstDate: DateTime.now().add(Duration(days: 1)),
      lastDate: DateTime.now().add(Duration(days: 365)),
      initialDate: DateTime.now().add(Duration(days: 1)),
    );
    if (day == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: 10, minute: 0),
    );
    if (time == null || !context.mounted) return;
    final proposed = DateTime(
      day.year,
      day.month,
      day.day,
      time.hour,
      time.minute,
    );
    if (!proposed.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ListingStrings.futureDateRequired)),
      );
      return;
    }
    final message = await showDialog<String>(
      context: context,
      builder: (_) => const _OptionalMessageDialog(),
    );
    if (message == null || !context.mounted) return;
    final request = ViewingRequest(
      id: 'viewing-${DateTime.now().microsecondsSinceEpoch}',
      listingId: listing.id,
      tenantId: tenantId,
      ownerId: listing.ownerId,
      proposedDateTime: proposed,
      message: message.isEmpty ? null : message,
      createdAt: DateTime.now(),
    );
    try {
      await ref.read(viewingRequestRepositoryProvider).create(request);
    } catch (_) {
      if (context.mounted) _showSaveError(context);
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

  Future<void> _update(
    BuildContext context,
    WidgetRef ref,
    ViewingRequest request,
    ViewingRequestStatus status,
  ) async {
    try {
      await ref
          .read(viewingRequestRepositoryProvider)
          .updateStatus(request.id, status);
    } catch (_) {
      if (context.mounted) _showSaveError(context);
      return;
    }
    if (!context.mounted) return;
    ref.invalidate(tenantViewingRequestsProvider);
    ref.invalidate(ownerViewingRequestsProvider);
  }

  void _showSaveError(BuildContext context) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(StateStrings.saveError)));
  }
}

class _OptionalMessageDialog extends StatefulWidget {
  const _OptionalMessageDialog();

  @override
  State<_OptionalMessageDialog> createState() => _OptionalMessageDialogState();
}

class _OptionalMessageDialogState extends State<_OptionalMessageDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(ListingStrings.optionalMessage),
      content: TextField(
        controller: _controller,
        maxLines: 3,
        decoration: InputDecoration(hintText: ListingStrings.messageHint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, ''),
          child: Text(ListingStrings.skip),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: Text(ListingStrings.submit),
        ),
      ],
    );
  }
}
