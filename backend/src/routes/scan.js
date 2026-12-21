const express = require('express');
const { query, one } = require('../db');
const map = require('../utils/mappers');
const { HttpError, badRequest } = require('../utils/errors');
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
 * → { identified: true, id, suggestedItem, suggestedCategory, matchedWasteItemId, createdAt, confirmationStatus }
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
    `INSERT INTO scans (user_id, suggested_item, suggested_category, matched_waste_item_id)
     VALUES ($1, $2, $3, $4) RETURNING *`,
    [req.user.id, result.suggestedItem, categoryName, result.matchedWasteItemId],
  );
  res.json(map.scan(row));
});

module.exports = router;
