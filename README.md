# Fair Share

**Spin the wheel. Share the chores.**

Fair Share is a Flutter app that helps roommates split household chores without arguments. Add your roommates, add chores worth points, and spin an animated wheel to pick who does what. Finish a chore to earn points, climb the leaderboard, and level up your pet.

- **Repository:** https://github.com/purvick/CS-1635--MPX-Roomate-Chore-App-Fair-Share-.git 

## App pitch

Chore splitting usually ends in "I did it last time." Fair Share lets a wheel decide, so nobody argues. Every completed chore earns points, the leaderboard shows who is pulling their weight, and each roommate has a pet that evolves from an egg to a dragon as their points grow. 

### Features

- **Roommates and chores:** add and remove both, with a confirmation dialog and an Undo snackbar.
- **Spin the wheel:** an animated wheel picks a roommate. It avoids picking the same person twice in a row for the same chore.
- **Chore status:** assigned chores are **Not done** or **In progress**. Toggle with the play/pause button, or swipe right to complete.
- **Points and leaderboard:** completing a chore awards its points, with trophy badges for the top three.
- **Pets:** Egg, Chick (10 pts), Kitten (20), Fox (50), Lion (100), Dragon (200).
- **Motivational quote:** completing a chore fetches a quote from a public API, with an offline fallback.

### Advanced features
| **Animation** | The wheel spins with an `AnimationController` and an ease-out curve, and lands exactly on the pre-picked roommate. |
| **Hardware** | A click for every slice that passes the pointer, a heavy impact when the wheel lands, and a medium impact on completion. |
| **Gesture** | Swipe right to complete a chore, swipe left to remove a chore or roommate, long-press to remove a roommate. |

### Screenshots
refer to the screenshot folder 

## API and services used

### ZenQuotes API (public REST)

- Endpoint: `GET https://zenquotes.io/api/random`
- No API key is required.
- Used in `lib/services/quote_service.dart` after a chore is completed.
- The JSON body is parsed in a background isolate with `compute()`.

Inspirational quotes provided by [ZenQuotes API](https://zenquotes.io/).

## MVVM architecture

| Layer | Files | Responsibility |
|---|---|---|
| **Models** | `models/chore.dart`, `models/member.dart` | Plain data classes with `copyWith`, `fromJson` and `toJson`. No logic. |
| **ViewModel** | `viewmodels/chore_viewmodel.dart` | Business logic and async orchestration. Exposes an immutable `ChoreState` (status, chores, members, error) whose lists are `List.unmodifiable`. |
| **Views** | `views/*.dart` | Declarative widgets bound to `ChoreState` with Provider. They only call ViewModel commands and never mutate state. |
| **Services** | `services/*.dart` | Storage and network access, injected into the ViewModel so tests can replace them. |

### Project structure

```
lib/
  main.dart
  models/        chore.dart, member.dart
  services/      quote_service.dart, storage_service.dart
  viewmodels/    chore_viewmodel.dart
  views/         home_view.dart, chore_list_body.dart,
                 leaderboard_view.dart, wheel_view.dart
test/            chore_list_body_test.dart, chore_viewmodel_test.dart
assets/icon/     app icon and splash source images
```

## Build instructions

### Requirements

- Flutter SDK with Dart `^3.13.7` (check with `flutter --version`)
- An Android emulator or device. iOS requires a Mac with Xcode.
- Internet on first launch so Google Fonts can download (they are cached afterward).

### Run

```bash
git clone https://github.com/purvick/CS-1635--MPX-Roomate-Chore-App-Fair-Share-.git
cd CS-1635--MPX-Roomate-Chore-App-Fair-Share-
flutter pub get
flutter run
```

### Tests and analysis

```bash
flutter analyze
flutter test
```

## Dependencies

| Package | Purpose |
|---|---|
| `provider` | State management (MVVM binding) |
| `http` | ZenQuotes API requests |
| `shared_preferences` | Local persistence |
| `google_fonts` | Fredoka and Nunito fonts |
| `cupertino_icons` | iOS-style icons |
| `flutter_launcher_icons` (dev) | App icon generation |
| `flutter_native_splash` (dev) | Launch screen generation |
| `flutter_lints` (dev) | Lint rules |

## Testing

- **Widget tests:** loading spinner, empty message, error message with Retry, chore title and points, and the remove button.
- **ViewModel unit tests:** removing a roommate moves open chores, persistence on save, undo, unknown ids ignored, state lists are unmodifiable, and removing a chore with undo. Tests use an in-memory `FakeStorage`.

**Author:** `<Purvi Chandra Kumar >`, University of Pittsburgh, Fall 2026