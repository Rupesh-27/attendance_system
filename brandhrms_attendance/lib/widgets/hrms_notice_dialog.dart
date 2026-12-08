import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/backend_config.dart';
import '../services/language_service.dart';

/// Shows a clean Phase-1 BrandHRMS informational dialog with an optional link
/// to open the BrandHRMS Web Portal when an in-app write flow is unavailable.
Future<void> showBrandHrmsNoticeDialog(
  BuildContext context, {
  required String message,
  bool showPortalButton = true,
}) async {
  const primaryColor = Color(0xFF0F9D8A);
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.info_outline, color: primaryColor, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              tr('hrms_portal_title'),
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: Text(
        message,
        style: const TextStyle(
          fontSize: 13.5,
          height: 1.45,
          color: Color(0xFF334155),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(tr('ok')),
        ),
        if (showPortalButton)
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final uri = Uri.tryParse(BackendConfig.hrmsPortalUrl);
              if (uri != null) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
            icon: const Icon(Icons.open_in_new_rounded, size: 16),
            label: Text(tr('hrms_open_portal')),
          ),
      ],
    ),
  );
}
