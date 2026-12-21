const express = require('express');
const { query, one } = require('../db');
const v = require('../utils/validate');
const map = require('../utils/mappers');
const { notFound } = require('../utils/errors');
const { requireAuth, requireAdmin } = require('../middleware/auth');
const { notifyAllUsers } = require('../services/notify');

const router = express.Router();
router.use(requireAuth);

// GET /api/notifications → my notifications, newest first
router.get('/', async (req, res) => {
  const rows = await query(
    'SELECT * FROM notifications WHERE user_id = $1 ORDER BY created_at DESC LIMIT 100',
    [req.user.id],
  );
  res.json(rows.map(map.notification));
});

// PATCH /api/notifications/read-all → mark everything read
router.patch('/read-all', async (req, res) => {
  await query('UPDATE notifications SET is_read = true WHERE user_id = $1 AND NOT is_read', [req.user.id]);
  res.status(204).end();
});

// PATCH /api/notifications/:id/read
router.patch('/:id/read', async (req, res) => {
  const row = await one(
    'UPDATE notifications SET is_read = true WHERE id = $1 AND user_id = $2 RETURNING *',
    [Number(req.params.id) || 0, req.user.id],
  );
  if (!row) throw notFound('Notification not found.');
  res.json(map.notification(row));
});

// POST /api/notifications/broadcast  (admin) { title, message } → sent to every user
router.post('/broadcast', requireAdmin, async (req, res) => {
  const b = req.body ?? {};
  const rows = await notifyAllUsers({
    title: v.str(b.title, 'title', { max: 100 }),
    message: v.str(b.message, 'message', { max: 500 }),
    type: 'announcement',
  });
  res.status(201).json({ sentTo: rows.length });
});

module.exports = router;
