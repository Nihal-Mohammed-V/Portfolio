import 'package:flutter_portfolio/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Portfolio renders core resume sections', (WidgetTester tester) async {
    await tester.pumpWidget(const NihalPortfolioApp());
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Nihal Mohammed'), findsOneWidget);
    expect(find.text('Cookee Apps LLP'), findsOneWidget);
    expect(find.text('Download Resume'), findsWidgets);
  });
}
