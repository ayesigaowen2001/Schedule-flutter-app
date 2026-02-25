# Schedule App - TO-DO Manager

A feature-rich Flutter application for managing tasks and schedules. Users can create schedules for any period, add tasks with specific times, and receive reminders. The app supports CRUD operations on tasks, multiple themes, and uses SQLite for local data storage.

## Features

### Core Functionality

- **User Authentication**: Register and login with email/password
- **Task Management**: Create, read, update, and delete tasks
- **Scheduling**: Set tasks for specific dates and times
- **Task Completion**: Mark tasks as complete or incomplete
- **Reminders**: Get notifications for upcoming tasks (configurable before task time)
- **Task Filtering**: View tasks by date, priority, or completion status

### Advanced Features

- **Three Theme Modes**: Light, Dark, and System Default (with custom colors: #503BD8, #7BE492, #7DF9F)
- **Priority Levels**: High, Medium, and Low priority task categorization
- **Task Statistics**: View total, completed, incomplete, and overdue task counts
- **Overdue Detection**: Automatic identification of overdue tasks
- **Responsive UI**: Beautiful Material Design 3 interface
- **Local Database**: SQLite for secure offline data storage

## Project Architecture

The app follows the **MVC (Model-View-Controller)** architecture with SOLID principles:

```
lib/
├── models/
│   ├── task.dart              # Task data model
│   └── user.dart              # User data model
│
├── services/
│   ├── database_service.dart   # SQLite database operations
│   ├── task_service.dart       # Task business logic
│   └── notification_service.dart# Local notifications & reminders
│
├── controllers/
│   ├── auth_controller.dart    # Authentication logic (GetX)
│   └── task_controller.dart    # Task state management (GetX)
│
├── views/
│   ├── login_view.dart         # Login/Registration screen
│   ├── task_list_view.dart     # Task list with filters
│   └── add_edit_task_view.dart # Add/edit task screen
│
├── config/
│   └── theme.dart              # Theme configuration & colors
│
├── utils/                      # Utility functions (future)
│
└── main.dart                   # App entry point with routing
```

### Design Patterns Used

1. **Singleton Pattern**: DatabaseService and NotificationService ensure single instance
2. **Repository Pattern**: Services act as repositories for database operations
3. **Controller Pattern**: GetX controllers manage app state
4. **Factory Method**: Model classes have `fromJson()` factory constructors
5. **Observer Pattern**: GetX reactive variables for automatic UI updates

## Technology Stack

### Framework & UI

- **Flutter**: Cross-platform mobile development framework
- **Material Design 3**: Modern UI components and design language

### State Management

- **GetX (get)**: Reactive state management and routing
- **Shared Preferences**: User preference persistence

### Database & Storage

- **SQLite (sqflite)**: Local relational database
- **path_provider**: Cross-platform file path access

### Notifications

- **flutter_local_notifications**: Local notification system
- **timezone**: Timezone support for scheduled notifications

### Utilities

- **intl**: Internationalization and date/time formatting

## Installation & Setup

### Prerequisites

- Flutter SDK (3.10.7 or higher)
- Dart SDK
- Android Studio or Xcode (for emulator/device testing)

### Steps

1. **Clone/Extract the project**

   ```bash
   cd schedule_app
   ```

2. **Get dependencies**

   ```bash
   flutter pub get
   ```

3. **Run the app**

   ```bash
   flutter run
   ```

4. **Build for release**

   ```bash
   # Android
   flutter build apk --release

   # iOS
   flutter build ios --release
   ```

## Usage

### Registration & Login

1. Open the app and go to the login screen
2. Tap "Register" to create a new account
3. Fill in your name, email, and password
4. Login with your credentials

### Creating Tasks

1. From the task list screen, tap the **+** button
2. Enter task title and description
3. Select date and time for the task
4. Choose priority level (Low, Medium, High)
5. Tap "Create Task"

### Managing Tasks

- **Mark Complete**: Tap the checkbox next to a task
- **Edit Task**: Tap the three-dot menu and select "Edit"
- **Delete Task**: Tap the three-dot menu and select "Delete"
- **View by Filter**: Use tabs to filter by All, Today, Overdue, or High Priority

### Notifications

- Tasks will notify you 15 minutes before scheduled time
- Swipe away or tap notifications to dismiss
- Notifications can be customized in the code

##
