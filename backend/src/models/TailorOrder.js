const mongoose = require('mongoose');

const quotationSchema = new mongoose.Schema(
  {
    quotedPrice: {
      type: Number,
      min: 0,
    },
    estimatedDeliveryDate: {
      type: Date,
    },
    additionalInstructions: {
      type: String,
      default: '',
      trim: true,
    },
    sentAt: {
      type: Date,
    },
    customerDecision: {
      type: String,
      enum: ['pending', 'accepted', 'rejected'],
      default: 'pending',
    },
    respondedAt: {
      type: Date,
    },
  },
  { _id: false }
);

const tailorOrderSchema = new mongoose.Schema(
  {
    orderCode: {
      type: String,
      required: true,
      unique: true,
      trim: true,
    },
    tailor: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    customer: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
    },
    customerName: {
      type: String,
      required: true,
      trim: true,
    },
    customerPhone: {
      type: String,
      default: '',
      trim: true,
    },
    customerEmail: {
      type: String,
      default: '',
      trim: true,
    },
    customerAvatar: {
      type: String,
      default: '',
      trim: true,
    },
    category: {
      type: String,
      required: true,
      trim: true,
    },
    garmentType: {
      type: String,
      default: 'Basic Blouse',
      trim: true,
    },
    designImage: {
      type: String,
      default:
        'https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=800&q=80',
      trim: true,
    },
    measurements: {
      type: Map,
      of: String,
      default: {},
    },
    specialInstructions: {
      type: String,
      default: '',
      trim: true,
    },
    requestedDeliveryDate: {
      type: Date,
      required: true,
    },
    estimatedHours: {
      type: Number,
      default: 2,
      min: 0.5,
    },
    quotation: {
      type: quotationSchema,
      default: () => ({}),
    },
    status: {
      type: String,
      enum: [
        'request_received',
        'quoted',
        'accepted',
        'stitching_started',
        'ready_for_delivery',
        'completed',
        'rejected',
      ],
      default: 'request_received',
    },
    amountQuoted: {
      type: Number,
      default: 0,
      min: 0,
    },
    amountReceived: {
      type: Number,
      default: 0,
      min: 0,
    },
    paymentStatus: {
      type: String,
      enum: ['unpaid', 'partial', 'paid'],
      default: 'unpaid',
    },
    scheduledDate: {
      type: Date,
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model('TailorOrder', tailorOrderSchema);
