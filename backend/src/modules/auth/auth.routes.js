const express = require('express');
const { body } = require('express-validator');
const { validate } = require('../../middleware/validation');
const { authenticate } = require('../../middleware/auth');
const controller = require('./auth.controller');

const router = express.Router();

router.post('/register/customer', [
  body('full_name').notEmpty().withMessage('Ad soyad gerekli'),
  body('email').isEmail().withMessage('Geçerli bir e-posta girin'),
  body('password').isLength({ min: 6 }).withMessage('Şifre en az 6 karakter olmalı'),
  validate,
], controller.registerCustomer);

router.post('/register/business', [
  body('business_name').notEmpty().withMessage('İşletme adı gerekli'),
  body('full_name').notEmpty().withMessage('Ad soyad gerekli'),
  body('email').isEmail().withMessage('Geçerli bir e-posta girin'),
  body('password').isLength({ min: 6 }).withMessage('Şifre en az 6 karakter olmalı'),
  validate,
], controller.registerBusiness);

router.post('/login', [
  body('email').isEmail().withMessage('Geçerli bir e-posta girin'),
  body('password').notEmpty().withMessage('Şifre gerekli'),
  validate,
], controller.login);

router.get('/me', authenticate, controller.me);
router.post('/refresh', controller.refreshToken);
router.post('/logout', authenticate, controller.logout);

module.exports = router;
