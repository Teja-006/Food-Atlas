# Food Atlas — Flutter Web (mobile)

Phase 1: design system, onboarding, sign in / sign up (UI and validation),
and the app shell with bottom navigation.

Not connected yet (by design):
- Firebase Authentication. Sign-in shows "not connected yet" until
  `UnconnectedAuthService` is replaced with a Firebase implementation of `AuthService`.
- Restaurant data from the FastAPI backend (Home, Explore, Map, Saved, Account).
- Charminar and biryani photos (placeholders are used; see the TODO comments).

## Run

```powershell
flutter create --platforms=web .   # only if web/ is missing; keeps lib/ as is
flutter pub get
flutter run -d chrome --web-port 5000
```

To test on a phone-sized window in Chrome, open DevTools (F12), turn on the
device toolbar, and pick a phone.

Responsive: on phones the app fills the screen. On wider windows it is centred
at a phone-like width (430px) by `lib/core/layout/phone_frame.dart`, so no browser
device emulation is needed.

Routes: `/` onboarding, `/sign-in`, `/sign-up`, `/home`.
