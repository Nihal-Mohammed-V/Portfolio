import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_portfolio/core/data/portfolio_data.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens or downloads the bundled resume PDF across web and native targets.
Future<void> downloadResume() async {
  final Uri resumeUri;
  if (kIsWeb) {
    resumeUri = Uri.base.resolve(PortfolioData.resumeFileName);
  } else {
    resumeUri = Uri.parse(
      'https://nihal-mohammed-v.github.io/Portfolio/${PortfolioData.resumeFileName}',
    );
  }

  await launchUrl(
    resumeUri,
    mode: LaunchMode.externalApplication,
    webOnlyWindowName: '_blank',
  );
}

Future<void> openExternalUrl(String url) async {
  final uri = Uri.parse(url);
  await launchUrl(
    uri,
    mode: LaunchMode.externalApplication,
    webOnlyWindowName: '_blank',
  );
}
