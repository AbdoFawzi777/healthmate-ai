"""
HealthMate AI - Phase 1: Data Acquisition & Exploratory Data Analysis (EDA)
Downloads all three datasets, saves raw CSVs under ml/data/, and generates comprehensive EDA summaries.
"""

import os
import sys
import json
import logging
import requests
import io
import pandas as pd
import numpy as np

logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(message)s")

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DATA_DIR = os.path.join(BASE_DIR, "data")
os.makedirs(DATA_DIR, exist_ok=True)

def check_kaggle_credentials():
    """Checks if Kaggle credentials exist in ~/.kaggle/kaggle.json"""
    home = os.path.expanduser("~")
    kaggle_path = os.path.join(home, ".kaggle", "kaggle.json")
    if os.path.exists(kaggle_path):
        try:
            with open(kaggle_path, "r") as f:
                creds = json.load(f)
                if creds.get("username") and creds.get("key"):
                    logging.info("Kaggle credentials found for user: %s", creds.get("username"))
                    return True
        except Exception as e:
            logging.warning("Error reading kaggle.json: %s", e)
    
    logging.warning("=" * 70)
    logging.warning("KAGGLE CREDENTIALS NOT CONFIGURED")
    logging.warning("To configure Kaggle API credentials:")
    logging.warning("  1. Sign in to your Kaggle account (https://www.kaggle.com).")
    logging.warning("  2. Navigate to 'Account Settings' -> 'API' -> Click 'Create New Token'.")
    logging.warning("  3. Download 'kaggle.json' and place it at: %s", kaggle_path)
    logging.warning("  4. Ensure appropriate permissions (e.g. chmod 600 on Linux/Mac).")
    logging.warning("Falling back to Hugging Face / UCI mirrors for automated acquisition.")
    logging.warning("=" * 70)
    return False

def acquire_diabetes_dataset(has_kaggle):
    """
    Acquires Pima Indians Diabetes Dataset.
    Columns: pregnancies, glucose, blood_pressure, skin_thickness, insulin, bmi, diabetes_pedigree, age, outcome
    """
    raw_path = os.path.join(DATA_DIR, "diabetes_raw.csv")
    logging.info("--- 1. Acquiring Diabetes Dataset (Pima Indians) ---")
    
    # Try direct download from reliable public mirror
    url = "https://raw.githubusercontent.com/jbrownlee/Datasets/master/pima-indians-diabetes.data.csv"
    cols = [
        "pregnancies", "glucose", "blood_pressure", "skin_thickness",
        "insulin", "bmi", "diabetes_pedigree", "age", "outcome"
    ]
    try:
        response = requests.get(url, timeout=15)
        response.raise_for_status()
        df = pd.read_csv(io.StringIO(response.text), header=None, names=cols)
        df.to_csv(raw_path, index=False)
        logging.info("Saved raw diabetes dataset to %s (shape: %s)", raw_path, df.shape)
        return df
    except Exception as e:
        logging.error("Failed to download diabetes dataset: %s", e)
        raise

def acquire_heart_disease_dataset():
    """
    Acquires UCI Cleveland Heart Disease Dataset.
    Uses ucimlrepo package directly from UCI ML Repository (id=45).
    """
    raw_path = os.path.join(DATA_DIR, "heart_disease_raw.csv")
    logging.info("--- 2. Acquiring Heart Disease Dataset (UCI Cleveland) ---")
    
    try:
        from ucimlrepo import fetch_ucirepo
        heart_disease = fetch_ucirepo(id=45)
        X = heart_disease.data.features
        y = heart_disease.data.targets
        df = pd.concat([X, y], axis=1)
        # Rename column 'num' to 'target' or keep original for raw
        df.to_csv(raw_path, index=False)
        logging.info("Saved raw heart disease dataset to %s (shape: %s)", raw_path, df.shape)
        return df
    except Exception as e:
        logging.warning("ucimlrepo fetch failed (%s), attempting UCI direct URL fallback...", e)
        url = "https://archive.ics.uci.edu/ml/machine-learning-databases/heart-disease/processed.cleveland.data"
        cols = ["age", "sex", "cp", "trestbps", "chol", "fbs", "restecg", "thalach", "exang", "oldpeak", "slope", "ca", "thal", "num"]
        response = requests.get(url, timeout=15)
        response.raise_for_status()
        df = pd.read_csv(io.StringIO(response.text), header=None, names=cols, na_values="?")
        df.to_csv(raw_path, index=False)
        logging.info("Saved raw heart disease dataset via fallback to %s (shape: %s)", raw_path, df.shape)
        return df

