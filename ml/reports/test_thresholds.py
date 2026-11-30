import os
import numpy as np
import pandas as pd
from sklearn.model_selection import StratifiedKFold, cross_val_predict, train_test_split
from sklearn.pipeline import Pipeline
from sklearn.compose import ColumnTransformer
from sklearn.impute import SimpleImputer
from sklearn.preprocessing import StandardScaler, OneHotEncoder
from sklearn.linear_model import LogisticRegression
from sklearn.calibration import CalibratedClassifierCV
from sklearn.metrics import recall_score, precision_score, confusion_matrix, roc_auc_score

BASE_DIR = r"e:\Ai_model\healthmate-ai"

# =====================================================================
# 1. DIABETES OOF THRESHOLD OPTIMIZATION (Target Recall >= 80%)
# =====================================================================
df_diab = pd.read_csv(os.path.join(BASE_DIR, "ml", "data", "diabetes_raw.csv"))
feat_diab = ["pregnancies", "glucose", "blood_pressure", "skin_thickness", "insulin", "bmi", "diabetes_pedigree", "age"]
X_d = df_diab[feat_diab]
y_d = df_diab["outcome"]

X_d_tr, X_d_te, y_d_tr, y_d_te = train_test_split(X_d, y_d, test_size=0.20, random_state=42, stratify=y_d)

zero_as_missing = ["glucose", "blood_pressure", "skin_thickness", "insulin", "bmi"]
norm_num = ["pregnancies", "diabetes_pedigree", "age"]
prep_d = ColumnTransformer([
    ("zero", Pipeline([("imp", SimpleImputer(missing_values=0, strategy="median")), ("scale", StandardScaler())]), zero_as_missing),
    ("norm", Pipeline([("imp", SimpleImputer(strategy="median")), ("scale", StandardScaler())]), norm_num)
])

base_pipe_d = Pipeline([
    ("prep", prep_d),
    ("clf", LogisticRegression(class_weight="balanced", C=0.1, random_state=42, max_iter=1000))
])

# Calibrated pipeline
cal_pipe_d = CalibratedClassifierCV(estimator=base_pipe_d, method="sigmoid", cv=5)

# Generate Out-Of-Fold probabilities on X_d_tr using 5-fold CV
cv5 = StratifiedKFold(n_splits=5, shuffle=True, random_state=42)
oof_probs_raw = cross_val_predict(base_pipe_d, X_d_tr, y_d_tr, cv=cv5, method="predict_proba")[:, 1]
oof_probs_cal = cross_val_predict(cal_pipe_d, X_d_tr, y_d_tr, cv=cv5, method="predict_proba")[:, 1]

def find_optimal_threshold(y_true, y_probs, target_recall):
    thresholds = np.linspace(0.01, 0.99, 99)
    valid_candidates = []
    for t in thresholds:
        preds = (y_probs >= t).astype(int)
        rec = recall_score(y_true, preds, zero_division=0)
        prec = precision_score(y_true, preds, zero_division=0)
        cm = confusion_matrix(y_true, preds)
        tn, fp, fn, tp = cm.ravel()
        fpr = fp / (fp + tn) if (fp + tn) > 0 else 0.0
        if rec >= target_recall:
            valid_candidates.append({
                "threshold": round(float(t), 3),
                "recall": round(float(rec), 4),
                "precision": round(float(prec), 4),
                "fpr": round(float(fpr), 4),
                "fp_count": int(fp),
                "tp_count": int(tp)
            })
    # Pick the highest threshold that still satisfies recall >= target_recall to minimize False Positives
    if valid_candidates:
        return valid_candidates[-1]
    return None

best_t_d_raw = find_optimal_threshold(y_d_tr, oof_probs_raw, 0.80)
best_t_d_cal = find_optimal_threshold(y_d_tr, oof_probs_cal, 0.80)

