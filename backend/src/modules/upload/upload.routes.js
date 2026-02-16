const express = require('express');
const multer = require('multer');
const path = require('path');
const { authenticate, authorize } = require('../../middleware/auth');
const controller = require('./upload.controller');

const router = express.Router();

const avatarStorage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, path.join(__dirname, '../../../uploads/avatars'));
  },
  filename: (req, file, cb) => {
    const ext = path.extname(file.originalname).toLowerCase();
    cb(null, `${req.user.id}-${Date.now()}${ext}`);
  },
});

const businessPhotoStorage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, path.join(__dirname, '../../../uploads/business-photos'));
  },
  filename: (req, file, cb) => {
    const ext = path.extname(file.originalname).toLowerCase();
    cb(null, `${req.user.tenantId}-${Date.now()}${ext}`);
  },
});

const fileFilter = (req, file, cb) => {
  const allowed = ['.jpg', '.jpeg', '.png', '.webp'];
  const ext = path.extname(file.originalname).toLowerCase();
  if (allowed.includes(ext)) {
    cb(null, true);
  } else {
    cb(new Error('Sadece JPG, PNG ve WebP dosyaları kabul edilir'), false);
  }
};

const avatarUpload = multer({ storage: avatarStorage, fileFilter, limits: { fileSize: 5 * 1024 * 1024 } });
const businessPhotoUpload = multer({ storage: businessPhotoStorage, fileFilter, limits: { fileSize: 5 * 1024 * 1024 } });

router.use(authenticate);

router.post('/avatar', avatarUpload.single('avatar'), controller.uploadAvatar);
router.post('/business-photo', authorize('admin', 'business_owner'), businessPhotoUpload.single('photo'), controller.uploadBusinessPhoto);
router.delete('/business-photo/:id', authorize('admin', 'business_owner'), controller.deleteBusinessPhoto);
router.get('/business-photos', authorize('admin', 'business_owner'), controller.getBusinessPhotos);

module.exports = router;
