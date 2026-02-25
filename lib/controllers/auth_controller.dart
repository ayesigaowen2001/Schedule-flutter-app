import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/database_service.dart';

/// Authentication controller managing user login and registration.
///
/// This controller follows the MVC architecture and implements reactive
/// state management using GetX. It handles all user authentication logic
/// and maintains the current user state throughout the application.
class AuthController extends GetxController {
  final DatabaseService _databaseService = DatabaseService();
  late SharedPreferences _prefs;

  // Observable properties for reactive updates
  final currentUser = Rxn<User>();
  final isLoading = false.obs;
  final errorMessage = Rxn<String>();

  // Private constants
  static const String _userIdKey = 'user_id';

  @override
  void onInit() {
    super.onInit();
    _initializeSharedPreferences();
  }

  /// Initializes SharedPreferences instance.
  ///
  /// Called on controller initialization to set up persistent storage.
  Future<void> _initializeSharedPreferences() async {
    _prefs = await SharedPreferences.getInstance();
    _restoreUser();
  }

  /// Restores user from SharedPreferences if available.
  ///
  /// Useful for maintaining user session across app restarts.
  Future<void> _restoreUser() async {
    try {
      final userId = _prefs.getInt(_userIdKey);
      if (userId != null) {
        final user = await _databaseService.getUserById(userId);
        if (user != null) {
          currentUser.value = user;
        }
      }
    } catch (e) {
      _setError('Failed to restore user session: $e');
    }
  }

  /// Registers a new user with the provided credentials.
  ///
  /// Parameters:
  /// - [name]: Full name of the user
  /// - [email]: Email address (must be unique)
  /// - [password]: Password (should be hashed before storing)
  ///
  /// Returns true if registration is successful, false otherwise.
  /// Sets [errorMessage] if registration fails.
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      // Validate inputs
      if (name.isEmpty || email.isEmpty || password.isEmpty) {
        _setError('All fields are required');
        return false;
      }

      if (!_isValidEmail(email)) {
        _setError('Invalid email format');
        return false;
      }

      if (password.length < 6) {
        _setError('Password must be at least 6 characters');
        return false;
      }

      // Check if email already exists
      final existingUser = await _databaseService.getUserByEmail(email);
      if (existingUser != null) {
        _setError('Email already registered');
        return false;
      }

      // Create new user (in production, hash the password)
      // TODO: Implement proper password hashing using bcrypt or similar
      final newUser = User(
        name: name,
        email: email,
        password: password, // TODO: Hash password before storing
      );

      final userId = await _databaseService.createUser(newUser);
      final createdUser = await _databaseService.getUserById(userId);

      if (createdUser != null) {
        currentUser.value = createdUser;
        await _prefs.setInt(_userIdKey, userId);
        isLoading.value = false;
        return true;
      }

      _setError('Failed to create user');
      return false;
    } catch (e) {
      _setError('Registration failed: $e');
      return false;
    }
  }

  /// Logs in a user with the provided credentials.
  ///
  /// Parameters:
  /// - [email]: User's email address
  /// - [password]: User's password
  ///
  /// Returns true if login is successful, false otherwise.
  /// Sets [errorMessage] if login fails.
  Future<bool> login({required String email, required String password}) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      // Validate inputs
      if (email.isEmpty || password.isEmpty) {
        _setError('Email and password are required');
        return false;
      }

      // Fetch user from database
      final user = await _databaseService.getUserByEmail(email);

      if (user == null) {
        _setError('User not found');
        return false;
      }

      // TODO: Implement proper password verification using bcrypt
      // For now, doing plain text comparison (NOT RECOMMENDED FOR PRODUCTION)
      if (user.password != password) {
        _setError('Invalid password');
        return false;
      }

      currentUser.value = user;
      await _prefs.setInt(_userIdKey, user.id!);
      isLoading.value = false;
      return true;
    } catch (e) {
      _setError('Login failed: $e');
      return false;
    }
  }

  /// Logs out the current user.
  ///
  /// Clears the user session and removes stored user ID.
  Future<void> logout() async {
    try {
      currentUser.value = null;
      await _prefs.remove(_userIdKey);
      errorMessage.value = null;
    } catch (e) {
      _setError('Logout failed: $e');
    }
  }

  /// Updates the current user's profile information.
  ///
  /// Parameters:
  /// - [name]: New name (optional)
  /// - [email]: New email (optional)
  ///
  /// Returns true if update is successful, false otherwise.
  Future<bool> updateProfile({String? name, String? email}) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      if (currentUser.value == null) {
        _setError('No user logged in');
        return false;
      }

      final updatedUser = currentUser.value!.copyWith(
        name: name ?? currentUser.value!.name,
        email: email ?? currentUser.value!.email,
        updatedAt: DateTime.now(),
      );

      final success = await _databaseService.updateUser(updatedUser);

      if (success) {
        currentUser.value = updatedUser;
        isLoading.value = false;
        return true;
      }

      _setError('Failed to update profile');
      return false;
    } catch (e) {
      _setError('Profile update failed: $e');
      return false;
    }
  }

  /// Checks if user is currently authenticated.
  ///
  /// Returns true if a user is logged in, false otherwise.
  bool get isLoggedIn => currentUser.value != null;

  /// Gets the current user's ID.
  ///
  /// Returns the ID if user is logged in, null otherwise.
  int? get userId => currentUser.value?.id;

  /// Validates email format using a simple regex.
  ///
  /// Returns true if email format is valid, false otherwise.
  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  /// Sets the error message and stops loading.
  ///
  /// Internal helper method for consistent error handling.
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
