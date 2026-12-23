const mongoose = require('mongoose');
const Booking = require('../models/Booking');

const createBooking = async (req, res, next) => {
  try {
    const {
      customerName,
      phoneNumber,
      dressType,
      designDescription,
      bookingDate,
      deliveryDate,
      estimatedAmount,
      bookingStatus,
    } = req.body;

    if (
      !customerName ||
      !phoneNumber ||
      !dressType ||
      !designDescription ||
      !bookingDate ||
      !deliveryDate ||
      estimatedAmount === undefined ||
      estimatedAmount === null
    ) {
      return res.status(400).json({
        success: false,
        message: 'All booking fields are required.',
      });
    }

    const booking = await Booking.create({
      customerName,
      phoneNumber,
      dressType,
      designDescription,
      bookingDate,
      deliveryDate,
      estimatedAmount: Number(estimatedAmount),
      bookingStatus: bookingStatus || 'Pending',
    });

    return res.status(201).json({
      success: true,
      message: 'Booking created successfully.',
      data: booking,
    });
  } catch (error) {
    return next(error);
  }
};

const getAllBookings = async (_req, res, next) => {
  try {
    const bookings = await Booking.find().sort({ createdAt: -1 });
    return res.status(200).json({
      success: true,
      count: bookings.length,
      data: bookings,
    });
  } catch (error) {
    return next(error);
  }
};

const getBookingById = async (req, res, next) => {
  try {
    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid booking ID.',
      });
    }

    const booking = await Booking.findById(id);
    if (!booking) {
      return res.status(404).json({
        success: false,
        message: 'Booking not found.',
      });
    }

    return res.status(200).json({
      success: true,
      data: booking,
    });
  } catch (error) {
    return next(error);
  }
};

const updateBooking = async (req, res, next) => {
  try {
    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid booking ID.',
      });
    }

    const updated = await Booking.findByIdAndUpdate(id, req.body, {
      new: true,
      runValidators: true,
    });

    if (!updated) {
      return res.status(404).json({
        success: false,
        message: 'Booking not found.',
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Booking updated successfully.',
      data: updated,
    });
  } catch (error) {
    return next(error);
  }
};

const deleteBooking = async (req, res, next) => {
  try {
    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid booking ID.',
      });
    }

    const deleted = await Booking.findByIdAndDelete(id);
    if (!deleted) {
      return res.status(404).json({
        success: false,
        message: 'Booking not found.',
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Booking deleted successfully.',
    });
  } catch (error) {
    return next(error);
  }
};

module.exports = {
  createBooking,
  getAllBookings,
  getBookingById,
  updateBooking,
  deleteBooking,
};
