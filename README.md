# Forensic Deepfake Detection Repository

A monorepo for **S2 Cyber Security** deepfake forensics research, covering dataset documentation, machine learning/deep learning models, and a cross-platform Flutter application.

## Repository Structure

```text
.
├── dataset/
│   ├── Dataset.md           # Documentation for the DFD Entire Original Dataset
│   ├── testing.ipynb        # Dataset testing / exploration notebook
│   ├── source/              # Source video sequences (original & manipulated)
│   └── testing/             # Testing video sequences (original & manipulated)
├── docs/                    # Reference papers and forensic literature
├── src/
│   ├── apps/                # Flutter cross-platform application
│   └── models/
│       ├── ft-transformer/  # FT-Transformer model notebook
│       └── xgboost/         # XGBoost model notebook
├── .gitignore
└── README.md
```

## Components

### 1. Dataset (`dataset/`)
Uses the **Deep Fake Detection (DFD) Entire Original Dataset** (~3,400 `.mp4` videos split into original and manipulated sequences). See [dataset/Dataset.md](dataset/Dataset.md) for details.

### 2. Models (`src/models/`)
- **FT-Transformer:** `src/models/ft-transformer/ft-transformer.ipynb`
- **XGBoost:** `src/models/xgboost/xgboost.ipynb`

### 3. Apps (`src/apps/`)
A Flutter application located in `src/apps/`. To run it locally:
```bash
cd src/apps
flutter pub get
flutter run
```

### 4. Documentation (`docs/`)
Contains reference research papers on facial biometric anomalies and digital video forgery detection.
