import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../localization/common_strings.dart';

import 'empty_state.dart';
import 'error_view.dart';
import 'loading_view.dart';

/// A reusable widget for handling asynchronous UI states.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.dataBuilder,
    required this.onRetry,
    this.isEmpty,
    this.emptyBuilder,
    this.loadingMessage,
    this.errorMessage,
  });

  /// The asynchronous value provided by Riverpod.
  final AsyncValue<T> value;

  /// Builds the UI when data is successfully loaded.
  final Widget Function(T data) dataBuilder;

  /// Called when the user requests another attempt.
  final VoidCallback onRetry;

  /// Determines whether the loaded data is empty.
  final bool Function(T data)? isEmpty;

  /// Customizes the empty state.
  final Widget Function()? emptyBuilder;

  final String? loadingMessage;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    return value.when(
      loading: () => LoadingView(message: loadingMessage),

      error: (error, stackTrace) => ErrorView(
        message: errorMessage ?? CommonStrings.somethingWentWrong,
        onRetry: onRetry,
      ),

      data: (data) {
        final empty = isEmpty?.call(data) ?? false;

        if (empty) {
          return emptyBuilder?.call() ??
              EmptyState(
                icon: Icons.inbox_outlined,
                title: CommonStrings.noDataAvailable,
              );
        }

        return dataBuilder(data);
      },
    );
  }
}
