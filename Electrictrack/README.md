# Electrictrack

A simple full-stack EV charging station finder built with:

- **Mobile App (Android):** Flutter & Dart (`mobile_app/`)
- **Backend API:** Node.js, Express & JavaScript (`backend/`)
- **Database:** MongoDB with Mongoose (`backend/src/models/Station.js`)
- **Admin Dashboard:** React.js with Vite (`admin-dashboard/`)

## Folder Structure

```text
Electrictrack/
├── backend/                          # Node.js + Express + MongoDB API
│   ├── .env.example                  # Sample environment variables
│   ├── package.json                  # Backend dependencies & scripts
│   └── src/
│       ├── config/db.js              # MongoDB connection setup
│       ├── models/Station.js         # Mongoose schema for EV stations
│       ├── controllers/
│       │   └── stationController.js  # CRUD, search, filter & distance logic
│       ├── routes/stationRoutes.js   # /api/stations REST endpoints
│       ├── seed.js                   # Sample station seed script
│       └── server.js                 # Express app entry point
├── admin-dashboard/                  # React.js (Vite) Admin Panel
│   ├── index.html
│   ├── package.json
│   ├── vite.config.js                # Proxies /api to localhost:5000
│   └── src/
│       ├── api/stations.js           # Fetch helper for backend API
│       ├── components/
│       │   ├── StatsCards.jsx        # Summary metrics cards
│       │   ├── StationForm.jsx       # Create / edit station form
│       │   └── StationTable.jsx      # Searchable station table
│       ├── App.jsx                   # Dashboard state & layout
│       ├── index.css                 # Styling
│       └── main.jsx                  # React entry point
├── mobile_app/                       # Flutter + Dart Android App
│   ├── pubspec.yaml                  # Flutter dependencies (http)
│   ├── android/app/src/main/
│   │   └── AndroidManifest.xml       # INTERNET permission & app metadata
│   └── lib/
│       ├── main.dart                 # App entry point & theme
│       ├── models/station.dart       # Station Dart model
│       ├── services/api_service.dart # REST API client
│       ├── widgets/station_card.dart # Station list card widget
│       └── screens/
│           ├── home_screen.dart      # Search, filter & list screen
│           └── station_detail_screen.dart # Full station details screen
├── .gitignore
└── README.md
```

## Quick Start

### 1. Backend (Node.js + MongoDB)

```bash
cd Electrictrack/backend
copy .env.example .env
npm install
npm run seed
npm run dev
```

API runs at `http://localhost:5000`.

Endpoints:
- `GET /api/health`
- `GET /api/stations` (optional query params: `search`, `city`, `status`, `connector`, `lat`, `lng`)
- `GET /api/stations/stats`
- `GET /api/stations/:id`
- `POST /api/stations`
- `PUT /api/stations/:id`
- `DELETE /api/stations/:id`

### 2. Admin Dashboard (React.js)

```bash
cd Electrictrack/admin-dashboard
npm install
npm run dev
```

Opens at `http://localhost:5173`. Requests to `/api` are proxied to `http://localhost:5000`.

### 3. Mobile App (Flutter / Android)

```bash
cd Electrictrack/mobile_app
flutter pub get
flutter run
```

- On an Android emulator, the default API URL is `http://10.0.2.2:5000/api`.
- On a physical Android device, pass your computer's LAN IP:
  ```bash
  flutter run --dart-define=API_URL=http://<YOUR_PC_IP>:5000/api
  ```
