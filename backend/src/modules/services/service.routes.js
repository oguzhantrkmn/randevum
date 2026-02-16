const express = require('express');
const { body } = require('express-validator');
const { authenticate, authorize } = require('../../middleware/auth');
const { validate } = require('../../middleware/validation');
const controller = require('./service.controller');

const router = express.Router();
router.use(authenticate);

router.get('/', controller.getAll);
router.get('/:id', controller.getById);

router.post('/', authorize('admin', 'business_owner', 'staff'), [
  body('name').notEmpty().withMessage('Hizmet adı gerekli'),
  body('duration').isInt({ min: 1 }).withMessage('Geçerli bir süre girin'),
  body('price').isFloat({ min: 0 }).withMessage('Geçerli bir fiyat girin'),
  validate,
], controller.create);

router.put('/:id', authorize('admin', 'business_owner', 'staff'), controller.update);
router.delete('/:id', authorize('admin', 'business_owner'), controller.remove);

module.exports = router;
