"""
HealthMate AI - REST Inference API
Serves calibrated risk estimates, biomarker attributions, and metadata schemas for:
- Diabetes (Pima Indians)
- Heart Disease (UCI Cleveland)
- Sleep Disorders (Sleep Health & Lifestyle)

Educational Portfolio System - NOT a medical device.
"""

import os
import sys
import json
import logging
import datetime
import numpy as np
import pandas as pd
import joblib
import sklearn
from flask import Flask, request, jsonify
from flask_cors import CORS

# Import schemas and configuration
try:
    from api.schemas import SCHEMAS
    from api.config import CORS_ORIGINS, RISK_THRESHOLDS, DISCLAIMER_TEXT
except ImportError:
    from schemas import SCHEMAS
    from config import CORS_ORIGINS, RISK_THRESHOLDS, DISCLAIMER_TEXT

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] [%(name)s] %(message)s"
)
logger = logging.getLogger("HealthMate-API")

app = Flask(__name__)

# Configure CORS with environment variable (restricted for production deployment)
allowed_origins = [o.strip() for o in CORS_ORIGINS.split(",")] if CORS_ORIGINS != "*" else "*"
CORS(app, resources={r"/*": {"origins": allowed_origins}})
logger.info("CORS initialized with allowed origins: %s", CORS_ORIGINS)

# Constants & Paths
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.dirname(BASE_DIR)
MODELS_DIR = os.path.join(PROJECT_ROOT, "ml", "models")
REPORTS_DIR = os.path.join(PROJECT_ROOT, "ml", "reports")

# Global Model Cache
MODELS = {}
METRICS_DATA = {}

def load_artifacts():
    """Loads trained calibrated pipelines and metrics summary once at startup."""
    global MODELS, METRICS_DATA
    try:
        metrics_file = os.path.join(REPORTS_DIR, "metrics.json")
        if os.path.exists(metrics_file):
            with open(metrics_file, "r") as f:
                METRICS_DATA = json.load(f)
            logger.info("Loaded metrics report from %s", metrics_file)
            
            # Version compatibility check
            trained_env = METRICS_DATA.get("training_environment", {})
            trained_sklearn = trained_env.get("scikit_learn")
            current_sklearn = sklearn.__version__
            if trained_sklearn and trained_sklearn != current_sklearn:
                logger.warning(
                    "[VERSION MISMATCH WARNING]: Model was trained with scikit-learn %s, "
                    "but runtime environment has %s. Deserialization discrepancies may occur.",
                    trained_sklearn, current_sklearn
                )
            else:
                logger.info("Scikit-learn runtime (%s) matches training environment.", current_sklearn)
        else:
            logger.warning("Metrics file not found at %s", metrics_file)

        diabetes_path = os.path.join(MODELS_DIR, "diabetes_model.joblib")
        heart_path = os.path.join(MODELS_DIR, "heart_model.joblib")
        sleep_path = os.path.join(MODELS_DIR, "sleep_model.joblib")
        
        if os.path.exists(diabetes_path):
            MODELS["diabetes"] = joblib.load(diabetes_path)
            logger.info("Loaded calibrated Diabetes model pipeline from %s", diabetes_path)
        else:
            logger.warning("Diabetes model not found at %s", diabetes_path)
            
        if os.path.exists(heart_path):
            MODELS["heart"] = joblib.load(heart_path)
            logger.info("Loaded calibrated Heart model pipeline from %s", heart_path)
        else:
            logger.warning("Heart model not found at %s", heart_path)
            
        if os.path.exists(sleep_path):
            MODELS["sleep"] = joblib.load(sleep_path)
            logger.info("Loaded calibrated Sleep model pipeline from %s", sleep_path)
        else:
            logger.warning("Sleep model not found at %s", sleep_path)

    except Exception as e:
        logger.error("Error loading model artifacts: %s", e, exc_info=True)

# Load artifacts on application start
load_artifacts()

