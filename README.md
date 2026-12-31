# TaskFlow - Professional Task Management App

A cross-platform task management application designed specifically for jewellery industry sales teams. Built with Flutter for iOS, Android, Windows, and macOS.

## Features

### For Managers (Sales Managers)
- **Task Assignment**: Assign tasks to any staff member with priority, due dates, and checklists
- **Real-time Notifications**: Get instant notifications when tasks are completed or checklists are finished
- **Team Dashboard**: Overview of all team tasks with statistics (pending, in-progress, completed, overdue)
- **Staff Management**: Add, edit, and manage team members
- **Task Tracking**: View all assigned tasks with filtering and sorting options

### For Staff (Sales Executives)
- **My Tasks**: View all assigned tasks organized by status
- **Checklists**: Break down tasks into actionable checklist items
- **Progress Tracking**: Visual progress indicators for task completion
- **Notifications**: Receive task assignments and updates instantly
- **Task Details**: View complete task information including timeline, due dates, and notes

### Cross-Platform Support
- ✅ iOS (iPhone, iPad)
- ✅ Android (Phone, Tablet)
- ✅ Windows (Desktop)
- ✅ macOS (Desktop)
- ✅ Web (Browser)

## Tech Stack

- **Framework**: Flutter 3.x
- **State Management**: Riverpod 2.x
- **Local Storage**: Hive (NoSQL) + SharedPreferences
- **Networking**: HTTP package
- **Notifications**: Flutter Local Notifications + Firebase Cloud Messaging
- **Serialization**: Freezed + JSON Serializable
- **Navigation**: GoRouter
- **Architecture**: Clean Architecture with Repository Pattern

## Project Structure

```
lib/
├── constants/          # App constants, theme, colors
├── models/            # Data models (User, Task, Notification)
├── providers/         # Riverpod state management
├── screens/           # UI screens
├── services/          # Business logic services
├── widgets/           # Reusable UI components
├── utils/             # Helper functions
└── main.dart          # App entry point
```

## Getting Started

### Prerequisites
- Flutter SDK 3.2.0 or higher
- Dart 3.2.0 or higher
- Android Studio / VS Code
- Xcode (for iOS development)
- Visual Studio (for Windows development)

### Installation

1. **Clone the repository**
```bash
git clone <repository-url>
cd taskflow
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Generate code** (for Freezed, Hive, Riverpod)
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

4. **Run the app**
```bash
# For mobile
flutter run

# For desktop
flutter run -d windows
flutter run -d macos

# For web
flutter run -d chrome
```

### Build for Production

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release

# Windows
flutter build windows --release

# macOS
flutter build macos --release

# Web
flutter build web --release
```

## Configuration

### Environment Variables
Create a `.env` file in the root directory:
```
API_BASE_URL=https://api.yourdomain.com/v1
FIREBASE_PROJECT_ID=your-project-id
```

### Firebase Setup (for Push Notifications)
1. Create a Firebase project
2. Add Android/iOS apps
3. Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
4. Place in respective platform folders
5. Enable Cloud Messaging in Firebase Console

## Key Features Implementation

### Task Assignment Flow
1. Manager creates task with assignee, priority, due date, checklist
2. Task saved locally and synced to server
3. Push notification sent to assignee
4. Assignee sees task in "Pending" tab
5. Assignee starts task → moves to "In Progress"
6. Assignee completes checklist items
7. Assignee marks task complete
8. Manager receives completion notification

### Notification Types
- **Task Assigned**: New task assigned to staff
- **Task Completed**: Staff completed a task (manager gets notified)
- **Checklist Completed**: All checklist items done (manager gets notified)
- **Task Overdue**: Task past due date
- **Task Due Soon**: Task due within 3 days

### Data Persistence
- **Hive**: Local database for Users, Tasks, Notifications
- **SharedPreferences**: Settings, auth tokens, preferences
- **Auto-sync**: Background sync every 15 minutes (configurable)

## Customization

### Theme Colors (Jewellery Industry Theme)
- Primary: Deep Blue (#1E3A8A) - Trust & Professionalism
- Secondary: Emerald (#059669) - Growth & Success
- Accent: Gold/Amber (#D97706) - Luxury & Premium

### Adding New Languages
1. Add language code to `settings_screen.dart`
2. Create ARB files in `lib/l10n/`
3. Run `flutter gen-l10n`

## Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Credits

**Made by Prince** ❤️

Built for jewellery industry sales teams to streamline task management and improve team productivity.

---

## Support

For issues and feature requests, please create an issue in the repository.

## Roadmap

- [ ] Offline-first architecture with conflict resolution
- [ ] Task comments and collaboration
- [ ] File attachments support
- [ ] Calendar integration
- [ ] Advanced reporting and analytics
- [ ] Role-based permissions
- [ ] Multi-language support
- [ ] Dark mode improvements
- [ ] Biometric authentication
- [ ] Widget support for quick task view