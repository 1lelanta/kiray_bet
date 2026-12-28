import 'package:flutter_riverpod/flutter_riverpod.dart';

/// `true` while the listings on screen come from the offline cache.
final servedFromCacheProvider =
    NotifierProvider<ServedFromCacheNotifier, bool>(
      ServedFromCacheNotifier.new,
    );

class ServedFromCacheNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}
