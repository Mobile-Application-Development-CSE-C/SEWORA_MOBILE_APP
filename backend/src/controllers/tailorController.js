const TailorProfile = require('../models/TailorProfile');
const TailorOrder = require('../models/TailorOrder');

const ACTIVE_WORKLOAD_STATUSES = new Set([
  'accepted',
  'stitching_started',
  'ready_for_delivery',
]);

const ALLOWED_STATUS_VALUES = new Set([
  'request_received',
  'accepted',
  'stitching_started',
  'ready_for_delivery',
  'completed',
  'rejected',
]);

const toDateKey = (date) => {
  const d = new Date(date);
  if (Number.isNaN(d.getTime())) return '';
  return d.toISOString().split('T')[0];
};

const ensureProfile = async (user) => {
  let profile = await TailorProfile.findOne({ user: user._id });
  if (!profile) {
    profile = await TailorProfile.create({
      user: user._id,
      tailorName: user.fullName,
      shopName: `${user.fullName.split(' ')[0]}'s Stitch Studio`,
      contactPhone: user.phone || '',
      contactEmail: user.email || '',
    });
  }
  return profile;
};

const mapToObject = (val) => {
  if (!val) return {};
  if (val instanceof Map) return Object.fromEntries(val.entries());
  if (typeof val.toObject === 'function') return val.toObject();
  return { ...val };
};

const formatProfile = (profile) => ({
  id: profile._id.toString(),
  userId: profile.user.toString(),
  tailorName: profile.tailorName,
  shopName: profile.shopName,
  shopLocation: profile.shopLocation,
  contactPhone: profile.contactPhone,
  contactEmail: profile.contactEmail,
  profilePhoto: profile.profilePhoto,
  services: profile.services,
  startingPrices: mapToObject(profile.startingPrices),
  dailyWorkingHours: profile.dailyWorkingHours,
  dailyCapacity: profile.dailyCapacity,
  isAvailable: profile.isAvailable,
  garmentComplexityHours: mapToObject(profile.garmentComplexityHours),
});

const formatOrder = (order) => ({
  id: order._id.toString(),
  orderCode: order.orderCode,
  customerName: order.customerName,
  customerPhone: order.customerPhone,
  customerEmail: order.customerEmail,
  customerAvatar: order.customerAvatar,
  category: order.category,
  garmentType: order.garmentType,
  designImage: order.designImage,
  measurements: mapToObject(order.measurements),
  specialInstructions: order.specialInstructions,
  requestedDeliveryDate: order.requestedDeliveryDate,
  estimatedHours: order.estimatedHours,
  quotation: order.quotation
    ? {
        quotedPrice: order.quotation.quotedPrice ?? null,
        estimatedDeliveryDate: order.quotation.estimatedDeliveryDate ?? null,
        additionalInstructions: order.quotation.additionalInstructions || '',
        sentAt: order.quotation.sentAt ?? null,
        customerDecision: order.quotation.customerDecision || 'pending',
        respondedAt: order.quotation.respondedAt ?? null,
      }
    : null,
  status: order.status,
  amountQuoted: order.amountQuoted,
  amountReceived: order.amountReceived,
  paymentStatus: order.paymentStatus,
  scheduledDate:
    order.scheduledDate ||
    order.quotation?.estimatedDeliveryDate ||
    order.requestedDeliveryDate,
  createdAt: order.createdAt,
});

