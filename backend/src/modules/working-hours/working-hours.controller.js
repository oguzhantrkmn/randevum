const { v4: uuidv4 } = require('uuid');
const pool = require('../../config/database');
const { asyncHandler } = require('../../utils/helpers');

const getAll = asyncHandler(async (req, res) => {
  const [hours] = await pool.execute(
    'SELECT * FROM working_hours WHERE tenant_id = ? ORDER BY day_of_week ASC',
    [req.user.tenantId]
  );
  res.json({ success: true, data: hours });
});

const update = asyncHandler(async (req, res) => {
  const { hours } = req.body;
  if (!Array.isArray(hours)) {
    return res.status(400).json({ success: false, message: 'Geçersiz veri' });
  }

  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();

    // Delete existing and re-insert
    await connection.execute('DELETE FROM working_hours WHERE tenant_id = ?', [req.user.tenantId]);

    for (const h of hours) {
      await connection.execute(
        'INSERT INTO working_hours (id, tenant_id, day_of_week, is_open, open_time, close_time) VALUES (?, ?, ?, ?, ?, ?)',
        [uuidv4(), req.user.tenantId, h.day_of_week, h.is_open ? 1 : 0, h.open_time, h.close_time]
      );
    }

    await connection.commit();

    const [updated] = await pool.execute(
      'SELECT * FROM working_hours WHERE tenant_id = ? ORDER BY day_of_week ASC',
      [req.user.tenantId]
    );

    res.json({ success: true, data: updated, message: 'Çalışma saatleri güncellendi' });
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally {
    connection.release();
  }
});

module.exports = { getAll, update };
