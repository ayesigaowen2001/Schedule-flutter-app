import 'package:get/get.dart';
import '../models/task.dart';
import '../services/task_service.dart';

/// Task controller managing task state and operations.
///
/// This controller implements the MVC architecture with reactive state management
/// using GetX. It acts as a bridge between the views and the task service.
class TaskController extends GetxController {
  final TaskService _taskService = TaskService();

  // Observable properties
  final tasks = <Task>[].obs;
  final incompleteTasks = <Task>[].obs;
  final isLoading = false.obs;
  final errorMessage = Rxn<String>();
  final selectedTask = Rxn<Task>();

  // Task statistics
  final totalTasks = 0.obs;
  final completedTasks = 0.obs;
  final incompletedTasks = 0.obs;
  final overdueTasks = 0.obs;

  /// Initializes task data for a specific user.
  ///
  /// Parameters:
  /// - [userId]: ID of the user whose tasks to load
  Future<void> initializeTasksForUser(int userId) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      await loadAllTasks(userId);
      await updateStatistics(userId);

      isLoading.value = false;
    } catch (e) {
      _setError('Failed to initialize tasks: $e');
    }
  }

  /// Loads all tasks for a user.
  ///
  /// Parameters:
  /// - [userId]: ID of the user
  Future<void> loadAllTasks(int userId) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      final userTasks = await _taskService.getAllTasksForUser(userId);
      tasks.value = userTasks;

      // Also update incomplete tasks
      incompleteTasks.value = userTasks
          .where((task) => !task.isCompleted)
          .toList();

      isLoading.value = false;
    } catch (e) {
      _setError('Failed to load tasks: $e');
    }
  }

  /// Loads incomplete tasks for a user.
  ///
  /// Parameters:
  /// - [userId]: ID of the user
  Future<void> loadIncompleteTasks(int userId) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      incompleteTasks.value = await _taskService.getIncompleteTasksForUser(
        userId,
      );

      isLoading.value = false;
    } catch (e) {
      _setError('Failed to load incomplete tasks: $e');
    }
  }

  /// Creates a new task.
  ///
  /// Parameters:
  /// - [userId]: ID of the user who owns this task
  /// - [title]: Title of the task
  /// - [description]: Detailed description
  /// - [scheduledTime]: When the task should be executed
  /// - [priority]: Priority level (optional)
  ///
  /// Returns true if creation is successful, false otherwise.
  Future<bool> createTask({
    required int userId,
    required String title,
    required String description,
    required DateTime scheduledTime,
    String priority = Task.priorityMedium,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      // Validate inputs
      if (title.isEmpty || description.isEmpty) {
        _setError('Title and description are required');
        return false;
      }

      if (scheduledTime.isBefore(DateTime.now())) {
        _setError('Scheduled time cannot be in the past');
        return false;
      }

      final taskId = await _taskService.createTask(
        userId: userId,
        title: title,
        description: description,
        scheduledTime: scheduledTime,
        priority: priority,
      );

      if (taskId > 0) {
        // Reload tasks to update the list
        await loadAllTasks(userId);
        await updateStatistics(userId);
        isLoading.value = false;
        return true;
      }

      _setError('Failed to create task');
      return false;
    } catch (e) {
      _setError('Task creation failed: $e');
      return false;
    }
  }

  /// Updates an existing task.
  ///
  /// Parameters:
  /// - [userId]: ID of the user
  /// - [taskId]: ID of the task to update
  /// - [title]: New title (optional)
  /// - [description]: New description (optional)
  /// - [scheduledTime]: New scheduled time (optional)
  /// - [priority]: New priority (optional)
  ///
  /// Returns true if update is successful, false otherwise.
  Future<bool> updateTask({
    required int userId,
    required int taskId,
    String? title,
    String? description,
    DateTime? scheduledTime,
    String? priority,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      final success = await _taskService.updateTask(
        taskId: taskId,
        title: title,
        description: description,
        scheduledTime: scheduledTime,
        priority: priority,
      );

      if (success) {
        await loadAllTasks(userId);
        await updateStatistics(userId);
        isLoading.value = false;
        return true;
      }

      _setError('Failed to update task');
      return false;
    } catch (e) {
      _setError('Task update failed: $e');
      return false;
    }
  }

  /// Marks a task as completed.
  ///
  /// Parameters:
  /// - [userId]: ID of the user
  /// - [taskId]: ID of the task to complete
  ///
  /// Returns true if operation is successful, false otherwise.
  Future<bool> completeTask(int userId, int taskId) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      final success = await _taskService.completeTask(taskId);

      if (success) {
        await loadAllTasks(userId);
        await updateStatistics(userId);
        isLoading.value = false;
        return true;
      }

      _setError('Failed to complete task');
      return false;
    } catch (e) {
      _setError('Task completion failed: $e');
      return false;
    }
  }

  /// Marks a task as incomplete.
  ///
  /// Parameters:
  /// - [userId]: ID of the user
  /// - [taskId]: ID of the task
  ///
  /// Returns true if operation is successful, false otherwise.
  Future<bool> uncompleteTask(int userId, int taskId) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      final success = await _taskService.uncompleteTask(taskId);

      if (success) {
        await loadAllTasks(userId);
        await updateStatistics(userId);
        isLoading.value = false;
        return true;
      }

      _setError('Failed to uncomplete task');
      return false;
    } catch (e) {
      _setError('Task uncomplete failed: $e');
      return false;
    }
  }

  /// Deletes a task.
  ///
  /// Parameters:
  /// - [userId]: ID of the user
  /// - [taskId]: ID of the task to delete
  ///
  /// Returns true if deletion is successful, false otherwise.
  Future<bool> deleteTask(int userId, int taskId) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      final success = await _taskService.deleteTask(taskId);

      if (success) {
        await loadAllTasks(userId);
        await updateStatistics(userId);
        isLoading.value = false;
        return true;
      }

      _setError('Failed to delete task');
      return false;
    } catch (e) {
      _setError('Task deletion failed: $e');
      return false;
    }
  }

  /// Loads tasks for a specific date.
  ///
  /// Parameters:
  /// - [userId]: ID of the user
  /// - [date]: The date to filter tasks by
  Future<void> loadTasksForDate(int userId, DateTime date) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      tasks.value = await _taskService.getTasksForDate(userId, date);

      isLoading.value = false;
    } catch (e) {
      _setError('Failed to load tasks for date: $e');
    }
  }

  /// Loads overdue tasks for a user.
  ///
  /// Parameters:
  /// - [userId]: ID of the user
  Future<void> loadOverdueTasks(int userId) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      tasks.value = await _taskService.getOverdueTasks(userId);

      isLoading.value = false;
    } catch (e) {
      _setError('Failed to load overdue tasks: $e');
    }
  }

  /// Loads high priority tasks for a user.
  ///
  /// Parameters:
  /// - [userId]: ID of the user
  Future<void> loadHighPriorityTasks(int userId) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      tasks.value = await _taskService.getHighPriorityTasks(userId);

      isLoading.value = false;
    } catch (e) {
      _setError('Failed to load high priority tasks: $e');
    }
  }

  /// Updates task statistics for a user.
  ///
  /// Parameters:
  /// - [userId]: ID of the user
  Future<void> updateStatistics(int userId) async {
    try {
      final stats = await _taskService.getTaskStatistics(userId);

      totalTasks.value = stats['total'] ?? 0;
      completedTasks.value = stats['completed'] ?? 0;
      incompletedTasks.value = stats['incomplete'] ?? 0;
      overdueTasks.value = stats['overdue'] ?? 0;
    } catch (e) {
      _setError('Failed to update statistics: $e');
    }
  }

  /// Selects a task for viewing details.
  ///
  /// Parameters:
  /// - [task]: The task to select
  void selectTask(Task? task) {
    selectedTask.value = task;
  }

  /// Gets upcoming tasks (within the next 24 hours).
  ///
  /// Returns a list of incomplete tasks scheduled for today or tomorrow.
  List<Task> get upcomingTasks {
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));

    return incompleteTasks
        .where(
          (task) => !task.isCompleted && task.scheduledTime.isBefore(tomorrow),
        )
        .toList()
      ..sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));
  }

  /// Gets today's tasks.
  ///
  /// Returns a list of tasks scheduled for today.
  List<Task> get todaysTasks {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    return tasks
        .where(
          (task) =>
              task.scheduledTime.isAfter(startOfDay) &&
              task.scheduledTime.isBefore(endOfDay),
        )
        .toList()
      ..sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));
  }

  /// Internal helper for setting error messages.
  ///
  /// Stops loading and sets the error message.
  void _setError(String message) {
    errorMessage.value = message;
    isLoading.value = false;
  }

  @override
  void onClose() {
    super.onClose();
    // Clean up resources if needed
  }
}
