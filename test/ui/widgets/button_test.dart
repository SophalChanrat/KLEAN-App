import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';

void main() {
  Future<void> pump(WidgetTester tester, AppButton button) =>
      tester.pumpWidget(MaterialApp(home: Scaffold(body: button)));

  group('AppButton', () {
    testWidgets('a null onPressed disables the button', (tester) async {
      await pump(tester, const AppButton(text: 'Post', onPressed: null));

      expect(
        tester.widget<ElevatedButton>(find.byType(ElevatedButton)).enabled,
        isFalse,
      );
    });

    testWidgets('isLoading disables the button and hides the label', (
      tester,
    ) async {
      var taps = 0;
      await pump(
        tester,
        AppButton(text: 'Post', onPressed: () => taps++, isLoading: true),
      );

      expect(find.text('Post'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();
      expect(taps, 0, reason: 'a request in flight must not be fired twice');
    });

    testWidgets('an idle button shows its label and fires', (tester) async {
      var taps = 0;
      await pump(tester, AppButton(text: 'Post', onPressed: () => taps++));

      expect(find.text('Post'), findsOneWidget);
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();
      expect(taps, 1);
    });

    for (final type in ButtonType.values) {
      testWidgets('$type honours isLoading', (tester) async {
        await pump(
          tester,
          AppButton(text: 'Go', onPressed: () {}, type: type, isLoading: true),
        );

        expect(find.text('Go'), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      });
    }
  });
}
