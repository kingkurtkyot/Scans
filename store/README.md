# My Store — Professional POS & Inventory Management

A highly scalable, offline-primary Point of Sale (POS) and Inventory Management Flutter application. Built with a focus on data integrity, offline reliability, and professional aesthetics.

## 🚀 Key Features

*   **Offline-First:** Uses local SQLite (via Drift) as the primary source of truth.
*   **Hardened Architecture:** Strict foreign key constraints and optimized indexing for performance and data integrity.
*   **Stateless UI:** Robust state management using Riverpod ensures stability and predictable behavior.
*   **Data Sovereignty:** Built-in SQLite backup and restore system (Direct binary export).
*   **Professional Reporting:** Generate PDF End-of-Day Sales Reports directly from the app.
*   **Onboarding Wizard:** Mandatory business configuration flow for new installs.
*   **AI Integration:** Optional Gemini AI-powered data entry for inventory and restocking (requires internet).
*   **Unified Ecosystem:** Shared configuration for AI, Cloud, and Global Wallets across all mini-apps.
*   **Global Audit Trail:** Comprehensive activity logging for every system mutation with deep-linking support.
*   **Scheduler Mini-App:** Intelligent event management with AI-assisted scheduling and historical archiving.

## 🛠️ Technical Stack

*   **Framework:** Flutter (Clean Architecture)
*   **Database:** SQLite (Drift)
*   **State Management:** Riverpod
*   **Reporting:** PDF & Printing packages
*   **Automation:** Action Rate Limiting & Version Bumping scripts

## 📦 Getting Started

1. Clone the repository.
2. Run `flutter pub get`.
3. Run `dart run build_runner build` to generate database classes.
4. Launch the app to start the Onboarding Wizard.

## 📜 Development Directives

*   **Zero-Analyzer Policy:** Maintain a clean codebase with no analyzer warnings or errors.
*   **Stateless Strategy:** All UI components must be stateless `ConsumerWidget`s unless explicitly justified.
*   **Atomic Transactions:** All financial operations must be wrapped in ACID-compliant transactions.
*   **Schema Synchronization:** Any change to the local Drift database that affects the Supabase bridge MUST be updated in the `supabase_schema.sql` artifact immediately.
*   **Documentation Synchronization:** Every mini-app feature update or new module creation MUST be accompanied by a corresponding update to the `SuperAppGuideScreen` and the project documentation to ensure user-facing guides are never stale.
