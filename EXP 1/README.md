# EXP 1: Implement an Application with Basic Login and Landing Page Creation

## Overview
This experiment implements the landing page and authentication flow (login, registration, and password reset) for **SEWORA – Smart Tailor Booking & Workload Management System**.

## Implementation Paths
- **Landing Page**: `lib/features/landing/screens/landing_screen.dart`
- **Authentication Screens**:
  - `lib/features/auth/screens/login_screen.dart`
  - `lib/features/auth/screens/register_screen.dart`
  - `lib/features/auth/screens/forgot_password_screen.dart`
- **Authentication Models & Services**:
  - `lib/features/auth/models/user_model.dart`
  - `lib/features/auth/services/auth_service.dart`
  - `lib/features/auth/services/secure_storage_service.dart`
- **Backend Auth API**:
  - `backend/src/models/User.js`
  - `backend/src/controllers/authController.js`
  - `backend/src/routes/authRoutes.js`
