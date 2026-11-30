# Production Dockerfile for HealthMate AI REST API
FROM python:3.11-slim

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PORT=5000 \
    CORS_ORIGINS="*"

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

COPY api/requirements.txt /app/requirements.txt
RUN pip install --no-cache-dir -r /app/requirements.txt

COPY ml/models /app/ml/models
COPY ml/reports /app/ml/reports
COPY api /app/api

EXPOSE 5000

# Execute with Gunicorn production WSGI server
CMD ["gunicorn", "--workers", "2", "--bind", "0.0.0.0:5000", "--timeout", "120", "api.app:app"]
