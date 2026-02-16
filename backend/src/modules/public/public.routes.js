const express = require('express');
const controller = require('./public.controller');

const router = express.Router();

router.get('/categories', controller.getCategories);
router.get('/cities', controller.getCities);
router.get('/cities/:cityId/districts', controller.getDistricts);
router.get('/businesses', controller.getBusinesses);
router.get('/businesses/:id', controller.getBusinessDetail);

module.exports = router;
