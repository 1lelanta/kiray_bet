import 'dart:io';

import 'package:flutter/material.dart';

import '../listing_strings.dart';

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

  String? get _photoPath {
    final path = photoUrl?.trim();

    if (path == null || path.isEmpty) {
      return null;
    }

    return path;
  }

  Uri? get _uri {
    final path = _photoPath;
    if (path == null) return null;

    return Uri.tryParse(path);
  }

  bool get _isNetworkImage {
    final uri = _uri;

    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

bool get _isLocalImage {
  final path = _photoPath;
  final uri = _uri;

  if (path == null || uri == null) return false;

  // Windows paths, for example C:\Users\...\photo.png
  final isWindowsPath = RegExp(r'^[a-zA-Z]:[\\/]').hasMatch(path);

  return uri.scheme.isEmpty ||
      uri.scheme == 'file' ||
      isWindowsPath;
}

  @override
  Widget build(BuildContext context) {
    final label = semanticLabel ?? ListingStrings.photoLabel;

    if (_isNetworkImage) {
      return Semantics(
        image: true,
        label: label,
        child: Image.network(
          _photoPath!,
          width: width,
          height: height,
          fit: fit,
          excludeFromSemantics: true,
          errorBuilder: (context, error, stackTrace) =>
              _fallback(context, label),
        ),
      );
    }

    if (_isLocalImage) {
      final uri = _uri!;
      final file = uri.scheme == 'file'
          ? File.fromUri(uri)
          : File(_photoPath!);

      return Semantics(
        image: true,
        label: label,
        child: Image.file(
          file,
          width: width,
          height: height,
          fit: fit,
          excludeFromSemantics: true,
          errorBuilder: (context, error, stackTrace) =>
              _fallback(context, label),
        ),
      );
    }

    return _fallback(context, label);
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
