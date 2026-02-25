/// Application constants and utility functions.
///
/// Contains global constants, helper functions, and common utilities
/// used throughout the application.

/// Application-wide constants
abstract class AppConstants {
  // Connection & Communication
  static const String appName = 'Schedule App';
  static const String appVersion = '1.0.0';

  // Database
  static const String dbName = 'schedule_app.db';

  // Notification
  static const String notificationChannelId = 'schedule_app_channel';
  static const String notificationChannelName = 'Schedule App Notifications';
  static const int defaultReminderMinutesBefore = 15;

  // Auth
  static const int minPasswordLength = 6;

  // Validation
  static const String emailPattern =
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';

  // Form validation error messages
  static const String errorEmptyField = 'This field is required';
  static const String errorInvalidEmail = 'Please enter a valid email';
  static const String errorPasswordTooShort =
      'Password must be at least 6 characters';
  static const String errorPasswordMismatch = 'Passwords do not match';

  // Task-related
  static const List<String> priorityLevels = ['low', 'medium', 'high'];
}

/// Utility extension on String for validation
extension StringValidation on String {
  /// Checks if the string is a valid email
  bool get isValidEmail {
    final regex = RegExp(AppConstants.emailPattern);
    return regex.hasMatch(this);
  }

  /// Checks if the string is empty or only whitespace
  bool get isBlank => trim().isEmpty;

  /// Checks if the string is not empty and not only whitespace
  bool get isNotBlank => trim().isNotEmpty;
}

/// Utility extension on DateTime
extension DateTimeExtension on DateTime {
  /// Gets the start of the day (00:00:00)
  DateTime get startOfDay {
    return DateTime(year, month, day);
  }

  /// Gets the end of the day (23:59:59)
  DateTime get endOfDay {
    return DateTime(year, month, day, 23, 59, 59, 999);
  }

  /// Checks if this date is today
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Checks if this date is yesterday
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  /// Checks if this date is tomorrow
  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return year == tomorrow.year &&
        month == tomorrow.month &&
        day == tomorrow.day;
  }

  /// Gets a human-readable date string
  String get formattedDate {
    if (isToday) return 'Today';
    if (isYesterday) return 'Yesterday';
    if (isTomorrow) return 'Tomorrow';

    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${months[month - 1]} $day, $year';
  }

  /// Gets a human-readable time string
  String get formattedTime {
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }

  /// Checks if this datetime is in the past
  bool get isPast => isBefore(DateTime.now());

  /// Checks if this datetime is in the future
  bool get isFuture => isAfter(DateTime.now());
}

/// Duration extensions for convenience
extension DurationExtension on int {
  /// Converts minutes to Duration
  Duration get minutes => Duration(minutes: this);

  /// Converts hours to Duration
  Duration get hours => Duration(hours: this);

  /// Converts days to Duration
  Duration get days => Duration(days: this);
}
