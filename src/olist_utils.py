"""Shared helpers for the Olist low-review-risk analysis (BAN 5003 Final Project, Stage 2)."""
import os
from pathlib import Path

import numpy as np
import pandas as pd
from sqlalchemy import create_engine, text

SEED = 42
REPO_ROOT = Path(__file__).resolve().parents[1]
SQL_DIR = REPO_ROOT / "sql"
DATA_DIR = REPO_ROOT / "data"
OUT_DIR = REPO_ROOT / "outputs"

# Override with the DATABASE_URL environment variable (see README, "Data load").
DEFAULT_DB_URL = "postgresql+psycopg2://postgres@localhost:5432/olist"


def get_engine():
    url = os.environ.get("DATABASE_URL", DEFAULT_DB_URL)
    if url.startswith("postgresql://"):
        url = url.replace("postgresql://", "postgresql+psycopg2://", 1)
    return create_engine(url)


def run_sql_file(name, engine):
    """Run a committed .sql file from sql/ and return a DataFrame (the query is never inlined in Python)."""
    sql = (SQL_DIR / name).read_text(encoding="utf-8")
    with engine.connect() as conn:
        return pd.read_sql_query(text(sql), conn)


def precision_at_frac(y_true, scores, frac=0.05):
    """Share of the top `frac` highest-scored rows whose label is 1 (ties broken by position)."""
    y_true = np.asarray(y_true)
    scores = np.asarray(scores)
    k = max(1, int(round(len(scores) * frac)))
    top = np.argsort(-scores, kind="stable")[:k]
    return float(y_true[top].mean())


def engineer_features(df):
    """Build model features from the SQL extract. Every input is known when the carrier picks the order up."""
    d = pd.DataFrame(index=df.index)
    day = np.timedelta64(1, "D")
    hour = np.timedelta64(1, "h")
    purchase = pd.to_datetime(df["order_purchase_timestamp"])
    approved = pd.to_datetime(df["order_approved_at"])
    limit = pd.to_datetime(df["shipping_limit_date"])
    carrier = pd.to_datetime(df["order_delivered_carrier_date"])
    est = pd.to_datetime(df["order_estimated_delivery_date"])

    d["est_window_days"] = (est - purchase) / day            # promised delivery window at purchase
    d["est_days_after_pickup"] = (est - carrier) / day       # time left to the promise at pickup
    d["approval_delay_hours"] = (approved - purchase) / hour
    d["handoff_delay_days"] = (carrier - approved) / day     # approval -> carrier pickup
    d["pickup_vs_limit_days"] = (carrier - limit) / day      # > 0: seller handed off after its shipping limit
    d["purchase_dow"] = purchase.dt.dayofweek
    d["purchase_hour"] = purchase.dt.hour
    d["n_items"] = df["n_items"]
    d["n_sellers"] = df["n_sellers"]
    d["log_price_total"] = np.log1p(df["price_total"])
    d["log_freight_total"] = np.log1p(df["freight_total"])
    d["freight_ratio"] = df["freight_total"] / df["price_total"].replace(0, np.nan)
    d["log_weight_g"] = np.log1p(df["weight_g"])
    d["log_volume_cm3"] = np.log1p(df["volume_cm3"])
    d["installments"] = df["installments"]
    d["category"] = df["category"].fillna("unknown")
    d["payment_type"] = df["payment_type"].fillna("unknown")
    d["customer_state"] = df["customer_state"].fillna("unknown")
    d["seller_state"] = df["seller_state"].fillna("unknown")
    d["same_state"] = (df["customer_state"] == df["seller_state"]).astype(int)
    return d


NUMERIC = ["est_window_days", "est_days_after_pickup", "approval_delay_hours", "handoff_delay_days",
           "pickup_vs_limit_days", "purchase_dow", "purchase_hour", "n_items", "n_sellers",
           "log_price_total", "log_freight_total", "freight_ratio", "log_weight_g", "log_volume_cm3",
           "installments", "same_state"]
CATEGORICAL = ["category", "payment_type", "customer_state", "seller_state"]
