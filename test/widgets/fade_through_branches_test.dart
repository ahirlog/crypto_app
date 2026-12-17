import 'package:crypto_app/app/shell/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(int index) => MaterialApp(
  home: FadeThroughBranches(currentIndex: index, children: const [Text('home'), Text('markets'), Text('alerts')]),
);

double _opacityOf(WidgetTester tester, String label) => tester
    .widget<AnimatedOpacity>(find.ancestor(of: find.text(label), matching: find.byType(AnimatedOpacity)).first)
    .opacity;

void main() {
  testWidgets('previously active branch fades out when switching tabs', (tester) async {
    await tester.pumpWidget(_host(2));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_host(0));
    await tester.pumpAndSettle();
    expect(_opacityOf(tester, 'home'), 1);
    expect(_opacityOf(tester, 'alerts'), 0);
    // The rendered opacity must actually reach 0 (the fade must not be frozen).
    final rendered = tester.renderObject<RenderAnimatedOpacity>(
      find.ancestor(of: find.text('alerts'), matching: find.byType(AnimatedOpacity)).first,
    );
    expect(rendered.opacity.value, 0);
  });
}
