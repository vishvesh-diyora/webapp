import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webapp/features/website/presentation/screens/hosted_site_webview_screen.dart';

bool _useInAppWebView() {
  if (kIsWeb) return false;
  return defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;
}

/// Opens a saved hosted site: new browser tab on web, in-app WebView on iOS/Android.
Future<void> openHostedSiteUrl(
  BuildContext context, {
  required String url,
}) async {
  final uri = Uri.parse(url);

  if (kIsWeb) {
    final opened = await launchUrl(uri, webOnlyWindowName: '_blank');
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open link in a new tab')),
      );
    }
    return;
  }

  if (_useInAppWebView()) {
    if (!context.mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => HostedSiteWebViewScreen(url: url),
      ),
    );
    return;
  }

  final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open link')),
    );
  }
}