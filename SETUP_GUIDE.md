# Setup & Development Guide

## Initial Setup

### Prerequisites

- Flutter SDK (3.10.7+)
- Dart SDK (3.10.7+)
- Git
- IDE: Android Studio, VS Code, or IntelliJ IDEA

### Installation Steps

1. **Clone/Extract the Repository**

   ```bash
   cd schedule_app
   ```

2. **Get Dependencies**

   ```bash
   flutter pub get
   ```

3. **Generate Necessary Files**

   ```bash
   # Generate platform-specific files
   flutter pub get
   ```

4. **Run the App**

   ```bash
   # On device/emulator
   flutter run

   # With specific device
   flutter run -d <device_id>

   # With additional options
   flutter run --no-sound-null-safety
   ```

## Development Environment Setup

### Android Setup

1. Install Android SDK (API 21+)
2. Configure emulator or connect physical device
3. Enable USB debugging on physical device
4. Verify with: `flutter doctor -v`

### iOS Setup (macOS only)

1. Install Xcode (12.0+)
2. Install CocoaPods: `sudo gem install cocoapods`
3. Navigate to ios folder: `cd ios && pod install && cd ..`
4. Verify with: `flutter doctor -v`

### Configure Emulator

```bash
# Create Android Emulator
flutter emulators --create --name Pixel_API_29

# Start Emulator
flutter emulators --launch Pixel_API_29
```

## Project Structure Walkthrough

### Core Files

- **main.dart**: Entry point, routing setup, theme configuration
- **pubspec.yaml**: Project dependencies and metadata

### Models

- **User.dart**: User entity with authentication info
- **Task.dart**: Task entity with scheduling logic

### Services

- **DatabaseService**: SQLite operations (Singleton)
- **TaskService**: Task business logic
- **NotificationService**: Notification scheduling

### Controllers

- **AuthController**: Authentication & session (GetX)
- **TaskController**: Task state management (GetX)

### Views

- **LoginView**: Login/Registration screen
- **TaskListView**: Main task list with filters
- **AddEditTaskView**: Create/Edit task form

### Configuration

- **theme.dart**: Colors, themes, theme controller

## Customization Guide

### Changing Colors

Edit `lib/config/theme.dart`:

```dart
class AppColors {
  static const Color primaryPurple = Color(0xFF503BD8);  // Change primary
  static const Color secondaryGreen = Color(0xFF7BE492); // Change secondary
  static const Color accentBlue = Color(0xFF7DF9F);      // Change accent

  // Add custom colors
  static const Color customColor = Color(0xFF123456);
}
```

Then update the theme:

```dart
ColorScheme.light(
  primary: AppColors.customColor,
  // ... other colors
)
```

### Changing Notification Timing

In `lib/controllers/task_controller.dart`:

```dart
// Find scheduleTaskReminder call
await _taskService.scheduleTaskReminder(task, minutesBefore: 30); // Change 30 to desired minutes
```

### Customizing Task Priority Levels

In `lib/models/task.dart`:

```dart
// Modify these constants
static const String priorityUrgent = 'urgent';  // New priority
static const String priorityHigh = 'high';
static const String priorityMedium = 'medium';
static const String priorityLow = 'low';
```

Update the color mapping in `lib/views/task_list_view.dart`:

```dart
Color _getPriorityColor(String priority) {
  switch (priority) {
    case Task.priorityUrgent:
      return Colors.red[800]!;
    case Task.priorityHigh:
      return AppColors.highPriority;
    // ... other cases
  }
}
```

### Adding New Routes

In `lib/main.dart`:

```dart
static List<GetPage> _getPages() {
  return [
    // Existing routes...

    // Add new route
    GetPage(
      name: '/new-route',
      page: () => const NewView(),
      transition: Transition.fadeIn,
    ),
  ];
}
```

Then navigate:

```dart
Get.toNamed('/new-route');
Get.offNamed('/new-route'); // Replace current route
Get.offAllNamed('/new-route'); // Clear stack
```

### Adding New Dependencies

1. Add to `pubspec.yaml`:

   ```yaml
   dependencies:
     new_package: ^1.0.0
   ```

2. Run:

   ```bash
   flutter pub get
   ```

3. Import in your code:
   ```dart
   import 'package:new_package/new_package.dart';
   ```

## Common Development Tasks

### Add New Feature

1. **Create Model** (if needed)

   ```dart
   // lib/models/new_model.dart
   class NewModel {
     // ... implementation
   }
   ```

2. **Create Service** (if needed)

   ```dart
   // lib/services/new_service.dart
   class NewService {
     // ... business logic
   }
   ```

3. **Create/Update Controller**

   ```dart
   // lib/controllers/new_controller.dart
   class NewController extends GetxController {
     // ... state & methods
   }
   ```

