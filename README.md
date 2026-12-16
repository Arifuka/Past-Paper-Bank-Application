# PaperBank KICT

PaperBank KICT is a Flutter mobile app for KICT students to organise and find past examination papers. It was developed for Mobile Development Section 2

## Features
| Feature | Status |
|---|---|
| Browse past papers by course and year | Implemented |
| Search papers | Implemented |
| Filter by course, year, and paper type together | Implemented |
| Add and edit paper details with form validation | Implemented |
| View paper details and answer availability | Implemented |
| Delete a paper with confirmation | Implemented |
| Save and load paper records on the device | Implemented with `shared_preferences` |
| Attach, preview, and download a paper file | Implemented for PDF and image files |
| About screen and bottom navigation | Implemented |
| Helpful empty states for an empty list and no matches | Implemented |

### Extension checklist
| Extension | Requirement | Status |
|---|---|---|
| E1 | Favourite/pin papers and filter to favourites only | Partially implemented: favourite toggle is available; favourites-only filtering remains to be verified/finished |
| E2 | Sort by course name or newest | Implemented |
| E7 | Friendly empty state when there are no papers or no search/filter matches | Implemented, including clear-filters/add-paper actions |

## Team contributions
| Team member | Matric number | Contribution |
|---|---:|---|
| Farhana Huda Binti Farid | 2315264 | Papers list, search, course/year/type filters, sorting |
| Farah Syamimi Binti Kharduddin | 2316530 | `PastPaper` model, sample papers, add/edit form, validation |
| Nur Naqiyyah Murshidah Binti Ahmad Wudan Nadzran | 2310030 | Paper detail screen, delete confirmation, answer badge, favourites |
| Nur Dayana Binti Ramlan | 2314096 | Bottom navigation, About screen, local persistence, E7 empty state, README |

## Paper data
Each paper record contains an ID, course code, year, semester, paper type, location/contact, answer availability, favourite status, and an optional local file path.

Paper records are stored as JSON using `shared_preferences`. Attached PDF/image files are copied into the app's local documents directory; the app stores their paths with the corresponding paper record. This is local storage and does not synchronise records or files across devices.

## Requirements
- Flutter SDK installed and available on `PATH`
- An Android emulator/device or another Flutter-supported device

## Run the app
Open a terminal in the project root (the folder containing `pubspec.yaml`) and run:

```bash
flutter pub get
flutter run
```

To see available devices and choose one:

```bash
flutter devices
flutter run -d <device-id>
```

Replace `<device-id>` with the ID printed by `flutter devices`.

## Analyze and test
Run these commands from the project root:

```bash
flutter analyze
flutter test
```

## Persistence smoke test
1. Run the app and add or edit a paper.
2. Stop the app completely.
3. Run it again with `flutter run`.
4. Confirm the paper record and its saved details are still present.
