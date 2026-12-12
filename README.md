# Notice 101

Notice 101 is a notice board mobile application built with Flutter & Dart for students to stay updated with school notices.

## Features
- **Notice Board Screen**: Displays notices sorted chronologically with category icons, relative timestamps, and unread indicators.
- **In-Place Card Expansion**: Tapping a notice expands it in-place to show full text details without leaving the screen, marking it as read instantly.
- **Optimistic State Updates & Fail-Safe Rollback**: Notice status updates optimistically for a responsive user experience. If a background save operation fails, state rolls back gracefully with a retry snackbar action.
- **Unread Count & Filter Chips**: Instant filter chips for All, Unread, Exams, Classes, and General notices with real-time unread badge counts.
- **Local Storage Persistence**: Notice read state is stored locally using SharedPreferences to survive app restarts.
- **Skeleton & Empty & Error States**: Displays pulsing skeleton loading placeholders during initial loading (5-second mock delay), responsive empty views for empty/caught-up states, and error handling with a retry action.
- **Localization**: Full English and Bangla language support using easy_localization with instant language toggle.
- **Light & Dark Theme**: Custom Material 3 theme matching the required color palette (#0891B2, #E6F6FA, #0F2530, #E5484D).

## Tech Stack & Architecture
- **Framework**: Flutter (Dart 3)
- **State Management**: flutter_riverpod & riverpod_annotation
- **Routing**: go_router
- **Networking**: dio with custom MockNoticesAdapter
- **Code Generation**: freezed & json_serializable
- **Localization**: easy_localization
- **Persistence**: shared_preferences
- **Feature-first Architecture**: `features/notices/{data, domain, presentation}`

## How to Run

1. Clone the repository.
2. Fetch dependencies and run code generation:
   ```bash
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs
   ```
3. Analyze and test the project:
   ```bash
   flutter analyze
   flutter test
   ```
4. Launch the application:
   ```bash
   flutter run
   ```

## Key Decisions
- **Feature-first Layering**: Clean separation between Data (DTOs, Repository Implementation, API), Domain (Models, Filters, Interfaces), and Presentation (Screen, Controller, Widgets).
- **Riverpod State Notation**: Used `AsyncNotifier` in `NoticesController` for clean state transitions between loading, data, and error.
- **Semantics & Accessibility**: Cards and unread badges use semantic labels and accessibility roles.

## What Was Cut
- Real backend backend endpoints (used Dio Mock Adapter with JSON assets).
- Complex push notification background services.

## Future Improvements
- Add search functionality across notice titles and bodies.
- Push notification integration for new urgent notices.
- Swipe gestures for archiving notices.

