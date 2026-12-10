"""AI381 Lab 5 - Churn Prediction API with Prometheus metrics."""

import time

import joblib
import pandas as pd
from fastapi import FastAPI, Request
from fastapi.responses import Response
from prometheus_client import CONTENT_TYPE_LATEST, Counter, Histogram, generate_latest
from pydantic import BaseModel, Field

MODEL_PATH = "model.joblib"
FEATURES = [
    "tenure_months",
    "monthly_charges",
    "contract",
    "internet_service",
    "support_calls",
]

class Customer(BaseModel):
    tenure_months: int = Field(ge=0)
    monthly_charges: float = Field(ge=0)
    contract: str
    internet_service: str
    support_calls: int = Field(ge=0)


app = FastAPI(title="AI381 Lab 5 Churn API")
model = joblib.load(MODEL_PATH)

REQUESTS = Counter(
    "http_requests_total",
    "Total HTTP requests",
    ["path", "status"],
)

LATENCY = Histogram(
    "http_request_duration_seconds",
    "HTTP request latency",
    ["path"],
)

PREDICTIONS = Histogram(
    "churn_prediction_probability",
    "Distribution of predicted churn probabilities",
    buckets=(0.0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0),
)


@app.middleware("http")
async def monitor_requests(request: Request, call_next):
    if request.url.path != "/predict":
        return await call_next(request)

    start = time.perf_counter()
    status = 500

    try:
        response = await call_next(request)
        status = response.status_code
        return response
    finally:
        REQUESTS.labels(path="/predict", status=str(status)).inc()
        LATENCY.labels(path="/predict").observe(
            time.perf_counter() - start
        )


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/metrics")
def metrics():
    return Response(
        content=generate_latest(),
        media_type=CONTENT_TYPE_LATEST,
    )


@app.post("/predict")
def predict(customer: Customer):
    X = pd.DataFrame([customer.model_dump()])[FEATURES]
    probability = float(model.predict_proba(X)[0, 1])

    PREDICTIONS.observe(probability)

    return {"churn_probability": round(probability, 3)}
