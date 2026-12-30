<div align="center">

# RISI CHART

**A calm, distraction-free Mandala Chart app for turning big goals into simple daily steps — one clean 3×3 grid at a time.**

![Version](https://img.shields.io/badge/version-1.3.0-2E5458?style=flat-square)
![Platform](https://img.shields.io/badge/platform-Android%20%7C%20iOS--ready-3E7D65?style=flat-square)
![Storage](https://img.shields.io/badge/offline--first-100%25%20local-52606D?style=flat-square)
![Built with](https://img.shields.io/badge/built%20with-Flutter%20%26%20Dart-02569B?style=flat-square)

</div>

---

## What is RISI CHART?

**RISI CHART** is a goal-planning mobile app inspired by the **Mandala Chart** — a famous Japanese planning method created by Yasuo Matsumura and popularized by baseball star Shohei Ohtani.

Traditional Mandala Charts put **81 tiny squares (9×9)** on a single sheet of paper. That works on a big desk, but on a phone screen it feels crowded, confusing, and stressful.

**RISI CHART solves that problem.** Instead of showing all 81 boxes at once, your screen only ever shows **one calm 3×3 grid**:

- Your **main goal** sits clearly in the center.
- **8 surrounding squares** hold the key steps or areas that support it.
- Tap any surrounding square to **step inside its own 3×3 grid** — and break it down even further, as many levels deep as you need.

No clutter. No noise. Just the exact step you are working on right now.

---

## How It Works

```text
  1. HOME SCREEN                 2. MAIN GOAL (3×3)              3. SUB-GOAL (3×3)
 ┌───────────────────┐          ┌───────┬───────┬───────┐       ┌───────┬───────┬───────┐
 │ RISI CHART        │          │ Sub 1 │ Sub 2 │ Sub 3 │       │ Do 1  │ Do 2  │ Do 3  │
 │                   │   tap    ├───────┼───────┼───────┤  tap  ├───────┼───────┼───────┤
 │ • Fitness 2027    │ ───────► │ Sub 4 │ MAIN  │ Sub 5 │ ────► │ Do 4  │ SUB 1 │ Do 5  │
 │ • Learn Guitar    │          ├───────┼───────┼───────┤       ├───────┼───────┼───────┤
 │                   │          │ Sub 6 │ Sub 7 │ Sub 8 │       │ Do 6  │ Do 7  │ Do 8  │
 │  [ + New Project ]│          └───────┴───────┴───────┘       └───────┴───────┴───────┘
 └───────────────────┘              Main Goal in center          Sub-goal moves to center
```

### Everyday Step-by-Step Flow
1. **Open the app** — you see your list of projects with a small progress bar and when you last updated each one.
2. **Tap `+ New Project`** — name your goal and start either with a **Blank Project** or a **Starter Template** (*Champion Blueprint*, *Personal Growth*, or *Learn a New Skill*).
3. **Fill your 3×3 grid** — tap any empty `+` square to add a short title. Keep it simple!
4. **Go deeper when needed** — tap any filled square to open its own inner 3×3 grid. There is **no limit** to how deep you can go.
5. **Always know where you are** — a clean **breadcrumb bar** at the top (for example: `Main Goal › Health › Cardio`) lets you jump straight back to any parent level with one tap.
6. **Track your progress** — tap the small check circle on an item to mark it done. Parent squares and the Home screen automatically calculate your completion count and percentage (`X/Y • %`).
7. **Keep the grid clean with hidden notes** — outer squares only show their **title** so they stay easy to read. Whenever you want extra details, tap the **Notes / Description** button inside to write longer thoughts without cluttering the grid.
8. **Rearrange effortlessly** — press and hold any square, then drag it onto another square to swap their positions.

---

## What You Need to Use It

- An **Android phone** (no computer needed after installing).
- **No account or login** — open it and start planning right away.
- **No internet connection required** — everything is saved privately right on your phone.
- *(Optional)* Permission to show **notifications** if you turn on the Daily Reminder.

---

## Key Features at a Glance

| Feature | How it helps you |
| :--- | :--- |
| **Calm 3×3 Drill-Down** | Replaces confusing 9×9 screens with one focused 3×3 grid at a time. |
| **Unlimited Depth** | Every square can open its own 3×3 grid, so big goals can break down as far as you need. |
| **Starter Templates** | Start from scratch or pick a ready-made template to learn the method quickly. |
| **Progress Tracker** | Check off actions and watch percentages update automatically across every level. |
| **Title-Only Cards + Hidden Notes** | Keeps squares peaceful and readable while storing rich descriptions inside. |
| **Breadcrumb Navigation** | Shows your exact path (`Goal › Area › Step`) and lets you jump back easily. |
| **Drag & Drop Reorder** | Hold and drag any square to swap places with another square in the grid. |
| **3-Step Safe Delete** | Prevents accidental deletion of a project: *(1)* review impact summary, *(2)* type the exact project name, *(3)* confirm final acknowledgment. |
| **Light, Dark & 5 Calm Themes** | Choose **Light**, **Dark**, or **Auto**, plus 5 handcrafted themes: *Calm Minimal*, *Warm Paper*, *Soft Sage*, *Midnight OLED*, and *Sakura Blossom* (Japanese cherry blossom branch with gently drifting petals). |
| **Search Everywhere** | Find any goal, sub-goal, or hidden note across every nested level — tap a result to jump straight there. |
| **Daily Reminder** | Optional gentle daily notification at your chosen time with a custom message. |
| **PNG Export (3×3 & 9×9)** | Share a crisp focused **3×3 Grid** card or a **Classic 9×9 Overview** wallpaper image of your Mandala chart. |
| **Offline JSON Backup & Restore** | Export a single project or all projects as a JSON file, and import backups anytime without overwriting existing charts. |
| **Custom App Icon & Splash** | Clean minimalist 3×3 RISI CHART launcher icon (Android adaptive icon) with matching Light/Dark launch screen. |
| **In-App Updates** | Check for new releases directly inside **Settings → Updates** and install updates over your existing app without manual file copying. |

---

## Planned for Future Versions

- Daily habit streaks & recurring check-ins
- Android home screen widget showing your active goal and progress
- Full multi-level PDF export of the entire project tree

---

---

# Technical Overview

> The section below is for developers and anyone interested in the software, tools, programming languages, and architecture behind **RISI CHART v1.3.0**.

## Tech Stack & Tools

| Category | Technology / Package | Version | Purpose |
| :--- | :--- | :--- | :--- |
| **UI Framework** | **Flutter** (stable, Material 3) | `3.41.9` | Cross-platform mobile UI (Android first, iOS-ready) |
| **Language** | **Dart** | `3.11.5` | Application logic, state, models, and UI |
| **Local Database** | **SQLite** via [`sqflite`](https://pub.dev/packages/sqflite) | `^2.4.2+1` | Structured offline storage for projects and recursive node trees |
| **Preferences** | [`shared_preferences`](https://pub.dev/packages/shared_preferences) | `^2.5.6` | Persisting theme mode, preset ID, and reminder settings |
| **Notifications** | [`flutter_local_notifications`](https://pub.dev/packages/flutter_local_notifications) | `^22.3.3` | Scheduled offline daily reminder notifications |
| **Timezones** | [`timezone`](https://pub.dev/packages/timezone) & [`flutter_timezone`](https://pub.dev/packages/flutter_timezone) | `^0.11.2` / `^5.1.1` | Resolving device local timezone for accurate daily scheduling |
| **Image & File Sharing** | [`share_plus`](https://pub.dev/packages/share_plus) | `^13.3.1` | Sharing exported PNG grids and JSON backup files |
| **File Import** | [`file_picker`](https://pub.dev/packages/file_picker) | `^13.6.3` | Selecting `.json` backup files from device storage |
| **Paths & Files** | [`path`](https://pub.dev/packages/path) & [`path_provider`](https://pub.dev/packages/path_provider) | `^1.9.1` / `^2.1.6` | Safe cross-platform file paths and temporary export files |
| **Utilities** | [`uuid`](https://pub.dev/packages/uuid) & [`intl`](https://pub.dev/packages/intl) | `^4.7.0` / `^0.20.3` | Collision-free node/project IDs and human-readable date formatting |
| **Android Build** | Gradle (Kotlin DSL), Java 17, `desugar_jdk_libs` | `2.1.4` | Core library desugaring (`POST_NOTIFICATIONS`, boot receiver, multidex) |
| **Icons & Linting** | `cupertino_icons`, `flutter_lints` | `^1.0.8` / `^6.0.0` | Static analysis and consistent Dart style rules |
| **Version Control** | **Git** & **GitHub** | — | Source control and release tracking (`main` branch) |

---

## Architecture

RISI CHART follows a clean **layered MVVM + Repository** architecture so UI rendering, state logic, and local storage remain strictly separated:

```mermaid
flowchart TD
    UI["UI Layer (Screens & Reusable Widgets)"] --> VM["ViewModels (ChangeNotifier State)"]
    VM --> REPO["Repositories (MandalaRepository, TemplateRepository)"]
    REPO --> DB["Services (DatabaseService / SQLite)"]
    VM --> EXP["ExportService (PNG & JSON Share / FilePicker)"]
    VM --> SET["SettingsService (SharedPreferences)"]
    VM --> NOTIF["NotificationService (Local Notifications + TZ)"]
```

### Design Highlights
- **Recursive Unlimited-Depth Data Model:** Stored in two normalized SQLite tables (`projects` and `nodes`) with foreign-key cascading (`ON DELETE CASCADE`) and indexes on `project_id` and `parent_id`. Each node references its `parent_id` and occupies `slot_index` (`0..7` around its parent, or `-1` for the root node).
  ```text
  [0] [1] [2]
  [3] [C] [4]   C = currently focused parent node
  [5] [6] [7]
  ```
- **Atomic Slot Swapping:** Drag-and-drop reordering swaps `slot_index` values inside a single SQLite transaction.
- **Recursive Leaf Progress:** `MandalaRepository.computeNodeProgress()` walks arbitrary nesting depths to compute `completed`, `total`, `directChildCount`, `descendantCount`, and `maxDepth`.
- **Conflict-Safe Backup Restore:** Exporting produces a versioned JSON schema (`schemaVersion: 1`). Importing regenerates fresh UUIDs and remaps every `parentId` inside a transaction so existing charts are never overwritten.
- **Off-Screen High-DPI PNG Rendering:** `ChartGridScreen` mounts either `PngExportCanvas` (`3×3` at `3.0×` pixel ratio) or `MandalaOverviewCanvas` (classic `9×9` at `2.5×` pixel ratio) inside an off-screen `OverlayEntry` wrapped in a `RepaintBoundary` and exports crisp PNG bytes via `toImage()`.
- **Pluggable Theme System & Ambient Effects:** Semantic grid colors live in `ThemeExtension<RisiPalette>` and are registered in `RisiThemes.presets` (*Calm Minimal*, *Warm Paper*, *Soft Sage*, *Midnight OLED*, and *Sakura Blossom* — with an `IgnorePointer` `CustomPainter` overlay for gentle falling petals).
- **Recursive Search:** `MandalaRepository.searchNodes()` searches both titles and hidden descriptions across every nesting depth, ranking title hits first and attaching each result's ancestor breadcrumb path.
- **Zero Runtime Font/Network Dependencies:** Uses system typography and fully local assets so the app works reliably offline from first launch.

---

## Project Structure

```text
lib/
├── main.dart
├── domain/
│   └── models/
│       ├── app_settings.dart          # Theme mode, preset ID, reminder config
│       ├── chart_template.dart        # Recursive template specification
│       ├── mandala_node.dart          # Node model + NodeProgress summary
│       └── mandala_project.dart       # Project model + ProjectSummary
├── data/
│   ├── services/
│   │   ├── database_service.dart      # SQLite schema & connection management
│   │   ├── export_service.dart        # PNG/JSON share sheet & file picker
│   │   ├── notification_service.dart  # Daily local notifications & timezone setup
│   │   └── settings_service.dart      # SharedPreferences persistence
│   └── repositories/
│       ├── mandala_repository.dart    # CRUD, recursive progress, path builder, JSON I/O
│       └── template_repository.dart   # Built-in starter templates
└── ui/
    ├── core/
    │   ├── theme/app_theme.dart       # RisiPalette, Light/Dark themes, preset registry
    │   └── widgets/
    │       ├── cell_editor_sheet.dart     # Quick title & description bottom sheet
    │       ├── delete_project_dialog.dart # Mandatory 3-step delete confirmation
    │       ├── description_sheet.dart     # Dedicated hidden notes editor
    │       ├── mandala_overview_canvas.dart # Classic 9×9 overview wallpaper card
    │       ├── png_export_canvas.dart     # Exportable 3×3 snapshot card
    │       └── progress_pill.dart         # Minimal linear progress bar & label
    └── features/
        ├── home/                      # Project list, template picker, actions menu
        ├── chart/                     # 3×3 grid, search sheet, breadcrumbs, drag-reorder, PNG export
        └── settings/                  # Theme presets, daily reminder, backup & restore
test/
└── widget_test.dart                   # Unit tests (progress, paths, JSON) & 3-step delete widget test
```

---

## Run, Test & Build Locally

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`3.41.x` or compatible)
- Android SDK / JDK 17 (for Android builds)

### Commands
```bash
# 1. Install dependencies
flutter pub get

# 2. Run static analysis
flutter analyze

# 3. Run unit & widget tests
flutter test

# 4. Run on a connected device or emulator
flutter run

# 5. Build a release APK
flutter build apk --release
```

The compiled Android APK is generated at:
```text
build/app/outputs/flutter-apk/app-release.apk
```

---

## Automated Cloud Releases & In-App Updates (Private Repo)

RISI CHART includes a **GitHub Actions** workflow ([`.github/workflows/release.yml`](.github/workflows/release.yml)) that automatically analyzes, tests, builds, signs, and publishes an APK to **GitHub Releases** whenever you push a version tag:

```bash
git tag v1.2.0
git push origin v1.2.0
```

### One-Time Release Signing Setup (Recommended)
To let every new APK install cleanly **over** your existing phone app (keeping all saved charts):
1. Generate a personal keystore once on your PC:
   ```bash
   keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Base64-encode `upload-keystore.jks` and add these 4 secrets in **GitHub → Settings → Secrets and variables → Actions**:
   - `ANDROID_KEYSTORE_BASE64`
   - `ANDROID_STORE_PASSWORD`
   - `ANDROID_KEY_ALIAS` (`upload`)
   - `ANDROID_KEY_PASSWORD`

*(Keystores and `android/key.properties` are ignored in `.gitignore` and never committed.)*

### Using In-App Updates While This Repo Is Private
1. On GitHub, go to **Settings → Developer settings → Personal access tokens → Fine-grained tokens**.
2. Create a read-only token scoped **only** to `Risi26/RISI-CHART` with **`Contents: Read-only`**.
3. On your phone, open **RISI CHART → Settings → Updates → Private repo access token**, paste the token once, then tap **Check for updates** anytime.
   - The token stays stored locally on your device.
   - When downloading APK assets from GitHub Releases, the updater automatically strips the `Authorization` header before following redirects to object storage.

---

## License

This project is licensed under the terms in the [LICENSE](LICENSE) file.
