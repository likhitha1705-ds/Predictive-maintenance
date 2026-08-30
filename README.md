# Predictive Maintenance System

A professional industrial predictive-maintenance dashboard for live machine monitoring,
fault/anomaly detection, Explainable AI, alerts, and email notifications.

---

## Quick Start

### Prerequisites
- Python 3.10+
- Node.js 18+
- npm 9+

---

### 1. Start Backend

**Option A — Double-click:**
```
start_backend.bat
```

**Option B — Manual:**
```bash
cd backend
pip install -r requirements.txt
python app.py
```

Backend runs at: **http://localhost:5000**

---

### 2. Start Frontend

**Option A — Double-click:**
```
start_frontend.bat
```

**Option B — Manual:**
```bash
cd frontend
npm install
npm run dev
```

Frontend runs at: **http://localhost:3000**

---

## Usage

### Step 1 — Train Models
1. Open http://localhost:3000
2. Go to **Train Model Configuration**
3. Click **TRAIN / RETRAIN MODELS**
4. Wait for training to complete (see live log)

This trains:
- Random Forest classifier (200 trees, balanced weights)
- Isolation Forest anomaly detector (contamination = 4.2%)
- SHAP TreeExplainer for feature explanations

### Step 2 — Dataset Demonstration
Once models are trained, go to **Dashboard** and use the Demo Controls:
- **Auto Play** — automatically processes readings one by one
- **Next / Previous** — step through readings manually
- **Go** — jump to a specific reading index

### Step 3 — ThingSpeak Live
1. Go to **ThingSpeak Live**
2. Channel ID, Read API Key, Write API Key are pre-filled
3. Click **TEST CONNECTION** first
4. Click **CONNECT** to start live monitoring

The ThingSpeak channel must have fields that map to:
- `Temperature` or `Motor Temperature` → Motor Temperature (°C)
- `Ambient_Temperature` or `Ambient Temperature` → Ambient Temperature (°C)

If required fields are missing, the system shows:
`INSUFFICIENT DATA FOR PREDICTION` — no random values are used.

---

## Architecture

```
TRAINING:
PREDICTIVE_MAINTENANCE_FINAL_3150.xlsx
  → Cleaned_Data sheet
  → Remove leakage output columns
  → Feature Engineering
  → Preprocessing (StandardScaler)
  → Random Forest (n=200, class_weight=balanced)
  → Isolation Forest (n=200, contamination=0.042)
  → SHAP TreeExplainer
  → Save to backend/saved_models/

LIVE (ThingSpeak connected):
ThingSpeak API
  → Real sensor reading
  → Feature mapping (field1→Temperature etc.)
  → Feature engineering (rolling stats, z-score, rate of change)
  → StandardScaler (saved)
  → Random Forest predict
  → Isolation Forest detect
  → Threshold checking (dataset-derived)
  → SHAP explanation
  → Determine: Normal / Warning / Fault / Anomaly
  → Save to SQLite
  → Generate alert if needed
  → Send email (async SMTP)
  → Update dashboard

OFFLINE (Dataset Demo):
PREDICTIVE_MAINTENANCE_FINAL_3150.xlsx
  → Row-by-row reading
  → Feature engineering
  → Same pipeline as live
  → Dashboard demonstration
```

---

## Pages

| Page | Description |
|------|-------------|
| Dashboard | Live status, KPIs, charts, demo controls |
| Train Model Configuration | Dataset info, train button, metrics, confusion matrix |
| ThingSpeak Live | Connect/disconnect, test, field mapping, live readings |
| Temperature Monitoring | Motor & ambient temp charts, rate of change, stability |
| Explainable AI | SHAP explanations, threshold violations, feature values |
| Alert History | All alerts with severity, explanation, email status |
| Reading History | Every processed reading with full details |
| Model Information | Dataset info, model metrics, feature importance |
| Thresholds | Dataset-derived thresholds, editable per parameter |
| Email Settings | SMTP config, recipients, test email, notification history |

---

## Dataset

- **File:** `backend/data/PREDICTIVE_MAINTENANCE_FINAL_3150.xlsx`
- **Sheet:** `Cleaned_Data`
- **Rows:** 3,150
- **Target:** `Condition` (Normal / Anomaly)
- **Class distribution:** 3,018 Normal · 132 Anomaly

---

## Email Configuration

Pre-configured with:
- **Sender:** predictivemaintenance01@gmail.com
- **SMTP:** smtp.gmail.com:587 (TLS)
- **Recipients:** pratheekshagajendra@gmail.com, adithidatta16@gmail.com
- **Cooldown:** 10 minutes between repeat alerts

To update: Go to **Email Settings** page and click **Save Settings**.

---

## Database

SQLite database at: `backend/data/predictive_maintenance.db`

Tables:
- `readings` — all processed readings
- `alerts` — all generated alerts
- `email_notifications` — email send history
- `threshold_configs` — configurable thresholds
- `model_info` — trained model metadata
- `system_config` — key-value system settings

The architecture is PostgreSQL-ready — change `SQLALCHEMY_DATABASE_URI` in `app.py`.

---

## Notes

- Models are trained **once** and reused for all predictions
- No model retraining happens for each live reading
- Thresholds are **dataset-derived** (5th–95th percentile), not certified safety limits
- The system clearly distinguishes **LIVE** and **DATASET DEMONSTRATION** modes
- All readings, predictions, anomalies, and alerts are permanently stored
