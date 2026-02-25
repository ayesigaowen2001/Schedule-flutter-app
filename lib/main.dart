import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'config/theme.dart';
import 'controllers/auth_controller.dart';
import 'services/database_service.dart';
import 'services/notification_service.dart';
import 'views/login_view.dart';
import 'views/task_list_view.dart';
import 'views/add_edit_task_view.dart';

// void main() async {
//   // Ensure Flutter binding is initialized
//   WidgetsFlutterBinding.ensureInitialized();

//   // Initialize services
//   await _initializeServices();

//   runApp(const MyApp());
// }
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initializeServices();
  runApp(const MyApp());
}

/// Initializes all app services before running the app.
///
/// This includes database initialization and notification service setup.
// Future<void> _initializeServices() async {
//   // Initialize database
//   final db = DatabaseService();
//   await db.database; // Trigger initialization

//   // Initialize notifications
//   final notificationService = NotificationService();
//   await notificationService.initialize();
// }
Future<void> _initializeServices() async {
  try {
    // Initialize database
    final db = DatabaseService();
    await db.database;

    // Initialize notifications
    final notificationService = NotificationService();
    await notificationService.initialize();
  } catch (e, stackTrace) {
    debugPrint('Service initialization failed: $e');
    debugPrintStack(stackTrace: stackTrace);

    // Optional: show error UI or fallback
    // For now, we just log it
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Schedule App',
      debugShowCheckedModeBanner: false,
      // Theme configuration
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      // Routing
      initialRoute: _getInitialRoute(),
      getPages: _getPages(),
      home: _getInitialWidget(),
    );
  }

  /// Gets the initial route based on authentication state.
  ///
  /// Returns '/login' if user is not authenticated, '/tasks' otherwise.
  String _getInitialRoute() {
    return '/login';
  }

  /// Gets the initial widget to display.
  ///
  /// Checks if user is logged in and displays appropriate screen.
  Widget _getInitialWidget() {
    final authController = Get.put(AuthController());

    return Obx(() {
      if (authController.isLoggedIn) {
        return const TaskListView();
      } else {
        return const LoginView();
      }
    });
  }

  /// Defines all the routes in the application.
  ///
  /// Returns a list of GetPage objects for routing.
  static List<GetPage> _getPages() {
    return [
      GetPage(
        name: '/login',
        page: () => const LoginView(),
        transition: Transition.fadeIn,
      ),
      GetPage(
        name: '/tasks',
        page: () => const TaskListView(),
        transition: Transition.fadeIn,
        bindings: [
          BindingsBuilder(() {
            Get.put(AuthController());
          }),
        ],
      ),
      GetPage(
        name: '/add-task',
        page: () => const AddEditTaskView(),
        transition: Transition.rightToLeft,
      ),
      GetPage(
        name: '/edit-task',
        page: () {
          final task = Get.arguments;
          return AddEditTaskView(initialTask: task);
        },
        transition: Transition.rightToLeft,
      ),
    ];
  }
}
