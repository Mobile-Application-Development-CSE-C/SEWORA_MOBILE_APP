# EXP 3: Develop an Application That Makes Use of Databases

## Overview
This experiment integrates a local **MongoDB** database (`mongodb://127.0.0.1:27017/sewora`, collection `bookings`) with the SEWORA Flutter app via a **Node.js + Express.js + Mongoose** REST API, supporting full CRUD operations for Tailor Bookings.

## Implementation Paths
- **Flutter Booking Module**:
  - `lib/features/bookings/models/booking_model.dart`
  - `lib/features/bookings/services/booking_api_service.dart`
  - `lib/features/bookings/screens/booking_list_screen.dart`
  - `lib/features/bookings/screens/booking_form_screen.dart`
- **Backend Booking API**:
  - `backend/src/models/Booking.js`
  - `backend/src/controllers/bookingController.js`
  - `backend/src/routes/bookingRoutes.js`
  - `backend/src/app.js`
- **App Integration**:
  - `lib/core/constants/api_constants.dart`
  - `lib/core/routes/app_routes.dart`
  - `lib/features/dashboard/screens/customer_dashboard_screen.dart`
  - `lib/features/tailor_dashboard/screens/tailor_dashboard_screen.dart`
