const express = require('express');
const { body } = require('express-validator');
const { validate } = require('../../middleware/validation');
const { authenticate } = require('../../middleware/auth');
const controller = require('./customer-appointments.controller');

const router = express.Router();

router.use(authenticate);

router.post('/book', [
  body('tenant_id').notEmpty().withMessage('İşletme ID gerekli'),
  body('service_id').notEmpty().withMessage('Hizmet ID gerekli'),
  body('appointment_date').notEmpty().withMessage('Tarih gerekli'),
  body('start_time').notEmpty().withMessage('Başlangıç saati gerekli'),
  validate,
], controller.bookAppointment);

router.get('/my-appointments', controller.getMyAppointments);
router.get('/available-slots', controller.getAvailableSlots);

module.exports = router;
