# EXP 3: Develop an Application That Makes Use of Databases

## Aim
To integrate a local **MongoDB** database (`mongodb://127.0.0.1:27017/sewora`, collection `bookings`) with the SEWORA Flutter application using a **Node.js + Express.js + Mongoose** REST API to perform full CRUD (Create, Read, Update, Delete) operations on Tailor Bookings.

## Algorithm
1. **Backend (Node.js + Express + Mongoose)**:
   - Connect to local MongoDB (`mongodb://127.0.0.1:27017/sewora`) in `backend/src/config/db.js`.
   - Define the `Booking` Mongoose schema (`customerName`, `phoneNumber`, `dressType`, `designDescription`, `bookingDate`, `deliveryDate`, `estimatedAmount`, `bookingStatus`) in `backend/src/models/Booking.js`.
   - Implement CRUD controllers (`createBooking`, `getAllBookings`, `getBookingById`, `updateBooking`, `deleteBooking`) in `backend/src/controllers/bookingController.js`.
   - Expose REST endpoints under `/api/bookings` in `backend/src/routes/bookingRoutes.js` and mount them in `backend/src/app.js`.
2. **Frontend (Flutter)**:
   - Create `BookingModel` (`lib/features/bookings/models/booking_model.dart`) with `fromJson` and `toJson`.
   - Create `BookingApiService` (`lib/features/bookings/services/booking_api_service.dart`) using `http` to call `/api/bookings`.
   - Build `BookingListScreen` to display bookings, refresh, edit, and delete with confirmation dialog.
   - Build `BookingFormScreen` to create new bookings or update existing ones.
   - Integrate `/bookings` route into `AppRoutes` and dashboard `AppBar` actions.

## Software Requirements
- **Frontend**: Flutter SDK, Dart, `http`, `google_fonts`, `lucide_icons_flutter`
- **Backend**: Node.js, Express.js, Mongoose, `cors`, `dotenv`
- **Database**: MongoDB Community Server (`mongodb://127.0.0.1:27017/sewora`), MongoDB Compass

## Program / Source Code
- **Flutter**:
  - `lib/features/bookings/models/booking_model.dart`
  - `lib/features/bookings/services/booking_api_service.dart`
  - `lib/features/bookings/screens/booking_list_screen.dart`
  - `lib/features/bookings/screens/booking_form_screen.dart`
- **Backend**:
  - `backend/src/models/Booking.js`
  - `backend/src/controllers/bookingController.js`
  - `backend/src/routes/bookingRoutes.js`
  - `backend/src/app.js`
  - `backend/src/server.js`
  - `backend/src/config/db.js`
  - `backend/package.json`

## Result
The Tailor Booking Management module was successfully implemented with full MongoDB CRUD integration via Express REST APIs.