4. **Create View**

   ```dart
   // lib/views/new_view.dart
   class NewView extends StatelessWidget {
     // ... UI implementation
   }
   ```

5. **Add Route**
   - Update `_getPages()` in main.dart

### Debug the App

```bash
# Debug mode (default)
flutter run -d debug

# With verbose logging
flutter run -v

# With hot reload
flutter run --hot

# Profile mode (performance testing)
flutter run --profile

# Release mode
flutter run --release
```

### View Database

```bash
# Open SQLite database
# Path: /Documents/schedule_app.db

# Recommended tools:
# - DB Browser for SQLite (GUI)
# - sqlite3 CLI
# - Through Flutter DevTools
```

### Check Dependencies

```bash
# View all dependencies
flutter pub deps

# Check for outdated packages
flutter pub outdated

# Upgrade dependencies
flutter pub upgrade

# Upgrade specific package
flutter pub upgrade package_name
```

## Performance Optimization

### Database Query Optimization

1. Use indexed columns for frequent queries
2. Limit result set with WHERE clauses
3. Use LIMIT for pagination

### UI Optimization

1. Use const constructors where possible
2. Avoid rebuilding entire widgets
3. Use GetX reactive variables efficiently
4. Implement lazy loading for large lists

### Memory Management

1. Dispose controllers properly
2. Close database on app close
3. Cancel stream subscriptions
4. Clear large cached objects

## Testing Setup

### Run Tests

```bash
# All tests
flutter test

# Specific test file
flutter test test/services/database_service_test.dart

# With coverage
flutter test --coverage
```

### Write Tests

Create test file: `test/services/task_service_test.dart`

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:schedule_app/models/task.dart';
import 'package:schedule_app/services/task_service.dart';

void main() {
  group('TaskService', () {
    late TaskService taskService;

    setUp(() {
      taskService = TaskService();
    });

    test('creates task successfully', () async {
      final taskId = await taskService.createTask(
        userId: 1,
        title: 'Test Task',
        description: 'Test Description',
        scheduledTime: DateTime.now().add(Duration(days: 1)),
      );

      expect(taskId, greaterThan(0));
    });
  });
}
```

## Build & Release

### Android Release Build

```bash
# Build APK
flutter build apk --release

# Build App Bundle (for Play Store)
flutter build appbundle --release
```

Output location: `build/app/outputs/flutter-apk/`

### iOS Release Build

```bash
# Build IPA
flutter build ios --release

# Or use Xcode for distribution
open ios/Runner.xcworkspace
```

### Build Configuration

Edit `pubspec.yaml`:

```yaml
version: 1.0.0+1
```

- `1.0.0`: Version code (visible to users)
- `1`: Build number (iOS)

## Troubleshooting

### Common Issues

**Issue**: "API 19 not found"

```bash
# Solution: Update to supported API
flutter doctor --android-licenses
```

**Issue**: "Gradle build failed"

```bash
# Solution: Clean and rebuild
flutter clean
flutter pub get
flutter run
```

**Issue**: "iOS Pod dependencies error"

```bash
# Solution: Update pods
cd ios
rm -rf Pods
rm Podfile.lock
pod install
cd ..
flutter run
```

**Issue**: "Hot reload not working"

```bash
# Solution: Use hot restart
flutter run
# Then press 'R' instead of 'r'
```

### Enable Debugging

```dart
// Print debug info
print('Debug message: $variable');

// Use debugger
// In Android Studio: Set breakpoint and run in debug mode

// Long print for large objects
import 'dart:developer' as developer;
developer.log('Large object: ${objectToInspect.toString()}',
  name: 'myapp');
```

## Code Organization Best Practices

1. **Imports Organization**

   ```dart
   // Dart imports
   import 'dart:async';

   // Flutter imports
   import 'package:flutter/material.dart';

   // Third-party imports
   import 'package:get/get.dart';

   // Relative imports
   import '../models/task.dart';
   ```

2. **File Naming**: Use snake_case
   - `my_service.dart` ❌ (not MyService)
   - `my_service.dart` ✅

3. **Class Naming**: Use PascalCase
   - `MyService` ✅
   - `my_service` ❌

4. **Variable/Method Naming**: Use camelCase
   - `myVariable` ✅
   - `MyVariable` ❌
   - `my_variable` ❌

## Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [GetX Documentation](https://github.com/jonataslaw/getx)
- [SQLite with Flutter](https://flutter.dev/docs/cookbook/persistence/sqlite)
- [Material Design 3](https://m3.material.io/)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)

## Getting Help

1. Check existing documentation
2. Search GitHub issues
3. Ask on Stack Overflow with `flutter` tag
4. Check Flutter Discord community
5. Review app logs: `flutter logs`