def acquire_sleep_dataset(has_kaggle):
    """
    Acquires Sleep Health and Lifestyle Dataset.
    Columns: Person ID, Gender, Age, Occupation, Sleep Duration, Quality of Sleep,
             Physical Activity Level, Stress Level, BMI Category, Blood Pressure,
             Heart Rate, Daily Steps, Sleep Disorder
    """
    raw_path = os.path.join(DATA_DIR, "sleep_health_raw.csv")
    logging.info("--- 3. Acquiring Sleep Health and Lifestyle Dataset ---")
    
    # Mirror on Hugging Face (DATA-Asimov/health-and-sleep-relation)
    url = "https://huggingface.co/datasets/DATA-Asimov/health-and-sleep-relation/raw/main/Sleep_health_and_lifestyle_dataset.csv"
    try:
        response = requests.get(url, timeout=15)
        response.raise_for_status()
        df = pd.read_csv(io.StringIO(response.text))
        df.to_csv(raw_path, index=False)
        logging.info("Saved raw sleep health dataset to %s (shape: %s)", raw_path, df.shape)
        return df
    except Exception as e:
        logging.error("Failed to download sleep dataset: %s", e)
        raise

def print_eda_summary(title, df, target_col, zero_as_missing_cols=None):
    """Prints a detailed and structured EDA summary for a dataset."""
    print("\n" + "=" * 70)
    print(f"EDA SUMMARY: {title}")
    print("=" * 70)
    print(f"Dataset Shape: {df.shape[0]} rows, {df.shape[1]} columns")
    print(f"Column Names: {list(df.columns)}")
    print(f"Data Types:\n{df.dtypes.to_string()}")
    
    # Missing values
    missing = df.isnull().sum()
    print("\nExplicit Missing Values (NaN):")
    if missing.sum() == 0:
        print("  None (0 explicit NaNs)")
    else:
        for col, count in missing[missing > 0].items():
            pct = (count / len(df)) * 100
            print(f"  - {col}: {count} ({pct:.1f}%)")
            
    # Domain-specific zero missing values (e.g. Pima)
    if zero_as_missing_cols:
        print("\nDomain-Specific Hidden Missing Values (Zeros representing missing):")
        for col in zero_as_missing_cols:
            if col in df.columns:
                zero_cnt = (df[col] == 0).sum()
                pct = (zero_cnt / len(df)) * 100
                print(f"  - {col}: {zero_cnt} zeros ({pct:.1f}%)")

    # Class Balance
    print(f"\nTarget Class Balance ('{target_col}'):")
    val_counts = df[target_col].value_counts(dropna=False)
    for val, count in val_counts.items():
        pct = (count / len(df)) * 100
        val_str = "None/Normal" if pd.isna(val) else str(val)
        print(f"  - Value {val_str}: {count} ({pct:.1f}%)")
        
    # Key correlations with target (numeric features)
    numeric_df = df.select_dtypes(include=[np.number])
    if target_col in numeric_df.columns:
        corr = numeric_df.corr()[target_col].sort_values(ascending=False)
        print(f"\nCorrelations with Target ('{target_col}'):")
        for feature, val in corr.items():
            if feature != target_col:
                print(f"  - {feature:20s}: {val:+.4f}")
    else:
        # If target is categorical, encode temporarily for correlation display
        temp_encoded = df[target_col].astype("category").cat.codes
        corr = numeric_df.apply(lambda col: col.corr(temp_encoded)).sort_values(ascending=False)
        print(f"\nCorrelations with Encoded Target ('{target_col}'):")
        for feature, val in corr.items():
            print(f"  - {feature:20s}: {val:+.4f}")

    print("=" * 70)

def main():
    has_kaggle = check_kaggle_credentials()
    
    # 1. Diabetes
    df_diabetes = acquire_diabetes_dataset(has_kaggle)
    print_eda_summary(
        title="1. Pima Indians Diabetes Dataset",
        df=df_diabetes,
        target_col="outcome",
        zero_as_missing_cols=["glucose", "blood_pressure", "skin_thickness", "insulin", "bmi"]
    )
    
    # 2. Heart Disease
    df_heart = acquire_heart_disease_dataset()
    print_eda_summary(
        title="2. UCI Cleveland Heart Disease Dataset",
        df=df_heart,
        target_col="num",
        zero_as_missing_cols=None
    )
    
    # 3. Sleep Health
    df_sleep = acquire_sleep_dataset(has_kaggle)
    print_eda_summary(
        title="3. Sleep Health and Lifestyle Dataset",
        df=df_sleep,
        target_col="Sleep Disorder",
        zero_as_missing_cols=None
    )

if __name__ == "__main__":
    main()
