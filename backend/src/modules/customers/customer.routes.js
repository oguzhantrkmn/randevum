const express = require('express');
const { body } = require('express-validator');
const { authenticate } = require('../../middleware/auth');
const { validate } = require('../../middleware/validation');
const controller = require('./customer.controller');

const router = express.Router();
router.use(authenticate);

router.get('/', controller.getAll);
router.get('/:id', controller.getById);
router.post('/', [
  body('full_name').notEmpty().withMessage('Ad soyad gerekli'),
  body('phone').notEmpty().withMessage('Telefon gerekli'),
  validate,
], controller.create);
router.put('/:id', controller.update);
router.delete('/:id', controller.remove);

module.exports = router;
