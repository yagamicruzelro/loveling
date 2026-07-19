import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:loveling/theme/colors.dart';

class UpdateService {
  // CONFIGURATION: Replace this with your actual GitHub username and repository name
  static const String githubUsername = "yagamicruzelro";
  static const String repoName = "loveling";

  // Raw URL to fetch the version info
  static const String updateUrl =
      "https://raw.githubusercontent.com/$githubUsername/$repoName/main/version.json";

  // Current app version code and name
  static const String currentVersionName = "2.0.0";
  static const int currentVersionCode = 2;

  static Future<void> checkForUpdates(
    BuildContext context,
    String currentRole,
  ) async {
    try {
      final client = HttpClient();
      // Set a short timeout (5 seconds) so it doesn't hang if user is offline
      client.connectionTimeout = const Duration(seconds: 5);

      final request = await client.getUrl(Uri.parse(updateUrl));
      final response = await request.close();

      if (response.statusCode == 200) {
        final responseBody = await response.transform(utf8.decoder).join();
        final data = json.decode(responseBody);

        final String latestVersionName = data['versionName'] ?? "2.0.0";
        final int latestVersionCode = data['versionCode'] ?? 2;
        final String changelog =
            data['changelog'] ?? "Peningkatan performa dan perbaikan bug.";
        final String downloadUrl =
            data['downloadUrl'] ??
            "https://github.com/$githubUsername/$repoName/releases/latest";

        if (latestVersionCode > currentVersionCode) {
          if (context.mounted) {
            _showUpdateDialog(
              context,
              currentRole,
              latestVersionName,
              changelog,
              downloadUrl,
            );
          }
        }
      }
    } catch (e) {
      // Quietly ignore network issues, offline, etc.
      debugPrint("Update check failed: $e");
    }
  }

  static void _showUpdateDialog(
    BuildContext context,
    String currentRole,
    String latestVersionName,
    String changelog,
    String downloadUrl,
  ) {
    final primaryColor = LovelingColors.getPrimary(currentRole);

    showDialog(
      context: context,
      barrierDismissible: false, // Force user decision or skip
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.system_update_alt,
                  color: primaryColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Update Tersedia! 🚀',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Versi Baru: v$latestVersionName (Saat ini: v$currentVersionName)',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Yang Baru:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Text(
                  changelog,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF334155),
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Catatan: Update akan diunduh melalui browser dan langsung dapat dipasang untuk memperbarui aplikasi.',
                style: TextStyle(
                  fontSize: 9,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Nanti Saja',
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                final Uri url = Uri.parse(downloadUrl);
                if (await canLaunchUrl(url)) {
                  await launchUrl(url, mode: LaunchMode.externalApplication);
                }
                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.download, size: 16),
                  SizedBox(width: 8),
                  Text(
                    'Update Sekarang',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