const computeWorkloadSummary = (orders, profile) => {
  const dailyMap = new Map();
  const todayKey = toDateKey(new Date());

  for (const order of orders) {
    if (!ACTIVE_WORKLOAD_STATUSES.has(order.status)) continue;
    const targetDate =
      order.scheduledDate ||
      order.quotation?.estimatedDeliveryDate ||
      order.requestedDeliveryDate;
    const key = toDateKey(targetDate);
    if (!key) continue;

    if (!dailyMap.has(key)) {
      dailyMap.set(key, {
        date: key,
        assignedHours: 0,
        orderCount: 0,
        orders: [],
      });
    }
    const entry = dailyMap.get(key);
    entry.assignedHours += Number(order.estimatedHours || 2);
    entry.orderCount += 1;
    entry.orders.push(formatOrder(order));
  }

  const dailyWorkload = Array.from(dailyMap.values())
    .sort((a, b) => a.date.localeCompare(b.date))
    .map((item) => ({
      ...item,
      remainingHours: Math.max(
        0,
        Number((profile.dailyWorkingHours - item.assignedHours).toFixed(1))
      ),
      isOverloaded:
        item.assignedHours > profile.dailyWorkingHours ||
        item.orderCount > profile.dailyCapacity,
    }));

  const todayEntry = dailyWorkload.find((d) => d.date === todayKey);
  const todayWorkloadHours = todayEntry ? todayEntry.assignedHours : 0;

  return {
    dailyWorkingHours: profile.dailyWorkingHours,
    dailyCapacity: profile.dailyCapacity,
    todayWorkloadHours,
    todayRemainingHours: Math.max(
      0,
      Number((profile.dailyWorkingHours - todayWorkloadHours).toFixed(1))
    ),
    overloadedDays: dailyWorkload.filter((d) => d.isOverloaded).map((d) => d.date),
    dailyWorkload,
    garmentComplexityHours: mapToObject(profile.garmentComplexityHours),
  };
};

const getDashboard = async (req, res, next) => {
  try {
    const profile = await ensureProfile(req.user);
    const orders = await TailorOrder.find({ tailor: req.user._id }).sort({
      createdAt: -1,
    });

    const totalOrders = orders.length;
    const pendingRequests = orders.filter(
      (o) => o.status === 'request_received' || o.status === 'quoted'
    ).length;
    const ordersInProgress = orders.filter((o) =>
      ['accepted', 'stitching_started', 'ready_for_delivery'].includes(o.status)
    ).length;
    const completedOrders = orders.filter(
      (o) => o.status === 'completed'
    ).length;

    const now = new Date();
    const currentMonth = now.getMonth();
    const currentYear = now.getFullYear();

    let totalEarningsReceived = 0;
    let monthlyEarningsReceived = 0;
    let pendingPayments = 0;
    let quotedUnconfirmedAmount = 0;

    for (const o of orders) {
      totalEarningsReceived += Number(o.amountReceived || 0);
      const updated = new Date(o.updatedAt || o.createdAt);
      if (
        updated.getMonth() === currentMonth &&
        updated.getFullYear() === currentYear
      ) {
        monthlyEarningsReceived += Number(o.amountReceived || 0);
      }
      if (
        ['accepted', 'stitching_started', 'ready_for_delivery', 'completed'].includes(
          o.status
        )
      ) {
        pendingPayments += Math.max(
          0,
          Number(o.amountQuoted || 0) - Number(o.amountReceived || 0)
        );
      } else if (o.status === 'quoted') {
        quotedUnconfirmedAmount += Number(o.amountQuoted || 0);
      }
    }

    const workload = computeWorkloadSummary(orders, profile);

    return res.status(200).json({
      success: true,
      profile: formatProfile(profile),
      stats: {
        totalOrders,
        pendingRequests,
        ordersInProgress,
        completedOrders,
        todayWorkloadHours: workload.todayWorkloadHours,
        dailyWorkingHours: profile.dailyWorkingHours,
        monthlyEarningsReceived,
        totalEarningsReceived,
        pendingPayments,
        quotedUnconfirmedAmount,
      },
      orders: orders.map(formatOrder),
      workload,
    });
  } catch (error) {
    return next(error);
  }
};

const getProfile = async (req, res, next) => {
  try {
    const profile = await ensureProfile(req.user);
    return res.status(200).json({
      success: true,
      profile: formatProfile(profile),
    });
  } catch (error) {
    return next(error);
  }
};

