# StockFlow WMS

A warehouse management app for Android and the web, built with Flutter. It keeps the whole catalogue and stock ledger on the device, so stock can be found, counted and moved without a connection. Changes queue up locally and sync when the network returns.

**[Try the live demo](https://uzzist.github.io/stock_flow/)** and press **Sign in**. The demo account is already filled in, and changes stay in your browser.

[![Web demo](https://github.com/uzzist/stock_flow/actions/workflows/web.yml/badge.svg)](https://github.com/uzzist/stock_flow/actions/workflows/web.yml)

<p>
  <img src="docs/screenshots/dashboard.png" width="24%" alt="Dashboard with the stock health bar and products to restock">
  <img src="docs/screenshots/products.png" width="24%" alt="Product list with a stock gauge on each row">
  <img src="docs/screenshots/product_details.png" width="24%" alt="Product details with stock on hand and history">
  <img src="docs/screenshots/record_movement.png" width="24%" alt="Recording a stock movement with a live preview">
</p>

## Features

- **Dashboard.** Stock health at a glance, total stock value, and the products to restock first. Every figure is computed from the database and updates as stock moves.
- **Products.** Search by name, SKU or barcode, filter by category and stock level, sort, add, edit and delete.
- **Barcode scanning.** Scan with the camera to open a product, choose one for a stock movement or fill in the product form. An unknown code can be added as a new product straight away.
- **Stock gauges.** Each product shows how full its shelf is, with a notch at the reorder level.
- **Stock movements.** Receive, issue or adjust stock from the dashboard or a product, with large controls and a preview of the result. The ledger is append-only and keeps the running balance.
- **Offline first.** Every screen reads from SQLite. Writes are saved and queued in one transaction, then pushed in order.
- **Secure sessions.** Tokens live in the platform's secure storage. Expired access tokens are refreshed once and shared between waiting requests.
- **Adaptive Material 3 UI.** Light and dark themes, a navigation bar on phones and a navigation rail on wider windows.

<p>
  <img src="docs/screenshots/login.png" width="24%" alt="Sign in screen">
  <img src="docs/screenshots/inventory.png" width="24%" alt="Stock movements grouped by day">
  <img src="docs/screenshots/profile.png" width="24%" alt="Profile with the sync status">
  <img src="docs/screenshots/dashboard_dark.png" width="24%" alt="Dashboard in the dark theme">
</p>

### On the web

The same code runs in the browser, with the database stored on the device there too. Wider windows get side navigation and a two-column dashboard.

<p>
  <img src="docs/screenshots/dashboard_web.png" width="49%" alt="Dashboard in Chrome with side navigation">
  <img src="docs/screenshots/products_web.png" width="49%" alt="Product list in Chrome with search and filters">
</p>

## Architecture

The code is organised by feature, and each feature separates `presentation`, `domain` and `data` where it needs them. The interface only watches the local database. The network never feeds a screen directly.

```mermaid
flowchart LR
  UI[Pages and widgets] --> P[Riverpod providers]
  P --> R[Repositories]
  R <--> DB[(Drift / SQLite)]
  R -->|refresh| API[REST API via Dio]
  DB -->|sync queue| S[Sync service]
  S -->|push in order| API
```

```text
lib/
├── app/          Router, shell and theme
├── core/         Database, network, secure storage, shared widgets
└── features/
    ├── auth/         Sign in, session restore, sign out
    ├── dashboard/    Stock summary
    ├── products/     Catalogue, search, forms
    ├── inventory/    Stock movements
    ├── scanner/      Barcode camera
    ├── sync/         Offline queue
    ├── suppliers/    Supplier data
    └── profile/      Account and sync status
```

### How sync works

1. A change and its queue entry are written in the same database transaction, so neither can exist without the other.
2. The queue runs when the device comes online and whenever a new change is added.
3. Network and server errors leave the change pending for the next attempt.
4. A change the server rejects is marked as failed and holds back later changes to the same product only. It can be retried from the profile screen.
5. A catalogue refresh never overwrites products with unsynced edits, and local stock always comes from the ledger.

### Data integrity

- Tables are `STRICT`, with checks and foreign keys enforced by SQLite.
- Triggers stop stock movements from being edited or deleted.
- Prices are stored as whole cents, never as floating point numbers.
- Schema changes ship as versioned migrations with tests.

## Tech stack

| Area | Packages |
| --- | --- |
| State | `flutter_riverpod` 3 |
| Navigation | `go_router` 18 |
| Database | `drift` |
| Network | `dio`, `connectivity_plus` |
| Models | `freezed`, `json_serializable` |
| Session | `flutter_secure_storage` |
| Scanning | `mobile_scanner` |
| Interface | `material_ui` (Material 3) |

## Getting started

You need a Flutter SDK with Dart 3.13.1 or newer.

```bash
git clone https://github.com/uzzist/stock_flow.git
cd stock_flow
flutter pub get
flutter run
```

To run it in Chrome, or build it for hosting:

```bash
flutter run -d chrome
flutter build web
```

The hosted build goes in `build/web`. Serve it over HTTPS, which browsers require for the camera and for encrypted session storage.

The sign in form is filled with a public [DummyJSON](https://dummyjson.com) demo account, `emilys` / `emilyspass`.

After changing a table or model, regenerate the code:

```bash
dart run build_runner build
```

`web/sqlite3.wasm` and `web/drift_worker.js` run the database in the browser. Replace both with the matching versions when upgrading `drift`.

## Tests

```bash
flutter analyze
flutter test
```

Unit and widget tests cover the database, migrations, token refresh, sync queue, barcode scanning and main screens. An integration test runs the full flow on a device and saves the screenshots on this page:

```bash
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart
```

Every push to `main` runs the analyzer and tests on GitHub Actions, then publishes the web demo if they pass.

## Limitations

- DummyJSON accepts writes but does not store them. New products and stock changes persist on the device only.
- Suppliers and categories have no management screens yet.
- On the web, the page needs a connection to load. Once open, it keeps working offline.
- Tested on Android and in Chrome. The iOS and macOS builds have not been tested.
