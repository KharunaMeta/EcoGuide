const express = require('express');
const { query, one } = require('../db');
const v = require('../utils/validate');
const map = require('../utils/mappers');
const { notFound } = require('../utils/errors');
const { requireAuth, requireAdmin } = require('../middleware/auth');
const { announceSchedule, sendDueReminders } = require('../services/reminders');

const router = express.Router();

// GET /api/schedules → upcoming collection days (public). ?all=true includes past ones.
router.get('/', async (req, res) => {
  const all = req.query.all === 'true';
  const rows = await query(
    `SELECT * FROM collection_schedules
      WHERE $1 OR scheduled_at >= now() - interval '1 day'
      ORDER BY scheduled_at`,
    [all],
  );
  res.json(rows.map(map.reminder));
});

function readSchedule(b, { partial }) {
  const opt = { optional: partial };
  return {
    title: v.str(b.title, 'title', { max: 150, ...opt }),
    scheduledAt: v.date(b.scheduledDateTime, 'scheduledDateTime', opt),
    category: v.str(b.category, 'category', { max: 60, optional: true }),
    location: v.str(b.location, 'location', { max: 200, optional: true }),
    source: v.oneOf(b.source, 'source', ['official', 'demo'], { optional: true }),
  };
}

// POST /api/schedules  (admin) { title, scheduledDateTime, category?, location?, source? }
router.post('/', requireAuth, requireAdmin, async (req, res) => {
  const s = readSchedule(req.body ?? {}, { partial: false });
  const row = await one(
    `INSERT INTO collection_schedules (title, scheduled_at, category, location, source)
     VALUES ($1, $2, COALESCE($3, 'General'), $4, COALESCE($5, 'official')) RETURNING *`,
    [s.title, s.scheduledAt, s.category, s.location, s.source],
  );
  res.status(201).json(map.reminder(row));
});

// PATCH /api/schedules/:id  (admin). Changing the time re-arms the reminder.
router.patch('/:id', requireAuth, requireAdmin, async (req, res) => {
  const s = readSchedule(req.body ?? {}, { partial: true });
  const row = await one(
    `UPDATE collection_schedules SET
       title        = COALESCE($2, title),
       scheduled_at = COALESCE($3, scheduled_at),
       category     = COALESCE($4, category),
       location     = COALESCE($5, location),
       source       = COALESCE($6, source),
       notified_at  = CASE WHEN $3::timestamptz IS NULL THEN notified_at ELSE NULL END
     WHERE id = $1 RETURNING *`,
    [Number(req.params.id) || 0, s.title, s.scheduledAt, s.category, s.location, s.source],
  );
  if (!row) throw notFound('Schedule not found.');
  res.json(map.reminder(row));
});

// DELETE /api/schedules/:id  (admin)
router.delete('/:id', requireAuth, requireAdmin, async (req, res) => {
  const row = await one('DELETE FROM collection_schedules WHERE id = $1 RETURNING id', [Number(req.params.id) || 0]);
  if (!row) throw notFound('Schedule not found.');
  res.status(204).end();
});

// POST /api/schedules/:id/notify  (admin) — send this reminder now (handy for demos)
router.post('/:id/notify', requireAuth, requireAdmin, async (req, res) => {
  const row = await one(
    'UPDATE collection_schedules SET notified_at = now() WHERE id = $1 RETURNING *',
    [Number(req.params.id) || 0],
  );
  if (!row) throw notFound('Schedule not found.');
  await announceSchedule(row);
  res.json({ sent: true });
});

// POST /api/schedules/run-reminders  (admin) — run the reminder check right now
router.post('/run-reminders', requireAuth, requireAdmin, async (req, res) => {
  res.json({ announced: await sendDueReminders() });
});

module.exports = router;
