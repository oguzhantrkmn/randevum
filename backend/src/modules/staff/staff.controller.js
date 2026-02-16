const bcrypt = require('bcryptjs');
const { v4: uuidv4 } = require('uuid');
const pool = require('../../config/database');
const { asyncHandler, paginate, paginationMeta } = require('../../utils/helpers');
const authConfig = require('../../config/auth');

const getAll = asyncHandler(async (req, res) => {
  const { page, limit, offset } = paginate(req.query.page, req.query.limit);

  const [countResult] = await pool.execute(
    'SELECT COUNT(*) as total FROM users WHERE tenant_id = ? AND role IN ("admin", "staff")',
    [req.user.tenantId]
  );
  const total = countResult[0].total;

  const [staff] = await pool.execute(
    'SELECT id, tenant_id, email, full_name, role, phone, avatar_url, created_at FROM users WHERE tenant_id = ? AND role IN ("admin", "staff") ORDER BY created_at DESC LIMIT ? OFFSET ?',
    [req.user.tenantId, limit, offset]
  );

  res.json({
    success: true,
    data: staff,
    meta: paginationMeta(total, page, limit),
  });
});

const create = asyncHandler(async (req, res) => {
  const { full_name, email, password, role, phone } = req.body;

  const [existing] = await pool.execute('SELECT id FROM users WHERE email = ?', [email]);
  if (existing.length > 0) {
    return res.status(409).json({ success: false, message: 'Bu e-posta zaten kullanılıyor' });
  }

  const id = uuidv4();
  const passwordHash = await bcrypt.hash(password, authConfig.saltRounds);

  await pool.execute(
    'INSERT INTO users (id, tenant_id, email, password_hash, full_name, role, phone) VALUES (?, ?, ?, ?, ?, ?, ?)',
    [id, req.user.tenantId, email, passwordHash, full_name, role || 'staff', phone || null]
  );

  const [created] = await pool.execute(
    'SELECT id, tenant_id, email, full_name, role, phone, created_at FROM users WHERE id = ?',
    [id]
  );

  res.status(201).json({ success: true, data: created[0], message: 'Personel eklendi' });
});

const remove = asyncHandler(async (req, res) => {
  const [user] = await pool.execute(
    'SELECT role FROM users WHERE id = ? AND tenant_id = ?',
    [req.params.id, req.user.tenantId]
  );

  if (user.length === 0) {
    return res.status(404).json({ success: false, message: 'Personel bulunamadı' });
  }

  if (user[0].role === 'admin') {
    return res.status(400).json({ success: false, message: 'Admin kullanıcı silinemez' });
  }

  await pool.execute('DELETE FROM users WHERE id = ? AND tenant_id = ?', [req.params.id, req.user.tenantId]);
  res.json({ success: true, message: 'Personel silindi' });
});

module.exports = { getAll, create, remove };
