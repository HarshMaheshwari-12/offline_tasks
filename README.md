# offline_tasks - Flutter

Offline-first task manager using sqflite for local storage and Firebase Firestore for cloud sync.

Features:
- Auth: Firebase Email/Password
- Local storage: sqflite
- Offline CRUD for tasks with attachment support
- Automatic sync when online + manual Pull-to-refresh
- Conflict detection and user-driven resolution
- Sync status indicators, offline banner, and pull-to-refresh

Setup:
1. Clone project.
2. Add Firebase project and download platform config files:
    - Put google-services.json into android/app/
    - Put GoogleService-Info.plist into ios/Runner/
3. Run `flutter pub get`.
4. Run the app on device/emulator.
5. Register with email/password and try offline flows.

Notes:
- Firestore structure: users/{uid}/tasks/{taskId}
- Attachment upload uses Firebase Storage — stub included; implement if needed.

