const express = require('express');
const { body } = require('express-validator');
const { authenticate } = require('../../middleware/auth');
const { validate } = require('../../middleware/validation');
const controller = require('./payment.controller');

const router = express.Router();
router.use(authenticate);

router.post('/create-intent', [
  body('appointment_id').notEmpty().withMessage('Randevu ID gerekli'),
  validate,
], controller.createPaymentIntent);

router.post('/confirm', [
  body('payment_id').notEmpty().withMessage('Ödeme ID gerekli'),
  validate,
], controller.confirmPayment);

router.get('/appointment/:appointmentId', controller.getByAppointment);

module.exports = router;
