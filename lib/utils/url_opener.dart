import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

Future<bool> openExternalUrl(BuildContext context, String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) {
    _showError(context, 'Invalid link.');
    return false;
  }

  try {
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      _showError(context, 'Could not open link in browser.');
    }
    return launched;
  } catch (_) {
    if (context.mounted) {
      _showError(context, 'Could not open link in browser.');
    }
    return false;
  }
}

void _showError(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}
