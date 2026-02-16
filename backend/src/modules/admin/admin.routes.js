const express = require('express');
const { body } = require('express-validator');
const { validate } = require('../../middleware/validation');
const { authenticate, authorize } = require('../../middleware/auth');
const controller = require('./admin.controller');

const router = express.Router();

router.use(authenticate);
router.use(authorize('super_admin'));

router.get('/stats', controller.getStats);
router.get('/tenants', controller.getTenants);
router.patch('/tenants/:id/status', [
  body('is_active').isBoolean().withMessage('is_active alanı gerekli'),
  validate,
], controller.updateTenantStatus);
router.get('/users', controller.getUsers);
router.get('/categories', controller.getAdminCategories);
router.post('/categories', [
  body('name').notEmpty().withMessage('Kategori adı gerekli'),
  validate,
], controller.createCategory);
router.patch('/categories/:id', controller.updateCategory);

module.exports = router;
