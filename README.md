# PaperBank KICT

PaperBank KICT is a Flutter mobile application for organising past examination papers used by KICT students. The project follows Topic 18: Past Paper Bank.

The app provides a Papers section and an About section. Paper entries include course code, year, semester, paper type, location or contact, answer availability and favourite status.

## Features

- Bottom navigation between Papers and About
- About screen with app and developer information
- Empty-state screen for empty or unmatched paper lists
- Add, edit, delete and favourite paper data support through the shared project model
- Local saving and loading of paper records with `shared_preferences`
- Course, year and paper-type filtering as implemented by the team list screen

## Team

| Name | Matric number | Responsibility |
|---|---|---|
| Farhana Huda Binti Farid | 2315264 | List screen, search, course/year filters, paper type filter and sorting |
| Farah Syamimi Binti Kharduddin | 2316530 | Past paper model, sample papers, add/edit form and validation |
| Nur Naqiyyah Murshidah Binti Ahmad Wudan Nadzran | 2310030 | Detail screen, delete confirmation, answer badge and favourites |
| Nur Dayana Binti Ramlan | 2314096 | Bottom navigation, About screen, local storage, empty state and README |

## PastPaper model

Each paper is represented by:

- `id`
- `course`
- `year`
- `semester`
- `paperType`
- `location`
- `hasAnswer`
- `isFavourite`

## Storage

The `PaperStorage` service saves the complete paper list as JSON in `shared_preferences` under the `past_papers` key.

`load()` returns the stored papers. `save()` writes the complete list whenever it changes. The service also restores the five Farah-provided sample papers when no saved paper list exists.

Shared preferences stores data locally on the device. It does not upload files or synchronise records between devices.

## Empty state

The reusable `EmptyState` widget shows the icon, title, message and optional action button. It is used for:

- No papers available
- No papers matching search or filters

The Clear filters button should be connected to the list screen's filter-reset function.

## Technologies

- Flutter
- Dart
- `shared_preferences`
- `flutter_test`

## Getting started

Requirements:

- Flutter SDK
- Dart SDK
- Android Studio or VS Code

Install dependencies:

```bash
flutter pub get
```

Run the app:

```bash
flutter run
```

Analyse and test:

```bash
flutter analyze
flutter test
```

## Testing persistence

1. Start the app.
2. Add or edit a paper.
3. Fully stop the app.
4. Run the app again.
5. Confirm that the changed paper remains.
