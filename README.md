# AayuPath MVP — Two-Sided Smart Ambulance Routing

A working starting point: **User side** (search nearest hospital by distance/ETA, bed availability,
and doctor specialization; send an SOS request) and **Hospital side** (update live bed counts,
manage on-duty doctors, accept/track incoming SOS requests).

## What's included
- `backend/` — Flask + SQLite REST API (auth, hospital search, bed/doctor management, request workflow)
- `frontend/` — Plain HTML/JS dashboards (no build step needed) with a Leaflet map

## How to run

### 1. Backend
```bash
cd backend
python -m venv venv
source venv/bin/activate      # Windows: venv\Scripts\activate
pip install -r requirements.txt
python seed.py                # populates 3 demo hospitals + doctors
python app.py                 # starts API at http://127.0.0.1:5000
```

### 2. Frontend
No build tools needed — just open the files in a browser, or serve them so
`localStorage`/fetch work cleanly:
```bash
cd frontend
python -m http.server 5500
```
Then visit `http://127.0.0.1:5500/index.html`.

If your backend runs on a different host/port, edit `frontend/config.js`.

### 3. Try it out
- Sign up as a **User**, then "Use current location" (or it defaults to Bandra, Mumbai)
  and search — you'll see the 3 seeded demo hospitals ranked by distance/ETA/beds.
- Log in as a **Hospital** using one of the seeded accounts, e.g.
  `hinduja@aayupath.demo` / `password123` — update bed counts or doctors and
  refresh the User search to see it reflected.
- Send an SOS from the User dashboard, then switch to the Hospital dashboard to
  see it appear under "Incoming SOS requests" and change its status.

## What's simplified for the one-day MVP (and what to build next)
- **Ranking** currently uses straight-line (haversine) distance + a simple bed-availability
  score. Next: replace with ACO running on the real OpenStreetMap road graph (`osmnx` +
  `networkx`) and live traffic weighting — this was your original Phase 1/2 approach.
- **Live updates** use polling every 8 seconds. Next: swap in Flask-SocketIO / WebSockets
  for true real-time push (bed count changes, request status, ambulance position).
- **Traffic prediction**: not yet included. Next: train a scikit-learn/XGBoost model on
  historical congestion patterns and feed predicted congestion into the ACO heuristic.
- **Auth** uses a simple JWT — fine for a demo; for production harden token storage/rotation.
- **Multi-ambulance coordination / hospital load-balancing**: not yet included — natural
  "Phase 3" extension once single-request flow is solid.

## Database schema (SQLite, auto-created by `db.create_all()`)
- `users` — patients/dispatchers
- `hospitals` — includes live bed/ICU counts, lat/lng
- `doctors` — linked to a hospital, specialization + on-duty flag
- `requests` — SOS requests linking a user to a hospital, with status lifecycle:
  `pending → accepted → dispatched → arrived` (or `cancelled`)
