const express = require('express');
const mysql = require('mysql2/promise');
const multer = require('multer');
const cors = require('cors');
const path = require('path');
const fs = require('fs');
const crypto = require('crypto');
const bcrypt = require('bcryptjs');

const PORT = process.env.PORT || 3000;
const UPLOAD_DIR = path.join(__dirname, 'uploads', 'photos');
fs.mkdirSync(UPLOAD_DIR, { recursive: true });

const pool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'cmms_user',
  password: process.env.DB_PASSWORD || 'cmms_river_dev',
  database: process.env.DB_NAME || 'cmms_river',
  waitForConnections: true,
  connectionLimit: 10,
});

const app = express();
app.use(cors());
app.use(express.json());
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

const storage = multer.diskStorage({
  destination: UPLOAD_DIR,
  filename: (req, file, cb) =>
    cb(null, `${crypto.randomUUID()}${path.extname(file.originalname)}`),
});
const upload = multer({ storage, limits: { fileSize: 5 * 1024 * 1024 } });

// ========== AUTH ==========
// ponytail: verifies the PIN but issues no JWT yet — the app has no login
// flow; add token issuance when it does.
app.post('/api/auth/login', async (req, res) => {
  const { username, pin } = req.body || {};
  const [rows] = await pool.execute(
    'SELECT * FROM users WHERE username = ? AND is_active = TRUE',
    [username ?? ''],
  );
  const user = rows[0];
  if (!user || !bcrypt.compareSync(String(pin ?? ''), user.pin_hash)) {
    return res.status(401).json({ error: 'Invalid username or PIN' });
  }
  await pool.execute('UPDATE users SET last_login = NOW() WHERE id = ?', [user.id]);
  res.json({
    user: {
      id: user.id,
      username: user.username,
      fullName: user.full_name,
      role: user.role,
    },
  });
});

// ========== SHELTERS ==========
app.get('/api/shelters', async (req, res) => {
  const search = `%${req.query.search || ''}%`;
  const limit = Math.min(parseInt(req.query.limit, 10) || 50, 500);
  const [rows] = await pool.execute(
    `SELECT * FROM shelters
     WHERE (shelter_code LIKE ? OR shelter_name LIKE ?) AND status = 'active'
     ORDER BY shelter_code LIMIT ${limit}`,
    [search, search],
  );
  res.json({ shelters: rows });
});

// ========== TASKS ==========
app.get('/api/major-tasks', async (req, res) => {
  const [rows] = await pool.execute(
    "SELECT * FROM major_tasks WHERE status = 'active' ORDER BY display_order",
  );
  res.json({ majorTasks: rows });
});

app.get('/api/sub-tasks', async (req, res) => {
  const { majorTaskId } = req.query;
  const [rows] = majorTaskId
    ? await pool.execute(
        'SELECT * FROM sub_tasks WHERE major_task_id = ? ORDER BY display_order',
        [majorTaskId],
      )
    : await pool.execute(
        'SELECT * FROM sub_tasks ORDER BY major_task_id, display_order',
      );
  res.json({ subTasks: rows });
});

// ========== REPORTS ==========
app.post('/api/reports', upload.array('photos', 20), async (req, res) => {
  const {
    report_uuid, user_id, shelter_code, major_task_id,
    comments, sub_task_ids, device_info,
  } = req.body;
  const subTaskIds = JSON.parse(sub_task_ids || '[]');

  const conn = await pool.getConnection();
  try {
    await conn.beginTransaction();
    const [result] = await conn.execute(
      `INSERT INTO reports
         (report_uuid, user_id, shelter_code, major_task_id, comments, device_info, synced_at)
       VALUES (?, ?, ?, ?, ?, ?, NOW())`,
      [report_uuid, user_id, shelter_code, major_task_id, comments || null, device_info || null],
    );
    const reportId = result.insertId;
    for (const subTaskId of subTaskIds) {
      await conn.execute(
        'INSERT INTO report_sub_tasks (report_id, sub_task_id) VALUES (?, ?)',
        [reportId, subTaskId],
      );
    }
    for (const [i, file] of (req.files || []).entries()) {
      await conn.execute(
        'INSERT INTO photos (report_id, photo_url, caption, uploaded_at) VALUES (?, ?, ?, NOW())',
        [reportId, `/uploads/photos/${file.filename}`, req.body[`caption_${i}`] || null],
      );
    }
    await conn.commit();
    res.json({ success: true, reportId });
  } catch (err) {
    await conn.rollback();
    // Client retry after a lost response: the report is already stored, so
    // report success — otherwise it would stay queued on the device forever.
    if (err.code === 'ER_DUP_ENTRY') {
      return res.json({ success: true, duplicate: true });
    }
    throw err;
  } finally {
    conn.release();
  }
});

// ========== HQ COMMENTS ==========
app.get('/api/comments/hq', async (req, res) => {
  const [rows] = await pool.execute(
    `SELECT c.* FROM hq_comments c
     JOIN reports r ON c.report_uuid = r.report_uuid
     WHERE r.user_id = ? AND c.is_read = FALSE
     ORDER BY c.created_at DESC`,
    [req.query.user_id || ''],
  );
  res.json({ comments: rows, unreadCount: rows.length });
});

// Express 5 forwards rejected promises here automatically.
app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).json({ error: err.message });
});

app.listen(PORT, () => console.log(`CMMS API running on port ${PORT}`));
