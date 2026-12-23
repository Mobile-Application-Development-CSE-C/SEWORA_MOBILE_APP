# EXP 1: Implement an Application with Basic Login and Landing Page Creation

## Aim
To design and implement a basic Landing Page and Authentication (Login, Registration, and Forgot Password) module for the **SEWORA – Smart Tailor Booking & Workload Management System** using Flutter.

## Algorithm
1. Initialize the Flutter application with the SEWORA theme (`SeworaColors`, Poppins typography) and named routes (`AppRoutes`).
2. Render `LandingScreen` as the initial route (`/`) showcasing SEWORA branding, hero section, and navigation buttons to Login/Register.
3. Navigate to `LoginScreen` (`/login`) or `RegisterScreen` (`/register`) using `Navigator.pushNamed`.
4. Validate user inputs (email, password) using `Validators` and authenticate via `AuthService` against the Express + MongoDB backend.
5. Store the JWT token securely using `SecureStorageService` and route the user to the appropriate dashboard (`CustomerDashboardScreen` or `TailorDashboardScreen`).

## Software Requirements
- **Frontend**: Flutter SDK, Dart, `google_fonts`, `lucide_icons_flutter`, `flutter_secure_storage`, `http`
- **Backend**: Node.js, Express.js, MongoDB, Mongoose, `jsonwebtoken`, `bcryptjs`
- **IDE**: VS Code / Android Studio

## Program / Source Code
- `lib/main.dart`
- `lib/features/landing/screens/landing_screen.dart`
- `lib/features/auth/screens/login_screen.dart`
- `lib/features/auth/screens/register_screen.dart`
- `lib/features/auth/screens/forgot_password_screen.dart`
- `lib/features/auth/models/user_model.dart`
- `lib/features/auth/services/auth_service.dart`
- `lib/features/auth/services/secure_storage_service.dart`
- `lib/core/` & `lib/shared/`

> **Note**: This experiment shares the unified Flutter project at the repository root (`pubspec.yaml`, `android/`, `assets/`, `backend/`).

## Output Screenshots
### Landing Page
![Landing Page](screenshots/landing.png)

### Login Screen
![Login Screen](screenshots/login.png)

## Result
The Landing Page and Authentication (Login, Register, Forgot Password) screens were successfully implemented and verified in the SEWORA Flutter application.
