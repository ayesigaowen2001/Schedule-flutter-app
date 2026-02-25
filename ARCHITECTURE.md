# Architecture Documentation

## Overview

The Schedule App follows the **MVC (Model-View-Controller)** architecture pattern combined with GetX for state management. The application strictly adheres to SOLID principles and object-oriented design patterns.

## Architecture Layers

### 1. Models Layer (`lib/models/`)

Models represent the data entities in the application.

#### `User.dart`

- **Responsibility**: Represent user data
- **Features**:
  - Immutable design with copyWith pattern
  - JSON serialization/deserialization
  - Equality and hashCode implementation
  - Proper encapsulation

#### `Task.dart`

- **Responsibility**: Represent task/schedule data
- **Features**:
  - Priority levels (high, medium, low)
  - Status properties (isOverdue, isUpcoming, isDueToday)
  - JSON serialization
  - Immutable design

### 2. Services Layer (`lib/services/`)

Services handle business logic and data persistence without being aware of the UI.

#### `DatabaseService.dart`

- **Pattern**: Singleton
- **Responsibility**:
  - SQLite database operations
  - CRUD operations for users and tasks
  - Database initialization and migration
- **Key Methods**:
  - User operations: `createUser()`, `getUserById()`, `updateUser()`, `deleteUser()`
  - Task operations: `createTask()`, `getTaskById()`, `getOverdueTasks()`, etc.
  - Database management: `closeDatabase()`, `deleteDatabase()`

**Design Decisions**:

- Single database instance across app
- Transaction support for consistency
- Foreign key constraints for data integrity
- Indexed columns for performance

#### `TaskService.dart`

- **Pattern**: Service/Repository
- **Responsibility**:
  - Business logic for task operations
  - Task filtering and statistics
  - Acts as bridge between controllers and database
- **Key Responsibilities**:
  - Filter operations (by date, priority, completion)
  - Statistical calculations
  - Task lifecycle management

#### `NotificationService.dart`

- **Pattern**: Singleton
- **Responsibility**:
  - Local notification scheduling
  - Reminder management
  - Timezone handling
- **Features**:
  - Cross-platform notifications (Android/iOS)
  - Scheduled reminders
  - Notification lifecycle management

### 3. Controllers Layer (`lib/controllers/`)

Controllers manage application state and handle user interactions.

#### `AuthController.dart` (GetX)

- **Extends**: GetxController
- **Responsibility**:
  - User authentication
  - Session management
  - User preference persistence
- **Reactive Variables**:
  - `currentUser`: Observable user object
  - `isLoading`: Loading state
  - `errorMessage`: Error messaging
- **Methods**:
  - `register()`: New user registration
  - `login()`: User authentication
  - `logout()`: Clear user session
  - `updateProfile()`: Profile updates

#### `TaskController.dart` (GetX)

- **Extends**: GetxController
- **Responsibility**:
  - Task state management
  - Task CRUD operations
  - Task filtering and statistics
- **Reactive Variables**:
  - `tasks`: Observable task list
  - `incompleteTasks`: Incomplete tasks filter
  - Task statistics: `totalTasks`, `completedTasks`, etc.
- **Key Features**:
  - Computed properties (todaysTasks, upcomingTasks)
  - Automatic UI updates via observables
  - Error handling and loading states

### 4. Views Layer (`lib/views/`)

Views are stateful/stateless widgets that display UI and handle user interactions.

#### `LoginView.dart`

- **Type**: StatefulWidget
- **Responsibility**: User authentication UI
- **Features**:
  - Login and registration toggle
  - Form validation
  - Error display
  - Loading state feedback

#### `TaskListView.dart`

- **Type**: StatefulWidget
- **Responsibility**: Display and manage tasks
- **Features**:
  - Tabbed filtering (All, Today, Overdue, High Priority)
  - Task completion toggle
  - Task deletion
  - Navigation to add/edit screens
  - Statistics display

#### `AddEditTaskView.dart`

- **Type**: StatefulWidget
- **Responsibility**: Create and edit tasks
- **Features**:
  - Date and time pickers
  - Priority selection
  - Form validation
  - Support for both create and edit modes

### 5. Configuration Layer (`lib/config/`)

#### `theme.dart`

- **Responsibility**: Theme and styling
- **Contents**:
  - Color definitions (AppColors)
  - Light and dark themes
  - Theme mode controller
  - Material Design 3 configuration

**Color Scheme**:

- Primary: #503BD8 (Purple)
- Secondary: #7BE492 (Green)
- Accent: #7DF9F (Cyan)
- Semantic colors for success, error, warning

### 6. Utilities Layer (`lib/utils/`)

#### `constants.dart`

