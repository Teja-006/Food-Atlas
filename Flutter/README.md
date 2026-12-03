# Food Atlas — Flutter Web (mobile-first)

## Run
```powershell
flutter pub get
flutter run -d chrome --web-port 5000 --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

## One-time setup: Google Maps
The Map tab and the restaurant mini-map use the Google Maps JavaScript API.
Open `web/index.html` and replace `YOUR_GOOGLE_MAPS_API_KEY` with your key
(restrict it by HTTP referrer in Google Cloud: localhost:5000 and your Vercel domain).

## Tabs and routes
Bottom bar: Home · Explore · (+ Add) · Map · Account.
Other routes: `/restaurant/<id>`, `/restaurant/<id>/reviews`, `/collections`, `/add-restaurant`, `/edit-profile`, `/settings`.
`/` is an auth gate: signed-in users go straight to the app (session is kept on the device).

## Endpoints to confirm — `lib/core/config/api_endpoints.dart`
- `GET/PUT /users/me`  → profile (falls back to Firebase + this device if the server says no)
- `GET/POST /restaurants/{id}/reviews`  → reviews
Add Restaurant submit/photo upload is still not connected (no POST route known).
