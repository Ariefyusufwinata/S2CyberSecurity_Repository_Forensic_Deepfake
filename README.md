# Forensic Deepfake Inspector

A cross-platform **Flutter** application for **S2 Cyber Security** deepfake forensics, designed with a 16:9 landscape workstation layout for **Windows**, **Linux**, **macOS**, and **Web**, backed by an **XGBoost ONNX** model (`assets/models/xgboost_deepfake_model.onnx`).

## Repository Structure

```text
.
├── assets/
│   ├── images/
│   │   ├── app_icon.png                   # Application icon & header emblem
│   │   └── icon.jpg                       # Original artwork source
│   └── models/
│       └── xgboost_deepfake_model.onnx    # Trained XGBoost deepfake detection model
├── lib/
│   ├── main.dart                          # Application entry point
│   └── src/
│       ├── controllers/
│       │   └── deepfake_controller.dart   # State & inference transaction logic
│       ├── models/
│       │   └── forensic_sample.dart       # Sample metadata & biometric feature model
│       ├── routes/
│       │   └── app_routes.dart            # Named route definitions
│       ├── theme/
│       │   └── forensic_theme.dart        # Parchment & espresso-ink color palette and theme
│       ├── views/
│       │   └── deepfake_dashboard_view.dart # 16:9 forensic workstation view
│       └── widgets/
│           ├── forensic_results_pane.dart # Verdict & biometric feature score panel
│           ├── media_input_pane.dart      # Input preview, ROI overlay & controls
│           └── top_workstation_bar.dart   # Application header bar
├── test/
│   └── widget_test.dart                   # 16:9 dashboard widget test
├── linux/                                 # Linux desktop runner
├── macos/                                 # macOS desktop runner
├── web/                                   # Web runner & favicon/icons
├── windows/                               # Windows desktop runner
├── analysis_options.yaml
└── pubspec.yaml
```

## Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`sdk: ^3.14.0`)
- Target platform toolchain:
  - **Web**: Chrome / Edge
  - **Windows**: Visual Studio with *Desktop development with C++*
  - **Linux**: GTK / Clang toolchain
  - **macOS**: Xcode

### Install Dependencies & Run

```bash
flutter pub get
flutter run -d chrome
```

For desktop targets:
```bash
flutter run -d windows   # Windows
flutter run -d linux     # Linux
flutter run -d macos     # macOS
```

## Verification

```bash
flutter analyze
flutter test
```

## Releases

Multi-platform release builds (**Windows**, **Linux**, **macOS**, and **Web**) are automated via GitHub Actions in [`.github/workflows/release.yml`](.github/workflows/release.yml) when pushing a `v*` tag (e.g. `v1.0.0`).

## License

This project is licensed under the **GNU General Public License v3.0 (GPLv3)** — see the [LICENSE](LICENSE) file for details.
