"""
HealthMate AI - API Endpoint Pytest Test Suite
Verifies functionality, input validation, probability calibration/risk_score range,
risk-oriented labeling, configurable CORS, and mandatory disclaimer presence.
"""

import os
import sys
import json
import pytest

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
API_DIR = os.path.dirname(BASE_DIR)
if API_DIR not in sys.path:
    sys.path.insert(0, API_DIR)

from app import app

@pytest.fixture
def client():
    app.config["TESTING"] = True
    with app.test_client() as client:
        yield client

# =====================================================================
# 1. Health & Metadata Endpoints
# =====================================================================
def test_health_endpoint(client):
    """GET /health returns 200 and lists all 3 loaded models."""
    response = client.get("/health")
    assert response.status_code == 200
    data = response.get_json()
    assert data["status"] == "healthy"
    assert "diabetes" in data["models_loaded"]
    assert "heart" in data["models_loaded"]
    assert "sleep" in data["models_loaded"]

def test_schema_endpoints(client):
    """GET /schema/<model> returns valid schemas for diabetes, heart, and sleep."""
    for model_name in ["diabetes", "heart", "sleep"]:
        response = client.get(f"/schema/{model_name}")
        assert response.status_code == 200
        schema = response.get_json()
        assert schema["model_id"] == model_name
        assert "fields" in schema
        assert len(schema["fields"]) > 0
        
        for field in schema["fields"]:
            assert "name" in field
            assert "type" in field
            assert "label" in field

    # Explicit schema length checks
    assert len(client.get("/schema/diabetes").get_json()["fields"]) == 8
    assert len(client.get("/schema/heart").get_json()["fields"]) == 13
    assert len(client.get("/schema/sleep").get_json()["fields"]) == 9, "Sleep schema must have exactly 9 features (3 subjective proxies removed)"

def test_schema_not_found(client):
    """GET /schema/invalid returns 404 with error description."""
    response = client.get("/schema/non_existent_model")
    assert response.status_code == 404
    data = response.get_json()
    assert "error" in data

def test_models_metrics_endpoint(client):
    """GET /models/metrics returns 200 with 5x3 CV results and 95% CIs."""
    response = client.get("/models/metrics")
    assert response.status_code == 200
    data = response.get_json()
    assert "models" in data
    assert "diabetes" in data["models"]
    assert "heart_disease" in data["models"]
    assert "sleep_health" in data["models"]
    
    # Check enhanced statistical fields
    diabetes_metrics = data["models"]["diabetes"]["metrics"]
    assert "bootstrap_95_ci" in diabetes_metrics
    assert "calibration" in diabetes_metrics
    assert "cv_repeated_5x3" in diabetes_metrics

# =====================================================================
# 2. Diabetes Prediction Endpoint
# =====================================================================
def test_predict_diabetes_valid(client):
    """POST /predict/diabetes returns risk prediction, calibrated risk_score, and disclaimer."""
    payload = {
        "pregnancies": 6,
        "glucose": 148,
        "blood_pressure": 72,
        "skin_thickness": 35,
        "insulin": 0,
        "bmi": 33.6,
        "diabetes_pedigree": 0.627,
        "age": 50
    }
    response = client.post("/predict/diabetes", json=payload)
    assert response.status_code == 200
    data = response.get_json()
    assert data["model"] == "diabetes"
    assert "prediction" in data
    assert "label" in data
    assert "Higher estimated risk" in data["label"] or "Lower estimated risk" in data["label"]
    assert "probability" in data
    assert 0.0 <= data["probability"] <= 1.0
    assert "risk_score" in data
    assert 0.0 <= data["risk_score"] <= 100.0
    assert data["risk_level"] in ["Low", "Medium", "High"]
    assert "explanation" in data
    assert isinstance(data["top_factors"], list)
    assert data["disclaimer"] == "This is not a medical diagnosis. Consult a doctor."

