import 'package:flutter/material.dart';

import '../listing_strings.dart';

/// Displays a listing photo with a theme-aware fallback and semantic label.
class ListingPhoto extends StatelessWidget {
  const ListingPhoto({
    super.key,
    required this.photoUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.semanticLabel,
  });

  final String? photoUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final String? semanticLabel;

  bool get _hasValidUrl {
    final uri = Uri.tryParse(photoUrl?.trim() ?? '');

    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final label = semanticLabel ?? ListingStrings.photoLabel;
    if (!_hasValidUrl) {
      return _fallback(context, label);
    }

    return Semantics(
      image: true,
      label: label,
      child: Image.network(
        photoUrl!.trim(),
        width: width,
        height: height,
        fit: fit,
        excludeFromSemantics: true,
        errorBuilder: (context, error, stackTrace) => _fallback(context, label),
      ),
    );
  }

  Widget _fallback(BuildContext context, String label) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      image: true,
      label: label,
      child: SizedBox(
        width: width,
        height: height,
        child: ColoredBox(
          color: colorScheme.surfaceContainerHighest,
          child: Center(
            child: Icon(
              Icons.home_work_outlined,
              size: 34,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