const updateProfile = async (req, res, next) => {
  try {
    const profile = await ensureProfile(req.user);
    const {
      tailorName,
      shopName,
      shopLocation,
      contactPhone,
      contactEmail,
      profilePhoto,
      services,
      startingPrices,
      dailyWorkingHours,
      dailyCapacity,
      isAvailable,
      garmentComplexityHours,
    } = req.body;

    if (typeof tailorName === 'string' && tailorName.trim().length >= 2) {
      profile.tailorName = tailorName.trim();
    }
    if (typeof shopName === 'string' && shopName.trim().length >= 2) {
      profile.shopName = shopName.trim();
    }
    if (typeof shopLocation === 'string') {
      profile.shopLocation = shopLocation.trim();
    }
    if (typeof contactPhone === 'string') {
      profile.contactPhone = contactPhone.trim();
    }
    if (typeof contactEmail === 'string') {
      profile.contactEmail = contactEmail.trim();
    }
    if (typeof profilePhoto === 'string' && profilePhoto.trim().isNotEmpty !== false) {
      profile.profilePhoto = profilePhoto.trim() || profile.profilePhoto;
    }
    if (Array.isArray(services)) {
      profile.services = services.map((s) => String(s).trim()).filter(Boolean);
    }
    if (startingPrices && typeof startingPrices === 'object') {
      profile.startingPrices = startingPrices;
    }
    if (dailyWorkingHours !== undefined) {
      const hours = Number(dailyWorkingHours);
      if (Number.isNaN(hours) || hours < 1 || hours > 16) {
        return res.status(400).json({
          success: false,
          message: 'Daily working hours must be between 1 and 16.',
        });
      }
      profile.dailyWorkingHours = hours;
    }
    if (dailyCapacity !== undefined) {
      const cap = Number(dailyCapacity);
      if (Number.isNaN(cap) || cap < 1 || cap > 20) {
        return res.status(400).json({
          success: false,
          message: 'Daily capacity must be between 1 and 20 orders.',
        });
      }
      profile.dailyCapacity = cap;
    }
    if (typeof isAvailable === 'boolean') {
      profile.isAvailable = isAvailable;
    }
    if (garmentComplexityHours && typeof garmentComplexityHours === 'object') {
      profile.garmentComplexityHours = garmentComplexityHours;
    }

    await profile.save();

    return res.status(200).json({
      success: true,
      message: 'Tailor profile updated successfully.',
      profile: formatProfile(profile),
    });
  } catch (error) {
    return next(error);
  }
};

const getOrders = async (req, res, next) => {
  try {
    const { status } = req.query;
    const filter = { tailor: req.user._id };
    if (status && typeof status === 'string') {
      filter.status = status;
    }
    const orders = await TailorOrder.find(filter).sort({ createdAt: -1 });
    return res.status(200).json({
      success: true,
      orders: orders.map(formatOrder),
    });
  } catch (error) {
    return next(error);
  }
};

const createOrderRequest = async (req, res, next) => {
  try {
    const {
      customerName,
      customerPhone,
      customerEmail,
      category,
      garmentType,
      designImage,
      measurements,
      specialInstructions,
      requestedDeliveryDate,
      estimatedHours,
    } = req.body;

    if (!customerName || !category || !requestedDeliveryDate) {
      return res.status(400).json({
        success: false,
        message:
          'Customer name, stitching category, and requested delivery date are required.',
      });
    }

    const orderCode = `SEW-${Math.floor(3000 + Math.random() * 6999)}`;
    const order = await TailorOrder.create({
      orderCode,
      tailor: req.user._id,
      customerName: customerName.trim(),
      customerPhone: (customerPhone || '').trim(),
      customerEmail: (customerEmail || '').trim(),
      category: category.trim(),
      garmentType: (garmentType || category).trim(),
      designImage:
        designImage ||
        'https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=800&q=80',
      measurements: measurements || {},
      specialInstructions: (specialInstructions || '').trim(),
      requestedDeliveryDate: new Date(requestedDeliveryDate),
      estimatedHours: Number(estimatedHours) || 2,
      status: 'request_received',
    });

    return res.status(201).json({
      success: true,
      message: 'Booking request created.',
      order: formatOrder(order),
    });
  } catch (error) {
    return next(error);
  }
};

