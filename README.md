# Recallify

A Flutter app for creating and studying flashcards, with per-user cloud authentication and fast local storage. Built as an academic project with production-style architecture: clean state management, offline-first data, and proper auth flows.

## Features

- **Email/password authentication** — sign up, log in, and password reset via Firebase Auth
- **Per-user flashcard decks** — each account's cards are stored in an isolated local Hive box, keyed by UID
- **Create, edit, and delete flashcards** — with category tagging and swipe-to-delete
- **Study mode** — 3D flip-card animation between question and answer, with progress tracking and previous/next navigation
- **Manage mode** — browse, edit, and organize the full deck
- **Form validation** — live email/password validation with a password strength meter on sign up
- **Branded splash screen** — shown while auth state and the user's deck are loading

## Tech stack

| Layer | Choice |
|---|---|
| Framework | Flutter (Material 3) |
| State management | Riverpod 2.x (`AsyncNotifier`, `StreamProvider`, `FutureProvider`) |
| Auth | Firebase Authentication |
| Local storage | Hive (per-user boxes) |
| Language | Dart |

## Architecture

```
lib/
├── main.dart                 # App entry point, theme, Firebase/Hive init
├── models/
│   ├── flashcard.dart         # Hive data model
│   └── flashcard.g.dart       # Generated Hive type adapter
├── providers/
│   ├── auth_provider.dart     # authServiceProvider, authStateProvider
│   └── flashcard_provider.dart# Per-user box + flashcard CRUD state
├── services/
│   └── auth_service.dart      # Firebase Auth wrapper + friendly error mapping
├── screens/
│   ├── auth_gate.dart         # Routes between Login and HomeShell by auth state
│   ├── splash_screen.dart     # Branded loading screen
│   ├── login_screen.dart
│   ├── signup_screen.dart
│   ├── home_screen.dart       # Bottom-nav shell (Study / Manage)
│   ├── study_screen.dart
│   ├── manage_screen.dart
│   └── add_edit_screen.dart
├── widgets/
│   └── flip_card_widget.dart  # Reusable 3D flip animation
└── utils/
    └── validators.dart        # Shared form validation + error messages
```

**Design notes:**
- `currentUserBoxProvider` resolves the signed-in user's UID directly from `authStateProvider` rather than relying on a manually-scoped `ProviderScope` override — this keeps every provider usable from any screen, including ones reached via `Navigator.push`.
- `flashcardProvider` is an `AsyncNotifier`, so the UI can distinguish "box still opening" from "empty deck" from "load failed."
- The auth stream uses `userChanges()` instead of `authStateChanges()` so profile updates (like the display name set right after sign up) are reflected without an extra manual refresh.

## Getting started

### Prerequisites
- Flutter SDK (stable channel)
- A Firebase project with **Email/Password** sign-in enabled

### Setup

```bash
git clone <your-repo-url>
cd flashcard_quiz
flutter pub get
```

Connect Firebase:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

This generates `lib/firebase_options.dart`. Then in `main.dart`, swap:

```dart
await Firebase.initializeApp();
```

for:

```dart
await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
```

If you add or change fields on the `Flashcard` model, regenerate the Hive adapter:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Run

```bash
flutter run
```

## Known limitations

- Flashcard data is stored locally per device (Hive) — it does not sync across devices. Firestore sync could be added later using the same per-user scoping pattern as the auth box.
- No password complexity requirements are enforced server-side beyond Firebase's own minimum; client-side validation (`validators.dart`) enforces the stronger rules shown in the UI.

## Author

Laiba — BS Software Engineering, Superior University, Sargodha (2023–2027)
