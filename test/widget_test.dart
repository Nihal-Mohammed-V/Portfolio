import 'package:flutter_portfolio/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Portfolio renders core resume sections and split projects', (WidgetTester tester) async {
    await tester.pumpWidget(const NihalPortfolioApp());
    // Allow FallingName3D + staggered reveals to progress cleanly.
    await tester.pump(const Duration(seconds: 5));

    expect(find.bySemanticsLabel('Nihal Mohammed'), findsOneWidget);
    expect(find.text('Cookee Apps LLP'), findsOneWidget);
    expect(find.text('B2B E-Commerce App'), findsOneWidget);
    expect(find.text('Education & Learning App'), findsOneWidget);
    expect(find.text('Download Resume'), findsWidgets);
  });
}
