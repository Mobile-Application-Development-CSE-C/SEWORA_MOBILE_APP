import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/sewora_colors.dart';
import '../models/customer_dashboard_models.dart';

/// Clearly labelled sample data for the SEWORA Customer Dashboard UI.
/// Backend MongoDB/live booking integration is not connected in this module.
class SampleCustomerData {
  SampleCustomerData._();

  static const List<StitchingCategory> categories = [
    StitchingCategory(
      id: 'blouse',
      name: 'Blouse Stitching',
      tagline: 'Designer cuts & bridal finish',
      imageUrl:
          'https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=800&q=80',
      icon: LucideIcons.sparkles,
      accentColor: SeworaColors.primaryCoralPink,
      startingPrice: 450,
    ),
    StitchingCategory(
      id: 'chudithar',
      name: 'Chudithar Stitching',
      tagline: 'Crisp drape & modern necklines',
      imageUrl: 'assets/images/chudithar_stitching.jpg',
      icon: LucideIcons.shirt,
      accentColor: SeworaColors.secondaryLavender,
      startingPrice: 550,
    ),
    StitchingCategory(
      id: 'salwar',
      name: 'Salwar Stitching',
      tagline: 'Patiala, palazzo & classic sets',
      imageUrl:
          'https://images.unsplash.com/photo-1558769132-cb1aea458c5e?auto=format&fit=crop&w=800&q=80',
      icon: LucideIcons.scissors,
      accentColor: SeworaColors.accentPeach,
      startingPrice: 600,
    ),
    StitchingCategory(
      id: 'alterations',
      name: 'Alterations',
      tagline: 'Precision resizing & hemming',
      imageUrl:
          'https://images.unsplash.com/photo-1517841905240-472988babdf9?auto=format&fit=crop&w=800&q=80',
      icon: LucideIcons.ruler,
      accentColor: SeworaColors.primaryCoralDark,
      startingPrice: 150,
    ),
    StitchingCategory(
      id: 'custom_dress',
      name: 'Custom Dress Design',
      tagline: 'Runway silhouettes made to fit',
      imageUrl:
          'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?auto=format&fit=crop&w=800&q=80',
      icon: LucideIcons.palette,
      accentColor: SeworaColors.secondaryLavender,
      startingPrice: 1200,
    ),
    StitchingCategory(
      id: 'pant',
      name: 'Pant Stitching',
      tagline: 'Structured trousers & clean lines',
      imageUrl:
          'https://images.unsplash.com/photo-1594938298603-c8148c4dae35?auto=format&fit=crop&w=800&q=80',
      icon: LucideIcons.layers,
      accentColor: SeworaColors.primaryCoralPink,
      startingPrice: 500,
    ),
  ];

  static const List<TailorShop> nearbyTailors = [
    TailorShop(
      id: 't1',
      shopName: 'Atelier Meera Boutique',
      ownerName: 'Meera Krishnan',
      imageUrl:
          'https://images.unsplash.com/photo-1556905055-8f358a7a47b2?auto=format&fit=crop&w=900&q=80',
      rating: 4.9,
      reviewCount: 214,
      distanceKm: 1.2,
      startingPrice: 450,
      services: [
        'Blouse Stitching',
        'Chudithar Stitching',
        'Custom Dress Design',
      ],
      workload: TailorWorkload.low,
      nextAvailableSlot: 'Tomorrow, 11:00 AM',
      experienceYears: 11,
      completedOrders: 1420,
      address: '24 Rose Garden Lane, Indiranagar',
      bio:
          'Specializing in bridal saree blouses, aari embroidery finishing, and bespoke ethnic silhouettes with guaranteed trial-first fitting.',
    ),
    TailorShop(
      id: 't2',
      shopName: 'Silk & Stitch Studio',
      ownerName: 'Kavya Nair',
      imageUrl:
          'https://images.unsplash.com/photo-1558769132-cb1aea458c5e?auto=format&fit=crop&w=900&q=80',
      rating: 4.8,
      reviewCount: 168,
      distanceKm: 2.1,
      startingPrice: 500,
      services: [
        'Salwar Stitching',
        'Chudithar Stitching',
        'Alterations',
      ],
      workload: TailorWorkload.balanced,
      nextAvailableSlot: 'Thu, 3:30 PM',
      experienceYears: 8,
      completedOrders: 980,
      address: '108 MG Road Arcade, 2nd Floor',
      bio:
          'Known for ultra-comfortable daily wear chudithars, pleated Patiala salwars, and same-day express alterations.',
    ),
    TailorShop(
      id: 't3',
      shopName: 'Vogue Thread Tailors',
      ownerName: 'Arjun Menon',
      imageUrl:
          'https://images.unsplash.com/photo-1594938298603-c8148c4dae35?auto=format&fit=crop&w=900&q=80',
      rating: 4.7,
      reviewCount: 132,
      distanceKm: 2.8,
      startingPrice: 500,
      services: [
        'Pant Stitching',
        'Custom Dress Design',
        'Alterations',
      ],
      workload: TailorWorkload.low,
      nextAvailableSlot: 'Tomorrow, 4:00 PM',
      experienceYears: 14,
      completedOrders: 1850,
      address: '17 Crescent Avenue, Koramangala',
      bio:
          'Precision pattern drafting for structured trousers, tailored formalwear, and contemporary custom dresses.',
    ),
    TailorShop(
      id: 't4',
      shopName: 'Zari & Hem Couture',
      ownerName: 'Farhana Begum',
      imageUrl:
          'https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=900&q=80',
      rating: 4.9,
      reviewCount: 289,
      distanceKm: 3.4,
      startingPrice: 650,
      services: [
        'Blouse Stitching',
        'Custom Dress Design',
        'Salwar Stitching',
      ],
      workload: TailorWorkload.high,
      nextAvailableSlot: 'Sat, 10:30 AM',
      experienceYears: 16,
      completedOrders: 2310,
      address: '52 Heritage Plaza, Jayanagar',
      bio:
          'Master couture house crafting custom lehengas, designer padded blouses, and festive ensembles with hand-finished details.',
    ),
    TailorShop(
      id: 't5',
      shopName: 'FitCraft Express',
      ownerName: 'Ramesh Verma',
      imageUrl:
          'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?auto=format&fit=crop&w=900&q=80',
      rating: 4.6,
      reviewCount: 95,
      distanceKm: 0.9,
      startingPrice: 150,
      services: [
        'Alterations',
        'Pant Stitching',
        'Chudithar Stitching',
      ],
      workload: TailorWorkload.low,
      nextAvailableSlot: 'Today, 5:30 PM',
      experienceYears: 9,
      completedOrders: 1120,
      address: '9 Market Street, Near Metro Gate 2',
      bio:
          'Fast, reliable alterations, zipper replacements, trouser tapering, and everyday chudithar tailoring.',
    ),
  ];

