const express = require('express');
const { authenticate, authorize } = require('../../middleware/auth');
const controller = require('./working-hours.controller');

const router = express.Router();
router.use(authenticate);

router.get('/', controller.getAll);
router.put('/', authorize('admin', 'business_owner'), controller.update);

module.exports = router;
