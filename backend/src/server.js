require('dotenv').config();
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const { errorHandler, notFound } = require('./middleware/error');

const path = require('path');
const authRoutes = require('./modules/auth/auth.routes');
const tenantRoutes = require('./modules/tenants/tenant.routes');
const serviceRoutes = require('./modules/services/service.routes');
const staffRoutes = require('./modules/staff/staff.routes');
const customerRoutes = require('./modules/customers/customer.routes');
const appointmentRoutes = require('./modules/appointments/appointment.routes');
const paymentRoutes = require('./modules/payments/payment.routes');
const dashboardRoutes = require('./modules/dashboard/dashboard.routes');
const workingHoursRoutes = require('./modules/working-hours/working-hours.routes');
const publicRoutes = require('./modules/public/public.routes');
const adminRoutes = require('./modules/admin/admin.routes');
const customerAppointmentRoutes = require('./modules/customer-appointments/customer-appointments.routes');
const uploadRoutes = require('./modules/upload/upload.routes');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(helmet({ crossOriginResourcePolicy: { policy: 'cross-origin' } }));
app.use(cors());
app.use(morgan('dev'));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Static files for uploads
app.use('/uploads', express.static(path.join(__dirname, '../uploads')));

// Health check
app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

// Public routes (no auth required)
app.use('/api/v1', publicRoutes);

// Auth routes
app.use('/api/v1/auth', authRoutes);

// Protected business routes
app.use('/api/v1/tenant', tenantRoutes);
app.use('/api/v1/services', serviceRoutes);
app.use('/api/v1/staff', staffRoutes);
app.use('/api/v1/customers', customerRoutes);
app.use('/api/v1/appointments', appointmentRoutes);
app.use('/api/v1/payments', paymentRoutes);
app.use('/api/v1/dashboard', dashboardRoutes);
app.use('/api/v1/working-hours', workingHoursRoutes);

// Customer appointment routes
app.use('/api/v1/customer', customerAppointmentRoutes);

// Upload routes
app.use('/api/v1/upload', uploadRoutes);

// Admin routes
app.use('/api/v1/admin', adminRoutes);

// Error handling
app.use(notFound);
app.use(errorHandler);

app.listen(PORT, () => {
  console.log(`Randevum API running on port ${PORT}`);
  console.log(`Environment: ${process.env.NODE_ENV || 'development'}`);
});

module.exports = app;
