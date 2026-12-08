# Food Atlas

**Discover. Explore. Save your favourite restaurants.**

Food Atlas is a restaurant discovery platform that makes finding and exploring restaurants easier. Users can discover restaurants, explore details, view locations, save favourites, and contribute by submitting new places.

The platform consists of a React web application and a Flutter mobile application, powered by a shared FastAPI backend and MongoDB database.

## Features

- **Restaurant Discovery** – Browse and search restaurants across different locations.
- **Category Filters** – Explore restaurants by cuisine and category.
- **Restaurant Details** – View photos, menus, contact information, and other details.
- **Location & Directions** – Find restaurants on the map and navigate to them.
- **Saved Places** – Bookmark favourite restaurants for quick access.
- **User Accounts** – Sign in and manage your profile.
- **Restaurant Submissions** – Submit new restaurants to the platform.
- **Admin Management** – Review, approve, or reject restaurant submissions.

## Tech Stack

| Component | Technologies |
|---|---|
| Web Application | React, Vite |
| Mobile Application | Flutter, Dart |
| Backend | Python, FastAPI |
| Database | MongoDB Atlas |
| Authentication | Firebase Authentication |
| Maps | Google Maps |
| Deployment | Vercel, Render |

## Architecture

```text
 ┌──────────────────────────┐       ┌──────────────────────────┐
 │     WEB APPLICATION      │       │    MOBILE APPLICATION   │
 │                          │       │                          │
 │     React + Vite         │       │     Flutter              │
 │     Vercel               │       │                          │
 └────────────┬─────────────┘       └────────────┬─────────────┘
              │                                  │
              └────────────────┬─────────────────┘
                               │
                   ┌───────────▼───────────┐
                   │    FIREBASE AUTH     │
                   │  User Authentication │
                   │  Firebase ID Tokens  │
                   └───────────┬───────────┘
                               │
                         HTTPS Requests
                               │
                               ▼
                 ┌────────────────────────────┐
                 │                            │
                 │       FOOD ATLAS API       │◀──────────────────┐
                 │       FastAPI · Render     │                   │
                 │                            │                   │
                 │  • User APIs               │    Private Admin  │
                 │  • Restaurant APIs         │    API Requests   │
                 │  • Saved Places            │                   │
                 │  • Restaurant Submissions  │                   │
                 │  • Admin Endpoints         │                   │
                 │                            │                   │
                 └──────────────┬─────────────┘                   │
                                │                                 │
                                │                         ┌───────┴────────────┐
                                │                         │                    │
                                ▼                         │    SECUREACCESS    │
                  ┌────────────────────────┐              │                    │
                  │                        │              │   Admin Console    │
                  │     MONGODB ATLAS      │              │   React + FastAPI  │
                  │                        │              │   Separate Project │
                  │     FoodAtlas DB       │              │                    │
                  │                        │              └────────────────────┘
                  └────────────────────────┘
```

### Authentication

- **Web & Mobile:** Both applications use Firebase Authentication and send Firebase ID tokens to the Food Atlas API.
- **Admin:** SecureAccess uses signed, short-lived tokens to access private admin endpoints.
- **Database:** The Food Atlas API handles database operations through MongoDB Atlas.

## Project Structure

```text
Food-Atlas/
├── Flutter/       # Flutter mobile application
├── frontend/      # React web application
├── backend/       # FastAPI backend and APIs
└── data/          # Restaurant datasets
```

## Getting Started

**1. Clone the repository**

```bash
git clone https://github.com/Teja-006/Food-Atlas.git
cd Food-Atlas
```

**2. Configure environment variables**

Set up the required environment variables for the backend, web application, and mobile application.

**3. Run the applications**

Follow the setup instructions in each project directory:

- `backend/` – FastAPI server
- `frontend/` – React web application
- `Flutter/` – Flutter mobile application

## Live Demo

[Food Atlas – Web Application](https://food-atlas-nine.vercel.app/)