print("DIABETES (Target Recall >= 80%):")
print(f"Raw Model OOF Best Threshold:        {best_t_d_raw}")
print(f"Calibrated Model OOF Best Threshold: {best_t_d_cal}")

# Fit on full training data and test on holdout test set
cal_pipe_d.fit(X_d_tr, y_d_tr)
base_pipe_d.fit(X_d_tr, y_d_tr)

test_probs_cal_d = cal_pipe_d.predict_proba(X_d_te)[:, 1]
test_preds_cal_d = (test_probs_cal_d >= best_t_d_cal["threshold"]).astype(int)
print(f"Holdout Test on Calibrated Model @ threshold {best_t_d_cal['threshold']}:")
print(f"  Test Recall:    {recall_score(y_d_te, test_preds_cal_d):.4f}")
print(f"  Test Precision: {precision_score(y_d_te, test_preds_cal_d):.4f}")
cm_d = confusion_matrix(y_d_te, test_preds_cal_d)
print(f"  Test Confusion Matrix [TN, FP; FN, TP]:\n{cm_d}")


# =====================================================================
# 2. HEART DISEASE OOF THRESHOLD OPTIMIZATION (Target Recall >= 85%)
# =====================================================================
df_heart = pd.read_csv(os.path.join(BASE_DIR, "ml", "data", "heart_disease_raw.csv"))
X_h = df_heart.drop(columns=["num"])
y_h = (df_heart["num"] > 0).astype(int)

X_h_tr, X_h_te, y_h_tr, y_h_te = train_test_split(X_h, y_h, test_size=0.20, random_state=42, stratify=y_h)

num_h = ["age", "trestbps", "chol", "thalach", "oldpeak"]
cat_h = ["sex", "cp", "fbs", "restecg", "exang", "slope", "ca", "thal"]
prep_h = ColumnTransformer([
    ("num", Pipeline([("imp", SimpleImputer(strategy="median")), ("scale", StandardScaler())]), num_h),
    ("cat", Pipeline([("imp", SimpleImputer(strategy="most_frequent")), ("ohe", OneHotEncoder(handle_unknown="ignore", sparse_output=False))]), cat_h)
])

base_pipe_h = Pipeline([
    ("prep", prep_h),
    ("clf", LogisticRegression(class_weight="balanced", C=0.1, random_state=42, max_iter=1000))
])

cal_pipe_h = CalibratedClassifierCV(estimator=base_pipe_h, method="sigmoid", cv=5)

oof_probs_h_raw = cross_val_predict(base_pipe_h, X_h_tr, y_h_tr, cv=cv5, method="predict_proba")[:, 1]
oof_probs_h_cal = cross_val_predict(cal_pipe_h, X_h_tr, y_h_tr, cv=cv5, method="predict_proba")[:, 1]

best_t_h_raw = find_optimal_threshold(y_h_tr, oof_probs_h_raw, 0.85)
best_t_h_cal = find_optimal_threshold(y_h_tr, oof_probs_h_cal, 0.85)

print("\nHEART DISEASE (Target Recall >= 85%):")
print(f"Raw Model OOF Best Threshold:        {best_t_h_raw}")
print(f"Calibrated Model OOF Best Threshold: {best_t_h_cal}")

cal_pipe_h.fit(X_h_tr, y_h_tr)
test_probs_cal_h = cal_pipe_h.predict_proba(X_h_te)[:, 1]
test_preds_cal_h = (test_probs_cal_h >= best_t_h_cal["threshold"]).astype(int)
print(f"Holdout Test on Calibrated Model @ threshold {best_t_h_cal['threshold']}:")
print(f"  Test Recall:    {recall_score(y_h_te, test_preds_cal_h):.4f}")
print(f"  Test Precision: {precision_score(y_h_te, test_preds_cal_h):.4f}")
cm_h = confusion_matrix(y_h_te, test_preds_cal_h)
print(f"  Test Confusion Matrix [TN, FP; FN, TP]:\n{cm_h}")
