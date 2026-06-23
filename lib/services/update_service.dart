import 'dart:io';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';

class UpdateService {
  /// Check for app updates and prompt user if update is available
  static Future<void> checkForUpdate(BuildContext context, {bool showSnackbar = true}) async {
    // Only works on Android
    if (!Platform.isAndroid) {
      return;
    }

    try {
      // Check for update availability
      AppUpdateInfo updateInfo = await InAppUpdate.checkForUpdate();

      if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
        // Check if immediate update is available
        if (updateInfo.immediateUpdateAllowed) {
          // Start immediate update
          await InAppUpdate.performImmediateUpdate();
        } else if (updateInfo.flexibleUpdateAllowed) {
          // Start flexible update
          final result = await InAppUpdate.startFlexibleUpdate();
          
          if (result == AppUpdateResult.success) {
            // After download completes, install the update
            await InAppUpdate.completeFlexibleUpdate();
            if (showSnackbar && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Update downloaded. Restart app to install.'),
                  duration: Duration(seconds: 3),
                ),
              );
            }
          }
        } else {
          // Update available but not allowed, show message
          if (showSnackbar && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Update available. Please update from Play Store.'),
                duration: Duration(seconds: 3),
              ),
            );
          }
        }
      } else if (updateInfo.updateAvailability == UpdateAvailability.updateNotAvailable) {
        if (showSnackbar && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('App is up to date!'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      // Handle errors silently or show a message
      debugPrint('Error checking for update: $e');
      if (showSnackbar && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error checking for updates: ${e.toString()}'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  /// Check for updates silently (without showing snackbars)
  static Future<void> checkForUpdateSilently() async {
    if (!Platform.isAndroid) {
      return;
    }

    try {
      AppUpdateInfo updateInfo = await InAppUpdate.checkForUpdate();

      if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
        if (updateInfo.immediateUpdateAllowed) {
          await InAppUpdate.performImmediateUpdate();
        } else if (updateInfo.flexibleUpdateAllowed) {
          final result = await InAppUpdate.startFlexibleUpdate();
          if (result == AppUpdateResult.success) {
            await InAppUpdate.completeFlexibleUpdate();
          }
        }
      }
    } catch (e) {
      debugPrint('Error checking for update silently: $e');
    }
  }
}
