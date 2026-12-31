const express = require('express');
const { query, one } = require('../db');
const map = require('../utils/mappers');
const v = require('../utils/validate');
const { HttpError, badRequest, notFound } = require('../utils/errors');
const { requireAuth } = require('../middleware/auth');
const { imageUpload } = require('../middleware/upload');
const { identifyWaste, geminiEnabled } = require('../services/gemini');

const router = express.Router();

// Status 422 (not 5xx) on purpose: the app turns it into its friendly
// "Item identification is unavailable right now" screen.
const aiUnavailable = () =>
  new HttpError(
    422,
    'Item identification is unavailable right now. You can search the waste guide instead.',
    'ai_unavailable',
  );

/**
 * POST /api/scan  (multipart, file field "image")
 * → { identified: true, id, suggestedItem, suggestedCategory, matchedWasteItemId,
 *     aiDisposalSteps, aiWarnings, createdAt, confirmationStatus }
 *   aiDisposalSteps / aiWarnings are only filled when the item is not in the waste guide
 * → { identified: false }  when nothing recognisable is in the photo
 */
router.post('/', requireAuth, imageUpload, async (req, res) => {
  if (!req.image) throw badRequest('Please attach a photo in the "image" field.');
  if (!geminiEnabled()) throw aiUnavailable();

  const categories = await query('SELECT id, name FROM waste_categories ORDER BY sort_order');
  const items = await query('SELECT id, name, category_id FROM waste_items ORDER BY name');

  let result;
  try {
    result = await identifyWaste(req.image, categories, items);
  } catch (err) {
    console.error('Gemini scan failed:', err.message);
    throw aiUnavailable();
  }
  if (!result.identified) return res.json({ identified: false });

  const categoryName = categories.find((c) => c.id === result.categoryId)?.name ?? 'General waste';
  const row = await one(
    `INSERT INTO scans (user_id, suggested_item, suggested_category, matched_waste_item_id, ai_disposal_steps, ai_warnings)
     VALUES ($1, $2, $3, $4, $5, $6) RETURNING *`,
    [
      req.user.id,
      result.suggestedItem,
      categoryName,
      result.matchedWasteItemId,
      result.disposalSteps,
      result.warnings,
    ],
  );
  res.json(map.scan(row));
});

/**
 * PATCH /api/scan/:id  { confirmationStatus: "confirmed" }
 *                      { confirmationStatus: "corrected", wasteItemId }
 * Saves whether the AI was right. suggested_item keeps the AI's own answer, so
 * confirmed vs corrected rows show how accurate the scanner is.
 */
router.patch('/:id', requireAuth, async (req, res) => {
  const body = req.body ?? {};
  const status = v.oneOf(body.confirmationStatus, 'confirmationStatus', ['confirmed', 'corrected']);
  const wasteItemId = status === 'corrected' ? v.str(body.wasteItemId, 'wasteItemId', { max: 100 }) : null;
  if (!/^\d{1,18}$/.test(req.params.id)) throw notFound('Scan not found.');

  const row = await one(
    `UPDATE scans
        SET confirmation_status = $1, matched_waste_item_id = COALESCE($2, matched_waste_item_id)
      WHERE id = $3 AND user_id = $4 RETURNING *`,
    [status, wasteItemId, req.params.id, req.user.id],
  );
  if (!row) throw notFound('Scan not found.');
  res.json(map.scan(row));
});

module.exports = router;
