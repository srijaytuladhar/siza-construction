# Project Sayogi — Enterprise Business & Construction Management App

Project Sayogi is a premium, enterprise-grade project management mobile application built for businesses (specifically tailored for construction site and business operations). It is designed to act as an all-in-one SaaS product combining project planning, task boards, CRM/leads funnels, warehouse logistics, and financial ledger tracking.

This version is a high-fidelity, production-ready **offline-first prototype** utilizing **Hive** for instant local state persistence.

---

## Tech Stack
- **Framework:** Flutter (latest stable, targetting Android, iOS, and Web)
- **State Management:** Riverpod (StateNotifier controllers managing database synchronizations)
- **Offline Storage:** Hive (no external API calls, persistent user sessions, and auto-seeded logs)
- **App Session:** SharedPreferences (preserves onboarding views, logged-in accounts, and theme modes)
- **Navigation Routing:** GoRouter (nested tab navigations via StatefulShellRoute)
- **Charts Visualization:** fl_chart (custom pie, bar, and line metrics charts)
- **UI Design System:** Material 3 (with Glassmorphic elements, shimmer skeleton loaders, custom buttons, inputs, and beautiful Dark/Light mode support)

---

## Modular Project Architecture
The codebase strictly adheres to **Clean Architecture** patterns separated by feature folders:

```
lib/
├── core/
│   ├── routes/          # GoRouter tab configurations
│   ├── services/        # Hive initialization and database seeding
│   ├── shared/          # Custom widgets, animations, global providers and model definitions
│   └── theme/           # Material 3 light/dark style configurations
└── features/
    ├── auth/            # Onboarding slider, login, sign-up, and forgot password screens
    ├── dashboard/       # Main navigation host shell and Executive dashboard screen
    ├── projects/        # Project listings, interactive Kanban columns, timeline cost logs
    ├── crm/             # Leads pipeline sales funnel charts, call logs, follow-up calendar
    ├── finance/         # Invoices billing log, cash flow bar charts, approvals workflow
    ├── inventory/       # Stock catalog ledger, warehouse dispatches, QR code scan mockup
    ├── notifications/   # System alerts (low-stock warning, billing updates)
    └── profile/         # Settings panel, profile settings, and data resets
```

---

## Getting Started

### Prerequisites
- Flutter SDK (v3.19.0 or higher)
- Dart SDK
- Android Studio / VS Code (with Flutter extensions)

### Installation & Run

1. **Clone the workspace** and navigate to the project directory:
   ```bash
   cd siza-construction
   ```

2. **Download dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run the static analyzer** to ensure clean build conditions:
   ```bash
   flutter analyze
   ```

4. **Launch the application** on an emulator or plugged device:
   ```bash
   flutter run
   ```

---

## Simulated Database Seeding
Upon the very first launch, the local Hive database automatically seeds itself with rich, realistic dummy data so the app looks complete and operational:
- **Default Authentication Account:**
  - **Email:** `manager@sayogi.com`
  - **Password:** `password123`
  - *You can also register a brand new custom account offline which will immediately write into Hive.*
- **Pre-loaded Modules:**
  - 3 large construction projects (Greenvalley Heights, Central Business Plaza, Highway Bypass) containing multiple tasks, milestones, logs, and cost metrics.
  - 5 active CRM leads with call histories and deal valuations.
  - 5 warehouse items (Cement, Steel, Sand, etc.) with low-stock warning triggers.
  - Invoices and expense ledgers ready for payment approvals.

### Resetting & Developer Tools
If you want to clear your offline modifications and reload the original seeded data:
1. Navigate to **Workspace Settings** (Profile icon at the top-right of the dashboard).
2. Click **Re-seed Database**.
3. Confirm the reset. The providers will instantly refresh, resetting the views cleanly.