  static const List<CustomerBooking> initialBookings = [
    CustomerBooking(
      id: 'SEW-2048',
      tailorName: 'Meera Krishnan',
      shopName: 'Atelier Meera Boutique',
      serviceName: 'Blouse Stitching',
      bookingDate: '12 Dec 2026',
      deliveryDate: '18 Dec 2026',
      status: BookingStatus.inProgress,
      amount: 850,
      imageUrl:
          'https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=800&q=80',
      notes: 'Boat neck with gold piping & back tassels (Sample Order)',
    ),
    CustomerBooking(
      id: 'SEW-2052',
      tailorName: 'Kavya Nair',
      shopName: 'Silk & Stitch Studio',
      serviceName: 'Chudithar Stitching',
      bookingDate: '14 Dec 2026',
      deliveryDate: '21 Dec 2026',
      status: BookingStatus.confirmed,
      amount: 650,
      imageUrl: 'assets/images/chudithar_stitching.jpg',
      notes: 'Cotton lining included, 3/4th sleeves (Sample Order)',
    ),
    CustomerBooking(
      id: 'SEW-1984',
      tailorName: 'Ramesh Verma',
      shopName: 'FitCraft Express',
      serviceName: 'Alterations',
      bookingDate: '02 Dec 2026',
      deliveryDate: '04 Dec 2026',
      status: BookingStatus.delivered,
      amount: 220,
      imageUrl:
          'https://images.unsplash.com/photo-1517841905240-472988babdf9?auto=format&fit=crop&w=800&q=80',
      notes: 'Denim hemming & waist tuck (Sample Order)',
    ),
  ];

  static const List<MeasurementProfile> initialMeasurements = [
    MeasurementProfile(
      id: 'm1',
      profileName: 'Ethnic Wear Standard',
      garmentType: 'Chudithar & Salwar',
      updatedAt: 'Updated 08 Dec 2026',
      accentColor: SeworaColors.primaryCoralPink,
      measurements: {
        'Bust': '35.5 in',
        'Waist': '29.0 in',
        'Hip': '38.0 in',
        'Shoulder': '14.5 in',
        'Sleeve': '16.5 in',
        'Top Length': '41.0 in',
      },
      notes: 'Prefers 1-inch ease at waist for breathable daily wear.',
    ),
    MeasurementProfile(
      id: 'm2',
      profileName: 'Bridal Blouse Fit',
      garmentType: 'Blouse Stitching',
      updatedAt: 'Updated 28 Nov 2026',
      accentColor: SeworaColors.secondaryLavender,
      measurements: {
        'Bust': '35.0 in',
        'Underbust': '29.5 in',
        'Shoulder': '14.0 in',
        'Armhole': '15.5 in',
        'Front Neck': '7.0 in',
        'Blouse Length': '14.5 in',
      },
      notes: 'Padded princess-cut with side zip preference.',
    ),
    MeasurementProfile(
      id: 'm3',
      profileName: 'Tailored Trousers',
      garmentType: 'Pant Stitching',
      updatedAt: 'Updated 15 Nov 2026',
      accentColor: SeworaColors.primaryCoralDark,
      measurements: {
        'Waist': '29.5 in',
        'Hip': '38.5 in',
        'Thigh': '22.0 in',
        'Inseam': '29.0 in',
        'Outseam': '39.5 in',
        'Ankle': '13.5 in',
      },
      notes: 'High-rise cigarette fit with side pockets.',
    ),
  ];
}
