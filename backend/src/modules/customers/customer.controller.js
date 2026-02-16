const { v4: uuidv4 } = require('uuid');
const pool = require('../../config/database');
const { asyncHandler, paginate, paginationMeta } = require('../../utils/helpers');

const getAll = asyncHandler(async (req, res) => {
  const { page, limit, offset } = paginate(req.query.page, req.query.limit);
  const search = req.query.search || '';

  let countQuery = 'SELECT COUNT(*) as total FROM customers WHERE tenant_id = ?';
  let dataQuery = `SELECT c.*, (SELECT COUNT(*) FROM appointments a WHERE a.customer_id = c.id) as total_appointments FROM customers c WHERE c.tenant_id = ?`;
  const params = [req.user.tenantId];

  if (search) {
    countQuery += ' AND (full_name LIKE ? OR phone LIKE ?)';
    dataQuery += ' AND (c.full_name LIKE ? OR c.phone LIKE ?)';
    params.push(`%${search}%`, `%${search}%`);
  }

  const [countResult] = await pool.execute(countQuery, params);
  const total = countResult[0].total;

  dataQuery += ' ORDER BY c.created_at DESC LIMIT ? OFFSET ?';
  const [customers] = await pool.execute(dataQuery, [...params, limit, offset]);

  res.json({ success: true, data: customers, meta: paginationMeta(total, page, limit) });
});

const getById = asyncHandler(async (req, res) => {
  const [customers] = await pool.execute(
    `SELECT c.*, (SELECT COUNT(*) FROM appointments a WHERE a.customer_id = c.id) as total_appointments FROM customers c WHERE c.id = ? AND c.tenant_id = ?`,
    [req.params.id, req.user.tenantId]
  );
  if (customers.length === 0) {
    return res.status(404).json({ success: false, message: 'Müşteri bulunamadı' });
  }
  res.json({ success: true, data: customers[0] });
});

const create = asyncHandler(async (req, res) => {
  const { full_name, email, phone, notes } = req.body;
  const id = uuidv4();
  await pool.execute(
    'INSERT INTO customers (id, tenant_id, full_name, email, phone, notes) VALUES (?, ?, ?, ?, ?, ?)',
    [id, req.user.tenantId, full_name, email || null, phone, notes || null]
  );
  const [created] = await pool.execute(
    `SELECT c.*, 0 as total_appointments FROM customers c WHERE c.id = ?`, [id]
  );
  res.status(201).json({ success: true, data: created[0], message: 'Müşteri oluşturuldu' });
});

const update = asyncHandler(async (req, res) => {
  const { full_name, email, phone, notes } = req.body;
  await pool.execute(
    'UPDATE customers SET full_name = ?, email = ?, phone = ?, notes = ? WHERE id = ? AND tenant_id = ?',
    [full_name, email || null, phone, notes || null, req.params.id, req.user.tenantId]
  );
  const [updated] = await pool.execute(
    `SELECT c.*, (SELECT COUNT(*) FROM appointments a WHERE a.customer_id = c.id) as total_appointments FROM customers c WHERE c.id = ?`,
    [req.params.id]
  );
  res.json({ success: true, data: updated[0], message: 'Müşteri güncellendi' });
});

const remove = asyncHandler(async (req, res) => {
  await pool.execute('DELETE FROM customers WHERE id = ? AND tenant_id = ?', [req.params.id, req.user.tenantId]);
  res.json({ success: true, message: 'Müşteri silindi' });
});

module.exports = { getAll, getById, create, update, remove };
