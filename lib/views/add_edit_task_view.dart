import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/auth_controller.dart';
import '../controllers/task_controller.dart';
import '../models/task.dart';

/// Add/Edit task screen.
///
/// Allows users to create new tasks or edit existing ones.
/// Provides date and time pickers, priority selection, and validation.
class AddEditTaskView extends StatefulWidget {
  final Task? initialTask;

  const AddEditTaskView({Key? key, this.initialTask}) : super(key: key);

  @override
  State<AddEditTaskView> createState() => _AddEditTaskViewState();
}

class _AddEditTaskViewState extends State<AddEditTaskView> {
  late TaskController taskController;
  late AuthController authController;
  late TextEditingController titleController;
  late TextEditingController descriptionController;

  late DateTime selectedDateTime;
  late String selectedPriority;
  late int userId;

  bool isEditMode = false;

  @override
  void initState() {
    super.initState();
    taskController = Get.find<TaskController>();
    authController = Get.find<AuthController>();

    userId = authController.userId ?? 0;
    isEditMode = widget.initialTask != null;

    // Initialize controllers
    titleController = TextEditingController();
    descriptionController = TextEditingController();

    // Initialize with existing task data if editing
    if (isEditMode && widget.initialTask != null) {
      titleController.text = widget.initialTask!.title;
      descriptionController.text = widget.initialTask!.description;
      selectedDateTime = widget.initialTask!.scheduledTime;
      selectedPriority = widget.initialTask!.priority;
    } else {
      // Default to tomorrow at 9 AM for new tasks
      selectedDateTime = DateTime.now().add(const Duration(days: 1));
      selectedDateTime = DateTime(
        selectedDateTime.year,
        selectedDateTime.month,
        selectedDateTime.day,
        9,
        0,
      );
      selectedPriority = Task.priorityMedium;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  /// Shows date picker to select task date.
  Future<void> _selectDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDateTime,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (pickedDate != null) {
      setState(() {
        selectedDateTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          selectedDateTime.hour,
          selectedDateTime.minute,
        );
      });
    }
  }

  /// Shows time picker to select task time.
  Future<void> _selectTime() async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(selectedDateTime),
    );

    if (pickedTime != null) {
      setState(() {
        selectedDateTime = DateTime(
          selectedDateTime.year,
          selectedDateTime.month,
          selectedDateTime.day,
          pickedTime.hour,
          pickedTime.minute,
        );
      });
    }
  }

  /// Validates form and creates or updates task.
  Future<void> _saveTask() async {
    // Validation
    if (titleController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter a task title',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (descriptionController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter a task description',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    bool success;

    if (isEditMode && widget.initialTask != null) {
      // Update existing task
      success = await taskController.updateTask(
        userId: userId,
        taskId: widget.initialTask!.id!,
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        scheduledTime: selectedDateTime,
        priority: selectedPriority,
      );

      if (success) {
        Get.snackbar(
          'Success',
          'Task updated successfully',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        Get.back();
      } else {
        Get.snackbar(
          'Error',
          'Failed to update task',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } else {
      // Create new task
      success = await taskController.createTask(
        userId: userId,
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        scheduledTime: selectedDateTime,
        priority: selectedPriority,
      );

      if (success) {
        Get.snackbar(
          'Success',
          'Task created successfully',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        Get.back();
      } else {
        Get.snackbar(
          'Error',
          'Failed to create task',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
  }

  /// Builds priority selector widget.
  Widget _buildPrioritySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Priority', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildPriorityOption(
                Task.priorityLow,
                'Low',
                Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildPriorityOption(
                Task.priorityMedium,
                'Medium',
                Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildPriorityOption(
                Task.priorityHigh,
                'High',
                Colors.red,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Builds individual priority option button.
  ///
  /// Parameters:
  /// - [value]: The priority value
  /// - [label]: Display label for the priority
  /// - [color]: Color for this priority level
  Widget _buildPriorityOption(String value, String label, Color color) {
    final isSelected = selectedPriority == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedPriority = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.2) : Colors.transparent,
          border: Border.all(
            color: isSelected ? color : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? color : Colors.grey,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final timeFormat = DateFormat('HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Task' : 'Add New Task'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title field
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: 'Task Title',
                  hintText: 'Enter task title',
                  prefixIcon: const Icon(Icons.title),
                ),
              ),
              const SizedBox(height: 16),

              // Description field
              TextField(
                controller: descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: 'Description',
                  hintText: 'Enter task description',
                  prefixIcon: const Icon(Icons.description),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),

              // Date and Time selection
              Text(
                'Schedule',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today),
                      label: Text(dateFormat.format(selectedDateTime)),
                      onPressed: _selectDate,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.access_time),
                      label: Text(timeFormat.format(selectedDateTime)),
                      onPressed: _selectTime,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Priority selector
              _buildPrioritySelector(),
              const SizedBox(height: 32),

              // Save button
              Obx(
                () => ElevatedButton(
                  onPressed: taskController.isLoading.value ? null : _saveTask,
                  child: taskController.isLoading.value
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Text(isEditMode ? 'Update Task' : 'Create Task'),
                ),
              ),

              const SizedBox(height: 12),

              // Cancel button
              OutlinedButton(
                onPressed: () => Get.back(),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
