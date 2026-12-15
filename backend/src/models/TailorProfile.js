const mongoose = require('mongoose');

const DEFAULT_COMPLEXITY_HOURS = {
  'Basic Blouse': 2,
  'Blouse Stitching': 2,
  Kurti: 3,
  'Chudithar Stitching': 3,
  'Salwar Stitching': 3.5,
  Alterations: 1.5,
  'Pant Stitching': 2.5,
  'Custom Dress Design': 6,
  'Bridal Lehenga/Suit': 10,
};

const DEFAULT_STARTING_PRICES = {
  'Blouse Stitching': 450,
  'Chudithar Stitching': 550,
  'Salwar Stitching': 600,
  Alterations: 150,
  'Custom Dress Design': 1200,
  'Pant Stitching': 500,
};

const tailorProfileSchema = new mongoose.Schema(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      unique: true,
    },
    tailorName: {
      type: String,
      required: true,
      trim: true,
    },
    shopName: {
      type: String,
      default: 'SEWORA Tailor Studio',
      trim: true,
    },
    shopLocation: {
      type: String,
      default: 'Indiranagar, Bengaluru',
      trim: true,
    },
    contactPhone: {
      type: String,
      default: '',
      trim: true,
    },
    contactEmail: {
      type: String,
      default: '',
      trim: true,
    },
    profilePhoto: {
      type: String,
      default:
        'https://images.unsplash.com/photo-1556905055-8f358a7a47b2?auto=format&fit=crop&w=900&q=80',
      trim: true,
    },
    services: {
      type: [String],
      default: [
        'Blouse Stitching',
        'Chudithar Stitching',
        'Salwar Stitching',
        'Alterations',
        'Custom Dress Design',
        'Pant Stitching',
      ],
    },
    startingPrices: {
      type: Map,
      of: Number,
      default: () => ({ ...DEFAULT_STARTING_PRICES }),
    },
    dailyWorkingHours: {
      type: Number,
      default: 8,
      min: 1,
      max: 16,
    },
    dailyCapacity: {
      type: Number,
      default: 4,
      min: 1,
      max: 20,
    },
    isAvailable: {
      type: Boolean,
      default: true,
    },
    garmentComplexityHours: {
      type: Map,
      of: Number,
      default: () => ({ ...DEFAULT_COMPLEXITY_HOURS }),
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model('TailorProfile', tailorProfileSchema);
