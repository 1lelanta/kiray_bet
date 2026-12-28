import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/offline_description_generator.dart';
import '../../domain/description_generator.dart';

/// Provides the active [DescriptionGenerator].
///
/// Defaults to [OfflineDescriptionGenerator] so drafting works offline with no
/// account or API cost. Tests and cloud builds override this provider.
final descriptionGeneratorProvider = Provider<DescriptionGenerator>(
  (ref) => OfflineDescriptionGenerator(),
);
