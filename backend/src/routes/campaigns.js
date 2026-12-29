const express = require('express');
const { query, one } = require('../db');
const v = require('../utils/validate');
const map = require('../utils/mappers');
const { badRequest, notFound } = require('../utils/errors');
const { requireAuth, requireAdmin } = require('../middleware/auth');
const { sendCampaignNotifications, announceCampaign } = require('../services/campaigns');

const router = express.Router();

// GET /api/campaigns → ongoing + upcoming campaigns, soonest first (public).
// ?status=ongoing|upcoming narrows the list, ?all=true includes ended ones.
router.get('/', async (req, res) => {
  const status = v.oneOf(req.query.status, 'status', ['ongoing', 'upcoming'], { optional: true });
  const rows = await query(
    `SELECT * FROM campaigns
      WHERE ($1 OR ends_at > now())
        AND ($2::text IS NULL
             OR ($2 = 'ongoing'  AND starts_at <= now() AND ends_at > now())
             OR ($2 = 'upcoming' AND starts_at > now()))
      ORDER BY starts_at`,
    [req.query.all === 'true', status ?? null],
  );
  res.json(rows.map(map.campaign));
});

// GET /api/campaigns/:id
router.get('/:id', async (req, res) => {
  const row = await one('SELECT * FROM campaigns WHERE id = $1', [req.params.id]);
  if (!row) throw notFound('Campaign not found.');
  res.json(map.campaign(row));
});

function readCampaign(b, { partial }) {
  const opt = { optional: partial };
  return {
    title: v.str(b.title, 'title', { max: 150, ...opt }),
    description: v.str(b.description, 'description', { optional: true }),
    organiser: v.str(b.organiser, 'organiser', { max: 150, optional: true }),
    locationName: v.str(b.locationName, 'locationName', { max: 200, ...opt }),
    latitude: v.num(b.latitude, 'latitude', { min: -90, max: 90, ...opt }),
    longitude: v.num(b.longitude, 'longitude', { min: -180, max: 180, ...opt }),
    startsAt: v.date(b.startsAt, 'startsAt', opt),
    endsAt: v.date(b.endsAt, 'endsAt', opt),
    acceptedCategoryIds: v.strList(b.acceptedCategoryIds, 'acceptedCategoryIds', { optional: true }),
    contactNumber: v.str(b.contactNumber, 'contactNumber', { max: 60, optional: true }),
    isDemo: v.bool(b.isDemo, 'isDemo', { optional: true }),
  };
}

function checkDates(startsAt, endsAt) {
  if (endsAt <= startsAt) throw badRequest('endsAt must be after startsAt.');
}

// The campaign is already saved at this point, so a notification problem must
// not turn into an error reply. The regular job covers later campaigns.
const notifyIfDue = () =>
  sendCampaignNotifications().catch((err) => console.error('Campaign notification failed:', err.message));

// POST /api/campaigns  (admin). Users are told straight away if it is on now or starts soon.
router.post('/', requireAuth, requireAdmin, async (req, res) => {
  const c = readCampaign(req.body ?? {}, { partial: false });
  checkDates(c.startsAt, c.endsAt);
  const row = await one(
    `INSERT INTO campaigns (title, description, organiser, location_name, latitude, longitude,
                            starts_at, ends_at, accepted_category_ids, contact_number, is_demo)
     VALUES ($1, COALESCE($2, ''), COALESCE($3, ''), $4, $5, $6, $7, $8, COALESCE($9::text[], '{}'), $10, COALESCE($11, false))
     RETURNING *`,
    [c.title, c.description, c.organiser, c.locationName, c.latitude, c.longitude,
     c.startsAt, c.endsAt, c.acceptedCategoryIds, c.contactNumber, c.isDemo],
  );
  await notifyIfDue();
  res.status(201).json(map.campaign(row));
});

// PATCH /api/campaigns/:id  (admin). Moving the start date re-arms both notifications.
router.patch('/:id', requireAuth, requireAdmin, async (req, res) => {
  const c = readCampaign(req.body ?? {}, { partial: true });
  const current = await one('SELECT * FROM campaigns WHERE id = $1', [req.params.id]);
  if (!current) throw notFound('Campaign not found.');
  checkDates(c.startsAt ?? current.starts_at, c.endsAt ?? current.ends_at);
  const row = await one(
    `UPDATE campaigns SET
       title                 = COALESCE($2, title),
       description           = COALESCE($3, description),
       organiser             = COALESCE($4, organiser),
       location_name         = COALESCE($5, location_name),
       latitude              = COALESCE($6, latitude),
       longitude             = COALESCE($7, longitude),
       starts_at             = COALESCE($8, starts_at),
       ends_at               = COALESCE($9, ends_at),
       accepted_category_ids = COALESCE($10, accepted_category_ids),
       contact_number        = COALESCE($11, contact_number),
       is_demo               = COALESCE($12, is_demo),
       upcoming_notified_at  = CASE WHEN COALESCE($8, starts_at) = starts_at THEN upcoming_notified_at END,
       started_notified_at   = CASE WHEN COALESCE($8, starts_at) = starts_at THEN started_notified_at END,
       updated_at            = now()
     WHERE id = $1 RETURNING *`,
    [req.params.id, c.title, c.description, c.organiser, c.locationName, c.latitude, c.longitude,
     c.startsAt, c.endsAt, c.acceptedCategoryIds, c.contactNumber, c.isDemo],
  );
  if (!row) throw notFound('Campaign not found.');
  await notifyIfDue();
  res.json(map.campaign(row));
});

// DELETE /api/campaigns/:id  (admin)
router.delete('/:id', requireAuth, requireAdmin, async (req, res) => {
  const row = await one('DELETE FROM campaigns WHERE id = $1 RETURNING id', [req.params.id]);
  if (!row) throw notFound('Campaign not found.');
  res.status(204).end();
});

// POST /api/campaigns/:id/notify  (admin) — tell everyone now (handy for demos)
router.post('/:id/notify', requireAuth, requireAdmin, async (req, res) => {
  const row = await one('SELECT * FROM campaigns WHERE id = $1', [req.params.id]);
  if (!row) throw notFound('Campaign not found.');
  const now = new Date();
  if (row.ends_at <= now) throw badRequest('This campaign has already ended.');
  await announceCampaign(row, row.starts_at <= now ? 'ongoing' : 'upcoming');
  res.json({ sent: true });
});

module.exports = router;
