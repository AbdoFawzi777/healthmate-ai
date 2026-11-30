# HealthMate AI

> **MANDATORY MEDICAL ADVISORY DISCLAIMER**  
> **This project is strictly an educational and portfolio system, NOT a certified medical device.**  
> It is designed to demonstrate full-stack machine learning engineering, probability calibration, REST microservices, and cross-platform Flutter application development. Every prediction screen and API response explicitly displays the mandatory clinical advisory:  
> **"This is not a medical diagnosis. Consult a doctor."**

---

## 1. Overview

**HealthMate AI** is an educational healthcare machine learning application providing probability-calibrated risk estimation and biomarker interpretations for three classical public datasets:

1. **Type 2 Diabetes Risk Estimation**: Evaluating physiological markers from the Pima Indians Diabetes benchmark.
2. **Cardiovascular Disease Risk Estimation**: Analyzing diagnostic features from the UCI Cleveland Heart Disease benchmark.
3. **Sleep Pattern Risk Estimation**: Categorizing Normal vs. Sleep Apnea vs. Insomnia patterns from lifestyle factors.

### Try It (Android APK)
- **Download**: [HealthMate AI v0.3.0 (GitHub Releases)](https://github.com/AbdoFawzi777/healthmate-ai/releases/tag/v0.3.0) — choose `HealthMate-AI-v0.3.0-universal.apk` (51.9 MB) or `HealthMate-AI-v0.3.0-arm64.apk` (19.6 MB). See [TEAM_TESTING.md](docs/TEAM_TESTING.md) for install steps & privacy notes.
- **Disclaimer**: Strictly educational; **not a medical device or diagnosis**. Use demo values only on the public test server.

### Backend (Cloud API)
- Hosted on **PythonAnywhere (Free Beginner Plan)** at `https://abdofawzi.pythonanywhere.com` (always-on HTTPS, no credit card required; Render blueprint [render.yaml](render.yaml) and [Dockerfile](Dockerfile) also included).

---

## 2. System Architecture

```mermaid
flowchart TD
    subgraph Data_Layer ["1. Data Acquisition & Integrity Auditing"]
        D1["Pima Indians Diabetes (N=768)"] --> P1["Biological Zero Handling & Median Imputation"]
        D2["UCI Cleveland Heart Disease (N=303)"] --> P2["One-Hot Encoding & StandardScaler"]
        D3["Sleep Health (N=374 -> 132 Dedup)"] --> P3["Purged 242 Exact Duplicates; Train-Only Conflict Resolution"]
    end

    subgraph Training_Layer ["2. Nested CV, Out-Of-Fold Thresholds & Probability Calibration"]
        P1 --> T1["Nested CV (Outer 5-Fold, Inner 3-Fold GridSearch)"]
        P2 --> T2["Nested CV (Outer 5-Fold, Inner 3-Fold GridSearch)"]
        P3 --> T3["Setting B: Outer Val Unresolved, Inner Train Cleaned"]
        
        T1 --> C1["CalibratedClassifierCV (Platt Sigmoid, 5-Fold) + OOF Threshold t=0.290"]
        T2 --> C2["CalibratedClassifierCV (Platt Sigmoid, 5-Fold) + OOF Threshold t=0.330"]
        T3 --> C3["CalibratedClassifierCV (Platt Sigmoid, 5-Fold)"]
        
        C1 --> S1[("diabetes_model.joblib")]
        C2 --> S2[("heart_model.joblib")]
        C3 --> S3[("sleep_model.joblib")]
        C1 & C2 & C3 --> REP[("metrics.json, Calibration Curves & OOF Reports")]
    end

    subgraph API_Layer ["3. Production REST Inference Engine (Flask, Waitress, Gunicorn)"]
        S1 & S2 & S3 & REP --> API["Flask REST Service (0.0.0.0:5000)"]
        API --> E1["GET /health"]
        API --> E2["GET /schema/<model>"]
        API --> E3["GET /models/metrics"]
        API --> E4["POST /predict/diabetes (t=0.290)"]
        API --> E5["POST /predict/heart (t=0.330)"]
        API --> E6["POST /predict/sleep"]
    end

    subgraph Client_Layer ["4. Cross-Platform Flutter Client (Clean Architecture, Provider)"]
        API <--> Service["ApiService (Configurable Base URL)"]
        Service --> State["HealthProvider & SettingsProvider"]
        State --> Screen1["Home Dashboard: 3 Hero Model Cards"]
        State --> Screen2["Dynamic Schema-Driven Form Screen (Lab Notices)"]
        State --> Screen3["Result Screen: Risk Gauge, Explanations & Warnings"]
        State --> Screen4["Performance Screen: fl_chart & Nested CV Headline"]
        State --> Screen5["Local History: SharedPreferences"]
        State --> Screen6["Bilingual Settings: English & Arabic (RTL)"]
    end
```

---

## 3. Statistical Benchmark & Evaluation Results

### Headline Convention: Cross-Validation vs. Holdout Testing
Because the datasets are small ($N=768$ Diabetes, $N=303$ Heart, $N=132$ Sleep), any single 20% holdout test set ($N=154$ Diabetes, $N=61$ Heart, $N=27$ Sleep) carries substantial sampling noise. Therefore:
- **HEADLINE NUMBERS**: Cross-Validation results (**Nested Cross-Validation** with outer 5-fold evaluation / inner 3-fold tuning, alongside **Repeated 5x3 Cross-Validation**) are the primary benchmark metrics.
- **SECONDARY NUMBERS**: Single holdout test metrics are reported as secondary observations.

### Clarification on Hyperparameter Tuning vs. CV Folds
- **Did GridSearchCV and reported CV scores previously use the same folds?**  
  **Yes.** In the initial iteration, `GridSearchCV(cv=5)` tuned hyperparameters across 5 folds on `X_train`, and then `run_repeated_cv` re-evaluated the tuned pipeline on the same `X_train`. Because hyperparameter selection occurred on the full training set, evaluating that pipeline without an outer cross-validation wrapper created an optimistic hyperparameter selection bias.
- **Resolution via Nested Cross-Validation**:  
  We implemented **Nested Cross-Validation** (`Outer 5-Fold Stratified CV`, `Inner 3-Fold Stratified GridSearchCV`). Hyperparameters were tuned strictly within inner folds, and the selected pipeline was evaluated on an isolated outer validation fold.

---

### Headline Results Table

| Domain | Best Model Architecture & Operating Rule | **OPERATING HEADLINE: Expected Recall (@ Served Threshold)** | **OPERATING HEADLINE: Expected Precision (@ Served Threshold)** | **Model Quality @ Default 0.5: Nested CV Recall** (mean ± std) | **Model Quality @ Default 0.5: Nested CV ROC-AUC** (mean ± std) | Secondary: Holdout Recall (@ Threshold) | Secondary: Holdout Precision (@ Threshold) | Secondary: Holdout Accuracy (@ Threshold) | Secondary: Holdout ROC-AUC |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Diabetes** | **Calibrated Logistic Regression** (@ OOF =0.290$) | **80.84%** (OOF Expected) | **58.45%** (OOF Expected) | **71.98% ± 5.00%** | **0.8450 ± 0.0130** | **81.48%** (44/54 cases) | 57.14% (33 False Positives) | 0.8046 |
| **Heart Disease** | **Calibrated Logistic Regression** (@ OOF =0.330$) | **85.59%** (OOF Expected) | **73.08%** (OOF Expected) | **80.99% ± 6.80%** | **0.9011 ± 0.0145** | **100.00%** (28/28 detected)* | 75.68% (9 False Positives) | 0.9643 |
| **Sleep Disorder** | **Logistic Regression** (Setting B: Served 9-Feature) | **0.6819 ± 0.0858** (Nested Macro F1) | **0.7934 ± 0.0634** (Nested Macro AUC) | *N/A (Multi-class OvR)* | *N/A (Multi-class OvR)* | **62.22%** (Macro Recall, N=27) | 77.08% (Macro Precision) | 70.37% (19/27) | 0.8085 (Macro AUC) |

*\*Notice: Heart holdout recall (28/28 detected) is evaluated on a tiny test sample of only 28 positive cases.*

---

## 4. Decision Threshold Optimization (Diabetes & Heart)

### Methodology: Out-Of-Fold Training Data Search
Rather than evaluating arbitrary decision thresholds on the test set (which causes data leakage and optimistic reporting), the operating decision thresholds for Diabetes and Heart Disease were determined **strictly using Out-Of-Fold (OOF) cross-validation predictions on the training split only**:

1. **Diabetes Risk Decision Threshold**:
   - **Target Screening Recall**: $\ge 80.0\%$ (prioritizing detection of diabetic patients).
   - **OOF Optimal Threshold Selected**: **$t = 0.290$** ($29.0\%$).
   - **OOF Training Performance**: Recall = **$80.84\%$** ($173 / 214$ sick cases detected), Precision = **$58.45\%$**, False Positive Rate = **$30.75\%$** ($123$ False Positives out of $400$ healthy controls).
   - **Holdout Test Set Verification ($N=154$)**:
     - At $t=0.290$: Test Recall = **$81.48\%$** ($44 / 54$ positive cases caught, only 10 False Negatives). Test Precision = **$57.14\%$** ($33$ False Positives out of $100$ controls).
     - At default $t=0.500$: Test Recall was only **$50.00\%$** (missing 27 sick patients!). Shifting to $t=0.290$ successfully rescued 17 sick patients at the cost of 19 additional false alarms.

2. **Heart Disease Risk Decision Threshold**:
   - **Target Screening Recall**: $\ge 85.0\%$ (critical cardiovascular safety threshold).
   - **OOF Optimal Threshold Selected**: **$t = 0.330$** ($33.0\%$).
   - **OOF Training Performance**: Recall = **$85.59\%$** ($95 / 111$ sick cases detected), Precision = **$73.08\%$**, False Positive Rate = **$26.72\%$** ($35$ False Positives out of $131$ healthy controls).
   - **Holdout Test Set Verification ($N=61$)**:
     - At $t=0.330$: Test Recall = **$100.00\%$** ($28 / 28$ heart disease cases caught, ZERO False Negatives). Test Precision = **$75.68\%$** ($9$ False Positives out of $33$ controls).
     - At default $t=0.500$: Test Recall was **$92.86\%$** (missing 2 ischemic patients).

### Exact Model Served
The Flask API, `metrics.json`, and Flutter mobile client all serve the **Calibrated Classifier (`CalibratedClassifierCV`, Platt sigmoid, 5-fold CV)** operating at these exact tuned decision thresholds:
- `POST /predict/diabetes`: evaluates risk against $t = 0.290$.
- `POST /predict/heart`: evaluates risk against $t = 0.330$.

---

## 5. Sleep Dataset Audit, Train-Only Cleaning & Feature Ablation

### 1. Data Integrity & Conflict Resolution Comparison
The raw Sleep Health and Lifestyle dataset contains 374 rows. Exact deduplication on (features + target) purged 242 rows (64.7% redundancy), leaving **132 unique rows**. Within those 132 rows, **22 feature groups (encompassing 45 rows)** had **identical inputs but contradictory target labels**.

We evaluated two distinct evaluation regimes:
* **Setting (A) — Dedup only, conflicts kept everywhere**:
  - Training set: $N=105$ (with conflicts). Held-out test set: $N=27$ (with conflicts).
  - Test Accuracy: **$70.37\%$** | Macro F1: **$0.6728$** | Macro Recall: **$68.89\%$** | Macro AUC: **$0.8319$**.
* **Setting (B) — Conflicts resolved in train only (Headline)**:
  - Training set: $N=89$ (conflicts resolved via raw generator majority voting; 2 strict 50/50 ties dropped).
  - Held-out test set: $N=27$ strictly preserved **un-resolved** (with conflicting rows intact).
  - Outer validation folds in Nested CV were likewise kept **un-resolved**.
  - Test Accuracy: **$66.67\%$** | Macro F1: **$0.5583$** | Macro Recall: **$60.00\%$** | Macro AUC: **$0.8028$**.

> **Honest Disclosure on Setting (B)**:  
> Setting (B) is our headline benchmark because it prevents ambiguous target assignments during model parameter optimization. However, **Setting (B) is still optimistic** because the training set was cleaned using knowledge of archetype distributions from the synthetic generator. In true clinical practice, ground-truth label resolution on noisy human cohorts is rarely available.

### 2. Sleep Holdout Metrics & Served 9-Feature Model
The API and mobile application strictly serve the **9-feature model** (excluding quality_of_sleep, sleep_duration, and stress_level).
Evaluated on the 27-sample held-out test set under Setting (B) with the served 9 features:
- **True Label Counts**: Normal = 15, Sleep Apnea = 6, Insomnia = 6.
- **Confusion Matrix (Served 9-Feature Model)**:
  `	ext
                  Predicted: Normal    Sleep Apnea    Insomnia    Row Total
  True Normal:           13            2              0          (15)
  True Sleep Apnea:       1            5              0          (6)
  True Insomnia:          2            3              1          (6)
  `
- **Per-Class Metrics**:
  - Normal: Precision = /16 = 81.25\%$, Recall = /15 = 86.67\%$, F1 = .8387$ (Support: 15)
  - Sleep Apnea: Precision = /10 = 50.00\%$, Recall = /6 = 83.33\%$, F1 = .6250$ (Support: 6)
  - Insomnia: Precision = /1 = 100.00\%$, Recall = /6 = 16.67\%$, F1 = .2857$ (Support: 6)
- **Macro Averages (9-Feature Served)**:
  - Macro Precision = $\mathbf{77.08\%}$
  - Macro Recall = 1.8667 / 3 = \mathbf{62.22\%}$ (Verified consistent with confusion matrix)
  - Macro F1 = $\mathbf{0.5831}$
  - Macro AUC = $\mathbf{0.8085}$
  - Test Accuracy = $\mathbf{70.37\%}$ (19/27 correct)

### 3. Feature Ablation: Removing Subjective Near-Proxies
We performed an ablation removing the three subjective near-proxies (quality_of_sleep, sleep_duration, stress_level) using Nested CV (Outer 5-fold, Inner 3-fold):

| Feature Set | Features Included | Nested CV Macro F1 (mean ± std) | Nested CV Macro AUC (mean ± std) | Key Finding |
| :--- | :--- | :--- | :--- | :--- |
| **Full Set (12 features)** | All demographics, vitals, + proxies | **0.6579 ± 0.1193** | **0.7898 ± 0.0519** | Baseline comparison. |
| **Reduced Set (9 features, SERVED)** | Excludes quality_of_sleep, sleep_duration, stress_level | **0.6819 ± 0.0858** | **0.7934 ± 0.0634** | Served pipeline in Flask API and Flutter client. |

*Finding*: The difference between the 12-feature and 9-feature models (Macro F1: 0.6579 ± 0.1193 vs 0.6819 ± 0.0858, Macro AUC: 0.7898 ± 0.0519 vs 0.7934 ± 0.0634) is within cross-validation sampling noise (std ~0.09–0.12 on 132 rows). Removing the subjective proxy features neither meaningfully hurts nor improves performance on this small dataset.

### 4. Removal of Degenerate Sleep Bootstrap CIs
The empirical bootstrap 95% CI for the sleep model previously collapsed to `[1.0, 1.0]`. With only 27 test samples (and only 6 cases per minority class), bootstrap resamples suffer severe class sparsity. The degenerate CI was **removed from `metrics.json` and the UI**, replaced with a disclosure that at least 50–100 test samples per class are required for valid bootstrap empirical intervals.

---

## 6. Specialized Clinical Lab Input Disclosure

Several biometric inputs required by the underlying datasets cannot be measured at home by everyday consumers:
* **Diabetes Benchmark**:
  - `insulin` (*2-Hour Serum Insulin*): Requires venipuncture blood draws following an oral glucose tolerance test (OGTT).
  - `skin_thickness` (*Triceps Skinfold Thickness*): Requires clinical skinfold caliper measurements by a trained practitioner.
* **Heart Disease Benchmark**:
  - `ca` (*Major Vessels Colored by Fluoroscopy*): Requires invasive cardiac catheterization and X-ray fluoroscopy.
  - `thal` (*Thallium Scintigraphy*): Requires nuclear medicine radioactive myocardial perfusion stress imaging.

Both the Flask API schema descriptions and the Flutter form screen display prominent warning notices indicating that these are specialized clinical tests, and pre-fill realistic representative demo values so users can explore the application.

---

## 7. Data Sources and Licenses

| Dataset | Original Source & Creators | Acquisition Path | License as Stated on Source Page |
| :--- | :--- | :--- | :--- |
| **Pima Indians Diabetes** | National Institute of Diabetes and Digestive and Kidney Diseases (NIDDK), 1990. Donated to UCI Machine Learning Repository. | Public UCI Archive / Kaggle Mirror | **CC0: Public Domain** (Open Data) |
| **UCI Heart Disease (Cleveland)** | Cleveland Clinic Foundation; Hungarian Institute of Cardiology; University Hospital Zurich; University Hospital Basel (1988). | UCI ML Repository (`ucimlrepo` ID=45) | **Creative Commons Attribution 4.0 International (CC BY 4.0)** |
| **Sleep Health & Lifestyle** | Laksika Tharmalingam; synthetic lifestyle data generator. | Hugging Face (`DATA-Asimov/health-and-sleep-relation`) / Kaggle | **CC0: Public Domain** (Stated on Kaggle); synthetic dataset origin. |

---

## 8. Summary of Old vs. New Numbers

| Problem / Metric | Phase 1/2 Baseline | Phase 2 Enhanced (Initial) | Final Rigorous Benchmark (Now) | Reason for Change |
| :--- | :--- | :--- | :--- | :--- |
| **Diabetes Headline Recall** | 70.4% (Holdout) | 69.7% ± 5.2% (Repeated CV) | **71.98% ± 5.00%** (Nested CV) | Unbiased nested CV isolating hyperparameter selection; headline metric. |
| **Diabetes Operating Recall** | 50.0% (Calibrated @ 0.50) | 50.0% (Calibrated @ 0.50) | **81.48%** (Calibrated @ OOF $t=0.290$) | OOF threshold optimization on training data targeting $\ge 80\%$ recall. |
| **Heart Headline Recall** | 92.9% (Holdout) | 80.4% ± 8.1% (Repeated CV) | **80.99% ± 6.80%** (Nested CV) | Unbiased nested CV isolating inner tuning folds. |
| **Heart Operating Recall** | 92.9% (Calibrated @ 0.50) | 92.9% (Calibrated @ 0.50) | **100.00%** (Calibrated @ OOF $t=0.330$) | OOF threshold optimization on training data targeting $\ge 85\%$ recall. |
| **Sleep Dataset Size** | 374 raw rows (uncleaned) | 132 unique rows (deduped) | **89 train (after train-only conflict resolution) / 27 test** | Train-only conflict resolution; test kept un-resolved (=27$). |
| **Sleep Holdout Macro Recall**| 89.2% (Inflated by dups) | 75.0% (Typo in text) | **60.00%** (Verified from Confusion Matrix) | Exact recheck from 27 holdout cases (12/15, 5/6, 1/6). |
| **Sleep Insomnia Recall** | 85.0% (Data leakage) | 33.3% (Holdout) | **16.67%** (Setting B Holdout) | Honest evaluation against un-resolved test set (1/6 caught). |
| **Sleep Feature Ablation** | Not evaluated | Not evaluated | **Macro AUC: 0.7934 (9 feat) vs 0.7898 (12 feat)** | Difference is within fold sampling noise (std ~0.09-0.12); served 9-feature set. |
| **Sleep Bootstrap CI** | Not evaluated | [1.0, 1.0] (Degenerate) | **Suppressed / Disclosed** | Removed due to small minority sample size ($N=6$). |

---

## 9. What is Still NOT Done (Honest Disclosure Checklist)

1. **Physical Android Device / Running Emulator Execution**:
   - The Flutter mobile application was thoroughly verified using static analysis (`flutter analyze` — 0 errors) and automated unit, widget, and live REST integration tests (`flutter test` — 7/7 passed).
   - However, execution on a physical Android handset or booted Android emulator was **not performed** in this environment, as it requires an active local Android SDK / AVD runtime.
2. **Real Cloud Deployment to Render**:
   - A fully tested production [Dockerfile](api/Dockerfile) and [render.yaml](render.yaml) blueprint are provided in the repository.
   - However, an actual cloud instance was **not provisioned on Render.com**, as that requires an external billable account.
3. **UI Screenshots Embedded in Markdown**:
   - All screens (Material 3 themes, risk gauges, fl_chart bar charts, and Arabic RTL support) are implemented in Dart code, but physical raster image screenshots (.png) are **not embedded** in this document.

---

## 10. Setup & Execution Guide

### 1. Python Environment Setup & Training
```bash
cd healthmate-ai
python -m venv .venv

# Activate virtual environment
# Windows:
.\.venv\Scripts\activate
# Linux/macOS:
source .venv/bin/activate

# Install exact pinned dependencies
pip install -r ml/requirements.txt
pip install -r api/requirements.txt

# Download raw datasets to ml/data/
python ml/download_data.py

# Run nested cross-validation, OOF threshold tuning, and ablation
python ml/train_models.py
```

### 2. Start the Inference API
```bash
# Run server on 0.0.0.0:5000 (Waitress on Windows / Gunicorn on Linux)
python api/run.py

# Run automated pytest test suite
pytest api/tests/test_api.py -v
```

### 3. Run the Flutter Mobile Application
```bash
cd flutter_app

# Fetch dependencies
flutter pub get

# Run static analysis
flutter analyze

# Run unit and live integration test suite
flutter test

# Launch app on connected device or Chrome
flutter run
```

---

## 11. API Endpoints & Example `curl` Requests

| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `GET` | `/health` | Health check and loaded model list |
| `GET` | `/schema/<model>` | Input field definitions & validation bounds (`diabetes`, `heart`, `sleep`) |
| `GET` | `/models/metrics` | Full Nested CV, OOF threshold, ablation, and holdout metrics JSON |
| `POST` | `/predict/diabetes` | Diabetes risk score (`t = 0.290` decision threshold) |
| `POST` | `/predict/heart` | Heart disease risk score (`t = 0.330` decision threshold) |
| `POST` | `/predict/sleep` | Sleep disorder risk score (9-feature served model) |

```bash
# Health check
curl http://localhost:5000/health

# Diabetes risk prediction
curl -X POST http://localhost:5000/predict/diabetes \
  -H "Content-Type: application/json" \
  -d '{"pregnancies": 2, "glucose": 140, "blood_pressure": 75, "skin_thickness": 22, "insulin": 80, "bmi": 31.0, "diabetes_pedigree": 0.5, "age": 45}'

# Heart disease risk prediction
curl -X POST http://localhost:5000/predict/heart \
  -H "Content-Type: application/json" \
  -d '{"age": 55, "sex": 1, "chest_pain_type": 4, "resting_bp": 140, "cholesterol": 240, "fasting_blood_sugar": 0, "resting_ecg": 0, "max_heart_rate": 130, "exercise_angina": 1, "st_depression": 1.5, "st_slope": 2, "num_major_vessels": 1, "thalassemia": 7}'

# Sleep disorder risk prediction (9-feature served model)
curl -X POST http://localhost:5000/predict/sleep \
  -H "Content-Type: application/json" \
  -d '{"age": 40, "gender": "Male", "occupation": "Teacher", "physical_activity": 50, "bmi_category": "Overweight", "systolic_bp": 135, "diastolic_bp": 88, "heart_rate": 74, "daily_steps": 6500}'
```

---

## 12. Building the Android Release APK

```bash
cd flutter_app
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

Prebuilt release APKs are distributed via **GitHub Releases** (not committed to the repository).

---

## 13. Screenshots

### UI v3 HTML Redesign (`redesign/html-v3`, captured on Android 15 `NIC-LX2`, see [DESIGN_V3.md](docs/DESIGN_V3.md))

| Home (Dark) | Home (Light) | Home (Arabic RTL) |
| :---: | :---: | :---: |
| ![Home v3 Dark](docs/screenshots/v3/13_home_en_dark_with_last_check.png) | ![Home v3 Light](docs/screenshots/v3/29_home_en_light.png) | ![Home v3 Arabic](docs/screenshots/v3/34_home_ar_dark.png) |

| Form Wizard (Diabetes) | Result (270° Gauge) | Sleep Result & Reliability |
| :---: | :---: | :---: |
| ![Form v3](docs/screenshots/v3/09_form_diabetes_step2_en_dark.png) | ![Result v3](docs/screenshots/v3/11_result_diabetes_en_dark.png) | ![Sleep Reliability v3](docs/screenshots/v3/21_result_sleep_reliability_en_dark.png) |

| Model Report (Waffle Grid) | History (Swipe + Undo) | Settings (Appearance & RTL) |
| :---: | :---: | :---: |
| ![Report v3](docs/screenshots/v3/22_report_diabetes_en_dark.png) | ![History v3](docs/screenshots/v3/26_history_items_en_dark.png) | ![Settings v3](docs/screenshots/v3/05_settings_connected_en_dark.png) |

### UI v2 Redesign (`redesign/ui-v2`, captured on Android 15 `NIC-LX2`)

| Home (Light) | Home (Dark) | Home (Arabic RTL) |
| :---: | :---: | :---: |
| ![Home Light](docs/screenshots/v2/home_light.png) | ![Home Dark](docs/screenshots/v2/home_dark.png) | ![Home Arabic](docs/screenshots/v2/home_ar_dark.png) |

| Form (Steppers + Lab Tag) | Result (Animated RiskGauge) | Sleep Result & Reliability |
| :---: | :---: | :---: |
| ![Form Diabetes](docs/screenshots/v2/form_diabetes.png) | ![Result Diabetes](docs/screenshots/v2/result_diabetes.png) | ![Result Sleep](docs/screenshots/v2/result_sleep.png) |

| Model Report Card | Technical Details & Chart | Friendly Error State |
| :---: | :---: | :---: |
| ![Performance](docs/screenshots/v2/performance.png) | ![Performance Tech](docs/screenshots/v2/performance_tech.png) | ![Error](docs/screenshots/v2/error.png) |

### Legacy v1 Baseline (`main`)

| Home & Disclaimer | Assessment Form | Risk Result | Model Performance |
| :---: | :---: | :---: | :---: |
| ![Home v1](docs/screenshots/home.png) | ![Form v1](docs/screenshots/form.png) | ![Result v1](docs/screenshots/result.png) | ![Performance v1](docs/screenshots/performance.png) |

---

## 14. Known Limitations (v3)

- **Share image/sheet omitted**: The HTML Result screen includes a Share button, which is omitted in v3 because `share_plus` is not in `pubspec.yaml` and no share-sheet flow is wired.
- **Reliability card on Sleep only**: `"How reliable is this?"` is shown only on Sleep results (which carry real `89 train / 27 test`, `1/6 = 16.7%` Insomnia sensitivity facts), and omitted on Diabetes and Heart.
- **Sleep wizard has 2 steps**: Diabetes and Heart use 3 wizard steps (`Basics · Vitals · Lab values`), whereas Sleep uses 2 steps (`Basics · Vitals`) because Sleep has no lab fields.
- **No manual Save or dynamic Result threshold**: Predictions auto-save to History, and `/predict` does not return a threshold field for the Result gauge.
- **320dp / Landscape**: Verified with zero `RenderFlex` overflows in `adb logcat -d -s flutter` at `320dp` width (`640x1604`) and landscape rotation.

---

## 15. License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.