- Global constants
- Validation utilities
- Extension methods on built-in types
- String and DateTime helpers

## Design Patterns

### 1. Singleton Pattern

```dart
// DatabaseService and NotificationService
static final NotificationService _instance = NotificationService._internal();
factory NotificationService() => _instance;
```

### 2. Factory Method

```dart
// Model classes
factory User.fromJson(Map<String, dynamic> json) { ... }
Map<String, dynamic> toJson() { ... }
```

### 3. Observable Pattern (GetX)

```dart
final currentUser = Rxn<User>();
final tasks = <Task>[].obs;
final isLoading = false.obs;
```

### 4. Repository Pattern

```dart
// Services act as repositories
final user = await DatabaseService().getUserById(userId);
```

## SOLID Principles Implementation

### Single Responsibility Principle

- Each class has one reason to change
- DatabaseService handles only DB operations
- TaskService handles only task business logic
- Controllers manage only state

### Open/Closed Principle

- Can extend models with copyWith patterns
- Services can be extended without modification
- Theme customization without code changes

### Liskov Substitution Principle

- GetX controllers can be substituted
- Different services can replace each other

### Interface Segregation Principle

- Models have focused interfaces
- Services expose only needed methods
- Controllers expose needed reactive variables

### Dependency Inversion Principle

- Controllers depend on services, not database directly
- Views depend on controllers, not services
- GetX dependency injection for loose coupling

## Data Flow

### User Registration Flow

```
User Input → LoginView → AuthController.register()
→ DatabaseService.createUser() → User Created
→ UI Update (via Rxn<User>) → Navigate to Tasks
```

### Task Creation Flow

```
User Input → AddEditTaskView → TaskController.createTask()
→ TaskService.createTask() → DatabaseService.createTask()
→ NotificationService.scheduleTaskReminder() → Task Saved
→ UI Update (via Observable) → TaskListView Refreshes
```

## State Management

### GetX Benefits Used

1. **Reactive Variables**: Automatic UI updates
2. **GetPages**: Easy navigation with type-safe routing
3. **Bindings**: Dependency injection
4. **Snackbars/Dialogs**: Built-in UI feedback
5. **Computed Properties**: Derived state without extra variables

### Controller Lifecycle

```
onInit() → Initialize data → Update UI → onClose() → Cleanup
```

## Database Schema

### Users Table

- id (PRIMARY KEY)
- name
- email (UNIQUE)
- password (hashed)
- createdAt
- updatedAt

### Tasks Table

- id (PRIMARY KEY)
- userId (FOREIGN KEY → users.id)
- title
- description
- scheduledTime
- isCompleted
- priority
- createdAt
- updatedAt

**Indexes**: userId, scheduledTime for performance

## Error Handling Strategy

1. **Try-Catch Blocks**: All service methods wrapped
2. **User Feedback**: Snackbars for errors
3. **Validation**: Input validation before submission
4. **Default Values**: Safe defaults for optional fields
5. **Error Propagation**: Clear error messages to UI

## Performance Considerations

1. **Database Indexing**: Faster queries for common filters
2. **Lazy Loading**: Tasks loaded on demand
3. **Immutable Models**: Efficient state updates
4. **Reactive Variables**: Only affected widgets rebuild
5. **Connection Pooling**: Single database instance

## Security Considerations

1. **LocalDatabase**: Sensitive data never sent to server
2. **Input Validation**: Prevent injection attacks
3. **Session Management**: User session persistence
4. **Password Hashing**: (TODO: Implement bcrypt)
5. **Foreign Key Constraints**: Data integrity

## Future Enhancements

1. **Backend Integration**: Frappe API support
2. **Cloud Sync**: Backup and sync across devices
3. **Recurring Tasks**: Task repetition patterns
4. **Collaboration**: Share tasks with other users
5. **Advanced Analytics**: Task completion trends
6. **Subtasks**: Break down complex tasks
7. **Categories/Tags**: Better task organization
8. **Search**: Full-text search across tasks
9. **Export**: PDF, CSV export functionality
10. **Voice Input**: Voice-to-text task creation

## Testing Strategy

### Unit Tests

- Model serialization/deserialization
- Service business logic
- Controller methods (mock DatabaseService)

### Widget Tests

- View rendering
- User interaction handling
- Navigation flow

### Integration Tests

- End-to-end user flows
- Database operations
- Notification scheduling

## Deployment Considerations

1. **Release Builds**: Strip debug info
2. **ProGuard**: Obfuscation for Android
3. **App Signing**: Signed APK/IPA
4. **Version Management**: Semantic versioning
5. **Analytics**: Track user behavior
6. **Crash Reporting**: Error tracking
