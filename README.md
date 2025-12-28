# THS Admin Panel ✨

Lightweight Flutter admin dashboard for Total Homecare Services — manage categories, services, orders and users with a Supabase-backed backend. Desktop/web-first admin UX with master/detail lists and NavigationRail.

Quick links
- Entrypoint: [`main`](lib/main.dart) — [lib/main.dart](lib/main.dart)  
- Routing: [`appRouter`](lib/routes/app_router.dart) — [lib/routes/app_router.dart](lib/routes/app_router.dart)  
- Splash: [`SplashScreen`](lib/admin/screens/splash_screen.dart) — [lib/admin/screens/splash_screen.dart](lib/admin/screens/splash_screen.dart)  
- Core scaffold: [`AdminScaffold`](lib/admin/widgets/admin_scaffold.dart) — [lib/admin/widgets/admin_scaffold.dart](lib/admin/widgets/admin_scaffold.dart)  
- Auth provider: [`AuthProvider`](lib/providers/auth_provider.dart) — [lib/providers/auth_provider.dart](lib/providers/auth_provider.dart)  
- Example admin providers:
  - [`AdminCatalogProvider`](lib/admin/providers/admin_catalog_provider.dart) — [lib/admin/providers/admin_catalog_provider.dart](lib/admin/providers/admin_catalog_provider.dart)  
  - [`AdminOrdersProvider`](lib/admin/providers/admin_orders_provider.dart) — [lib/admin/providers/admin_orders_provider.dart](lib/admin/providers/admin_orders_provider.dart)  
- Config template (gitignored): [lib/env.dart](lib/env.dart)  
- Project dependencies: [pubspec.yaml](pubspec.yaml)  
- Ignore file: [.gitignore](.gitignore)

Short description 💡
A pragmatic admin panel focused on web/desktop workflows — authentication gating, CRUD for categories/services, order management, and user listing.

Features 🚀
- Supabase-based authentication, DB and storage integration
- Categories & services CRUD with image uploads
- Orders listing, filtering and status updates
- Users overview & quick actions
- Desktop-first UI: NavigationRail, master/detail, cards
- Provider state management + go_router routing

Tech stack 🧩
- Flutter (stable channel)  
- State management: provider — see [`AuthProvider`](lib/providers/auth_provider.dart) ([lib/providers/auth_provider.dart](lib/providers/auth_provider.dart))  
- Routing: go_router — router in [`app_router`](lib/routes/app_router.dart) ([lib/routes/app_router.dart](lib/routes/app_router.dart))  
- Backend: Supabase (auth, database, storage) — keys expected in [lib/env.dart](lib/env.dart)  
- See exact package versions in [pubspec.yaml](pubspec.yaml)

Folder structure 📁
- lib/
  - main.dart — app entry ([lib/main.dart](lib/main.dart))
  - env.dart — local Supabase keys (gitignored) ([lib/env.dart](lib/env.dart))
  - routes/ — app routing ([lib/routes/app_router.dart](lib/routes/app_router.dart))
  - admin/
    - screens/ — admin UI screens (e.g., [`SplashScreen`](lib/admin/screens/splash_screen.dart) — [lib/admin/screens/splash_screen.dart](lib/admin/screens/splash_screen.dart))
    - widgets/ — shared admin widgets (e.g., [`AdminScaffold`](lib/admin/widgets/admin_scaffold.dart) — [lib/admin/widgets/admin_scaffold.dart](lib/admin/widgets/admin_scaffold.dart))
    - providers/ — admin data providers (e.g., [`AdminCatalogProvider`](lib/admin/providers/admin_catalog_provider.dart) — [lib/admin/providers/admin_catalog_provider.dart](lib/admin/providers/admin_catalog_provider.dart))
  - providers/ — app-level providers (e.g., [`AuthProvider`](lib/providers/auth_provider.dart) — [lib/providers/auth_provider.dart](lib/providers/auth_provider.dart))

Setup instructions 🛠️
1. Clone
```sh
git clone <repo-url>
cd THS-AdminApp-main
```
2. Create local env config (gitignored) at `lib/env.dart`:
```dart
// filepath: lib/env.dart
const env = {
  'supabaseUrl': 'https://your-supabase-url',
  'supabaseAnonKey': 'your-anon-key',
};
```
3. Install deps
```sh
flutter pub get
```
4. Run
```sh
# web
flutter run -d chrome

# or desktop
flutter run
```

Routing & state
- Routing: central `go_router` configuration in [`app_router`](lib/routes/app_router.dart) — [lib/routes/app_router.dart](lib/routes/app_router.dart)  
- State: provider-based ChangeNotifiers (`AuthProvider`, admin providers) — [lib/providers/auth_provider.dart](lib/providers/auth_provider.dart)

Backend / API details 🔌
- Supabase powers auth, database and storage. Initialize Supabase in [`main`](lib/main.dart) with keys from [lib/env.dart](lib/env.dart). Providers under `lib/admin/providers/` execute DB/storage operations.

Screenshots 📸
Replace placeholders with real captures under `docs/screenshots/`:

- Dashboard  
  ![dashboard-placeholder](docs/screenshots/dashboard.png)

- Categories (master/detail)  
  ![categories-placeholder](docs/screenshots/categories.png)

- Orders list & detail  
  ![orders-placeholder](docs/screenshots/orders.png)

Notes & gotchas ⚠️
- `lib/env.dart` is intentionally gitignored. Add your Supabase credentials before running. See [.gitignore](.gitignore).  
- Admin UI optimized for web/desktop widths (NavigationRail, master/detail). Mobile layouts may need adjustments.  
- Check Supabase storage rules before uploading images.

Contributing 🤝
- Fork → branch (feat/...) → commit → PR  
- Keep Provider-based state, follow established folder layout and UI patterns. Add tests for data logic where appropriate.

License 📄
This repository currently contains no LICENSE file. Add one (for example MIT) in `LICENSE` to make it explicit.

Need help bootstrapping `lib/env.dart` or adding screenshot boilerplate in `docs/screenshots/`? I can generate them.