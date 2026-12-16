# Prime Locker Pro — Retailer app (Flutter)

The retailer app from the **Prime Locker UI** designs (R-01 to R-29). Front-end only for now:
every screen reads from `lib/data/app_store.dart`, which uses mock data until the backend is ready.

## Set up

```bash
flutter create --org com.primelocker --project-name prime_locker_retailer prime_locker_retailer
cd prime_locker_retailer
# copy in: pubspec.yaml, lib/, test/, assets/ (overwrite the generated files)
flutter pub get
flutter run
```

Needs Flutter 3.19 or newer (Dart 3.3+).

### Android settings (`android/app/src/main/AndroidManifest.xml`)

Inside `<manifest>`, above `<application>`:

```xml
<!-- Poppins is downloaded by google_fonts; release builds need this -->
<uses-permission android:name="android.permission.INTERNET" />

<!-- Lets url_launcher open the dialler, WhatsApp and Maps on Android 11+ -->
<queries>
  <intent><action android:name="android.intent.action.VIEW" /><data android:scheme="https" /></intent>
  <intent><action android:name="android.intent.action.DIAL" /><data android:scheme="tel" /></intent>
</queries>
```

## Demo sign-in (mock mode)

- **Mobile number:** any valid number → any 6-digit code (`000000` shows the error)
- **Username:** `srimobiles` / password `primelocker`

Mock data is set on **27 Sep 2026** (the date in the designs) so the overdue days match. Data is kept in
memory, so restarting the app resets it.

## Folder structure

```
lib/
  main.dart
  app/        theme.dart (colours, gradients, Poppins) · routes.dart (every route ↔ screen code)
  core/       format.dart (₹, dates, IMEI/mobile checks) · launch.dart (call, WhatsApp, maps)
  data/       models.dart · app_store.dart (all data + actions) · mock_seed.dart · api_config.dart
  widgets/    ui.dart (buttons, cards, badges, toggles…) · fields.dart · sheets.dart
  screens/
    auth/       R-06 splash · R-01 login choice · R-28 mobile · R-07 OTP · R-29 username
    shell.dart  bottom tabs: Home · Customers · [Prime QR] · EMI · Account
    home/       R-02 home · R-21 notifications
    enrol/      R-03 customer → R-04 device → R-08 EMI plan → R-09 QR → R-10 done
    customers/  R-11 list · R-12 detail · R-17 EMI schedule
    devices/    R-13 list · R-05 detail & controls · R-14 location · R-15 unlock code · R-20 reminder
    emi/        R-16 EMI dues · R-18 record payment · R-19 receipt
    account/    R-24 more · R-25 settings · R-22 support · R-23 new request · R-26 keys · R-27 request keys
```

## API integration (later)

1. Run with `--dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://…`
2. In `lib/data/app_store.dart`, every method marked `TODO(api)` names the endpoint it expects.
   Replace the mock body with the HTTP call (add `http` or `dio`); screens don't change.
3. Search the project for `TODO(` for the remaining hooks: camera (ID photos, IMEI scan),
   real map, fingerprint, Kannada/Hindi translations.

Rules the mock already follows (same as the web panel):
- A payment must cover whole installments, oldest first, with the ₹50 late fee per late installment.
- Unlocking after payment only happens when nothing else is overdue.
- Enrolling uses 1 key; no keys → enrolment is blocked. Only one key request can wait at a time.
