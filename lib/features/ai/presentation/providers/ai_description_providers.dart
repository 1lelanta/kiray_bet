import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../data/fallback_description_generator.dart';
import '../../data/http_description_generator.dart';
import '../../data/offline_description_generator.dart';
import '../../domain/description_generator.dart';

/// Provides the active [DescriptionGenerator].
///
/// Tries the project backend first, then drafts locally if that request fails.
/// Consent is still required because the remote generator sends listing data
/// off-device. The API key is held only by the backend.
final descriptionGeneratorProvider = Provider<DescriptionGenerator>(
  (ref) {
    final client = http.Client();
    ref.onDispose(client.close);
    return FallbackDescriptionGenerator(
      remote: HttpDescriptionGenerator(client: client),
      local: OfflineDescriptionGenerator(),
    );
  },
);
