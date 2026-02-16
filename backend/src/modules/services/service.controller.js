const { v4: uuidv4 } = require('uuid');
const pool = require('../../config/database');
const { asyncHandler, paginate, paginationMeta } = require('../../utils/helpers');

const getAll = asyncHandler(async (req, res) => {
  const { page, limit, offset } = paginate(req.query.page, req.query.limit);

  const [countResult] = await pool.execute(
    'SELECT COUNT(*) as total FROM services WHERE tenant_id = ?',
    [req.user.tenantId]
  );
  const total = countResult[0].total;

  const [services] = await pool.execute(
    'SELECT * FROM services WHERE tenant_id = ? ORDER BY name ASC LIMIT ? OFFSET ?',
    [req.user.tenantId, limit, offset]
  );

  res.json({
    success: true,
    data: services,
    meta: paginationMeta(total, page, limit),
  });
});

const getById = asyncHandler(async (req, res) => {
  const [services] = await pool.execute(
    'SELECT * FROM services WHERE id = ? AND tenant_id = ?',
    [req.params.id, req.user.tenantId]
  );
  if (services.length === 0) {
    return res.status(404).json({ success: false, message: 'Hizmet bulunamadı' });
  }
  res.json({ success: true, data: services[0] });
});

const create = asyncHandler(async (req, res) => {
  const { name, duration, price, description } = req.body;
  const id = uuidv4();
  await pool.execute(
    'INSERT INTO services (id, tenant_id, name, duration, price, description) VALUES (?, ?, ?, ?, ?, ?)',
    [id, req.user.tenantId, name, duration, price, description || null]
  );
  const [created] = await pool.execute('SELECT * FROM services WHERE id = ?', [id]);
  res.status(201).json({ success: true, data: created[0], message: 'Hizmet oluşturuldu' });
});

const update = asyncHandler(async (req, res) => {
  const fields = [];
  const values = [];

  if (req.body.name !== undefined) { fields.push('name = ?'); values.push(req.body.name); }
  if (req.body.duration !== undefined) { fields.push('duration = ?'); values.push(req.body.duration); }
  if (req.body.price !== undefined) { fields.push('price = ?'); values.push(req.body.price); }
  if (req.body.description !== undefined) { fields.push('description = ?'); values.push(req.body.description || null); }
  if (req.body.is_active !== undefined) { fields.push('is_active = ?'); values.push(req.body.is_active); }

  if (fields.length === 0) {
    return res.status(400).json({ success: false, message: 'Güncellenecek alan belirtilmedi' });
  }

  values.push(req.params.id, req.user.tenantId);
  await pool.execute(
    `UPDATE services SET ${fields.join(', ')} WHERE id = ? AND tenant_id = ?`,
    values
  );
  const [updated] = await pool.execute('SELECT * FROM services WHERE id = ? AND tenant_id = ?', [req.params.id, req.user.tenantId]);
  res.json({ success: true, data: updated[0], message: 'Hizmet güncellendi' });
});

const remove = asyncHandler(async (req, res) => {
  await pool.execute('DELETE FROM services WHERE id = ? AND tenant_id = ?', [req.params.id, req.user.tenantId]);
  res.json({ success: true, message: 'Hizmet silindi' });
});

module.exports = { getAll, getById, create, update, remove };