def test_predict_diabetes_validation_errors(client):
    """POST /predict/diabetes rejects empty payloads and out-of-range inputs with 400."""
    res_empty = client.post("/predict/diabetes", json={})
    assert res_empty.status_code == 400
    
    payload_bad = {
        "pregnancies": 2,
        "glucose": 5000,  # Biologically impossible
        "blood_pressure": 80,
        "skin_thickness": 20,
        "insulin": 85,
        "bmi": 28.5,
        "diabetes_pedigree": 0.45,
        "age": 30
    }
    res_bad = client.post("/predict/diabetes", json=payload_bad)
    assert res_bad.status_code == 400
    assert "details" in res_bad.get_json()

# =====================================================================
# 3. Heart Disease Prediction Endpoint
# =====================================================================
def test_predict_heart_valid(client):
    """POST /predict/heart handles standard field names, calibrated risk_score, and risk wording."""
    payload = {
        "age": 63,
        "sex": 1,
        "chest_pain_type": 1,
        "resting_bp": 145,
        "cholesterol": 233,
        "fasting_blood_sugar": 1,
        "resting_ecg": 2,
        "max_heart_rate": 150,
        "exercise_angina": 0,
        "st_depression": 2.3,
        "st_slope": 3,
        "num_major_vessels": 0,
        "thalassemia": 6
    }
    response = client.post("/predict/heart", json=payload)
    assert response.status_code == 200
    data = response.get_json()
    assert data["model"] == "heart"
    assert "prediction" in data
    assert "Higher estimated risk" in data["label"] or "Lower estimated risk" in data["label"]
    assert "risk_score" in data
    assert 0.0 <= data["risk_score"] <= 100.0
    assert data["risk_level"] in ["Low", "Medium", "High"]
    assert data["disclaimer"] == "This is not a medical diagnosis. Consult a doctor."

def test_predict_heart_validation_errors(client):
    """POST /predict/heart rejects invalid chest pain types and out-of-range BP with 400."""
    payload_bad = {
        "age": 55,
        "sex": 1,
        "chest_pain_type": 99,
        "resting_bp": 30,
        "cholesterol": 200,
        "fasting_blood_sugar": 0,
        "resting_ecg": 0,
        "max_heart_rate": 140,
        "exercise_angina": 0,
        "st_depression": 1.0,
        "st_slope": 1,
        "num_major_vessels": 0,
        "thalassemia": 3
    }
    response = client.post("/predict/heart", json=payload_bad)
    assert response.status_code == 400

# =====================================================================
# 4. Sleep Disorder Prediction Endpoint (9-Feature Served Model)
# =====================================================================
def test_predict_sleep_valid(client):
    """POST /predict/sleep returns multi-class risk estimate and class probabilities using 9 features."""
    payload = {
        "age": 44,
        "gender": "Female",
        "occupation": "Teacher",
        "physical_activity": 45,
        "bmi_category": "Overweight",
        "systolic_bp": 130,
        "diastolic_bp": 85,
        "heart_rate": 72,
        "daily_steps": 6000
    }
    response = client.post("/predict/sleep", json=payload)
    assert response.status_code == 200
    data = response.get_json()
    assert data["model"] == "sleep"
    assert data["predicted_category"] in ["Normal", "Sleep Apnea", "Insomnia"]
    assert "risk_score" in data
    assert 0.0 <= data["risk_score"] <= 100.0
    assert "class_probabilities" in data
    assert data["disclaimer"] == "This is not a medical diagnosis. Consult a doctor."

def test_predict_sleep_blood_pressure_string_parsing(client):
    """POST /predict/sleep correctly parses 'blood_pressure': '140/90' string using 9 features."""
    payload = {
        "age": 50,
        "gender": "Male",
        "occupation": "Nurse",
        "physical_activity": 90,
        "bmi_category": "Overweight",
        "blood_pressure": "140/90",
        "heart_rate": 75,
        "daily_steps": 10000
    }
    response = client.post("/predict/sleep", json=payload)
    assert response.status_code == 200
    data = response.get_json()
    assert data["model"] == "sleep"

