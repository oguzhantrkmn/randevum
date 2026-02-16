const pool = require('../../config/database');
const { asyncHandler } = require('../../utils/helpers');
const stripe = require('stripe')(process.env.STRIPE_SECRET_KEY);
const { v4: uuidv4 } = require('uuid');

const createPaymentIntent = asyncHandler(async (req, res) => {
  const { appointment_id } = req.body;

  const [appointments] = await pool.execute(
    `SELECT a.*, s.price, s.name as service_name FROM appointments a
     LEFT JOIN services s ON a.service_id = s.id
     WHERE a.id = ? AND a.tenant_id = ?`,
    [appointment_id, req.user.tenantId]
  );

  if (appointments.length === 0) {
    return res.status(404).json({ success: false, message: 'Randevu bulunamadı' });
  }

  const appointment = appointments[0];
  const amount = Math.round(appointment.price * 100); // Convert to kuruş

  const paymentIntent = await stripe.paymentIntents.create({
    amount,
    currency: 'try',
    metadata: {
      appointment_id,
      tenant_id: req.user.tenantId,
    },
  });

  // Save payment record
  const paymentId = uuidv4();
  await pool.execute(
    'INSERT INTO payments (id, tenant_id, appointment_id, amount, stripe_payment_intent_id, status) VALUES (?, ?, ?, ?, ?, ?)',
    [paymentId, req.user.tenantId, appointment_id, appointment.price, paymentIntent.id, 'pending']
  );

  res.json({
    success: true,
    data: {
      clientSecret: paymentIntent.client_secret,
      paymentId,
      amount: appointment.price,
    },
  });
});

const confirmPayment = asyncHandler(async (req, res) => {
  const { payment_id } = req.body;

  await pool.execute(
    'UPDATE payments SET status = ? WHERE id = ? AND tenant_id = ?',
    ['completed', payment_id, req.user.tenantId]
  );

  // Get appointment_id and mark as paid
  const [payments] = await pool.execute('SELECT appointment_id FROM payments WHERE id = ?', [payment_id]);
  if (payments.length > 0) {
    await pool.execute(
      'UPDATE appointments SET is_paid = 1 WHERE id = ? AND tenant_id = ?',
      [payments[0].appointment_id, req.user.tenantId]
    );
  }

  res.json({ success: true, message: 'Ödeme onaylandı' });
});

const getByAppointment = asyncHandler(async (req, res) => {
  const [payments] = await pool.execute(
    'SELECT * FROM payments WHERE appointment_id = ? AND tenant_id = ?',
    [req.params.appointmentId, req.user.tenantId]
  );
  res.json({ success: true, data: payments });
});

module.exports = { createPaymentIntent, confirmPayment, getByAppointment };