# =====================================================================
# Validation Helpers
# =====================================================================
def validate_input(data, schema):
    """
    Validates incoming JSON against a schema.
    Returns: (cleaned_dict, error_list)
    """
    if not isinstance(data, dict):
        return None, ["Request body must be a JSON object"]
        
    cleaned = {}
    errors = []
    
    for field in schema["fields"]:
        name = field["name"]
        aliases = field.get("aliases", [])
        
        val = None
        if name in data:
            val = data[name]
        else:
            for alias in aliases:
                if alias in data:
                    val = data[alias]
                    break
                    
        if val is None:
            if "default" in field:
                val = field["default"]
            else:
                errors.append(f"Missing required field: '{name}'")
                continue
                
        f_type = field.get("type")
        try:
            if f_type == "int":
                val = int(val)
                if "min" in field and val < field["min"]:
                    errors.append(f"'{name}' must be >= {field['min']} (received {val})")
                if "max" in field and val > field["max"]:
                    errors.append(f"'{name}' must be <= {field['max']} (received {val})")
            elif f_type == "float":
                val = float(val)
                if "min" in field and val < field["min"]:
                    errors.append(f"'{name}' must be >= {field['min']} (received {val})")
                if "max" in field and val > field["max"]:
                    errors.append(f"'{name}' must be <= {field['max']} (received {val})")
            elif f_type == "choice":
                choices = [c["value"] for c in field.get("choices", [])]
                if isinstance(choices[0], (int, float)):
                    val = float(val) if isinstance(choices[0], float) else int(val)
                else:
                    val = str(val).strip()
                    
                if val not in choices:
                    errors.append(f"'{name}' must be one of {choices} (received '{val}')")
        except (ValueError, TypeError):
            errors.append(f"Invalid data type for field '{name}'. Expected {f_type}.")
            continue
            
        cleaned[name] = val
        
    return cleaned, errors

# =====================================================================
# Explanation Generators (Educational & Statistical Tone)
# =====================================================================
def generate_diabetes_explanation(input_data, prob):
    """Generates feature attribution and statistical explanation for diabetes risk estimation."""
    factors = []
    reasons = []
    
    glucose = input_data.get("glucose", 120)
    bmi = input_data.get("bmi", 25.0)
    age = input_data.get("age", 30)
    pedigree = input_data.get("diabetes_pedigree", 0.45)
    
    if glucose >= 140:
        factors.append({"feature": "Glucose", "value": f"{glucose} mg/dL", "impact": "High Risk", "detail": "Elevated plasma glucose contributes substantially to estimated risk"})
        reasons.append(f"Elevated blood glucose ({glucose} mg/dL)")
    elif glucose >= 110:
        factors.append({"feature": "Glucose", "value": f"{glucose} mg/dL", "impact": "Moderate Risk", "detail": "Borderline glucose measurement"})
    else:
        factors.append({"feature": "Glucose", "value": f"{glucose} mg/dL", "impact": "Lower Risk", "detail": "Glucose level in normal reference range"})

    if bmi >= 30.0:
        factors.append({"feature": "BMI", "value": f"{bmi:.1f} kg/m²", "impact": "High Risk", "detail": "Elevated BMI is a major statistical risk factor"})
        reasons.append(f"Elevated Body Mass Index ({bmi:.1f})")
    elif bmi >= 25.0:
        factors.append({"feature": "BMI", "value": f"{bmi:.1f} kg/m²", "impact": "Moderate Risk", "detail": "Overweight BMI category"})
    else:
        factors.append({"feature": "BMI", "value": f"{bmi:.1f} kg/m²", "impact": "Lower Risk", "detail": "Normal weight BMI category"})

    if age >= 45:
        factors.append({"feature": "Age", "value": f"{age} yrs", "impact": "Elevated Risk", "detail": "Age >= 45 increases statistical risk"})
        reasons.append(f"Age factor ({age} yrs)")

    if pedigree >= 0.7:
        factors.append({"feature": "Genetic Pedigree", "value": f"{pedigree:.2f}", "impact": "Elevated Risk", "detail": "Higher family history score"})
        reasons.append("Higher diabetes pedigree function score")

    if reasons:
        explanation = "Model risk estimate based on statistical biomarker indicators: " + "; ".join(reasons) + "."
    else:
        explanation = "Model risk estimate indicates biomarkers reside within standard non-elevated reference ranges."
        
    return explanation, factors

