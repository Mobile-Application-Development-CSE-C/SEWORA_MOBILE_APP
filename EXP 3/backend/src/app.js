const express = require('express');
const cors = require('cors');
const authRoutes = require('./routes/authRoutes');
const tailorRoutes = require('./routes/tailorRoutes');
const bookingRoutes = require('./routes/bookingRoutes');

const app = express();

app.use(cors());
app.use(express.json({ limit: '100kb' }));

app.get('/api/health', (_req, res) => {
  res.status(200).json({
    success: true,
    service: 'SEWORA API',
    status: 'healthy',
  });
});

app.use('/api/auth', authRoutes);
app.use('/api/tailor', tailorRoutes);
app.use('/api/bookings', bookingRoutes);

app.use((_req, res) => {
  res.status(404).json({
    success: false,
    message: 'Requested endpoint not found.',
  });
});

app.use((err, _req, res, _next) => {
  const statusCode = err.statusCode || 500;
  const message =
    err.name === 'ValidationError'
      ? Object.values(err.errors)
          .map((e) => e.message)
          .join(' ')
      : err.message || 'Internal server error.';

  res.status(statusCode).json({
    success: false,
    message,
  });
});

module.exports = app;
