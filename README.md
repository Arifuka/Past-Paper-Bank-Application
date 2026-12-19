# PaperBank KICT — CSCI 4311 Group Project
Section 2 · Group Mindset · Topic 18 — Past Paper Bank

PaperBank KICT is a Flutter mobile app for KICT students to organise and find past examination papers. Our twist: two dropdowns (course, year) and paper type chips sit above the list and stack on the same filter, so a user can narrow the list three ways at once.

## Members
1. Farhana Huda Binti Farid (2315264) — built: papers list, search, course / year / type filters, sorting (E2)
2. Farah Syamimi Binti Kharduddin (2316530) — built: `PastPaper` model, sample papers, add / edit form, validation
3. Nur Naqiyyah Murshidah Binti Ahmad Wudan Nadzran (2310030) — built: paper detail screen, delete confirmation, answer badge, favourites (E1)
4. Nur Dayana Binti Ramlan (2314096) — built: bottom navigation, About screen, local persistence, E7 empty state, README

## How to run it
Requirements: Flutter SDK on your `PATH`, and an Android emulator/device or another Flutter-supported device.

Open a terminal in the project root (the folder containing `pubspec.yaml`) and run:

```bash
flutter pub get
flutter run
```

To choose a device:

```bash
flutter devices
flutter run -d <device-id>
```

Replace `<device-id>` with the ID printed by `flutter devices`.

To analyze and test:

```bash
flutter analyze
flutter test
```

## Demo videos (unlisted — total ~15 min)
Link: https://youtu.be/EokyEXTnyNQ
| Member | Demonstrates | 
|---|---|---|
| Farhana Huda | papers list, search, course / year / type filters (twist), sorting (E2) |
| Farah Syamimi | add / edit form + validation |
| Nur Naqiyyah Murshidah | detail screen, delete with confirm, answer badge, favourites (E1) |
| Nur Dayana | bottom navigation, About screen, restart test, empty states (E7) |

## AI declaration
Link: https://drive.google.com/drive/folders/13hv3OJ63P0mBLCwgoRdgQz3iJCI2ys58?usp=sharing

## Features checklist
Core spec:
- [x] 1. Four screens — list, detail, add/edit form, About
- [x] 2. One model class with 5+ fields (`PastPaper`)
- [x] 3. Full CRUD — add, read, edit, delete with confirm dialog
- [x] 4. Data survives a restart (`shared_preferences`)
- [x] 5. Search / filter on the list
- [x] 6. Form validation — at least 2 rules
- [x] 7. One custom widget reused in 2 places (answer badge)

Extensions (required: members - 1 = 3):
- [ ] E1 Favourite / pin papers + "favourites only" filter — partially implemented: the favourite toggle works; favourites-only filtering is still to be verified/finished
- [x] E2 Sort menu (by course name / newest)
- [x] E7 Empty state — friendly message when there are no papers or no search/filter matches, with clear-filters / add-paper actions

Also implemented: attach, preview and download a paper file (PDF and image files).

## Paper data
Each paper record contains an ID, course code, year, semester, paper type, location/contact, answer availability, favourite status, and an optional local file path.

Paper records are stored as JSON using `shared_preferences`. Attached PDF/image files are copied into the app's local documents directory, and the app stores their paths with the paper record. This is local storage only: records and files do not sync across devices.

### Persistence smoke test
1. Run the app and add or edit a paper.
2. Stop the app completely.
3. Run it again with `flutter run`.
4. Confirm the paper record and its saved details are still present.

## Contribution table
| Member | Built |
|---|---|
| Farhana Huda Binti Farid | Papers list, search, course / year / type filters, sorting (E2) |
| Farah Syamimi Binti Kharduddin | `PastPaper` model, sample papers, add / edit form, validation |
| Nur Naqiyyah Murshidah Binti Ahmad Wudan Nadzran | Paper detail screen, delete confirmation, answer badge, favourites (E1) |
| Nur Dayana Binti Ramlan | Bottom navigation, About screen, local persistence, E7 empty state, README |
