const express = require('express');
const { query, one } = require('../db');
const v = require('../utils/validate');
const map = require('../utils/mappers');
const { notFound, forbidden } = require('../utils/errors');
const { requireAuth, requireAdmin } = require('../middleware/auth');
const { imageUpload } = require('../middleware/upload');
const { saveImage } = require('../services/storage');
const { notifyUser } = require('../services/notify');

const CATEGORIES = ['illegal_dumping', 'overflowing_bin', 'incorrect_centre_info', 'other'];
const STATUSES = ['submitted', 'under_review', 'approved', 'rejected'];
const STATUS_LABEL = {
  submitted: 'submitted',
  under_review: 'now under review',
  approved: 'approved',
  rejected: 'not approved',
};
const CATEGORY_LABEL = {
  illegal_dumping: 'Illegal dumping',
  overflowing_bin: 'Overflowing waste bin',
  incorrect_centre_info: 'Incorrect centre information',
  other: 'Other waste issue',
};

const router = express.Router();
router.use(requireAuth);

/**
 * POST /api/reports  (multipart/form-data)
 * fields: category, description, locationDescription, latitude?, longitude?
 * file:   image (optional)
 * → 201 report
 */
router.post('/', imageUpload, async (req, res) => {
  const b = req.body ?? {};
  const category = v.oneOf(b.category, 'Category', CATEGORIES);
  const description = v.str(b.description, 'Description', { min: 10, max: 1000 });
  const locationDescription = v.str(b.locationDescription, 'Location', { max: 300 });
  const latitude = v.num(b.latitude, 'Latitude', { min: -90, max: 90, optional: true });
  const longitude = v.num(b.longitude, 'Longitude', { min: -180, max: 180, optional: true });

  const imageUrl = req.image ? await saveImage(req.image, 'reports', req) : null;

  const row = await one(
    `INSERT INTO reports (user_id, category, description, image_url, latitude, longitude, location_description)
     VALUES ($1, $2, $3, $4, $5, $6, $7) RETURNING *`,
    [req.user.id, category, description, imageUrl, latitude ?? null, longitude ?? null, locationDescription],
  );

  await notifyUser(req.user.id, {
    title: 'Report received',
    message: `Thanks! Your report "${CATEGORY_LABEL[category]}" (ECO-${row.id}) was submitted.`,
    type: 'report_update',
    relatedEntityId: String(row.id),
  });

  res.status(201).json(map.report(row));
});

// GET /api/reports/me → my reports, newest first
router.get('/me', async (req, res) => {
  const rows = await query('SELECT * FROM reports WHERE user_id = $1 ORDER BY created_at DESC', [req.user.id]);
  res.json(rows.map(map.report));
});

// GET /api/reports  (admin) ?status=submitted → all reports
router.get('/', requireAdmin, async (req, res) => {
  const status = v.oneOf(req.query.status, 'status', STATUSES, { optional: true }) ?? null;
  const rows = await query(
    `SELECT r.*, u.full_name AS reporter_name, u.email AS reporter_email
       FROM reports r JOIN users u ON u.id = r.user_id
      WHERE ($1::text IS NULL OR r.status = $1)
      ORDER BY r.created_at DESC`,
    [status],
  );
  res.json(rows.map((r) => ({ ...map.report(r), reporterName: r.reporter_name, reporterEmail: r.reporter_email })));
});

// GET /api/reports/:id → one report (owner or admin)
router.get('/:id', async (req, res) => {
  const row = await one('SELECT * FROM reports WHERE id = $1', [Number(req.params.id) || 0]);
  if (!row) throw notFound('Report not found.');
  if (String(row.user_id) !== String(req.user.id) && req.user.role !== 'admin') throw forbidden();
  res.json(map.report(row));
});

/**
 * PATCH /api/reports/:id/status  (admin)  { status, adminResponse? }
 * Updates the report and notifies the reporter (in-app + push).
 */
router.patch('/:id/status', requireAdmin, async (req, res) => {
  const b = req.body ?? {};
  const status = v.oneOf(b.status, 'status', STATUSES);
  const adminResponse = v.str(b.adminResponse, 'adminResponse', { max: 1000, optional: true });

  const row = await one(
    `UPDATE reports SET status = $2, admin_response = COALESCE($3, admin_response), updated_at = now()
      WHERE id = $1 RETURNING *`,
    [Number(req.params.id) || 0, status, adminResponse ?? null],
  );
  if (!row) throw notFound('Report not found.');

  await notifyUser(row.user_id, {
    title: 'Report update',
    message: `Your report "${CATEGORY_LABEL[row.category]}" (ECO-${row.id}) is ${STATUS_LABEL[status]}.` +
      (adminResponse ? ` ${adminResponse}` : ''),
    type: 'report_update',
    relatedEntityId: String(row.id),
  });

  res.json(map.report(row));
});

module.exports = router;
