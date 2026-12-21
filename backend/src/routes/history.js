const express = require('express');
const { query, one } = require('../db');
const v = require('../utils/validate');
const map = require('../utils/mappers');
const { badRequest } = require('../utils/errors');
const { requireAuth } = require('../middleware/auth');

const router = express.Router();
router.use(requireAuth);

// GET /api/history → my recycling activity, newest first
router.get('/', async (req, res) => {
  const rows = await query(
    'SELECT * FROM recycling_activities WHERE user_id = $1 ORDER BY created_at DESC LIMIT 200',
    [req.user.id],
  );
  res.json(rows.map(map.activity));
});

// POST /api/history  { wasteItemId, activityType: "scanned" | "confirmed_recycling" } → 201 activity
router.post('/', async (req, res) => {
  const b = req.body ?? {};
  const wasteItemId = v.str(b.wasteItemId, 'wasteItemId', { max: 64 });
  const activityType = v.oneOf(b.activityType, 'activityType', ['scanned', 'confirmed_recycling']);

  if (!(await one('SELECT 1 FROM waste_items WHERE id = $1', [wasteItemId]))) {
    throw badRequest('Unknown waste item.');
  }
  const row = await one(
    `INSERT INTO recycling_activities (user_id, waste_item_id, activity_type)
     VALUES ($1, $2, $3) RETURNING *`,
    [req.user.id, wasteItemId, activityType],
  );
  res.status(201).json(map.activity(row));
});

module.exports = router;