def generate_heart_explanation(input_data, prob):
    """Generates feature attribution and statistical explanation for cardiovascular risk estimation."""
    factors = []
    reasons = []
    
    ca = input_data.get("num_major_vessels", 0)
    cp = input_data.get("chest_pain_type", 2)
    exang = input_data.get("exercise_angina", 0)
    oldpeak = input_data.get("st_depression", 1.0)
    thal = input_data.get("thalassemia", 3)
    thalach = input_data.get("max_heart_rate", 150)
    
    if ca > 0:
        factors.append({"feature": "Major Vessels (Fluoroscopy)", "value": f"{ca} vessels", "impact": "High Risk", "detail": f"{ca} colored vessel(s) detected on fluoroscopy"})
        reasons.append(f"{ca} fluoroscopy-detected vessel marker(s)")
        
    if cp == 4:
        factors.append({"feature": "Chest Pain Type", "value": "Asymptomatic (Type 4)", "impact": "High Risk", "detail": "Asymptomatic presentation statistically correlates with higher risk in this dataset"})
        reasons.append("Asymptomatic chest discomfort pattern")
    elif cp in (1, 2):
        factors.append({"feature": "Chest Pain Type", "value": f"Type {cp}", "impact": "Moderate Risk", "detail": "Anginal chest discomfort reported"})

    if exang == 1:
        factors.append({"feature": "Exercise Angina", "value": "Present", "impact": "High Risk", "detail": "Exercise-induced angina reported"})
        reasons.append("Exercise-induced angina")

    if oldpeak >= 2.0:
        factors.append({"feature": "ST Depression", "value": f"{oldpeak:.1f} mm", "impact": "High Risk", "detail": "Pronounced ST depression during exercise test"})
        reasons.append(f"ST depression ({oldpeak:.1f} mm)")

    if thal == 7:
        factors.append({"feature": "Thallium Scan", "value": "Reversible Defect (7)", "impact": "High Risk", "detail": "Reversible defect noted on perfusion scan"})
        reasons.append("Reversible perfusion defect on thallium scan")

    if thalach < 120:
        factors.append({"feature": "Peak Heart Rate", "value": f"{thalach} bpm", "impact": "Elevated Risk", "detail": "Lower maximum heart rate achieved during test"})

    if reasons:
        explanation = "Model risk estimate based on cardiovascular markers: " + "; ".join(reasons) + "."
    else:
        explanation = "Model risk estimate indicates clinical exercise indicators fall within lower-risk patterns."

    return explanation, factors

def generate_sleep_explanation(input_data, label, prob):
    """Generates feature attribution and statistical explanation for sleep disorder risk estimation using 9-feature model."""
    factors = []
    reasons = []
    
    systolic = input_data.get("systolic_bp", 120)
    bmi_cat = input_data.get("bmi_category", "Normal")
    age = input_data.get("age", 35)
    steps = input_data.get("daily_steps", 7500)
    activity = input_data.get("physical_activity", 60)
    hr = input_data.get("heart_rate", 72)
    
    if systolic >= 135:
        factors.append({"feature": "Blood Pressure", "value": f"{systolic:.0f} mmHg systolic", "impact": "High Risk", "detail": "Systolic hypertension correlates strongly with Sleep Apnea patterns"})
        reasons.append(f"Elevated systolic BP ({systolic:.0f} mmHg)")

    if bmi_cat in ("Overweight", "Obese"):
        factors.append({"feature": "BMI Category", "value": bmi_cat, "impact": "High Risk", "detail": "Excess weight is an established risk factor for obstructive sleep airway obstruction"})
        reasons.append(f"Weight status ({bmi_cat})")

    if age >= 50:
        factors.append({"feature": "Age Factor", "value": f"{age} yrs", "impact": "Moderate Risk", "detail": "Older age correlates with increased prevalence of sleep breathing disorders"})
        reasons.append(f"Age profile ({age} yrs)")

    if steps < 5000:
        factors.append({"feature": "Daily Steps", "value": f"{steps} steps", "impact": "Low Activity", "detail": "Sedentary step count below 5,000 steps/day"})
        reasons.append(f"Sedentary step count ({steps} steps/day)")

    if activity < 30:
        factors.append({"feature": "Physical Activity", "value": f"{activity} min/day", "impact": "Low Activity", "detail": "Daily physical activity below 30 minutes"})

    if hr > 80:
        factors.append({"feature": "Resting Heart Rate", "value": f"{hr} bpm", "impact": "Elevated", "detail": "Resting heart rate above 80 bpm"})

    if reasons:
        explanation = f"Model statistical estimate (Note: Sleep model serves 9-feature set without subjective proxies; small synthetic data with limited Insomnia sensitivity). Estimated {label} pattern driven by: " + "; ".join(reasons) + "."
    else:
        explanation = "Model statistical estimate (Note: Sleep model serves 9-feature set without subjective proxies). Estimated healthy biomarkers, normal blood pressure, and active lifestyle."

    return explanation, factors

