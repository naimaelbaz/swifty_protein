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
Swifty Protein
├── Authentication         # Biometric + credential-based login, secure storage
├── Networking              # Async fetch of .cif files from RCSB
│   └── https://files.rcsb.org/ligands/view/{ligand}.cif
├── Parsing                 # Custom .cif parser → atoms, bonds, coordinates
├── Ligand List              # Search, filter, favorites, compare
├── 3D Rendering             # Ball-and-Stick / Space-Filling / Wireframe / Stick
├── Caching                  # Offline storage of previously loaded ligands
└── Settings                 # Theme, cache management, app info
```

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
- 3D rendering is handled via a Flutter-compatible 3D rendering approach (e.g. a Flutter 3D/OpenGL package or platform channel bridging to SceneKit/Filament) — full game engines are not used.
- Passwords are never stored in plain text; secure storage (`flutter_secure_storage`, backed by Keychain on iOS / KeyStore on Android) is used for credentials.
- Biometric authentication is implemented via `local_auth` (Face ID/Touch ID on iOS, BiometricPrompt on Android), with a password fallback where biometrics are unavailable — not supported on Web.
- All network and parsing operations run asynchronously (`Future`/`async`-`await`, isolates for heavy parsing) to keep the UI thread responsive.
- Error states (no connection, 404, malformed file, timeout) are surfaced to the user with clear, actionable messages.

## About

This project was developed as part of the **42 Cursus**, focused on advanced mobile development: 3D graphics rendering, biometric authentication, network programming, file parsing, and biochemistry fundamentals (CPK coloring, ball-and-stick models, ligand structures).

> *Heal the world, make it a better place. For you. For me. For the entire universe.*
> — Michel Jacques, CEO, Noachlly Global Pharmacetics Drugs & Medicine Inc.

## License

This project is distributed for educational purposes as part of the 42(1337) school curriculum.
