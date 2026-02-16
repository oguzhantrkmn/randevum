const pool = require('../../config/database');
const { asyncHandler } = require('../../utils/helpers');

const getProfile = asyncHandler(async (req, res) => {
  const [tenants] = await pool.execute('SELECT * FROM tenants WHERE id = ?', [req.user.tenantId]);
  if (tenants.length === 0) {
    return res.status(404).json({ success: false, message: 'İşletme bulunamadı' });
  }
  res.json({ success: true, data: tenants[0] });
});

const updateProfile = asyncHandler(async (req, res) => {
  const fields = [];
  const values = [];

  const allowedFields = ['business_name', 'phone', 'address', 'description', 'latitude', 'longitude'];
  for (const field of allowedFields) {
    if (req.body[field] !== undefined) {
      fields.push(`${field} = ?`);
      const val = req.body[field];
      values.push(val === '' ? null : val);
    }
  }

  if (fields.length === 0) {
    return res.status(400).json({ success: false, message: 'Güncellenecek alan belirtilmedi' });
  }

  values.push(req.user.tenantId);
  await pool.execute(`UPDATE tenants SET ${fields.join(', ')} WHERE id = ?`, values);

  const [updated] = await pool.execute('SELECT * FROM tenants WHERE id = ?', [req.user.tenantId]);
  res.json({ success: true, data: updated[0], message: 'İşletme bilgileri güncellendi' });
});

module.exports = { getProfile, updateProfile };
