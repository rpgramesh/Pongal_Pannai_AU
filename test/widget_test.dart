import "package:flutter_test/flutter_test.dart";
import "package:pongal_paanai_au/main.dart";

void main() {
  testWidgets("Pongal Paanai app loads", (WidgetTester tester) async {
    await tester.pumpWidget(const PongalPaanaiApp());
    expect(find.text("Pongal Paanai AU"), findsOneWidget);
  });
}
