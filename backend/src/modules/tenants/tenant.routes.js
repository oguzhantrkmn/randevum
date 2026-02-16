const express = require('express');
const { authenticate, authorize } = require('../../middleware/auth');
const controller = require('./tenant.controller');

const router = express.Router();

router.use(authenticate);
router.get('/profile', controller.getProfile);
router.put('/profile', authorize('admin', 'business_owner'), controller.updateProfile);

module.exports = router;
