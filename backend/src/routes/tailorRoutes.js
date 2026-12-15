const express = require('express');
const {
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
} = require('../controllers/tailorController');
const { protect, authorize } = require('../middleware/authMiddleware');

const router = express.Router();

router.use(protect, authorize('tailor'));

router.get('/dashboard', getDashboard);
router.get('/profile', getProfile);
router.put('/profile', updateProfile);
router.get('/orders', getOrders);
router.post('/orders', createOrderRequest);
router.post('/orders/seed-sample', seedSampleOrders);
router.post('/orders/:id/quote', sendQuotation);
router.post('/orders/:id/customer-decision', handleCustomerDecision);
router.post('/orders/:id/reject', rejectRequest);
router.patch('/orders/:id/status', updateOrderStatus);
router.get('/workload', getWorkload);
router.get('/customers', getCustomers);
router.get('/earnings', getEarnings);

module.exports = router;
