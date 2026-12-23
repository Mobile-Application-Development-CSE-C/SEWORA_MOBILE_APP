# EXP 2: Develop an Application That Uses Layout Managers and Event Listeners

## Aim
To develop responsive user interfaces using Flutter layout managers (`Scaffold`, `IndexedStack`, `Column`, `Row`, `ListView`, `GridView`, `Container`, `Card`) and interactive event listeners (`onPressed`, `onTap`, `onChanged`, `TextEditingController`) for the **Customer Dashboard** and **Tailor Dashboard** in SEWORA.

## Algorithm
1. Build `CustomerDashboardScreen` using `Scaffold` with a `BottomNavigationBar` and `IndexedStack` to switch between 5 tabs (Home, Explore Tailors, My Bookings, Measurements, Profile).
2. Implement search and filter event listeners (`TextEditingController`, `onChanged`, `onTap` on category chips) to dynamically filter tailors and bookings.
3. Build `TailorDashboardScreen` with `IndexedStack` tabs, summary stat cards (`TailorStatCard`), and workload management (`WorkloadManagementScreen`).
4. Handle user interactions such as opening `TailorDetailsScreen`, submitting quotations (`QuotationFormSheet`), and updating order statuses via button event listeners.

## Software Requirements
- **Frontend**: Flutter SDK, Dart, `google_fonts`, `lucide_icons_flutter`, `http`
- **IDE**: VS Code / Android Studio

## Program / Source Code
- `lib/features/dashboard/screens/customer_dashboard_screen.dart`
- `lib/features/dashboard/screens/tailor_details_screen.dart`
- `lib/features/dashboard/widgets/service_category_card.dart`
- `lib/features/dashboard/widgets/tailor_card.dart`
- `lib/features/dashboard/widgets/sewora_empty_state.dart`
- `lib/features/tailor_dashboard/screens/tailor_dashboard_screen.dart`
- `lib/features/tailor_dashboard/screens/workload_management_screen.dart`
- `lib/features/tailor_dashboard/screens/request_details_screen.dart`
- `lib/features/tailor_dashboard/screens/quotation_form_sheet.dart`
- `lib/features/tailor_dashboard/screens/tailor_customers_screen.dart`
- `lib/features/tailor_dashboard/screens/tailor_earnings_screen.dart`
- `lib/features/tailor_dashboard/widgets/tailor_stat_card.dart`

> **Note**: This experiment shares the unified Flutter project at the repository root (`pubspec.yaml`, `android/`, `assets/`, `backend/`).

## Output Screenshots
- Customer & Tailor Dashboards are integrated into the unified SEWORA application (`screenshots/`).

## Result
The Customer Dashboard and Tailor Dashboard were successfully implemented using Flutter layout managers and event listeners.
