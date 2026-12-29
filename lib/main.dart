import 'package:flutter/material.dart';
import 'package:flutter_portfolio/core/theme/editorial_theme.dart';
import 'package:flutter_portfolio/pages/portfolio_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NihalPortfolioApp());
}

class NihalPortfolioApp extends StatelessWidget {
  const NihalPortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nihal Mohammed — Flutter Developer',
      debugShowCheckedModeBanner: false,
      theme: EditorialTheme.light(),
      home: const PortfolioPage(),
    );
  }
}
