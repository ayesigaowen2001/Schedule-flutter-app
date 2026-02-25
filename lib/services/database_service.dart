import 'dart:async';
import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/user.dart';
import '../models/task.dart';

/// Database service for managing SQLite database operations.
///
/// This class implements the Singleton pattern to ensure only one database
/// connection is maintained throughout the app lifecycle. It follows
/// SOLID principles by being responsible for only database interactions.
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  // Table names
  static const String usersTable = 'users';
  static const String tasksTable = 'tasks';

  // Column names - Users table
  static const String userIdColumn = 'id';
  static const String nameColumn = 'name';
  static const String emailColumn = 'email';
  static const String passwordColumn = 'password';
  static const String userCreatedAtColumn = 'createdAt';
  static const String userUpdatedAtColumn = 'updatedAt';

  // Column names - Tasks table
  static const String taskIdColumn = 'id';
  static const String userIdTaskColumn = 'userId';
  static const String titleColumn = 'title';
  static const String descriptionColumn = 'description';
  static const String scheduledTimeColumn = 'scheduledTime';
  static const String isCompletedColumn = 'isCompleted';
  static const String priorityColumn = 'priority';
  static const String taskCreatedAtColumn = 'createdAt';
  static const String taskUpdatedAtColumn = 'updatedAt';

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  /// Gets the database instance, initializing it if necessary.
  ///
  /// Returns a Future that resolves to the initialized Database.
  /// Throws an exception if database initialization fails.
  Future<Database> get database async {
    _database ??= await _initDB();
    return _database!;
  }

  /// Initializes the SQLite database.
  ///
  /// Creates the database file and tables if they don't exist.
  /// Returns a Future that resolves to the initialized Database.
  Future<Database> _initDB() async {
    final dbDir = await getApplicationDocumentsDirectory();
    final dbPath = join(dbDir.path, 'schedule_app.db');

    return await openDatabase(dbPath, version: 1, onCreate: _onCreate);
  }

  /// Creates database tables on first initialization.
  ///
  /// Called only once when the database is first created.
  /// Creates [usersTable] and [tasksTable] with proper schemas.
  Future<void> _onCreate(Database db, int version) async {
    // Create users table
    await db.execute('''
      CREATE TABLE $usersTable(
        $userIdColumn INTEGER PRIMARY KEY AUTOINCREMENT,
        $nameColumn TEXT NOT NULL,
        $emailColumn TEXT UNIQUE NOT NULL,
        $passwordColumn TEXT NOT NULL,
        $userCreatedAtColumn TEXT NOT NULL,
        $userUpdatedAtColumn TEXT NOT NULL
      )
    ''');

    // Create tasks table with foreign key constraint
    await db.execute('''
      CREATE TABLE $tasksTable(
        $taskIdColumn INTEGER PRIMARY KEY AUTOINCREMENT,
        $userIdTaskColumn INTEGER NOT NULL,
        $titleColumn TEXT NOT NULL,
        $descriptionColumn TEXT,
        $scheduledTimeColumn TEXT NOT NULL,
        $isCompletedColumn INTEGER DEFAULT 0,
        $priorityColumn TEXT DEFAULT 'medium',
        $taskCreatedAtColumn TEXT NOT NULL,
        $taskUpdatedAtColumn TEXT NOT NULL,
        FOREIGN KEY($userIdTaskColumn) REFERENCES $usersTable($userIdColumn) ON DELETE CASCADE
      )
    ''');

    // Create index on userId for faster queries
    await db.execute(
      'CREATE INDEX idx_task_userId ON $tasksTable($userIdTaskColumn)',
    );

    // Create index on scheduled time for efficient reminder queries
    await db.execute(
      'CREATE INDEX idx_task_scheduledTime ON $tasksTable($scheduledTimeColumn)',
    );
  }

  // ============ USER OPERATIONS ============

  /// Creates a new user in the database.
  ///
  /// Returns the ID of the newly created user.
  /// Throws an exception if email already exists.
  Future<int> createUser(User user) async {
    try {
      final db = await database;
      return await db.insert(
        usersTable,
        user.toJson(),
        conflictAlgorithm: ConflictAlgorithm.fail,
      );
    } catch (e) {
      throw Exception('Failed to create user: $e');
    }
  }

  /// Retrieves a user by ID.
  ///
  /// Returns the User if found, otherwise null.
  Future<User?> getUserById(int id) async {
    try {
      final db = await database;
      final result = await db.query(
        usersTable,
        where: '$userIdColumn = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (result.isEmpty) return null;
      return User.fromJson(result.first);
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  /// Retrieves a user by email.
  ///
  /// Returns the User if found, otherwise null.
  Future<User?> getUserByEmail(String email) async {
    try {
      final db = await database;
      final result = await db.query(
        usersTable,
        where: '$emailColumn = ?',
        whereArgs: [email],
        limit: 1,
      );

      if (result.isEmpty) return null;
      return User.fromJson(result.first);
    } catch (e) {
      throw Exception('Failed to get user by email: $e');
    }
  }

  /// Updates an existing user.
  ///
  /// Returns true if update was successful, false otherwise.
  Future<bool> updateUser(User user) async {
    try {
      final db = await database;
      final result = await db.update(
        usersTable,
        user.copyWith(updatedAt: DateTime.now()).toJson(),
        where: '$userIdColumn = ?',
        whereArgs: [user.id],
      );

      return result > 0;
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }

  /// Deletes a user and all associated tasks.
  ///
  /// Returns true if deletion was successful, false otherwise.
  Future<bool> deleteUser(int id) async {
    try {
      final db = await database;
      final result = await db.delete(
        usersTable,
        where: '$userIdColumn = ?',
        whereArgs: [id],
      );

      return result > 0;
    } catch (e) {
      throw Exception('Failed to delete user: $e');
    }
  }

  // ============ TASK OPERATIONS ============

  /// Creates a new task in the database.
  ///
  /// Returns the ID of the newly created task.
  Future<int> createTask(Task task) async {
    try {
      final db = await database;
      return await db.insert(
        tasksTable,
        task.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw Exception('Failed to create task: $e');
    }
  }

  /// Retrieves a task by ID.
  ///
  /// Returns the Task if found, otherwise null.
  Future<Task?> getTaskById(int id) async {
    try {
      final db = await database;
      final result = await db.query(
        tasksTable,
        where: '$taskIdColumn = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (result.isEmpty) return null;
      return Task.fromJson(result.first);
    } catch (e) {
      throw Exception('Failed to get task: $e');
    }
  }

  /// Retrieves all tasks for a specific user.
  ///
  /// Returns a list of tasks ordered by scheduled time.
  Future<List<Task>> getTasksByUserId(int userId) async {
    try {
      final db = await database;
      final result = await db.query(
        tasksTable,
        where: '$userIdTaskColumn = ?',
        whereArgs: [userId],
        orderBy: '$scheduledTimeColumn ASC',
      );

      return result.map((json) => Task.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to get user tasks: $e');
    }
  }

  /// Retrieves all incomplete tasks for a specific user.
  ///
  /// Returns a list of incomplete tasks ordered by scheduled time.
  Future<List<Task>> getIncompleteTasksByUserId(int userId) async {
    try {
      final db = await database;
      final result = await db.query(
        tasksTable,
        where: '$userIdTaskColumn = ? AND $isCompletedColumn = ?',
        whereArgs: [userId, 0],
        orderBy: '$scheduledTimeColumn ASC',
      );

      return result.map((json) => Task.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to get incomplete tasks: $e');
    }
  }

  /// Retrieves all tasks due within a specific time range.
  ///
  /// Returns tasks scheduled between [startTime] and [endTime].
  Future<List<Task>> getTasksByDateRange(
    int userId,
    DateTime startTime,
    DateTime endTime,
  ) async {
    try {
      final db = await database;
      final result = await db.query(
        tasksTable,
        where: '$userIdTaskColumn = ? AND $scheduledTimeColumn BETWEEN ? AND ?',
        whereArgs: [
          userId,
          startTime.toIso8601String(),
          endTime.toIso8601String(),
        ],
        orderBy: '$scheduledTimeColumn ASC',
      );

      return result.map((json) => Task.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to get tasks by date range: $e');
    }
  }

  /// Retrieves all overdue tasks for a specific user.
  ///
  /// Returns incomplete tasks that are past their scheduled time.
  Future<List<Task>> getOverdueTasks(int userId) async {
    try {
      final db = await database;
      final now = DateTime.now().toIso8601String();
      final result = await db.query(
        tasksTable,
        where:
            '$userIdTaskColumn = ? AND $scheduledTimeColumn < ? AND $isCompletedColumn = ?',
        whereArgs: [userId, now, 0],
        orderBy: '$scheduledTimeColumn ASC',
      );

      return result.map((json) => Task.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to get overdue tasks: $e');
    }
  }

  /// Updates an existing task.
  ///
  /// Returns true if update was successful, false otherwise.
  Future<bool> updateTask(Task task) async {
    try {
      final db = await database;
      final result = await db.update(
        tasksTable,
        task.copyWith(updatedAt: DateTime.now()).toJson(),
        where: '$taskIdColumn = ?',
        whereArgs: [task.id],
      );

      return result > 0;
    } catch (e) {
      throw Exception('Failed to update task: $e');
    }
  }

  /// Marks a task as completed.
  ///
  /// Returns true if update was successful, false otherwise.
  Future<bool> completeTask(int taskId) async {
    try {
      final db = await database;
      final result = await db.update(
        tasksTable,
        {
          isCompletedColumn: 1,
          taskUpdatedAtColumn: DateTime.now().toIso8601String(),
        },
        where: '$taskIdColumn = ?',
        whereArgs: [taskId],
      );

      return result > 0;
    } catch (e) {
      throw Exception('Failed to complete task: $e');
    }
  }

  /// Deletes a task.
  ///
  /// Returns true if deletion was successful, false otherwise.
  Future<bool> deleteTask(int id) async {
    try {
      final db = await database;
      final result = await db.delete(
        tasksTable,
        where: '$taskIdColumn = ?',
        whereArgs: [id],
      );

      return result > 0;
    } catch (e) {
      throw Exception('Failed to delete task: $e');
    }
  }

  /// Deletes all tasks for a specific user.
  ///
  /// Returns the number of deleted tasks.
  Future<int> deleteAllTasksByUserId(int userId) async {
    try {
      final db = await database;
      return await db.delete(
        tasksTable,
        where: '$userIdTaskColumn = ?',
        whereArgs: [userId],
      );
    } catch (e) {
      throw Exception('Failed to delete user tasks: $e');
    }
  }

  // ============ DATABASE OPERATIONS ============

  /// Closes the database connection.
  ///
  /// Should be called when the app is shutting down.
  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  /// Deletes the entire database.
  ///
  /// WARNING: This will delete all data. Use with caution.
  Future<void> deleteDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }

    final dbDir = await getApplicationDocumentsDirectory();
    final dbPath = join(dbDir.path, 'schedule_app.db');

    try {
      await File(dbPath).delete();
    } catch (e) {
      // File may not exist
    }
  }
}
