const express = require('express');
const { body } = require('express-validator');
const { authenticate, authorize } = require('../../middleware/auth');
const { validate } = require('../../middleware/validation');
const controller = require('./staff.controller');

const router = express.Router();
router.use(authenticate);
router.use(authorize('admin', 'business_owner'));

router.get('/', controller.getAll);

router.post('/', [
  body('full_name').notEmpty().withMessage('Ad soyad gerekli'),
  body('email').isEmail().withMessage('Geçerli bir e-posta girin'),
  body('password').isLength({ min: 6 }).withMessage('Şifre en az 6 karakter olmalı'),
  validate,
], controller.create);

router.delete('/:id', controller.remove);

module.exports = router;