const sendQuotation = async (req, res, next) => {
  try {
    const { id } = req.params;
    const { quotedPrice, estimatedDeliveryDate, additionalInstructions } =
      req.body;

    const price = Number(quotedPrice);
    if (Number.isNaN(price) || price <= 0) {
      return res.status(400).json({
        success: false,
        message: 'Please enter a valid stitching price greater than 0.',
      });
    }

    const delivery = new Date(estimatedDeliveryDate);
    if (!estimatedDeliveryDate || Number.isNaN(delivery.getTime())) {
      return res.status(400).json({
        success: false,
        message: 'Please select a valid estimated delivery date.',
      });
    }

    const order = await TailorOrder.findOne({ _id: id, tailor: req.user._id });
    if (!order) {
      return res.status(404).json({
        success: false,
        message: 'Booking request not found.',
      });
    }

    const profile = await ensureProfile(req.user);
    const allOrders = await TailorOrder.find({ tailor: req.user._id });
    const workload = computeWorkloadSummary(allOrders, profile);
    const dateKey = toDateKey(delivery);
    const dayEntry = workload.dailyWorkload.find((d) => d.date === dateKey);
    const projectedHours =
      (dayEntry ? dayEntry.assignedHours : 0) + Number(order.estimatedHours || 2);
    const exceedsCapacity = projectedHours > profile.dailyWorkingHours;

    order.quotation = {
      quotedPrice: price,
      estimatedDeliveryDate: delivery,
      additionalInstructions: (additionalInstructions || '').trim(),
      sentAt: new Date(),
      customerDecision: 'pending',
    };
    order.amountQuoted = price;
    order.scheduledDate = delivery;
    order.status = 'quoted';

    await order.save();

    return res.status(200).json({
      success: true,
      message:
        'Quotation sent to customer. Booking will be confirmed once the customer accepts.',
      workloadWarning: exceedsCapacity
        ? `Projected ${projectedHours}h on ${dateKey} exceeds your ${profile.dailyWorkingHours}h daily limit.`
        : null,
      order: formatOrder(order),
    });
  } catch (error) {
    return next(error);
  }
};

const handleCustomerDecision = async (req, res, next) => {
  try {
    const { id } = req.params;
    const { decision } = req.body;

    if (!['accepted', 'rejected'].includes(decision)) {
      return res.status(400).json({
        success: false,
        message: 'Decision must be either accepted or rejected.',
      });
    }

    const order = await TailorOrder.findOne({ _id: id, tailor: req.user._id });
    if (!order) {
      return res.status(404).json({
        success: false,
        message: 'Order not found.',
      });
    }

    if (order.status !== 'quoted') {
      return res.status(400).json({
        success: false,
        message: 'Quotation decision can only be recorded for quoted requests.',
      });
    }

    order.quotation.customerDecision = decision;
    order.quotation.respondedAt = new Date();
    order.status = decision === 'accepted' ? 'accepted' : 'rejected';

    await order.save();

    return res.status(200).json({
      success: true,
      message:
        decision === 'accepted'
          ? 'Customer accepted the quotation. Booking is now confirmed!'
          : 'Customer rejected the quotation.',
      order: formatOrder(order),
    });
  } catch (error) {
    return next(error);
  }
};

const rejectRequest = async (req, res, next) => {
  try {
    const { id } = req.params;
    const order = await TailorOrder.findOne({ _id: id, tailor: req.user._id });
    if (!order) {
      return res.status(404).json({
        success: false,
        message: 'Booking request not found.',
      });
    }

    order.status = 'rejected';
    await order.save();

    return res.status(200).json({
      success: true,
      message: 'Booking request rejected.',
      order: formatOrder(order),
    });
  } catch (error) {
    return next(error);
  }
};

const updateOrderStatus = async (req, res, next) => {
  try {
    const { id } = req.params;
    const { status, amountReceived } = req.body;

    if (!ALLOWED_STATUS_VALUES.has(status)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid order status value.',
      });
    }

    const order = await TailorOrder.findOne({ _id: id, tailor: req.user._id });
    if (!order) {
      return res.status(404).json({
        success: false,
        message: 'Order not found.',
      });
    }

    order.status = status;

    if (amountReceived !== undefined) {
      const paid = Number(amountReceived);
      if (!Number.isNaN(paid) && paid >= 0) {
        order.amountReceived = paid;
        if (order.amountQuoted > 0 && paid >= order.amountQuoted) {
          order.paymentStatus = 'paid';
        } else if (paid > 0) {
          order.paymentStatus = 'partial';
        } else {
          order.paymentStatus = 'unpaid';
        }
      }
    }

    await order.save();

    return res.status(200).json({
      success: true,
      message: 'Order updated successfully.',
      order: formatOrder(order),
    });
  } catch (error) {
    return next(error);
  }
};

