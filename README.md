# CampusEats

A campus food ordering system with a customer menu, cart, checkout, live order tracking, and admin order management.

## Stack

- React + Vite
- Express
- SQLite database

## Setup

Install Node.js 18 or newer, then run:

```bash
npm install
npm run dev
```

Open `http://localhost:5173`. The Express API runs at `http://localhost:3001`.

## Flutter app

The Flutter client is available in `flutter_app/`.

```bash
cd flutter_app
flutter pub get
flutter run
```

## SQL database

Create or reset a SQLite database with:

```bash
sqlite3 campus_eats.db < sql/campus_eats.sql
```
