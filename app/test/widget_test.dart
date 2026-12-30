import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jantaku_mahjong/main.dart';

void main() {
  testWidgets('app boots and shows title', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: JantakuApp()));
    expect(find.textContaining('Jantaku Mahjong'), findsOneWidget);
  });
}