const getWorkload = async (req, res, next) => {
  try {
    const profile = await ensureProfile(req.user);
    const orders = await TailorOrder.find({ tailor: req.user._id }).sort({
      scheduledDate: 1,
    });
    const workload = computeWorkloadSummary(orders, profile);

    return res.status(200).json({
      success: true,
      workload,
    });
  } catch (error) {
    return next(error);
  }
};

const getCustomers = async (req, res, next) => {
  try {
    const orders = await TailorOrder.find({ tailor: req.user._id }).sort({
      createdAt: -1,
    });

    const customerMap = new Map();
    for (const order of orders) {
      const key = (order.customerPhone || order.customerEmail || order.customerName)
        .toLowerCase()
        .trim();

      if (!customerMap.has(key)) {
        customerMap.set(key, {
          name: order.customerName,
          phone: order.customerPhone || 'Not provided',
          email: order.customerEmail || 'Not provided',
          savedMeasurements: mapToObject(order.measurements),
          currentBookingStatus: order.status,
          previousOrders: [],
        });
      }
      const entry = customerMap.get(key);
      if (
        Object.keys(entry.savedMeasurements).length === 0 &&
        order.measurements
      ) {
        entry.savedMeasurements = mapToObject(order.measurements);
      }
      entry.previousOrders.push(formatOrder(order));
    }

    return res.status(200).json({
      success: true,
      customers: Array.from(customerMap.values()),
    });
  } catch (error) {
    return next(error);
  }
};

const getEarnings = async (req, res, next) => {
  try {
    const orders = await TailorOrder.find({ tailor: req.user._id }).sort({
      createdAt: -1,
    });

    const now = new Date();
    const currentMonth = now.getMonth();
    const currentYear = now.getFullYear();

    let totalEarningsReceived = 0;
    let monthlyEarningsReceived = 0;
    let completedOrdersTotal = 0;
    let pendingPayments = 0;
    let quotedUnconfirmedTotal = 0;

    for (const o of orders) {
      const quoted = Number(o.amountQuoted || 0);
      const received = Number(o.amountReceived || 0);

      totalEarningsReceived += received;

      const d = new Date(o.updatedAt || o.createdAt);
      if (d.getMonth() === currentMonth && d.getFullYear() === currentYear) {
        monthlyEarningsReceived += received;
      }

      if (o.status === 'completed') {
        completedOrdersTotal += quoted;
      }

      if (
        ['accepted', 'stitching_started', 'ready_for_delivery', 'completed'].includes(
          o.status
        )
      ) {
        pendingPayments += Math.max(0, quoted - received);
      } else if (o.status === 'quoted') {
        quotedUnconfirmedTotal += quoted;
      }
    }

    return res.status(200).json({
      success: true,
      earnings: {
        totalEarningsReceived,
        monthlyEarningsReceived,
        completedOrdersTotal,
        pendingPayments,
        quotedUnconfirmedTotal,
        orders: orders.map(formatOrder),
      },
    });
  } catch (error) {
    return next(error);
  }
};

