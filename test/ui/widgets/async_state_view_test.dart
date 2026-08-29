import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:klean_app/ui/widgets/display/async_state_view.dart';

void main() {
  Widget host(Widget child, {double? height}) => MaterialApp(
    home: Scaffold(
      body: height == null ? child : SizedBox(height: height, child: child),
    ),
  );

  AsyncStateView<String> view({
    bool isLoading = false,
    String? error,
    List<String> data = const ['a'],
    VoidCallback? onRetry,
  }) => AsyncStateView<String>(
    isLoading: isLoading,
    error: error,
    data: data,
    emptyMessage: 'nothing here',
    onRetry: onRetry,
    builder: (context, items) => Text('built ${items.length}'),
  );

  group('AsyncStateView', () {
    testWidgets('loading wins over every other state', (tester) async {
      await tester.pumpWidget(
        host(view(isLoading: true, error: 'boom', data: const [])),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('boom'), findsNothing);
      expect(find.text('nothing here'), findsNothing);
    });

    testWidgets('error wins over empty', (tester) async {
      await tester.pumpWidget(host(view(error: 'boom', data: const [])));

      expect(find.text('boom'), findsOneWidget);
      expect(find.text('nothing here'), findsNothing);
    });

    testWidgets('empty data shows the empty message', (tester) async {
      await tester.pumpWidget(host(view(data: const [])));

      expect(find.text('nothing here'), findsOneWidget);
      expect(find.text('built 0'), findsNothing);
    });

    testWidgets('the builder only runs on non-empty data', (tester) async {
      await tester.pumpWidget(host(view(data: const ['a', 'b'])));

      expect(find.text('built 2'), findsOneWidget);
    });

    testWidgets('retry fires onRetry', (tester) async {
      var retries = 0;
      await tester.pumpWidget(
        host(view(error: 'boom', onRetry: () => retries++)),
      );

      await tester.tap(find.text('Retry'));
      expect(retries, 1);
    });

    testWidgets('no retry button when onRetry is null', (tester) async {
      await tester.pumpWidget(host(view(error: 'boom')));

      expect(find.text('boom'), findsOneWidget);
      expect(find.text('Retry'), findsNothing);
    });
  });

  const longMessage =
      'Location is required to show nearby restaurants, and this '
      'message is deliberately far longer than any real one';

  testWidgets('a compact error view fits the 96px category strip', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        KleanErrorView(message: longMessage, onRetry: () {}, compact: true),
        height: 96,
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('a full-size error view does not truncate', (tester) async {
    await tester.pumpWidget(host(const KleanErrorView(message: longMessage)));

    final text = tester.widget<Text>(find.text(longMessage));
    expect(text.maxLines, isNull);
    expect(text.overflow, isNull);
  });
}
