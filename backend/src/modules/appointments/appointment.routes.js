const express = require('express');
const { body } = require('express-validator');
const { authenticate } = require('../../middleware/auth');
const { validate } = require('../../middleware/validation');
const controller = require('./appointment.controller');

const router = express.Router();
router.use(authenticate);

router.get('/', controller.getAll);
router.get('/calendar', controller.getCalendar);
router.get('/upcoming', controller.getUpcoming);
router.get('/:id', controller.getById);
router.post('/', [
  body('customer_id').notEmpty().withMessage('Müşteri gerekli'),
  body('service_id').notEmpty().withMessage('Hizmet gerekli'),
  body('appointment_date').notEmpty().withMessage('Tarih gerekli'),
  body('start_time').notEmpty().withMessage('Başlangıç saati gerekli'),
  validate,
], controller.create);
router.patch('/:id/status', [
  body('status').notEmpty().withMessage('Durum gerekli'),
  validate,
], controller.updateStatus);

module.exports = router;
