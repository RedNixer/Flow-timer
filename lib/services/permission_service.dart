import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  static Future<void> requestPermissions(BuildContext context) async {
    try {
      // Request notification permission
      final notificationStatus = await Permission.notification.status;
      if (notificationStatus.isDenied) {
        final result = await Permission.notification.request();
        if (result.isPermanentlyDenied) {
          _showPermissionDialog(context, 'Notifiche');
        }
      }
    } catch (e) {
      debugPrint('Error requesting permissions: $e');
    }
  }

  static void _showPermissionDialog(BuildContext context, String permission) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: Text(
          'Permesso $permission',
          style: const TextStyle(color: Colors.white),
        ),
        content: Text(
          'Per usare tutte le funzionalità, abilita $permission nelle impostazioni.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annulla'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Impostazioni'),
          ),
        ],
      ),
    );
  }
}
