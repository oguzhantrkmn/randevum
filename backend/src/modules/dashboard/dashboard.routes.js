const express = require('express');
const { authenticate } = require('../../middleware/auth');
const controller = require('./dashboard.controller');

const router = express.Router();
router.use(authenticate);

router.get('/stats', controller.getStats);

module.exports = router;
