import 'package:flutter_test/flutter_test.dart';
import 'package:matematik_macerasi/main.dart';

void main() {
  testWidgets('Karşılama ekranı açılış testi', (WidgetTester tester) async {
    await tester.pumpWidget(const MatematikMacerasiApp());
     expect(find.text('Başlayalım'), findsOneWidget);
  });
}