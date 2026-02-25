import '../models/task.dart';
import '../services/database_service.dart';

/// Task service for managing task business logic.
///
/// This service handles all task-related operations and acts as a bridge
/// between the database service and the task controller. It implements
/// SOLID principles by having a single responsibility.
class TaskService {
  final DatabaseService _databaseService = DatabaseService();

  /// Creates a new task.
  ///
  /// Parameters:
  /// - [userId]: ID of the user who owns this task
  /// - [title]: Title of the task
  /// - [description]: Detailed description of the task
  /// - [scheduledTime]: When the task should be executed
  /// - [priority]: Priority level of the task
  ///
  /// Returns the ID of the newly created task.
  Future<int> createTask({
    required int userId,
    required String title,
    required String description,
    required DateTime scheduledTime,
    String priority = Task.priorityMedium,
  }) async {
    final task = Task(
      userId: userId,
      title: title,
      description: description,
      scheduledTime: scheduledTime,
      priority: priority,
    );

    return await _databaseService.createTask(task);
  }

  /// Retrieves a task by ID.
  ///
  /// Returns the Task if found, otherwise null.
  Future<Task?> getTaskById(int taskId) async {
    return await _databaseService.getTaskById(taskId);
  }

  /// Retrieves all tasks for a user.
  ///
  /// Returns a list of all tasks for the user, ordered by scheduled time.
  Future<List<Task>> getAllTasksForUser(int userId) async {
    return await _databaseService.getTasksByUserId(userId);
  }

  /// Retrieves incomplete tasks for a user.
  ///
  /// Returns a list of incomplete tasks, ordered by scheduled time.
  Future<List<Task>> getIncompleteTasksForUser(int userId) async {
    return await _databaseService.getIncompleteTasksByUserId(userId);
  }

  /// Retrieves completed tasks for a user.
  ///
  /// Parameters:
  /// - [userId]: ID of the user
  ///
  /// Returns a list of completed tasks.
  Future<List<Task>> getCompletedTasksForUser(int userId) async {
    final allTasks = await _databaseService.getTasksByUserId(userId);
    return allTasks.where((task) => task.isCompleted).toList();
  }

  /// Retrieves tasks for a specific date.
  ///
  /// Parameters:
  /// - [userId]: ID of the user
  /// - [date]: The date to filter tasks by
  ///
  /// Returns a list of tasks scheduled for the given date.
  Future<List<Task>> getTasksForDate(int userId, DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59, 999);

    return await _databaseService.getTasksByDateRange(
      userId,
      startOfDay,
      endOfDay,
    );
  }

  /// Retrieves overdue tasks for a user.
  ///
  /// Returns a list of incomplete tasks that are past their scheduled time.
  Future<List<Task>> getOverdueTasks(int userId) async {
    return await _databaseService.getOverdueTasks(userId);
  }

  /// Retrieves high priority tasks for a user.
  ///
  /// Returns a list of incomplete high priority tasks.
  Future<List<Task>> getHighPriorityTasks(int userId) async {
    final tasks = await getIncompleteTasksForUser(userId);
    return tasks.where((task) => task.priority == Task.priorityHigh).toList();
  }

  /// Updates an existing task.
  ///
  /// Parameters:
  /// - [taskId]: ID of the task to update
  /// - [title]: New title (optional)
  /// - [description]: New description (optional)
  /// - [scheduledTime]: New scheduled time (optional)
  /// - [priority]: New priority (optional)
  ///
  /// Returns true if update is successful, false otherwise.
  Future<bool> updateTask({
    required int taskId,
    String? title,
    String? description,
    DateTime? scheduledTime,
    String? priority,
  }) async {
    final task = await getTaskById(taskId);
    if (task == null) return false;

    final updatedTask = task.copyWith(
      title: title ?? task.title,
      description: description ?? task.description,
      scheduledTime: scheduledTime ?? task.scheduledTime,
      priority: priority ?? task.priority,
      updatedAt: DateTime.now(),
    );

    return await _databaseService.updateTask(updatedTask);
  }

  /// Marks a task as completed.
  ///
  /// Parameters:
  /// - [taskId]: ID of the task to complete
  ///
  /// Returns true if operation is successful, false otherwise.
  Future<bool> completeTask(int taskId) async {
    return await _databaseService.completeTask(taskId);
  }

  /// Marks a task as incomplete.
  ///
  /// Parameters:
  /// - [taskId]: ID of the task
  ///
  /// Returns true if operation is successful, false otherwise.
  Future<bool> uncompleteTask(int taskId) async {
    final task = await getTaskById(taskId);
    if (task == null) return false;

    return await _databaseService.updateTask(
      task.copyWith(isCompleted: false, updatedAt: DateTime.now()),
    );
  }

  /// Deletes a task.
  ///
  /// Parameters:
  /// - [taskId]: ID of the task to delete
  ///
  /// Returns true if deletion is successful, false otherwise.
  Future<bool> deleteTask(int taskId) async {
    return await _databaseService.deleteTask(taskId);
  }

  /// Deletes all completed tasks for a user.
  ///
  /// Parameters:
  /// - [userId]: ID of the user
  ///
  /// Returns the number of deleted tasks.
  Future<int> deleteCompletedTasks(int userId) async {
    final completedTasks = await getCompletedTasksForUser(userId);
    int deletedCount = 0;

    for (final task in completedTasks) {
      if (task.id != null && await deleteTask(task.id!)) {
        deletedCount++;
      }
    }

    return deletedCount;
  }

  /// Retrieves tasks within a date range.
  ///
  /// Parameters:
  /// - [userId]: ID of the user
  /// - [startDate]: Start of the date range
  /// - [endDate]: End of the date range
  ///
  /// Returns a list of tasks scheduled within the date range.
  Future<List<Task>> getTasksInDateRange(
    int userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    return await _databaseService.getTasksByDateRange(
      userId,
      startDate,
      endDate,
    );
  }

  /// Gets statistics about tasks for a user.
  ///
  /// Parameters:
  /// - [userId]: ID of the user
  ///
  /// Returns a map with task statistics.
  Future<Map<String, int>> getTaskStatistics(int userId) async {
    final allTasks = await getAllTasksForUser(userId);
    final incompleteTasks = await getIncompleteTasksForUser(userId);
    final overdueTasks = await getOverdueTasks(userId);

    return {
      'total': allTasks.length,
      'completed': allTasks.length - incompleteTasks.length,
      'incomplete': incompleteTasks.length,
      'overdue': overdueTasks.length,
    };
  }
}
