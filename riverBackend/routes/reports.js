const fs = require('fs');
const path = require('path');
const multer = require('multer');
const router = require('express').Router();
const db = require('../db');

const uploadDir = path.join(__dirname, '..', 'uploads');
fs.mkdirSync(uploadDir, { recursive: true });

const upload = multer({
  storage: multer.diskStorage({
    destination: uploadDir,
    filename: (req, file, cb) => cb(null,
      `${Date.now()}-${Math.round(Math.random() * 1e9)}${path.extname(file.originalname)}`),
  }),
  limits: { fileSize: 25 * 1024 * 1024, files: 20 },
});

// POST /api/reports — multipart, matching the app's SyncService contract:
// fields report_uuid, user_id, shelter_code, major_task_id, comments,
// sub_task_ids (JSON int array), device_info, caption_<i>; files "photos".
//
// Idempotent on report_uuid: the app marks a report synced only after a 200,
// so a resend after a lost response must overwrite, not duplicate or fail.
// ponytail: photo files from a superseded send are orphaned on disk; add a
// cleanup sweep if uploads/ ever grows into a problem.
router.post('/reports', upload.array('photos'), async (req, res, next) => {
  const f = req.body;
  if (!f.report_uuid || !f.user_id || !f.shelter_code || !f.major_task_id) {
    return res.status(400).json({ error: 'missing required fields' });
  }
  let subTaskIds;
  try {
    subTaskIds = JSON.parse(f.sub_task_ids || '[]');
    if (!Array.isArray(subTaskIds) || !subTaskIds.every(Number.isInteger)) {
      throw new Error();
    }
  } catch {
    return res.status(400).json({ error: 'sub_task_ids must be a JSON array of ints' });
  }

  const conn = await db.getConnection();
  try {
    await conn.beginTransaction();
    await conn.query(
      `INSERT INTO reports (uuid, user_id, shelter_code, major_task_id, comments, device_info)
         VALUES (?, ?, ?, ?, ?, ?) AS new
         ON DUPLICATE KEY UPDATE comments = new.comments, device_info = new.device_info`,
      [f.report_uuid, f.user_id, f.shelter_code, f.major_task_id,
        f.comments || null, f.device_info || null]);
    await conn.query(
      'DELETE FROM report_sub_tasks WHERE report_uuid = ?', [f.report_uuid]);
    if (subTaskIds.length) {
      await conn.query(
        'INSERT INTO report_sub_tasks (report_uuid, sub_task_id) VALUES ?',
        [subTaskIds.map((id) => [f.report_uuid, id])]);
    }
    await conn.query(
      'DELETE FROM report_photos WHERE report_uuid = ?', [f.report_uuid]);
    if (req.files && req.files.length) {
      await conn.query(
        'INSERT INTO report_photos (report_uuid, file_path, caption) VALUES ?',
        [req.files.map((file, i) =>
          [f.report_uuid, file.filename, f[`caption_${i}`] || null])]);
    }
    await conn.commit();
    res.json({ ok: true });
  } catch (err) {
    await conn.rollback();
    next(err);
  } finally {
    conn.release();
  }
});

module.exports = router;
