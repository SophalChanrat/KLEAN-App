import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class KleanLoader extends StatelessWidget {
  const KleanLoader({super.key, this.strokeWidth = 4});

  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return Center(child: CircularProgressIndicator(strokeWidth: strokeWidth));
  }
}

class KleanEmptyView extends StatelessWidget {
  const KleanEmptyView({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(KleanSpacings.m),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: KleanTextStyles.label.copyWith(
            color: KleanColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class KleanErrorView extends StatelessWidget {
  const KleanErrorView({
    super.key,
    required this.message,
    this.onRetry,
    this.compact = false,
  });

  final String message;
  final VoidCallback? onRetry;

  /// For the home feed, whose sections are fixed 96px and 200px boxes: caps the
  /// message at two lines so a long one cannot overflow. Off everywhere else,
  /// where the view owns most of a screen and truncating would hide the only
  /// diagnostic the user gets.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: KleanSpacings.m),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              maxLines: compact ? 2 : null,
              overflow: compact ? TextOverflow.ellipsis : null,
              style: KleanTextStyles.label.copyWith(color: KleanColors.danger),
            ),
            if (onRetry != null)
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(
                    horizontal: KleanSpacings.s,
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Retry',
                  style: KleanTextStyles.button.copyWith(
                    color: KleanColors.textPrimary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The four states every data-backed section has to render, in one place.
/// [builder] only ever sees a non-empty list.
class AsyncStateView<T> extends StatelessWidget {
  const AsyncStateView({
    super.key,
    required this.isLoading,
    required this.error,
    required this.data,
    required this.emptyMessage,
    required this.builder,
    this.onRetry,
    this.compact = false,
  });

  final bool isLoading;
  final String? error;
  final List<T> data;
  final String emptyMessage;
  final Widget Function(BuildContext context, List<T> data) builder;
  final VoidCallback? onRetry;

  /// Thin spinner and a two-line error cap, for the home feed's short boxes.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (isLoading) return KleanLoader(strokeWidth: compact ? 2 : 4);
    if (error != null) {
      return KleanErrorView(
        message: error!,
        onRetry: onRetry,
        compact: compact,
      );
    }
    if (data.isEmpty) return KleanEmptyView(message: emptyMessage);
    return builder(context, data);
  }
}
