# Deploying HealthMate AI API to Render (Free Plan)

This guide deploys the Flask REST API (`api/app.py`) to [Render](https://render.com) using the repository's [render.yaml](../render.yaml) Blueprint.

---

## 1. Prerequisites
- A GitHub account with `AbdoFawzi777/healthmate-ai` (public repo, or Render granted access if private).
- **Python runtime match**: The saved models (`ml/models/*.joblib`) were trained with **Python `3.11.17`** and `scikit-learn==1.4.2`. Both `render.yaml` (`PYTHON_VERSION=3.11.17`) and `.python-version` pin this exact version.

---

## 2. Click-by-Click Deployment (Blueprint — Recommended)
1. Go to https://dashboard.render.com and **Sign in with GitHub**.
2. Click **New +** → **Blueprint**.
3. Connect/select the **`healthmate-ai`** repository (`main` branch).
4. Render reads [render.yaml](../render.yaml) automatically:
   - **Service type**: Web Service (`healthmate-ai-api`)
   - **Runtime**: Python (`PYTHON_VERSION = 3.11.17`)
   - **Plan**: **Free**
   - **Build Command**: `pip install -r api/requirements.txt`
   - **Start Command**: `gunicorn --workers 1 --threads 4 --timeout 120 --bind 0.0.0.0:$PORT api.app:app`
   - **Health Check Path**: `/health`
   - **Environment Variables**: `PYTHON_VERSION=3.11.17`, `CORS_ORIGINS=*`
5. Choose your **Region** (pick the one closest to your users, e.g., `Frankfurt (EU Central)` or `Oregon (US West)`).
6. Click **Apply** / **Create Web Service** and wait ~2–4 minutes for the build and health check to pass.
7. Copy the generated HTTPS URL at the top of the service page (e.g., `https://healthmate-ai-api.onrender.com`).
8. Verify in your browser by opening `https://<your-service>.onrender.com/health` — you should see `{"status": "healthy", "models_loaded": ["diabetes", "heart", "sleep"], ...}`.
9. Run the smoke test from your PC:
   ```bash
   python scripts/smoke_test_remote.py https://<your-service>.onrender.com
   ```

*(Alternative: **New + → Web Service** → select repo → set Runtime `Python 3`, Build `pip install -r api/requirements.txt`, Start `gunicorn --workers 1 --threads 4 --timeout 120 --bind 0.0.0.0:$PORT api.app:app`, Health Check `/health`, Env `PYTHON_VERSION=3.11.17`, `CORS_ORIGINS=*`, Plan `Free`.)*

---

## 3. Redeploy & Rollback
- **Redeploy**: Push to `main` (auto-deploys) or click **Manual Deploy → Deploy latest commit** in the Render dashboard.
- **Rollback**: Open the **Events / Deploys** tab in Render, find the previous healthy deploy, and click **Rollback to this deploy** (or `git revert` on `main` and push).

---

## 4. Optional: Reduce Cold Starts with `cron-job.org`
1. Create a free account at https://cron-job.org.
2. Click **Create Cronjob**:
   - **URL**: `https://<your-service>.onrender.com/health`
   - **Schedule**: Every **10 minutes** (`*/10 * * * *`)
   - **Method**: `GET`
3. **Honest limits**: A 10-minute ping keeps the service warm while active, but **does not guarantee zero cold starts** — Render may still recycle/restart free instances anytime, and free-tier monthly instance-hour limits (750 hours/month) still apply if you run multiple free services.

---

## 5. Render Free-Plan Limits
- **Spin-down**: Sleeps after **15 minutes** of no inbound HTTP traffic.
- **Wake-up time**: First request after sleep takes **~30–60 seconds** (the HealthMate AI app shows a *"Waking up the server..."* banner after 4s and auto-retries once).
- **Monthly quota**: **750 free instance hours/month** across your Render account.
- **RAM / CPU**: **~512 MB RAM** (HealthMate API uses ~139 MB with all 3 models loaded under 1 worker) and shared CPU.
- **Restarts & Disk**: Ephemeral filesystem; Render may restart the container at any time (fine here because all models and `metrics.json` are read-only from git, and prediction history lives on the user's phone).
