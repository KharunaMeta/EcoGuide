const express = require('express');
const { one } = require('../db');
const map = require('../utils/mappers');
const { requireAuth } = require('../middleware/auth');

const router = express.Router();

// GET /api/dashboard → home screen data for the logged-in user
router.get('/', requireAuth, async (req, res) => {
  const userId = req.user.id;

  // Same tip all day, changes daily.
  const tip = await one(
    `SELECT title, body FROM tips
      ORDER BY id
     OFFSET (extract(doy FROM now())::int % GREATEST((SELECT count(*) FROM tips), 1))
      LIMIT 1`,
  );

  const counts = await one(
    `SELECT
       (SELECT count(*) FROM recycling_activities WHERE user_id = $1 AND activity_type = 'scanned')::int             AS items_scanned,
       (SELECT count(*) FROM recycling_activities WHERE user_id = $1 AND activity_type = 'confirmed_recycling')::int AS confirmed_recycling,
       (SELECT count(*) FROM reports WHERE user_id = $1)::int                                                        AS reports_submitted`,
    [userId],
  );

  const next = await one(
    'SELECT * FROM collection_schedules WHERE scheduled_at > now() ORDER BY scheduled_at LIMIT 1',
  );

  res.json({
    tipTitle: tip?.title ?? 'Eco tip',
    tipBody: tip?.body ?? '',
    itemsScanned: counts.items_scanned,
    confirmedRecycling: counts.confirmed_recycling,
    reportsSubmitted: counts.reports_submitted,
    nextReminder: next ? map.reminder(next) : null,
  });
});

module.exports = router;