# =====================================================================
# API Endpoints
# =====================================================================

@app.route("/health", methods=["GET"])
def health():
    """Health check endpoint confirming service status and loaded ML models."""
    return jsonify({
        "status": "healthy",
        "service": "HealthMate AI REST API",
        "timestamp": datetime.datetime.now().isoformat(),
        "models_loaded": list(MODELS.keys()),
        "version": "1.1.0"
    }), 200

@app.route("/schema/<model_name>", methods=["GET"])
def get_schema(model_name):
    """Returns the input schema, field definitions, and validation ranges for a model."""
    model_name = model_name.lower().strip()
    if model_name in SCHEMAS:
        return jsonify(SCHEMAS[model_name]), 200
    
    return jsonify({
        "error": "Model not found",
        "message": f"No schema available for '{model_name}'. Available schemas: {list(SCHEMAS.keys())}"
    }), 404

@app.route("/models/metrics", methods=["GET"])
def get_metrics():
    """Returns the comprehensive performance metrics, 5x3 CV results, and CIs."""
    if METRICS_DATA:
        return jsonify(METRICS_DATA), 200
    
    metrics_file = os.path.join(REPORTS_DIR, "metrics.json")
    if os.path.exists(metrics_file):
        with open(metrics_file, "r") as f:
            data = json.load(f)
        return jsonify(data), 200
        
    return jsonify({"error": "Metrics report not generated yet"}), 503

@app.route("/predict/diabetes", methods=["POST"])
def predict_diabetes():
    """Diabetes risk estimation endpoint."""
    if "diabetes" not in MODELS:
        return jsonify({"error": "Diabetes model not loaded"}), 503
        
    data = request.get_json(silent=True)
    if not data:
        return jsonify({"error": "Invalid JSON or empty request body"}), 400
        
    cleaned, errors = validate_input(data, SCHEMAS["diabetes"])
    if errors:
        return jsonify({"error": "Validation Error", "details": errors}), 400
        
    feature_order = [
        "pregnancies", "glucose", "blood_pressure", "skin_thickness",
        "insulin", "bmi", "diabetes_pedigree", "age"
    ]
    df_input = pd.DataFrame([{col: cleaned[col] for col in feature_order}])
    
    pipeline = MODELS["diabetes"]
    prob = float(pipeline.predict_proba(df_input)[0][1])
    
    # Classify prediction and risk level using OOF-tuned decision threshold (t=0.29 for >=80% screening recall)
    t_decision = RISK_THRESHOLDS["diabetes"]["decision_threshold"]
    t_high = RISK_THRESHOLDS["diabetes"]["high"]
    
    prediction = 1 if prob >= t_decision else 0
    if prob >= t_high:
        risk_level = "High"
    elif prob >= t_decision:
        risk_level = "Medium"
    else:
        risk_level = "Low"
        
    # Risk-oriented clinical wording (educational)
    label = "Higher estimated risk of diabetes" if prediction == 1 else "Lower estimated risk of diabetes"
    explanation, top_factors = generate_diabetes_explanation(cleaned, prob)
    
    return jsonify({
        "model": "diabetes",
        "prediction": prediction,
        "label": label,
        "probability": round(prob, 4),
        "risk_score": round(prob * 100, 1),
        "decision_threshold": t_decision,
        "risk_level": risk_level,
        "explanation": explanation,
        "top_factors": top_factors,
        "disclaimer": DISCLAIMER_TEXT
    }), 200

