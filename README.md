# Hostel Management Application

A Flutter + Firebase app for managing a hostel/guest house: guest records,
room inventory, bookings (check-in/check-out), a reports dashboard, and
SMS/email guest communication.

## Features

- **Auth** — Email/password login & registration (Firebase Auth)
- **Guests** — Add, edit, delete guest records (name, phone, email, ID proof, address, notes)
- **Rooms** — Manage room inventory with type, capacity, price, and status (available/occupied/maintenance)
- **Bookings** — Create bookings linking a guest to a room, with date range and auto-calculated total; check-in/check-out/cancel workflow that automatically updates room status
- **Reports** — Dashboard with guest/booking counts, revenue, and an occupancy pie chart
- **Communication** — One-tap SMS and email to any guest, using the phone's native SMS/mail app (no paid API needed)

## Project Structure

```
lib/
  models/          Guest, Room, Booking data classes
  services/        Firebase Auth, Firestore CRUD, SMS/Email launcher
  screens/
    auth/          Login, Register
    home/          Bottom-nav shell
    guests/        List + form
    rooms/         List (grid) + form
    bookings/      List + form
    reports/       Dashboard with charts
```

## Setup

### 1. Prerequisites
- Flutter SDK installed (`flutter --version` to check)
- A Firebase account (free tier is enough)
- Android Studio or Xcode set up for your target platform

### 2. Get the code running

```bash
cd hostel_management
flutter pub get
```

### 3. Connect Firebase (required — the app won't run without this)

The `lib/firebase_options.dart` in this project is a **placeholder**. You must
generate your own:

```bash
# One-time installs
dart pub global activate flutterfire_cli
npm install -g firebase-tools   # if you don't have the Firebase CLI yet
firebase login

# From the project root:
flutterfire configure
```

This will:
1. Ask you to select/create a Firebase project
2. Ask which platforms to configure (choose Android and/or iOS)
3. Automatically register your apps and overwrite `lib/firebase_options.dart`
   with real keys
4. Download `google-services.json` (Android) / `GoogleService-Info.plist` (iOS)
   into the right native folders

### 4. Enable the Firebase services this app uses

In the [Firebase console](https://console.firebase.google.com):
- **Authentication** → Sign-in method → enable **Email/Password**
- **Firestore Database** → Create database (start in production mode)
- Deploy the provided `firestore.rules` file:
  ```bash
  firebase deploy --only firestore:rules
  ```

### 5. Run the app

```bash
flutter run
```

Register an account on first launch, then start adding rooms, guests, and
bookings.

## Data Model (Firestore collections)

- **`guests`** — `{ name, phone, email, idProofNumber, address, notes, createdAt }`
- **`rooms`** — `{ roomNumber, type, capacity, pricePerNight, status, floor }`
- **`bookings`** — `{ guestId, guestName, roomId, roomNumber, checkInDate, checkOutDate, totalAmount, status, createdAt }`

Booking status changes (`checkedIn`, `checkedOut`, `cancelled`) automatically
flip the linked room's `status` field via a Firestore batch write, so room
availability always stays in sync.

## Extending this project

Good next steps if you want to go further for a college project write-up:
- **Push notifications**: add `firebase_messaging` to notify staff of new bookings
- **Automated SMS/Email** (no user tap required): move sending server-side via
  a Cloud Function + Twilio (SMS) or SendGrid (email), triggered on booking
  document writes
- **Role-based access**: add an `admin`/`staff` custom claim and tighten
  `firestore.rules` accordingly
- **PDF invoices**: generate a receipt PDF on checkout using the `pdf` package
- **Search & filters**: add a search bar to guests/bookings using Firestore
  query cursors or Algolia for full-text search

## Troubleshooting

- **"DefaultFirebaseOptions have not been configured"** → you skipped step 3;
  run `flutterfire configure`.
- **SMS/Email button does nothing** → the device/emulator has no SMS or mail
  app installed; test on a real device or one with Gmail installed.
- **Rooms don't show as "available" after checkout** → check that
  `firestore.rules` is deployed and your account is signed in.
