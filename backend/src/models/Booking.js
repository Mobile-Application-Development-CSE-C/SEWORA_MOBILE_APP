const mongoose = require('mongoose');

const bookingSchema = new mongoose.Schema(
  {
    customerName: {
      type: String,
      required: [true, 'Customer name is required.'],
      trim: true,
      minlength: [2, 'Customer name must be at least 2 characters.'],
    },
    phoneNumber: {
      type: String,
      required: [true, 'Phone number is required.'],
      trim: true,
      minlength: [7, 'Please enter a valid phone number.'],
    },
    dressType: {
      type: String,
      required: [true, 'Dress type is required.'],
      trim: true,
    },
    designDescription: {
      type: String,
      required: [true, 'Design description is required.'],
      trim: true,
    },
    bookingDate: {
      type: Date,
      required: [true, 'Booking date is required.'],
    },
    deliveryDate: {
      type: Date,
      required: [true, 'Delivery date is required.'],
    },
    estimatedAmount: {
      type: Number,
      required: [true, 'Estimated amount is required.'],
      min: [0, 'Estimated amount cannot be negative.'],
    },
    bookingStatus: {
      type: String,
      enum: ['Pending', 'In Progress', 'Ready', 'Delivered', 'Cancelled'],
      default: 'Pending',
    },
  },
  {
    timestamps: true,
    collection: 'bookings',
  }
);

module.exports = mongoose.model('Booking', bookingSchema);
