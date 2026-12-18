# Swifty Protein

A Flutter app for exploring chemical ligands from the RCSB Protein Data Bank.
Find a ligand, inspect its 3D structure, and compare two ligands side by side.
This is a team project from the 42 Cursus.

<img src="./docs/ios-welcome.png" alt="Swifty Protein welcome screen on an iPhone simulator" width="320">

## What you can do

- Search a bundled ligand index and load structural data on demand.
- Switch between visualization styles and select an atom for details.
- Use measurement interactions, favorites and the comparison view.
- Sign in with Firebase Authentication. Biometric unlock uses the device
  capabilities exposed to Flutter.

## Architecture

```mermaid
flowchart LR
    INDEX["Bundled ligand index"] --> UI["Flutter search and viewer screens"]
    UI --> LOAD["CIF fetch, cache and parser"]
    LOAD --> RCSB["RCSB ligand files"]
    LOAD --> MODEL["Dart atom and bond models"]
    MODEL --> CTRL["Viewer controller"]
    CTRL <-->|"JavaScript bridge"| VIEW["3Dmol.js inside a WebView"]
    UI --> AUTH["Firebase Auth and Firestore"]
```

The Dart parser turns CIF atom and bond records into viewer data. Parsing can
run in the background, and the cache avoids repeated downloads. The viewer
controller transfers models to the embedded HTML viewer and receives
selection or measurement events. This separates the Flutter screens from
the WebView rendering and input handling.

## Run the mobile app

Install Flutter with Dart compatible with the SDK constraint in
[`pubspec.yaml`](pubspec.yaml). Set up an Android emulator or iOS simulator
and confirm that `flutter doctor` detects its toolchain. Use an authorized
Firebase project for development. For a different Firebase project, generate
matching configuration for the target platform before starting the app.
The viewer also needs network access to load the structural data and
JavaScript dependencies.

```sh
git clone https://github.com/naimaelbaz/swifty_protein.git
cd swifty_protein
flutter pub get
flutter devices
flutter run -d <device-id>
```

Open search, enter a ligand identifier such as `ATP`, then open the
viewer and tap an atom. To compare two structures, select two ligands
in the comparison flow. The checked-in `flutter test` still targets the
Flutter starter counter and fails against the current interface.
Android and iOS are the documented targets here. The embedded WebView
and Firebase configuration should be checked before claiming web support.

## Contributors

The repository is a team project. Yasmine's contributions include
[the comparison flow](https://github.com/naimaelbaz/swifty_protein/commit/8d0fb9dce484d93ff12ccdbd14ba6b538abed21a)
and
[viewer rendering and zoom adjustments](https://github.com/naimaelbaz/swifty_protein/commit/44ff8e9b18df406bd7d273148248f71f7a734541).
See [the repository contributors](https://github.com/naimaelbaz/swifty_protein/graphs/contributors)
for the wider project history. The app was developed for educational use.