# =====================================================================
# 5. Risk Level Consistency with Decision Thresholds
# =====================================================================
def test_risk_level_consistency_with_decision_thresholds(client):
    """
    Verifies that risk_level bands (Low/Medium/High) are strictly consistent
    with decision thresholds: a result labelled 'Higher estimated risk' must
    NEVER carry risk_level 'Low'.
    """
    from config import RISK_THRESHOLDS, DECISION_THRESHOLDS

    # 1. Config Invariant Check
    for model_name in ["diabetes", "heart"]:
        t_dec = DECISION_THRESHOLDS[model_name]
        t_med = RISK_THRESHOLDS[model_name]["medium"]
        assert t_med == t_dec, (
            f"Config inconsistency in {model_name}: risk_level 'medium' ({t_med}) "
            f"must match decision_threshold ({t_dec})"
        )

    # 2. Endpoint Invariant Verification across diverse input payloads
    # (A) Diabetes High Risk Patient
    high_diab_payload = {
        "pregnancies": 8, "glucose": 185, "blood_pressure": 90,
        "skin_thickness": 40, "insulin": 250, "bmi": 38.5,
        "diabetes_pedigree": 1.2, "age": 55
    }
    res_high_d = client.post("/predict/diabetes", json=high_diab_payload)
    assert res_high_d.status_code == 200
    d_data = res_high_d.get_json()
    if "Higher estimated risk" in d_data["label"]:
        assert d_data["risk_level"] in ["Medium", "High"], (
            f"Higher estimated risk must never be Low: got {d_data['risk_level']}"
        )
        assert d_data["risk_level"] != "Low"

    # (B) Diabetes Low Risk Patient
    low_diab_payload = {
        "pregnancies": 0, "glucose": 75, "blood_pressure": 65,
        "skin_thickness": 15, "insulin": 50, "bmi": 19.5,
        "diabetes_pedigree": 0.15, "age": 21
    }
    res_low_d = client.post("/predict/diabetes", json=low_diab_payload)
    assert res_low_d.status_code == 200
    d_low_data = res_low_d.get_json()
    if "Lower estimated risk" in d_low_data["label"]:
        assert d_low_data["risk_level"] == "Low"

    # (C) Heart Disease High Risk Patient
    high_heart_payload = {
        "age": 68, "sex": 1, "chest_pain_type": 4, "resting_bp": 160,
        "cholesterol": 290, "fasting_blood_sugar": 1, "resting_ecg": 2,
        "max_heart_rate": 105, "exercise_angina": 1, "st_depression": 3.5,
        "st_slope": 2, "num_major_vessels": 3, "thalassemia": 7
    }
    res_high_h = client.post("/predict/heart", json=high_heart_payload)
    assert res_high_h.status_code == 200
    h_data = res_high_h.get_json()
    if "Higher estimated risk" in h_data["label"]:
        assert h_data["risk_level"] in ["Medium", "High"], (
            f"Higher estimated risk must never be Low: got {h_data['risk_level']}"
        )
        assert h_data["risk_level"] != "Low"

    # (D) Heart Disease Low Risk Patient
    low_heart_payload = {
        "age": 28, "sex": 0, "chest_pain_type": 1, "resting_bp": 110,
        "cholesterol": 170, "fasting_blood_sugar": 0, "resting_ecg": 0,
        "max_heart_rate": 180, "exercise_angina": 0, "st_depression": 0.0,
        "st_slope": 1, "num_major_vessels": 0, "thalassemia": 3
    }
    res_low_h = client.post("/predict/heart", json=low_heart_payload)
    assert res_low_h.status_code == 200
    h_low_data = res_low_h.get_json()
    if "Lower estimated risk" in h_low_data["label"]:
        assert h_low_data["risk_level"] == "Low"

# =====================================================================
# 6. CORS Headers Verification
# =====================================================================
def test_cors_headers(client):
    """Verifies that CORS headers respond to origin requests."""
    response = client.get("/health", headers={"Origin": "http://localhost:3000"})
    assert response.headers.get("Access-Control-Allow-Origin") in ["*", "http://localhost:3000"]
