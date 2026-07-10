import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:codename_zeus/main.dart';

void main() {
  testWidgets('App renders game-styled main menu', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CodenameZeusApp()));

    expect(find.text('CODENAME'), findsOneWidget);
    expect(find.text('ZEUS'), findsOneWidget);
    expect(find.text('BEGIN RUN'), findsOneWidget);
    expect(find.text('QUICK DUEL'), findsOneWidget);
  });

  testWidgets('Begin Run opens the act map', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CodenameZeusApp()));

    await tester.tap(find.text('BEGIN RUN'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('THE ASCENT'), findsOneWidget);
    expect(find.text('ENTER BATTLE'), findsOneWidget);
  });
}
