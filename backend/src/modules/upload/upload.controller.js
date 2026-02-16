const { v4: uuidv4 } = require('uuid');
const pool = require('../../config/database');
const { asyncHandler } = require('../../utils/helpers');
const path = require('path');
const fs = require('fs');

const uploadAvatar = asyncHandler(async (req, res) => {
  if (!req.file) {
    return res.status(400).json({ success: false, message: 'Fotoğraf yüklenmedi' });
  }

  const avatarUrl = `/uploads/avatars/${req.file.filename}`;

  // Delete old avatar file if exists
  const [users] = await pool.execute('SELECT avatar_url FROM users WHERE id = ?', [req.user.id]);
  if (users[0]?.avatar_url) {
    const oldPath = path.join(__dirname, '../../..', users[0].avatar_url);
    if (fs.existsSync(oldPath)) fs.unlinkSync(oldPath);
  }

  await pool.execute('UPDATE users SET avatar_url = ? WHERE id = ?', [avatarUrl, req.user.id]);

  res.json({ success: true, data: { avatar_url: avatarUrl }, message: 'Profil fotoğrafı güncellendi' });
});

const uploadBusinessPhoto = asyncHandler(async (req, res) => {
  if (!req.file) {
    return res.status(400).json({ success: false, message: 'Fotoğraf yüklenmedi' });
  }

  const [countResult] = await pool.execute(
    'SELECT COUNT(*) as total FROM tenant_photos WHERE tenant_id = ?',
    [req.user.tenantId]
  );
  if (countResult[0].total >= 10) {
    const filePath = path.join(__dirname, '../../..', 'uploads/business-photos', req.file.filename);
    if (fs.existsSync(filePath)) fs.unlinkSync(filePath);
    return res.status(400).json({ success: false, message: 'En fazla 10 fotoğraf yükleyebilirsiniz' });
  }

  const id = uuidv4();
  const photoUrl = `/uploads/business-photos/${req.file.filename}`;

  await pool.execute(
    'INSERT INTO tenant_photos (id, tenant_id, photo_url, sort_order) VALUES (?, ?, ?, ?)',
    [id, req.user.tenantId, photoUrl, countResult[0].total]
  );

  res.status(201).json({
    success: true,
    data: { id, photo_url: photoUrl },
    message: 'İşletme fotoğrafı eklendi',
  });
});

const deleteBusinessPhoto = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const [photos] = await pool.execute(
    'SELECT * FROM tenant_photos WHERE id = ? AND tenant_id = ?',
    [id, req.user.tenantId]
  );

  if (photos.length === 0) {
    return res.status(404).json({ success: false, message: 'Fotoğraf bulunamadı' });
  }

  const filePath = path.join(__dirname, '../../..', photos[0].photo_url);
  if (fs.existsSync(filePath)) fs.unlinkSync(filePath);

  await pool.execute('DELETE FROM tenant_photos WHERE id = ?', [id]);

  res.json({ success: true, message: 'Fotoğraf silindi' });
});

const getBusinessPhotos = asyncHandler(async (req, res) => {
  const [photos] = await pool.execute(
    'SELECT id, photo_url, sort_order FROM tenant_photos WHERE tenant_id = ? ORDER BY sort_order',
    [req.user.tenantId]
  );
  res.json({ success: true, data: photos });
});

module.exports = { uploadAvatar, uploadBusinessPhoto, deleteBusinessPhoto, getBusinessPhotos };
