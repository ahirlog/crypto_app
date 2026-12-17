import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/widgets/animated_price_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(double value, {bool reduceMotion = false}) => MaterialApp(
  theme: AppTheme.light(),
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: Scaffold(
      body: Center(
        child: AnimatedPriceText(value: value, currency: 'usd'),
      ),
    ),
  ),
);

String _rendered(WidgetTester tester) => tester
    .widgetList<Text>(find.descendant(of: find.byType(AnimatedPriceText), matching: find.byType(Text)))
    .map((t) => t.data ?? '')
    .join();

void main() {
  testWidgets('shows formatted price and updates after animation', (tester) async {
    await tester.pumpWidget(_host(100));
    expect(_rendered(tester), contains('100.00'));
    await tester.pumpWidget(_host(105.5));
    await tester.pump(const Duration(milliseconds: 100));
    // mid-animation: tick is in flight
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    expect(_rendered(tester), contains('105.50'));
    expect(_rendered(tester), isNot(contains('100.00')));
  });

  testWidgets('reduce motion updates instantly', (tester) async {
    await tester.pumpWidget(_host(100, reduceMotion: true));
    await tester.pumpWidget(_host(90, reduceMotion: true));
    await tester.pump();
    expect(_rendered(tester), contains('90.00'));
  });
}
