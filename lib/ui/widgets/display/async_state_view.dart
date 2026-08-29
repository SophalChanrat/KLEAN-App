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

/// Sized to survive the 96px category strip on the home feed: two lines of
/// message and a short retry button, never more.
class KleanErrorView extends StatelessWidget {
  const KleanErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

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
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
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
    this.strokeWidth = 4,
  });

  final bool isLoading;
  final String? error;
  final List<T> data;
  final String emptyMessage;
  final Widget Function(BuildContext context, List<T> data) builder;
  final VoidCallback? onRetry;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    if (isLoading) return KleanLoader(strokeWidth: strokeWidth);
    if (error != null) return KleanErrorView(message: error!, onRetry: onRetry);
    if (data.isEmpty) return KleanEmptyView(message: emptyMessage);
    return builder(context, data);
  }
}