const seedSampleOrders = async (req, res, next) => {
  try {
    const existingCount = await TailorOrder.countDocuments({
      tailor: req.user._id,
    });
    if (existingCount > 0) {
      const orders = await TailorOrder.find({ tailor: req.user._id }).sort({
        createdAt: -1,
      });
      return res.status(200).json({
        success: true,
        message: 'Existing orders loaded from MongoDB.',
        orders: orders.map(formatOrder),
      });
    }

    const now = Date.now();
    const day = 24 * 60 * 60 * 1000;

    const sampleDocs = [
      {
        orderCode: `SEW-${Math.floor(3100 + Math.random() * 800)}`,
        tailor: req.user._id,
        customerName: 'Ananya Sharma',
        customerPhone: '9845012345',
        customerEmail: 'ananya.s@example.com',
        category: 'Blouse Stitching',
        garmentType: 'Basic Blouse',
        designImage:
          'https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=800&q=80',
        measurements: {
          Bust: '35.5 in',
          Waist: '29.0 in',
          Shoulder: '14.5 in',
          Length: '14.5 in',
        },
        specialInstructions: 'Boat neck with gold piping and back dori.',
        requestedDeliveryDate: new Date(now + 2 * day),
        estimatedHours: 2,
        status: 'request_received',
      },
      {
        orderCode: `SEW-${Math.floor(4100 + Math.random() * 800)}`,
        tailor: req.user._id,
        customerName: 'Divya Nair',
        customerPhone: '9880198765',
        customerEmail: 'divya.nair@example.com',
        category: 'Custom Dress Design',
        garmentType: 'Bridal Lehenga/Suit',
        designImage:
          'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?auto=format&fit=crop&w=800&q=80',
        measurements: {
          Bust: '36.0 in',
          Waist: '30.0 in',
          Hip: '39.0 in',
          Length: '43.0 in',
        },
        specialInstructions:
          'Heavy bridal lehenga blouse & flare lining with can-can.',
        requestedDeliveryDate: new Date(now + 4 * day),
        estimatedHours: 10,
        status: 'request_received',
      },
      {
        orderCode: `SEW-${Math.floor(5100 + Math.random() * 800)}`,
        tailor: req.user._id,
        customerName: 'Priya Menon',
        customerPhone: '9741122334',
        customerEmail: 'priya.m@example.com',
        category: 'Chudithar Stitching',
        garmentType: 'Kurti',
        designImage:
          'https://images.unsplash.com/photo-1558769132-cb1aea458c5e?auto=format&fit=crop&w=800&q=80',
        measurements: {
          Bust: '34.0 in',
          Waist: '28.5 in',
          Sleeve: '16.0 in',
          Length: '41.0 in',
        },
        specialInstructions: 'Cotton lining with side slits.',
        requestedDeliveryDate: new Date(now + 1 * day),
        scheduledDate: new Date(now + 1 * day),
        estimatedHours: 3,
        quotation: {
          quotedPrice: 750,
          estimatedDeliveryDate: new Date(now + 1 * day),
          additionalInstructions: 'Includes pure cotton lining.',
          sentAt: new Date(now - day),
          customerDecision: 'accepted',
          respondedAt: new Date(now - 12 * 3600 * 1000),
        },
        amountQuoted: 750,
        amountReceived: 350,
        paymentStatus: 'partial',
        status: 'stitching_started',
      },
      {
        orderCode: `SEW-${Math.floor(6100 + Math.random() * 800)}`,
        tailor: req.user._id,
        customerName: 'Sneha Reddy',
        customerPhone: '9900112233',
        customerEmail: 'sneha.r@example.com',
        category: 'Pant Stitching',
        garmentType: 'Kurti',
        designImage:
          'https://images.unsplash.com/photo-1594938298603-c8148c4dae35?auto=format&fit=crop&w=800&q=80',
        measurements: {
          Waist: '29.5 in',
          Hip: '38.0 in',
          Inseam: '29.0 in',
        },
        specialInstructions: 'High-waist cigarette pants with pockets.',
        requestedDeliveryDate: new Date(now - 2 * day),
        scheduledDate: new Date(now - 2 * day),
        estimatedHours: 3,
        quotation: {
          quotedPrice: 650,
          estimatedDeliveryDate: new Date(now - 2 * day),
          sentAt: new Date(now - 5 * day),
          customerDecision: 'accepted',
          respondedAt: new Date(now - 4 * day),
        },
        amountQuoted: 650,
        amountReceived: 650,
        paymentStatus: 'paid',
        status: 'completed',
      },
    ];

    const created = await TailorOrder.insertMany(sampleDocs);

    return res.status(201).json({
      success: true,
      message: 'Sample orders seeded into MongoDB.',
      orders: created.map(formatOrder),
    });
  } catch (error) {
    return next(error);
  }
};

module.exports = {
  getDashboard,
  getProfile,
  updateProfile,
  getOrders,
  createOrderRequest,
  sendQuotation,
  handleCustomerDecision,
  rejectRequest,
  updateOrderStatus,
  getWorkload,
  getCustomers,
  getEarnings,
  seedSampleOrders,
};
