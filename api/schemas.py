"""
HealthMate AI - Field Schemas and Validation Rules
Used by Flask API to validate incoming POST bodies and served via GET /schema/<model>
to dynamically construct Flutter input forms.
"""

SCHEMAS = {
    "diabetes": {
        "model_id": "diabetes",
        "title": "Diabetes Risk Assessment",
        "description": "Assess risk of Type 2 Diabetes based on biometric and metabolic measurements.",
        "fields": [
            {
                "name": "pregnancies",
                "label": "Pregnancies",
                "type": "int",
                "min": 0,
                "max": 20,
                "default": 1,
                "step": 1,
                "unit": "count",
                "description": "Number of times pregnant"
            },
            {
                "name": "glucose",
                "label": "Plasma Glucose",
                "type": "float",
                "min": 40.0,
                "max": 300.0,
                "default": 120.0,
                "step": 1.0,
                "unit": "mg/dL",
                "description": "Plasma glucose concentration at 2 hours in an oral glucose tolerance test"
            },
            {
                "name": "blood_pressure",
                "label": "Diastolic Blood Pressure",
                "type": "float",
                "min": 40.0,
                "max": 180.0,
                "default": 72.0,
                "step": 1.0,
                "unit": "mm Hg",
                "description": "Diastolic blood pressure"
            },
            {
                "name": "skin_thickness",
                "label": "Skin Thickness",
                "type": "float",
                "min": 0.0,
                "max": 100.0,
                "default": 20.0,
                "step": 1.0,
                "unit": "mm",
                "description": "Triceps skinfold thickness",
                "requires_lab": True,
                "lab_note": "Specialized measurement: Requires clinical caliper measurement by a trained practitioner."
            },
            {
                "name": "insulin",
                "label": "2-Hour Serum Insulin",
                "type": "float",
                "min": 0.0,
                "max": 850.0,
                "default": 80.0,
                "step": 5.0,
                "unit": "mu U/ml",
                "description": "2-Hour serum insulin",
                "requires_lab": True,
                "lab_note": "Specialized lab test: Requires venipuncture blood draw following oral glucose tolerance test (OGTT)."
            },
            {
                "name": "bmi",
                "label": "Body Mass Index (BMI)",
                "type": "float",
                "min": 12.0,
                "max": 65.0,
                "default": 27.5,
                "step": 0.1,
                "unit": "kg/m²",
                "description": "Weight in kg / (height in m)²"
            },
            {
                "name": "diabetes_pedigree",
                "label": "Diabetes Pedigree Function",
                "type": "float",
                "min": 0.05,
                "max": 2.50,
                "default": 0.45,
                "step": 0.01,
                "unit": "score",
                "description": "Genetic risk score based on family history"
            },
            {
                "name": "age",
                "label": "Age",
                "type": "int",
                "min": 18,
                "max": 120,
                "default": 35,
                "step": 1,
                "unit": "years",
                "description": "Age in years"
            }
        ]
    },
    "heart": {
        "model_id": "heart",
        "title": "Heart Disease Risk Assessment",
        "description": "Evaluate cardiovascular disease likelihood based on clinical examination metrics.",
        "fields": [
            {
                "name": "age",
                "label": "Age",
                "type": "int",
                "min": 18,
                "max": 100,
                "default": 52,
                "step": 1,
                "unit": "years",
                "description": "Patient age in years"
            },
            {
                "name": "sex",
                "label": "Sex",
                "type": "choice",
                "default": 1,
                "choices": [
                    {"value": 1, "label": "Male"},
                    {"value": 0, "label": "Female"}
                ],
                "description": "Biological sex"
            },
            {
                "name": "chest_pain_type",
                "aliases": ["cp"],
                "label": "Chest Pain Type",
                "type": "choice",
                "default": 2,
                "choices": [
                    {"value": 1, "label": "Typical Angina"},
                    {"value": 2, "label": "Atypical Angina"},
                    {"value": 3, "label": "Non-Anginal Pain"},
                    {"value": 4, "label": "Asymptomatic"}
                ],
                "description": "Category of chest discomfort experienced"
            },
            {
                "name": "resting_bp",
                "aliases": ["trestbps"],
                "label": "Resting Blood Pressure",
                "type": "float",
                "min": 80.0,
                "max": 220.0,
                "default": 125.0,
                "step": 1.0,
                "unit": "mm Hg",
                "description": "Resting blood pressure on hospital admission"
            },
            {
                "name": "cholesterol",
                "aliases": ["chol"],
                "label": "Serum Cholesterol",
                "type": "float",
                "min": 100.0,
                "max": 600.0,
                "default": 220.0,
                "step": 1.0,
                "unit": "mg/dL",
                "description": "Serum cholesterol level"
            },
            {
                "name": "fasting_blood_sugar",
                "aliases": ["fbs"],
                "label": "Fasting Blood Sugar > 120 mg/dL",
                "type": "choice",
                "default": 0,
                "choices": [
                    {"value": 0, "label": "False (<= 120 mg/dL)"},
                    {"value": 1, "label": "True (> 120 mg/dL)"}
                ],
                "description": "Fasting blood sugar elevation indicator"
            },
            {
                "name": "resting_ecg",
                "aliases": ["restecg"],
                "label": "Resting ECG Results",
                "type": "choice",
                "default": 0,
                "choices": [
                    {"value": 0, "label": "Normal"},
                    {"value": 1, "label": "ST-T Wave Abnormality"},
                    {"value": 2, "label": "Left Ventricular Hypertrophy"}
                ],
                "description": "Resting electrocardiographic findings"
            },
            {
                "name": "max_heart_rate",
                "aliases": ["thalach"],
                "label": "Maximum Heart Rate Achieved",
                "type": "float",
                "min": 60.0,
                "max": 220.0,
                "default": 150.0,
                "step": 1.0,
                "unit": "bpm",
                "description": "Maximum heart rate achieved during stress test"
            },
            {
                "name": "exercise_angina",
                "aliases": ["exang"],
                "label": "Exercise-Induced Angina",
                "type": "choice",
                "default": 0,
                "choices": [
                    {"value": 0, "label": "No"},
                    {"value": 1, "label": "Yes"}
                ],
                "description": "Angina triggered by exercise"
            },
            {
                "name": "st_depression",
                "aliases": ["oldpeak"],
                "label": "ST Depression (Oldpeak)",
                "type": "float",
                "min": 0.0,
                "max": 7.0,
                "default": 1.0,
                "step": 0.1,
                "unit": "mm",
                "description": "ST depression induced by exercise relative to rest"
            },
            {
                "name": "st_slope",
                "aliases": ["slope"],
                "label": "Slope of Peak Exercise ST",
                "type": "choice",
                "default": 1,
                "choices": [
                    {"value": 1, "label": "Upsloping"},
                    {"value": 2, "label": "Flat"},
                    {"value": 3, "label": "Downsloping"}
                ],
                "description": "Slope of the peak exercise ST segment"
            },
            {
                "name": "num_major_vessels",
                "aliases": ["ca"],
                "label": "Major Vessels Colored (Fluoroscopy)",
                "type": "choice",
                "default": 0,
                "choices": [
                    {"value": 0, "label": "0 vessels"},
                    {"value": 1, "label": "1 vessel"},
                    {"value": 2, "label": "2 vessels"},
                    {"value": 3, "label": "3 vessels"}
                ],
                "description": "Number of major vessels (0-3) colored by fluoroscopy",
                "requires_lab": True,
                "lab_note": "Invasive clinical procedure: Requires cardiac catheterization fluoroscopy X-ray imaging."
            },
            {
                "name": "thalassemia",
                "aliases": ["thal"],
                "label": "Thalassemia Scintigraphy",
                "type": "choice",
                "default": 3,
                "choices": [
                    {"value": 3, "label": "Normal (3)"},
                    {"value": 6, "label": "Fixed Defect (6)"},
                    {"value": 7, "label": "Reversible Defect (7)"}
                ],
                "description": "Thallium heart scan status",
                "requires_lab": True,
                "lab_note": "Specialized nuclear medicine: Requires thallium-201 radioactive myocardial perfusion scan."
            }
        ]
    },
    "sleep": {
        "model_id": "sleep",
        "title": "Sleep Disorder Assessment",
        "description": "Identify risk of Insomnia or Sleep Apnea from lifestyle habits and vital signs.",
        "fields": [
            {
                "name": "age",
                "label": "Age",
                "type": "int",
                "min": 18,
                "max": 100,
                "default": 35,
                "step": 1,
                "unit": "years",
                "description": "Age in years"
            },
            {
                "name": "gender",
                "label": "Gender",
                "type": "choice",
                "default": "Male",
                "choices": [
                    {"value": "Male", "label": "Male"},
                    {"value": "Female", "label": "Female"}
                ],
                "description": "Biological sex"
            },
            {
                "name": "occupation",
                "label": "Occupation",
                "type": "choice",
                "default": "Engineer",
                "choices": [
                    {"value": "Software Engineer", "label": "Software Engineer"},
                    {"value": "Doctor", "label": "Doctor"},
                    {"value": "Teacher", "label": "Teacher"},
                    {"value": "Nurse", "label": "Nurse"},
                    {"value": "Engineer", "label": "Engineer"},
                    {"value": "Accountant", "label": "Accountant"},
                    {"value": "Lawyer", "label": "Lawyer"},
                    {"value": "Salesperson", "label": "Salesperson"},
                    {"value": "Scientist", "label": "Scientist"},
                    {"value": "Manager", "label": "Manager"},
                    {"value": "Sales Representative", "label": "Sales Representative"}
                ],
                "description": "Primary professional occupation"
            },
            {
                "name": "physical_activity",
                "label": "Physical Activity Level",
                "type": "int",
                "min": 0,
                "max": 180,
                "default": 60,
                "step": 5,
                "unit": "min/day",
                "description": "Minutes of moderate to vigorous physical activity daily"
            },
            {
                "name": "bmi_category",
                "label": "BMI Category",
                "type": "choice",
                "default": "Normal",
                "choices": [
                    {"value": "Normal", "label": "Normal Weight"},
                    {"value": "Overweight", "label": "Overweight"},
                    {"value": "Obese", "label": "Obese"}
                ],
                "description": "Body mass classification"
            },
            {
                "name": "systolic_bp",
                "label": "Systolic Blood Pressure",
                "type": "float",
                "min": 80.0,
                "max": 200.0,
                "default": 120.0,
                "step": 1.0,
                "unit": "mm Hg",
                "description": "Upper blood pressure number"
            },
            {
                "name": "diastolic_bp",
                "label": "Diastolic Blood Pressure",
                "type": "float",
                "min": 50.0,
                "max": 130.0,
                "default": 80.0,
                "step": 1.0,
                "unit": "mm Hg",
                "description": "Lower blood pressure number"
            },
            {
                "name": "heart_rate",
                "label": "Resting Heart Rate",
                "type": "int",
                "min": 45,
                "max": 130,
                "default": 72,
                "step": 1,
                "unit": "bpm",
                "description": "Resting heart rate in beats per minute"
            },
            {
                "name": "daily_steps",
                "label": "Daily Steps",
                "type": "int",
                "min": 500,
                "max": 30000,
                "default": 7500,
                "step": 250,
                "unit": "steps",
                "description": "Average step count tracked per day"
            }
        ]
    }
}
