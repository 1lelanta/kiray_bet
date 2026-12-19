import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../profile/presentation/providers/app_settings_provider.dart';
import 'authentication_providers.dart';

final selectedLanguageProvider =
    NotifierProvider<SelectedLanguageNotifier, String>(
      SelectedLanguageNotifier.new,
    );

class SelectedLanguageNotifier extends Notifier<String> {
  @override
  String build() {
    final saved = ref.watch(settingsRepositoryProvider).loadLanguage();
    return ref.watch(currentUserProvider)?.preferredLanguage ?? saved;
  }

  void setLanguage(String languageCode) {
    if (languageCode != 'en' && languageCode != 'am') {
      throw ArgumentError.value(languageCode, 'languageCode');
    }
    unawaited(ref.read(settingsRepositoryProvider).saveLanguage(languageCode));
    final current = ref.read(currentUserProvider);
    if (current != null) {
      ref
          .read(currentUserProvider.notifier)
          .updateProfile(
            name: current.name,
            phone: current.phone,
            preferredLanguage: languageCode,
          );
    }
    state = languageCode;
  }
}
