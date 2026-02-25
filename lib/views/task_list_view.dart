import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/auth_controller.dart';
import '../controllers/task_controller.dart';
import '../models/task.dart';
import '../config/theme.dart';

/// Task list screen displaying all user tasks.
///
/// Shows tasks in a filterable list with options to mark as complete,
/// delete, edit, and add new tasks. Uses reactive state management.
class TaskListView extends StatefulWidget {
  const TaskListView({Key? key}) : super(key: key);

  @override
  State<TaskListView> createState() => _TaskListViewState();
}

class _TaskListViewState extends State<TaskListView>
    with SingleTickerProviderStateMixin {
  late TaskController taskController;
  late AuthController authController;
  late TabController tabController;

  late int userId;

  // Filter options
  String selectedFilter = 'all'; // all, today, overdue, high-priority

  @override
  void initState() {
    super.initState();
    authController = Get.find<AuthController>();
    taskController = Get.put(TaskController());
    tabController = TabController(length: 4, vsync: this);

    userId = authController.userId ?? 0;

    // Initialize tasks for the user
    _initializeTasks();
  }

  /// Initializes task data for the current user.
  Future<void> _initializeTasks() async {
    if (userId > 0) {
      await taskController.initializeTasksForUser(userId);
    }
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  /// Handles task completion toggle.
  ///
  /// Parameters:
  /// - [task]: The task to toggle
  Future<void> _toggleTaskCompletion(Task task) async {
    if (task.id == null) return;

    if (task.isCompleted) {
      await taskController.uncompleteTask(userId, task.id!);
    } else {
      await taskController.completeTask(userId, task.id!);
    }
  }

  /// Handles task deletion.
  ///
  /// Parameters:
  /// - [task]: The task to delete
  Future<void> _deleteTask(Task task) async {
    if (task.id == null) return;

    Get.dialog(
      AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Get.back();
              await taskController.deleteTask(userId, task.id!);
              Get.snackbar(
                'Success',
                'Task deleted',
                backgroundColor: Colors.green,
                colorText: Colors.white,
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  /// Builds a task card widget.
  ///
  /// Parameters:
  /// - [task]: The task to display
  Widget _buildTaskCard(Task task) {
    final dateFormat = DateFormat('MMM dd, yyyy HH:mm');
    final priorityColor = _getPriorityColor(task.priority);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
      child: ListTile(
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (_) => _toggleTaskCompletion(task),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              task.description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.schedule, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  dateFormat.format(task.scheduledTime),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(width: 12),
                Chip(
                  label: Text(
                    task.priority.toUpperCase(),
                    style: const TextStyle(fontSize: 10),
                  ),
                  backgroundColor: priorityColor.withOpacity(0.2),
                  labelStyle: TextStyle(color: priorityColor),
                  side: BorderSide(color: priorityColor),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            PopupMenuItem(
              child: const Text('Edit'),
              onTap: () {
                // Navigate to edit task view
                Get.toNamed('/edit-task', arguments: task);
              },
            ),
            PopupMenuItem(
              child: const Text('Delete'),
              onTap: () => _deleteTask(task),
            ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  /// Gets color for priority level.
  ///
  /// Parameters:
  /// - [priority]: The priority level
  Color _getPriorityColor(String priority) {
    switch (priority) {
      case Task.priorityHigh:
        return AppColors.highPriority;
      case Task.priorityMedium:
        return AppColors.mediumPriority;
      case Task.priorityLow:
        return AppColors.lowPriority;
      default:
        return Colors.grey;
    }
  }

  /// Builds the task list content for a specific filter.
  ///
  /// Parameters:
  /// - [tasks]: List of tasks to display
  Widget _buildTaskList(List<Task> tasks) {
    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.task_alt, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No tasks found',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tasks.length,
      itemBuilder: (context, index) => _buildTaskCard(tasks[index]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Get.dialog(
                AlertDialog(
                  title: const Text('Logout'),
                  content: const Text('Are you sure you want to logout?'),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        authController.logout();
                        Get.offAllNamed('/login');
                      },
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: tabController,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Today'),
            Tab(text: 'Overdue'),
            Tab(text: 'High Priority'),
          ],
        ),
      ),
      body: Obx(
        () => taskController.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                controller: tabController,
                children: [
                  // All tasks
                  _buildTaskList(taskController.tasks),

                  // Today's tasks
                  _buildTaskList(taskController.todaysTasks),

                  // Overdue tasks
                  Obx(() {
                    final overdueTasks = taskController.tasks
                        .where((task) => task.isOverdue)
                        .toList();
                    return _buildTaskList(overdueTasks);
                  }),

                  // High priority tasks
                  Obx(() {
                    final highPriorityTasks = taskController.tasks
                        .where(
                          (task) =>
                              task.priority == Task.priorityHigh &&
                              !task.isCompleted,
                        )
                        .toList();
                    return _buildTaskList(highPriorityTasks);
                  }),
                ],
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to add task view
          Get.toNamed('/add-task');
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
