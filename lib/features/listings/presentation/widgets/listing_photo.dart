import 'package:flutter/material.dart';

/// Displays a listing photo with a fallback when no valid image is available.
class ListingPhoto extends StatelessWidget {
  const ListingPhoto({
    super.key,
    required this.photoUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  final String? photoUrl;
  final double? width;
  final double? height;
  final BoxFit fit;

  bool get _hasValidUrl {
    final uri = Uri.tryParse(photoUrl?.trim() ?? '');

    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasValidUrl) {
      return _fallback();
    }

    return Image.network(
      photoUrl!.trim(),
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => _fallback(),
    );
  }

  Widget _fallback() {
    return SizedBox(
      width: width,
      height: height,
      child: const ColoredBox(
        color: Color(0xFFE1E8E5),
        child: Center(child: Icon(Icons.home_work_outlined, size: 34)),
      ),
    );
  }
}
