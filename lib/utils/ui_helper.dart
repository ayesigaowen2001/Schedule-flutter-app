import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// UI Helper utility providing common UI patterns and functions.
///
/// This utility class provides reusable methods for displaying
/// dialogs, snackbars, and other common UI interactions.
class UIHelper {
  /// Shows a loading dialog that cannot be dismissed by tapping outside.
  ///
  /// Parameters:
  /// - [message]: Optional loading message text
  static void showLoadingDialog({String? message}) {
    Get.dialog(
      PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                if (message != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    message,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  /// Closes the current loading dialog.
  static void hideLoadingDialog() {
    if (Get.isDialogOpen == true) {
      Get.back();
    }
  }

  /// Shows a success snackbar.
  ///
  /// Parameters:
  /// - [title]: Snackbar title
  /// - [message]: Snackbar message
  /// - [duration]: How long to display (default 3 seconds)
  static void showSuccess({
    required String title,
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    Get.snackbar(
      title,
      message,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      icon: const Icon(Icons.check_circle, color: Colors.white),
      duration: duration,
    );
  }

  /// Shows an error snackbar.
  ///
  /// Parameters:
  /// - [title]: Snackbar title
  /// - [message]: Snackbar message
  /// - [duration]: How long to display (default 3 seconds)
  static void showError({
    required String title,
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    Get.snackbar(
      title,
      message,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      icon: const Icon(Icons.error_outline, color: Colors.white),
      duration: duration,
    );
  }

  /// Shows an info snackbar.
  ///
  /// Parameters:
  /// - [title]: Snackbar title
  /// - [message]: Snackbar message
  /// - [duration]: How long to display (default 3 seconds)
  static void showInfo({
    required String title,
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    Get.snackbar(
      title,
      message,
      backgroundColor: Colors.blue,
      colorText: Colors.white,
      icon: const Icon(Icons.info_outline, color: Colors.white),
      duration: duration,
    );
  }

  /// Shows a warning snackbar.
  ///
  /// Parameters:
  /// - [title]: Snackbar title
  /// - [message]: Snackbar message
  /// - [duration]: How long to display (default 3 seconds)
  static void showWarning({
    required String title,
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    Get.snackbar(
      title,
      message,
      backgroundColor: Colors.orange,
      colorText: Colors.white,
      icon: const Icon(Icons.warning_amber, color: Colors.white),
      duration: duration,
    );
  }

  /// Shows a confirmation dialog.
  ///
  /// Parameters:
  /// - [title]: Dialog title
  /// - [message]: Dialog message
  /// - [confirmText]: Confirm button text
  /// - [cancelText]: Cancel button text
  /// - [onConfirm]: Callback when confirmed
  /// - [onCancel]: Callback when cancelled
  static Future<bool?> showConfirmDialog({
    required String title,
    required String message,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) {
    return Get.dialog<bool?>(
      AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              onCancel?.call();
              Get.back(result: false);
            },
            child: Text(cancelText),
          ),
          ElevatedButton(
            onPressed: () {
              onConfirm?.call();
              Get.back(result: true);
            },
            child: Text(confirmText),
          ),
        ],
      ),
    );
  }

  /// Shows a custom dialog.
  ///
  /// Parameters:
  /// - [title]: Dialog title
  /// - [content]: Dialog content widget
  /// - [actions]: Dialog action buttons
  static Future<void> showCustomDialog({
    required String title,
    required Widget content,
    List<Widget>? actions,
  }) {
    return Get.dialog(
      AlertDialog(title: Text(title), content: content, actions: actions),
    );
  }

  /// Shows a bottom sheet.
  ///
  /// Parameters:
  /// - [child]: Widget to display in bottom sheet
  /// - [isDismissible]: Can be dismissed by tapping outside
  static void showBottomSheet({
    required Widget child,
    bool isDismissible = true,
  }) {
    Get.bottomSheet(child, isDismissible: isDismissible);
  }

  /// Shows a date picker.
  ///
  /// Parameters:
  /// - [initialDate]: Initial selected date
  /// - [firstDate]: Earliest selectable date
  /// - [lastDate]: Latest selectable date
  ///
  /// Returns selected date or null if cancelled.
  static Future<DateTime?> showDatePickerDialog({
    required DateTime initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
  }) {
    final first = firstDate ?? DateTime(1900);
    final last = lastDate ?? DateTime(2100);

    return showDatePicker(
      context: Get.context!,
      initialDate: initialDate,
      firstDate: first,
      lastDate: last,
    );
  }

  /// Shows a time picker.
  ///
  /// Parameters:
  /// - [initialTime]: Initial selected time
  ///
  /// Returns selected time or null if cancelled.
  static Future<TimeOfDay?> showTimePickerDialog({
    required TimeOfDay initialTime,
  }) {
    return showTimePicker(context: Get.context!, initialTime: initialTime);
  }

  /// Shows a toast-like notification.
  ///
  /// Parameters:
  /// - [message]: Message to display
  /// - [duration]: How long to display
  static void showToast({
    required String message,
    Duration duration = const Duration(seconds: 2),
  }) {
    Get.snackbar(
      '',
      message,
      duration: duration,
      backgroundColor: Colors.grey[800]!,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(8),
      borderRadius: 8,
    );
  }

  /// Gets the Scaffold context for showing snackbars.
  ///
  /// Returns the current BuildContext.
  static BuildContext? get context => Get.context;
}

/// Extension for easier error handling
extension UIErrorHandler on Object {
  /// Shows error message from exception
  void showErrorMessage() {
    UIHelper.showError(title: 'Error', message: toString());
  }
}
