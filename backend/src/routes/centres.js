const express = require('express');
const { query, one } = require('../db');
const v = require('../utils/validate');
const map = require('../utils/mappers');
const { badRequest, notFound } = require('../utils/errors');
const { requireAuth, requireAdmin } = require('../middleware/auth');

const router = express.Router();

// Great-circle distance in km (Haversine). $1 = lat, $2 = lng.
const DISTANCE_SQL = `
  6371 * 2 * asin(sqrt(least(1,
    power(sin(radians(latitude - $1::float8) / 2), 2) +
    cos(radians($1::float8)) * cos(radians(latitude)) * power(sin(radians(longitude - $2::float8) / 2), 2)
  )))`;

/**
 * GET /api/centres → all centres (public)
 * Optional: ?lat=2.29&lng=111.83          adds distanceKm and sorts nearest first
 *           &radiusKm=10                   only centres within 10 km
 *           &categoryId=ewaste             only centres accepting that category
 */
router.get('/', async (req, res) => {
  const lat = v.num(req.query.lat, 'lat', { min: -90, max: 90, optional: true });
  const lng = v.num(req.query.lng, 'lng', { min: -180, max: 180, optional: true });
  const radiusKm = v.num(req.query.radiusKm, 'radiusKm', { min: 0, optional: true });
  const categoryId = typeof req.query.categoryId === 'string' ? req.query.categoryId : null;
  if ((lat === undefined) !== (lng === undefined)) throw badRequest('Send both lat and lng.');

  let rows;
  if (lat !== undefined) {
    rows = await query(
      `SELECT * FROM (
         SELECT *, ${DISTANCE_SQL} AS distance_km FROM recycling_centres
          WHERE ($3::text IS NULL OR $3 = ANY(accepted_category_ids))
       ) c
       WHERE ($4::float8 IS NULL OR distance_km <= $4)
       ORDER BY distance_km`,
      [lat, lng, categoryId, radiusKm ?? null],
    );
  } else {
    rows = await query(
      `SELECT * FROM recycling_centres
        WHERE ($1::text IS NULL OR $1 = ANY(accepted_category_ids))
        ORDER BY name`,
      [categoryId],
    );
  }
  res.json(rows.map(map.centre));
});

// GET /api/centres/:id
router.get('/:id', async (req, res) => {
  const row = await one('SELECT * FROM recycling_centres WHERE id = $1', [req.params.id]);
  if (!row) throw notFound('Recycling centre not found.');
  res.json(map.centre(row));
});

function readCentre(b, { partial }) {
  const opt = { optional: partial };
  return {
    name: v.str(b.name, 'name', { max: 150, ...opt }),
    address: v.str(b.address, 'address', { max: 300, ...opt }),
    latitude: v.num(b.latitude, 'latitude', { min: -90, max: 90, ...opt }),
    longitude: v.num(b.longitude, 'longitude', { min: -180, max: 180, ...opt }),
    acceptedCategoryIds: v.strList(b.acceptedCategoryIds, 'acceptedCategoryIds', opt),
    operatingHours: v.str(b.operatingHours, 'operatingHours', { optional: true }),
    contactNumber: v.str(b.contactNumber, 'contactNumber', { optional: true }),
    description: v.str(b.description, 'description', { optional: true }),
    isDemo: v.bool(b.isDemo, 'isDemo', { optional: true }),
  };
}

// POST /api/centres  (admin)
router.post('/', requireAuth, requireAdmin, async (req, res) => {
  const c = readCentre(req.body ?? {}, { partial: false });
  const row = await one(
    `INSERT INTO recycling_centres (name, address, latitude, longitude, accepted_category_ids,
                                    operating_hours, contact_number, description, is_demo)
     VALUES ($1, $2, $3, $4, $5, COALESCE($6, 'Hours not available'), $7, COALESCE($8, ''), COALESCE($9, false))
     RETURNING *`,
    [c.name, c.address, c.latitude, c.longitude, c.acceptedCategoryIds,
     c.operatingHours, c.contactNumber, c.description, c.isDemo],
  );
  res.status(201).json(map.centre(row));
});

// PATCH /api/centres/:id  (admin)
router.patch('/:id', requireAuth, requireAdmin, async (req, res) => {
  const c = readCentre(req.body ?? {}, { partial: true });
  const row = await one(
    `UPDATE recycling_centres SET
       name                  = COALESCE($2, name),
       address               = COALESCE($3, address),
       latitude              = COALESCE($4, latitude),
       longitude             = COALESCE($5, longitude),
       accepted_category_ids = COALESCE($6, accepted_category_ids),
       operating_hours       = COALESCE($7, operating_hours),
       contact_number        = COALESCE($8, contact_number),
       description           = COALESCE($9, description),
       is_demo               = COALESCE($10, is_demo),
       updated_at            = now()
     WHERE id = $1 RETURNING *`,
    [req.params.id, c.name, c.address, c.latitude, c.longitude, c.acceptedCategoryIds,
     c.operatingHours, c.contactNumber, c.description, c.isDemo],
  );
  if (!row) throw notFound('Recycling centre not found.');
  res.json(map.centre(row));
});

// DELETE /api/centres/:id  (admin)
router.delete('/:id', requireAuth, requireAdmin, async (req, res) => {
  const row = await one('DELETE FROM recycling_centres WHERE id = $1 RETURNING id', [req.params.id]);
  if (!row) throw notFound('Recycling centre not found.');
  res.status(204).end();
});

module.exports = router;