@app.route("/predict/heart", methods=["POST"])
def predict_heart():
    """Heart disease risk estimation endpoint."""
    if "heart" not in MODELS:
        return jsonify({"error": "Heart disease model not loaded"}), 503
        
    data = request.get_json(silent=True)
    if not data:
        return jsonify({"error": "Invalid JSON or empty request body"}), 400
        
    cleaned, errors = validate_input(data, SCHEMAS["heart"])
    if errors:
        return jsonify({"error": "Validation Error", "details": errors}), 400
        
    uci_mapping = {
        "age": cleaned["age"],
        "sex": cleaned["sex"],
        "cp": cleaned["chest_pain_type"],
        "trestbps": cleaned["resting_bp"],
        "chol": cleaned["cholesterol"],
        "fbs": cleaned["fasting_blood_sugar"],
        "restecg": cleaned["resting_ecg"],
        "thalach": cleaned["max_heart_rate"],
        "exang": cleaned["exercise_angina"],
        "oldpeak": cleaned["st_depression"],
        "slope": cleaned["st_slope"],
        "ca": cleaned["num_major_vessels"],
        "thal": cleaned["thalassemia"]
    }
    df_input = pd.DataFrame([uci_mapping])
    
    pipeline = MODELS["heart"]
    prob = float(pipeline.predict_proba(df_input)[0][1])
    
    # Classify prediction and risk level using OOF-tuned decision threshold (t=0.33 for >=85% screening recall)
    t_decision = RISK_THRESHOLDS["heart"]["decision_threshold"]
    t_high = RISK_THRESHOLDS["heart"]["high"]
    
    prediction = 1 if prob >= t_decision else 0
    if prob >= t_high:
        risk_level = "High"
    elif prob >= t_decision:
        risk_level = "Medium"
    else:
        risk_level = "Low"
        
    label = "Higher estimated risk of heart disease" if prediction == 1 else "Lower estimated risk of heart disease"
    explanation, top_factors = generate_heart_explanation(cleaned, prob)
    
    return jsonify({
        "model": "heart",
        "prediction": prediction,
        "label": label,
        "probability": round(prob, 4),
        "risk_score": round(prob * 100, 1),
        "decision_threshold": t_decision,
        "risk_level": risk_level,
        "explanation": explanation,
        "top_factors": top_factors,
        "disclaimer": DISCLAIMER_TEXT
    }), 200

@app.route("/predict/sleep", methods=["POST"])
def predict_sleep():
    """Sleep disorder risk estimation endpoint."""
    if "sleep" not in MODELS:
        return jsonify({"error": "Sleep disorder model not loaded"}), 503
        
    data = request.get_json(silent=True)
    if not data:
        return jsonify({"error": "Invalid JSON or empty request body"}), 400
        
    if "blood_pressure" in data and isinstance(data["blood_pressure"], str) and "/" in data["blood_pressure"]:
        parts = data["blood_pressure"].split("/")
        if len(parts) == 2:
            try:
                data["systolic_bp"] = float(parts[0])
                data["diastolic_bp"] = float(parts[1])
            except ValueError:
                pass

    cleaned, errors = validate_input(data, SCHEMAS["sleep"])
    if errors:
        return jsonify({"error": "Validation Error", "details": errors}), 400
        
    feature_order = [
        "gender", "age", "occupation",
        "physical_activity", "bmi_category", "systolic_bp",
        "diastolic_bp", "heart_rate", "daily_steps"
    ]
    df_input = pd.DataFrame([{col: cleaned[col] for col in feature_order}])
    
    pipeline = MODELS["sleep"]
    pred_idx = int(pipeline.predict(df_input)[0])
    probs = pipeline.predict_proba(df_input)[0]
    
    # Displayed probability is specifically the calibrated probability of the predicted class
    predicted_class_prob = float(probs[pred_idx])
    
    class_names = ["Normal", "Sleep Apnea", "Insomnia"]
    raw_class_label = class_names[pred_idx]
    
    # Heuristic Risk Level mapping from config
    risk_level = RISK_THRESHOLDS["sleep"].get(raw_class_label, "Medium")
    
    # Risk-oriented wording
    if raw_class_label == "Sleep Apnea":
        label = "Higher estimated risk of Sleep Apnea"
    elif raw_class_label == "Insomnia":
        label = "Higher estimated risk of Insomnia"
    else:
        label = "Lower estimated risk (Normal sleep pattern)"
        
    explanation, top_factors = generate_sleep_explanation(cleaned, raw_class_label, predicted_class_prob)
    
    return jsonify({
        "model": "sleep",
        "prediction": pred_idx,
        "predicted_category": raw_class_label,
        "label": label,
        "probability": round(predicted_class_prob, 4),
        "risk_score": round(predicted_class_prob * 100, 1),
        "risk_level": risk_level,
        "class_probabilities": {
            class_names[i]: round(float(probs[i]), 4) for i in range(len(class_names))
        },
        "explanation": explanation,
        "top_factors": top_factors,
        "disclaimer": DISCLAIMER_TEXT
    }), 200

if __name__ == "__main__":
    port = int(os.environ.get("PORT", 5000))
    logger.info("Starting HealthMate AI Flask API on 0.0.0.0:%d", port)
    app.run(host="0.0.0.0", port=port, debug=False)
