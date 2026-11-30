"""
HealthMate AI - Centralized API & Model Configuration
"""

import os

# =====================================================================
# CORS Origins
# In production, set CORS_ORIGINS to trusted frontends (e.g. "https://myapp.com")
# "*" is permitted ONLY for local development and local testing.
# =====================================================================
CORS_ORIGINS = os.environ.get("CORS_ORIGINS", "*")

# =====================================================================
# Clinical Decision & Risk Thresholds
# Selected via Out-Of-Fold (OOF) cross-validation on training data ONLY:
# - Diabetes: threshold = 0.290 targeting >= 80% Recall (OOF Recall: 80.8%, Precision: 58.5%, FPR: 30.8%)
# - Heart:    threshold = 0.330 targeting >= 85% Recall (OOF Recall: 85.6%, Precision: 73.1%, FPR: 26.7%)
# =====================================================================
DECISION_THRESHOLDS = {
    "diabetes": 0.29,
    "heart": 0.33,
}

RISK_THRESHOLDS = {
    "diabetes": {
        "decision_threshold": 0.29,
        "medium": 0.29,
        "high": 0.60,
    },
    "heart": {
        "decision_threshold": 0.33,
        "medium": 0.33,
        "high": 0.60,
    },
    "sleep": {
        "Normal": "Low",
        "Insomnia": "Medium",
        "Sleep Apnea": "High",
    }
}

# Strict consistency check: Any score with prob >= decision_threshold triggers
# "Higher estimated risk", so medium threshold must strictly align with decision_threshold
# to guarantee that "Higher estimated risk" is NEVER assigned risk_level "Low".
for _m in ["diabetes", "heart"]:
    assert RISK_THRESHOLDS[_m]["medium"] == RISK_THRESHOLDS[_m]["decision_threshold"], (
        f"Inconsistency in {_m}: risk band 'medium' cutoff must match 'decision_threshold'"
    )

DISCLAIMER_TEXT = "This is not a medical diagnosis. Consult a doctor."

# =====================================================================
# Clinical Lab Parameter Disclosures
# Many input features require specialized laboratory bloodwork or imaging
# that typical consumers do not have access to at home.
# =====================================================================
SPECIALIZED_LAB_PARAMS = {
    "diabetes": [
        {"field": "insulin", "name": "2-Hour Serum Insulin", "requirement": "Venipuncture blood test following oral glucose tolerance test (OGTT)."},
        {"field": "skin_thickness", "name": "Triceps Skinfold Thickness", "requirement": "Caliper measurement by trained clinician."}
    ],
    "heart": [
        {"field": "ca", "name": "Major Vessels Colored by Fluoroscopy", "requirement": "Invasive cardiac catheterization / X-ray fluoroscopy."},
        {"field": "thalassemia", "name": "Thallium Stress Scintigraphy", "requirement": "Nuclear medicine myocardial perfusion imaging."}
    ]
}
