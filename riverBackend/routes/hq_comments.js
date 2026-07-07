const router = require('express').Router();
const db = require('../db');

// GET /api/hq-comments?user_id= — HQ comments on that user's reports,
// newest first, with report context; unread = not-yet-read count.
router.get('/hq-comments', async (req, res, next) => {
  try {
    if (!req.query.user_id) {
      return res.status(400).json({ error: 'user_id is required' });
    }
    const [rows] = await db.query(
      `SELECT c.id, c.report_uuid, c.comment, c.commented_by, c.created_at,
              c.is_read, r.shelter_code, m.task_name AS major_task_name
         FROM hq_comments c
         JOIN reports r ON r.uuid = c.report_uuid
         LEFT JOIN major_tasks m ON m.id = r.major_task_id
        WHERE r.user_id = ?
        ORDER BY c.created_at DESC, c.id DESC`,
      [req.query.user_id]);
    res.json({
      comments: rows,
      unread: rows.filter((c) => !c.is_read).length,
    });
  } catch (err) {
    next(err);
  }
});

// POST /api/hq-comments/mark-read {user_id} — the user opened the page;
// everything addressed to them is now read.
router.post('/hq-comments/mark-read', async (req, res, next) => {
  try {
    if (!req.body.user_id) {
      return res.status(400).json({ error: 'user_id is required' });
    }
    await db.query(
      `UPDATE hq_comments c
         JOIN reports r ON r.uuid = c.report_uuid
          SET c.is_read = 1
        WHERE r.user_id = ? AND c.is_read = 0`,
      [req.body.user_id]);
    res.json({ ok: true });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
