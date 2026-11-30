import nbformat as nbf
import os

nb = nbf.v4.new_notebook()

nb.cells.append(nbf.v4.new_markdown_cell("""# HealthMate AI - Machine Learning Walkthrough

This notebook provides an educational overview of:
1. **Pima Indians Diabetes Prediction**: Handling biological zero measurements, median imputation, Random Forest tuning.
2. **UCI Cleveland Heart Disease Prediction**: Categorical encoding, regularized Logistic Regression, sensitivity optimization.
3. **Sleep Health & Lifestyle Disorder Prediction**: Blood pressure feature parsing, multi-class XGBoost modeling.

> **Disclaimer**: This is an educational and portfolio project, NOT a medical device. Consult a physician for diagnosis.
"""))

nb.cells.append(nbf.v4.new_code_cell("""import os
import json
import pandas as pd
import numpy as np
import joblib

DATA_DIR = '../data'
MODELS_DIR = '../models'
REPORTS_DIR = '../reports'

df_diabetes = pd.read_csv(os.path.join(DATA_DIR, 'diabetes_raw.csv'))
df_heart = pd.read_csv(os.path.join(DATA_DIR, 'heart_disease_raw.csv'))
df_sleep = pd.read_csv(os.path.join(DATA_DIR, 'sleep_health_raw.csv'))

print(f"Diabetes dataset shape: {df_diabetes.shape}")
print(f"Heart disease dataset shape: {df_heart.shape}")
print(f"Sleep health dataset shape: {df_sleep.shape}")
"""))

nb.cells.append(nbf.v4.new_markdown_cell("""## 1. Inspect Trained Pipelines
Each pipeline incorporates full imputation, scaling, and the selected best estimator:
"""))

nb.cells.append(nbf.v4.new_code_cell("""diabetes_pipe = joblib.load(os.path.join(MODELS_DIR, 'diabetes_model.joblib'))
heart_pipe = joblib.load(os.path.join(MODELS_DIR, 'heart_model.joblib'))
sleep_pipe = joblib.load(os.path.join(MODELS_DIR, 'sleep_model.joblib'))

print("Diabetes Pipeline:", diabetes_pipe.named_steps)
print("Heart Pipeline:", heart_pipe.named_steps)
print("Sleep Pipeline:", sleep_pipe.named_steps)
"""))

nb.cells.append(nbf.v4.new_markdown_cell("""## 2. Benchmark Metrics Summary
Reviewing accuracy, precision, positive-class recall, and test ROC-AUC:
"""))

nb.cells.append(nbf.v4.new_code_cell("""with open(os.path.join(REPORTS_DIR, 'metrics.json')) as f:
    report = json.load(f)

for model_key, model_data in report['models'].items():
    m = model_data['metrics']
    print("=" * 50)
    print(f"Model: {model_key.upper()}")
    print(f"Best Algorithm:  {m['algorithm']}")
    print(f"Test ROC-AUC:    {m.get('test_roc_auc')}")
    print(f"Sick Recall:     {m.get('recall')}")
    print(f"Accuracy:        {m.get('accuracy')}")
    print(f"F1 Score:        {m.get('f1_score')}")
    print("=" * 50)
"""))

notebooks_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'notebooks')
os.makedirs(notebooks_dir, exist_ok=True)
notebook_path = os.path.join(notebooks_dir, 'eda_and_model_walkthrough.ipynb')
with open(notebook_path, 'w', encoding='utf-8') as f:
    nbf.write(nb, f)

print(f"Notebook successfully written to {notebook_path}")
