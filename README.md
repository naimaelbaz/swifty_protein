# Swifty Protein

A cross-platform **Flutter** application for interactive 3D visualization and analysis of chemical ligand structures from the **RCSB Protein Data Bank (PDB)**. Built as part of the 42 Cursus curriculum.

![Version](https://img.shields.io/badge/version-6.0-teal) ![Platform](https://img.shields.io/badge/platform-iOS%20%7C%20Android%20%7C%20Web-blue) ![Framework](https://img.shields.io/badge/framework-Flutter-02569B)

## Overview

Swifty Protein provides researchers and students with mobile tools to inspect biological ligand molecules in 3D. The app fetches Chemical Information Files (`.cif`) directly from RCSB PDB, parses atomic coordinates and bond records asynchronously, and renders them in an interactive 3D scene with configurable representation models, CPK coloring, and touch gestures.

## Features

### Authentication & Security
- **Biometric Authentication** — Fast login using Face ID / Touch ID or platform-native biometric prompts, with a graceful password fallback when biometrics aren't available on the device.
- **Credential Login & Account Creation** — Username/password signup with secure password hashing and local/remote credential management.
- **App State Security** — Enforces login authentication on app launch, return from background, or reopening, ensuring sensitive molecular data stays protected at all times.

### Ligand Explorer & Data Management
- **Ligand Catalog** — Browsable list populated from RCSB ligand datasets with real-time, case-insensitive search and filtering.
- **Favorites & Comparison** — Bookmark frequently analyzed ligands and select multiple entries for side-by-side comparative views.
- **Offline Caching** — Local `.cif` file cache with storage management tools in Settings for full offline availability.

### 3D Visualization & Interaction
- **Standard Representations** — Ball-and-Stick model with standard Corey-Pauling-Koltun (CPK) element color coding.
- **Multiple Display Modes** — Switch dynamically between Ball-and-Stick, Space-Filling (van der Waals radii), Wireframe, and Stick models without reloading data.
- **Touch Interactions** — Smooth 60 FPS gesture controls (drag rotation, pinch zoom, pan) and tap-to-inspect atom selection tooltips.
- **Export & Sharing** — Capture high-resolution renders of current 3D views to system storage or native share sheets.

## Architecture

```
lib/
├── constants/
├── controllers/
│   └── protein_viewer_controller.dart
├── models/
│   ├── atom.dart
│   ├── bond.dart
│   └── ligand.dart
├── services/
│   ├── biometric_service.dart
│   ├── cache_service.dart
│   ├── cif_parser.dart
│   ├── favorites_service.dart
│   ├── lifecycle_guard.dart
│   ├── ligand_repository.dart
│   └── share_export_service.dart
├── theme/
│   ├── app_colors.dart
│   └── theme_controller.dart
├── views/
│   ├── widgets/
│   │   ├── atom_info_card.dart
│   │   ├── atom_logo_widget.dart
│   │   ├── interaction_mode_dialog.dart
│   │   ├── ligand_share_sheet.dart
│   │   ├── measure_overlay.dart
│   │   ├── style_selector_bar.dart
│   │   ├── viewer_app_bar.dart
│   │   └── viewer_state_overlay.dart
│   ├── comparision_screen.dart
│   ├── favorites_screen.dart
│   ├── fingerprint_screen.dart
│   ├── loader_screen.dart
│   ├── login_screen.dart
│   ├── menu_component.dart
│   ├── onboarding_screen.dart
│   ├── protein_comparison_view.dart
│   ├── protein_viewer.dart
│   ├── search_screen.dart
│   ├── settings_screen.dart
│   ├── signup_screen.dart
│   └── welcome_screen.dart
├── firebase_options.dart
└── main.dart
```

**Layer responsibilities:**
- **`controllers/`** — App/business logic bridging services and views (e.g. `protein_viewer_controller.dart` drives the 3D viewer state).
- **`models/`** — Core data classes for parsed ligand structures (`atom`, `bond`, `ligand`).
- **`services/`** — Standalone, testable logic: biometric auth, `.cif` parsing, local caching, favorites persistence, ligand fetching (`ligand_repository`), sharing/export, and app lifecycle security (`lifecycle_guard`) that re-locks the app on background/resume.
- **`theme/`** — Centralized color palette and theme (light/dark) management.
- **`views/`** — Screens (onboarding, welcome, login/signup, fingerprint, search, protein viewer, comparison, favorites, settings) plus reusable `widgets/` for the 3D viewer UI (atom info cards, style selector, measurement overlay, share sheet, etc.).
- **`firebase_options.dart`** — Generated Firebase configuration (used for authentication and/or backend storage).
- **`main.dart`** — App entry point and route/dependency wiring.

## Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (latest stable channel) & Dart
- Xcode (for iOS builds/simulators) and/or Android Studio with an Android SDK (for Android builds/emulators)
- A physical device recommended for testing 3D rendering and biometric authentication (simulators/emulators may not fully reflect performance or biometric behavior)
- Internet connection (for fetching ligand `.cif` files from RCSB)

### Installation

```bash
git clone <repository-url>
cd swifty-protein
flutter pub get
```

### Running the App

Check available devices:
```bash
flutter devices
```

**Web (Chrome)**
```bash
flutter run -d chrome
```

**Android** (physical device or emulator)
```bash
flutter run -d <device-name-or-emulator-name>
```

**iOS** (simulator or physical device, from macOS)
```bash
flutter run -d <simulator-name-or-device-name>
```

### Configuration

The app reads the list of ligand identifiers to display from `ligands.txt` (one identifier per line). Ligand structure files are fetched at runtime from:

```
https://files.rcsb.org/ligands/view/{ligand}.cif
```

## Usage

1. **Create an account** or **log in** with your credentials.
2. Authenticate via **biometrics** (Face ID / Touch ID / fingerprint) or password.
3. Browse or **search** the ligand list.
4. Tap a ligand to fetch, parse, and render its 3D structure.
5. **Rotate**, **zoom**, and **pan** the molecule; tap an atom to inspect it.
6. Switch between visualization modes (Ball-and-Stick, Space-Filling, Wireframe, Stick).
7. **Star** ligands to save them to Favorites, or select two for **Compare**.
8. Use **Share** to export a snapshot of the current 3D view.

## Tech Notes

- Built with **Flutter**, targeting iOS, Android, and Web from a single codebase.
- Uses **Firebase** (see `firebase_options.dart`) for authentication and/or backend services.
- 3D rendering is handled via a Flutter-compatible 3D rendering approach (e.g. a Flutter 3D/OpenGL package or platform channel bridging to SceneKit/Filament) — full game engines are not used.
- `.cif` files are fetched via `ligand_repository.dart` and parsed by `cif_parser.dart` into `Atom`/`Bond`/`Ligand` models.
- `biometric_service.dart` handles Face ID/Touch ID/fingerprint auth, with `lifecycle_guard.dart` re-enforcing login whenever the app returns from the background.
- Passwords/credentials are never stored in plain text; secure storage is used where applicable.
- `cache_service.dart` persists previously loaded ligands locally for offline access; `favorites_service.dart` manages the favorites list.
- All network and parsing operations run asynchronously (`Future`/`async`-`await`) to keep the UI thread responsive.
- Error states (no connection, 404, malformed file, timeout) are surfaced to the user with clear, actionable messages.

## About

This project was developed as part of the **42 Cursus**, focused on advanced mobile development: 3D graphics rendering, biometric authentication, network programming, file parsing, and biochemistry fundamentals (CPK coloring, ball-and-stick models, ligand structures).

> *Heal the world, make it a better place. For you. For me. For the entire universe.*
> — Michel Jacques, CEO, Noachlly Global Pharmacetics Drugs & Medicine Inc.

## License

This project is distributed for educational purposes as part of the 42 school curriculum.
