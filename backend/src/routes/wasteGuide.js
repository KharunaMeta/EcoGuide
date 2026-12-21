const express = require('express');
const { query, one } = require('../db');
const v = require('../utils/validate');
const map = require('../utils/mappers');
const { badRequest, notFound } = require('../utils/errors');
const { requireAuth, requireAdmin } = require('../middleware/auth');

const DISPOSAL = ['recyclable', 'conditional', 'special_handling', 'compostable', 'general'];

// Mounted at /api/categories
const categories = express.Router();

// GET /api/categories → list (public, so the guide works before login)
categories.get('/', async (req, res) => {
  const rows = await query('SELECT * FROM waste_categories ORDER BY sort_order, name');
  res.json(rows.map(map.category));
});

// POST /api/categories  (admin)
categories.post('/', requireAuth, requireAdmin, async (req, res) => {
  const b = req.body ?? {};
  const id = v.str(b.id, 'id', { max: 40 }).toLowerCase();
  if (!/^[a-z0-9_-]+$/.test(id)) throw badRequest('id may only use lowercase letters, numbers, - and _.');
  const row = await one(
    `INSERT INTO waste_categories (id, name, description, icon_key, colour_key, sort_order)
     VALUES ($1, $2, $3, $4, $5, $6) RETURNING *`,
    [
      id,
      v.str(b.name, 'name', { max: 80 }),
      v.str(b.description, 'description', { optional: true }) ?? '',
      v.str(b.iconKey, 'iconKey', { optional: true }) ?? 'general',
      v.str(b.colourKey, 'colourKey', { optional: true }) ?? 'grey',
      v.num(b.sortOrder, 'sortOrder', { optional: true }) ?? 0,
    ],
  );
  res.status(201).json(map.category(row));
});

// Mounted at /api/waste-items
const items = express.Router();

// GET /api/waste-items?categoryId=plastic&q=bottle → list (public)
items.get('/', async (req, res) => {
  const categoryId = typeof req.query.categoryId === 'string' ? req.query.categoryId : null;
  const q = typeof req.query.q === 'string' && req.query.q.trim() ? `%${req.query.q.trim()}%` : null;
  const rows = await query(
    `SELECT * FROM waste_items
      WHERE ($1::text IS NULL OR category_id = $1)
        AND ($2::text IS NULL OR name ILIKE $2 OR description ILIKE $2)
      ORDER BY name`,
    [categoryId, q],
  );
  res.json(rows.map(map.wasteItem));
});

// GET /api/waste-items/:id
items.get('/:id', async (req, res) => {
  const row = await one('SELECT * FROM waste_items WHERE id = $1', [req.params.id]);
  if (!row) throw notFound('Waste item not found.');
  res.json(map.wasteItem(row));
});

function readItem(b, { partial }) {
  const opt = { optional: partial };
  return {
    name: v.str(b.name, 'name', { max: 120, ...opt }),
    categoryId: v.str(b.categoryId, 'categoryId', opt),
    description: v.str(b.description, 'description', { optional: true }),
    imageUrl: v.str(b.imageUrl, 'imageUrl', { optional: true }),
    disposalStatus: v.oneOf(b.disposalStatus, 'disposalStatus', DISPOSAL, opt),
    disposalInstructions: v.strList(b.disposalInstructions, 'disposalInstructions', { optional: true }),
    preparationSteps: v.strList(b.preparationSteps, 'preparationSteps', { optional: true }),
    warnings: v.strList(b.warnings, 'warnings', { optional: true }),
    source: v.str(b.source, 'source', { optional: true }),
  };
}

async function assertCategory(id) {
  if (id && !(await one('SELECT 1 FROM waste_categories WHERE id = $1', [id]))) {
    throw badRequest(`Unknown categoryId "${id}".`);
  }
}

// POST /api/waste-items  (admin)
items.post('/', requireAuth, requireAdmin, async (req, res) => {
  const i = readItem(req.body ?? {}, { partial: false });
  await assertCategory(i.categoryId);
  const row = await one(
    `INSERT INTO waste_items (name, category_id, description, image_url, disposal_status,
                              disposal_instructions, preparation_steps, warnings, source)
     VALUES ($1, $2, COALESCE($3, ''), $4, $5, COALESCE($6, '{}'), COALESCE($7, '{}'), COALESCE($8, '{}'), $9)
     RETURNING *`,
    [i.name, i.categoryId, i.description, i.imageUrl, i.disposalStatus,
     i.disposalInstructions, i.preparationSteps, i.warnings, i.source ?? 'EcoGuide admin'],
  );
  res.status(201).json(map.wasteItem(row));
});

// PATCH /api/waste-items/:id  (admin) — send only the fields to change
items.patch('/:id', requireAuth, requireAdmin, async (req, res) => {
  const i = readItem(req.body ?? {}, { partial: true });
  await assertCategory(i.categoryId);
  const row = await one(
    `UPDATE waste_items SET
       name                  = COALESCE($2, name),
       category_id           = COALESCE($3, category_id),
       description           = COALESCE($4, description),
       image_url             = COALESCE($5, image_url),
       disposal_status       = COALESCE($6, disposal_status),
       disposal_instructions = COALESCE($7, disposal_instructions),
       preparation_steps     = COALESCE($8, preparation_steps),
       warnings              = COALESCE($9, warnings),
       source                = COALESCE($10, source),
       updated_at            = now()
     WHERE id = $1 RETURNING *`,
    [req.params.id, i.name, i.categoryId, i.description, i.imageUrl, i.disposalStatus,
     i.disposalInstructions, i.preparationSteps, i.warnings, i.source],
  );
  if (!row) throw notFound('Waste item not found.');
  res.json(map.wasteItem(row));
});

// DELETE /api/waste-items/:id  (admin)
items.delete('/:id', requireAuth, requireAdmin, async (req, res) => {
  const row = await one('DELETE FROM waste_items WHERE id = $1 RETURNING id', [req.params.id]);
  if (!row) throw notFound('Waste item not found.');
  res.status(204).end();
});

module.exports = { categories, items };
