#!/usr/bin/env python3
"""
Remote / local smoke test for the HealthMate AI REST API.
Uses Python standard library only so it runs anywhere.

Usage:
    python scripts/smoke_test_remote.py https://your-service.onrender.com
    python scripts/smoke_test_remote.py http://127.0.0.1:5000
"""

import json
import sys
import time
import urllib.error
import urllib.request


DIABETES_DEMO = {
    "pregnancies": 1,
    "glucose": 120,
    "blood_pressure": 70,
    "skin_thickness": 20,
    "insulin": 79,
    "bmi": 27.5,
    "diabetes_pedigree": 0.47,
    "age": 35,
}

HEART_DEMO = {
    "age": 54,
    "sex": 1,
    "chest_pain_type": 3,
    "resting_bp": 130,
    "cholesterol": 240,
    "fasting_blood_sugar": 0,
    "resting_ecg": 1,
    "max_heart_rate": 150,
    "exercise_angina": 0,
    "st_depression": 1.0,
    "st_slope": 2,
    "num_major_vessels": 0,
    "thalassemia": 3,
}

SLEEP_DEMO = {
    "age": 38,
    "gender": "Male",
    "occupation": "Engineer",
    "physical_activity": 60,
    "bmi_category": "Normal",
    "systolic_bp": 120,
    "diastolic_bp": 80,
    "heart_rate": 70,
    "daily_steps": 7500,
}

INVALID_DIABETES = {
    "pregnancies": 1,
    "glucose": -50,  # out of range -> expect 400
    "blood_pressure": 70,
    "skin_thickness": 20,
    "insulin": 79,
    "bmi": 27.5,
    "diabetes_pedigree": 0.47,
    "age": 35,
}


def call(url, method="GET", payload=None, timeout=75):
    data = None
    headers = {}
    if payload is not None:
        data = json.dumps(payload).encode("utf-8")
        headers["Content-Type"] = "application/json"
    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    t0 = time.perf_counter()
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            body = resp.read().decode("utf-8", errors="replace")
            ms = (time.perf_counter() - t0) * 1000
            return resp.status, json.loads(body), ms
    except urllib.error.HTTPError as e:
        body = e.read().decode("utf-8", errors="replace")
        ms = (time.perf_counter() - t0) * 1000
        try:
            parsed = json.loads(body)
        except Exception:
            parsed = {"raw": body}
        return e.code, parsed, ms
    except Exception as e:
        ms = (time.perf_counter() - t0) * 1000
        return 0, {"error": str(e)}, ms


def main():
    if len(sys.argv) < 2:
        print("Usage: python scripts/smoke_test_remote.py <BASE_URL>")
        sys.exit(2)

    base = sys.argv[1].rstrip("/")
    tests = [
        ("GET /health", "GET", f"{base}/health", None, 200, lambda d: d.get("status") in ("ok", "healthy") and len(d.get("models_loaded", [])) == 3),
        ("GET /models/metrics", "GET", f"{base}/models/metrics", None, 200, lambda d: all(k in d.get("models", {}) for k in ("diabetes", "heart_disease", "sleep_health"))),
        ("POST /predict/diabetes", "POST", f"{base}/predict/diabetes", DIABETES_DEMO, 200, lambda d: "risk_score" in d and "disclaimer" in d),
        ("POST /predict/heart", "POST", f"{base}/predict/heart", HEART_DEMO, 200, lambda d: "risk_score" in d and "disclaimer" in d),
        ("POST /predict/sleep", "POST", f"{base}/predict/sleep", SLEEP_DEMO, 200, lambda d: "risk_score" in d and "disclaimer" in d),
        ("POST /predict/diabetes (invalid)", "POST", f"{base}/predict/diabetes", INVALID_DIABETES, 400, lambda d: "error" in d or "detail" in d),
    ]

    print(f"Smoke testing: {base}\n")
    print(f"{'Check':34s} | {'Status':6s} | {'Latency':9s} | {'Result'}")
    print("-" * 68)
    all_ok = True
    for name, method, url, payload, exp_status, validator in tests:
        status, data, ms = call(url, method=method, payload=payload)
        ok = (status == exp_status) and bool(validator(data))
        if not ok:
            all_ok = False
        res = "PASS" if ok else f"FAIL ({data})"
        print(f"{name:34s} | {status:<6d} | {ms:7.0f}ms | {res}")

    sys.exit(0 if all_ok else 1)


if __name__ == "__main__":
    main()
