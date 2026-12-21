import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../profile/presentation/providers/app_settings_provider.dart';
import 'authentication_providers.dart';

final selectedLanguageProvider =
    NotifierProvider<SelectedLanguageNotifier, String>(
      SelectedLanguageNotifier.new,
    );

class SelectedLanguageNotifier extends Notifier<String> {
  Future<void> _pendingWrite = Future<void>.value();

  @override
  String build() {
    final saved = ref.watch(settingsRepositoryProvider).loadLanguage();
    return ref.watch(currentUserProvider).value?.preferredLanguage ?? saved;
  }

  Future<void> setLanguage(String languageCode) {
    if (languageCode != 'en' && languageCode != 'am') {
      throw ArgumentError.value(languageCode, 'languageCode');
    }
    final repo = ref.read(settingsRepositoryProvider);
    final write = _pendingWrite.then((_) => repo.saveLanguage(languageCode));
    _pendingWrite = write.catchError((_) {});
    final current = ref.read(currentUserProvider).value;
    Future<void>? profileUpdate;
    if (current != null) {
      profileUpdate = ref
          .read(currentUserProvider.notifier)
          .updateProfile(
            name: current.name,
            phone: current.phone,
            preferredLanguage: languageCode,
          )
          .then<void>((_) {}, onError: (_) {});
    }
    state = languageCode;
    return profileUpdate == null
        ? write
        : Future.wait<void>([write, profileUpdate]).then((_) {});
  }
}
