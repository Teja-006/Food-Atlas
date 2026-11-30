# Food Atlas

Food Atlas is a restaurant discovery platform. Users browse and search restaurants, explore them on a map, save favourites, and suggest new places. Every suggestion is reviewed by an administrator in **SecureAccess** before it goes live.

## Features

- **Explore and search** restaurants by name, cuisine or area, with category filters and "Load more" paging.
- **Map** of restaurants with rating pins, a category filter, and "Near me". Dark Google Maps theme.
- **Restaurant pages** with photos (a 3D-style photo carousel), the menu, contact details, directions, and Zomato / Swiggy order links.
- **Save favourites** from any restaurant card or the restaurant page.
- **Add a place**: submit a restaurant with photos, menu image, location pin, and optional delivery links. New categories can be requested.
- **Accounts** via Firebase Authentication (email and Google), with email verification and password reset.
- **Profile** with name, username, phone, location, photo URL and notification settings.
- **Admin review** in SecureAccess: approve or reject submissions. Every decision is recorded with the admin's name and time.

## Architecture

```
            ┌──────────────────────┐
            │  Frontend (Vercel)   │   React + Vite
            │  food-atlas-nine...  │
            └──────┬───────────────┘
                   │ HTTPS (Firebase ID token)
                   ▼
            ┌──────────────────────┐        ┌──────────────────────┐
            │ Food Atlas API       │◀──────▶│ MongoDB Atlas        │
            │ FastAPI (Render)     │        │ FoodAtlas database   │
            └──────▲───────────────┘        └──────────────────────┘
                   │ private admin API (signed 60s token)
            ┌──────┴───────────────┐
            │ SecureAccess         │   Admin console (separate project)
            │ FastAPI + React      │
            └──────────────────────┘
```

Food Atlas and SecureAccess are separate projects with separate databases and are deployed separately. SecureAccess signs short-lived admin tokens with a private key that only it holds. Food Atlas only holds the public key, so it can verify an approval but can't create one.

## Tech stack

| Part | Technology |
|---|---|
| Frontend | React 18, Vite, React Router, Google Maps (`@react-google-maps/api`) |
| Backend | FastAPI, PyMongo, Pydantic, PyJWT |
| Database | MongoDB Atlas (with 2dsphere index for location queries) |
| Auth | Firebase Authentication (users), signed tokens (admins) |
| Images | Cloudinary (unsigned upload preset) |
| Hosting | Vercel (frontend), Render (backend), MongoDB Atlas (database) |

## Project structure

```
Food-Atlas/
├── backend/
│   ├── app/
│   │   ├── main.py            # app, CORS, security headers, routers
│   │   ├── config.py          # settings from environment variables
│   │   ├── db.py              # MongoDB connection and indexes
│   │   ├── deps.py            # auth dependencies (user / admin)
│   │   ├── admin_token.py     # verifies SecureAccess-signed tokens
│   │   ├── submissions.py     # submission workflow rules
│   │   └── routers/           # restaurants, submissions, profile, auth, admin
│   ├── data/restaurants.csv   # seed data
│   ├── seed.py                # loads seed data
│   └── requirements.txt
└── frontend/
    ├── src/
    │   ├── pages/             # Home, Explore, Map, Restaurant, Add, Profile, ...
    │   ├── components/        # Navbar (ui.jsx), Logo, PhotoCarousel, forms
    │   ├── data/              # API hooks and normalisation
    │   ├── lib/               # Maps style, Cloudinary upload, Firebase
    │   ├── auth.jsx           # sign-in state
    │   └── wired.css          # site styles
    ├── vercel.json            # SPA rewrites for Vercel
    └── .env.example
```

## Running locally

You need Node 18+, Python 3.12, and a MongoDB Atlas cluster.

### 1. Backend

```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env      # then fill in the values
uvicorn app.main:app --reload --port 8000
```

Check it's running at http://127.0.0.1:8000/api/health.

To load the sample restaurants (this resets seeded data only; user submissions are kept):

```powershell
python seed.py            # add or update seeded restaurants
python seed.py --reset    # remove seeded restaurants first, then re-add
```

### 2. Frontend

```powershell
cd frontend
npm install
copy .env.example .env      # then fill in the values
npm run dev                 # http://localhost:5173
```

## Environment variables

### Backend (`backend/.env`)

| Variable | Purpose |
|---|---|
| `MONGO_URI` | MongoDB connection string (use the legacy `mongodb://` form if SRV lookups fail on your network) |
| `MONGO_DB` | Database name, `FoodAtlas` |
| `FIREBASE_PROJECT_ID` | Used to verify Firebase ID tokens |
| `CORS_ORIGINS` | Allowed frontend origins, comma-separated, no trailing slash |
| `APP_ENV` | `development` or `production` (production hides `/docs`) |
| `SECUREACCESS_PUBLIC_KEY` | Public key used to verify admin tokens (from SecureAccess) |
| `SECUREACCESS_ISSUER` | `secureaccess` |
| `ADMIN_TOKEN_AUDIENCE` | `food-atlas-admin` |
| `MAX_PENDING_PER_USER` | Pending submissions allowed per user (default 5) |
| `MAX_SUBMISSIONS_PER_DAY` | Submissions per user per day (default 10) |

### Frontend (`frontend/.env`)

| Variable | Purpose |
|---|---|
| `VITE_API_URL` | Backend URL, no trailing slash (for example `http://127.0.0.1:8000` locally) |
| `VITE_FIREBASE_API_KEY`, `VITE_FIREBASE_AUTH_DOMAIN`, `VITE_FIREBASE_PROJECT_ID`, `VITE_FIREBASE_APP_ID` | Firebase web config |
| `VITE_GOOGLE_MAPS_API_KEY` | Google Maps key (restrict it to your domains) |
| `VITE_CLOUDINARY_CLOUD_NAME` | Cloudinary cloud name |
| `VITE_CLOUDINARY_UPLOAD_PRESET` | Unsigned Cloudinary upload preset |

`VITE_` values are public and end up in the browser bundle. Never put secrets (database URIs, signing keys) in a `VITE_` variable.

## Deployment

- **Frontend (Vercel):** set the root directory to `frontend` and add the `VITE_` variables. Add the Vercel domain to Firebase Authorized domains, and to the backend's `CORS_ORIGINS`.
- **Backend (Render):** web service with root directory `backend`, build command `pip install -r requirements.txt`, start command `uvicorn app.main:app --host 0.0.0.0 --port $PORT --proxy-headers`. Set the backend variables in Render's Environment tab, not in the repo.
- **Database:** MongoDB Atlas. Restrict Network Access to the hosts you need, and use a database user that only has access to `FoodAtlas`.
- **Admin console (SecureAccess):** deployed as its own project. Create the first administrator with `python -m app.scripts.create_admin`.

## Security notes

- Secrets live only in `.env` files and hosting dashboards. `.env` files are ignored by Git.
- Restaurant submissions are stored as pending and never appear publicly until an administrator approves them.
- The admin API accepts only tokens signed by SecureAccess, with a one-minute lifetime.
- Login in SecureAccess is rate-limited, and self-registration is off by default.

## Known limitations

- Reviews are not built yet ("coming soon").
- Photo uploads go through Cloudinary; there is no server-side image storage.
- Render's free tier sleeps after inactivity, so the first request can take 30–50 seconds.
- Google Maps requires billing to be enabled on the key's project.

## Licence

Educational project. Add a licence before publishing publicly.