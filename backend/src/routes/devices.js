const express = require('express');
const { query } = require('../db');
const v = require('../utils/validate');
const { requireAuth } = require('../middleware/auth');

const router = express.Router();
router.use(requireAuth);

/**
 * POST /api/devices  { token, platform? }
 * The app sends its Firebase Cloud Messaging token after login so the server
 * can push notifications to this phone. NOT in api_routes.dart yet — the
 * frontend needs to add this call once Firebase is set up in the app.
 */
router.post('/', async (req, res) => {
  const b = req.body ?? {};
  const token = v.str(b.token, 'token', { max: 4096 });
  const platform = v.oneOf(b.platform, 'platform', ['android', 'ios', 'web'], { optional: true }) ?? 'android';
  await query(
    `INSERT INTO device_tokens (token, user_id, platform) VALUES ($1, $2, $3)
     ON CONFLICT (token) DO UPDATE SET user_id = EXCLUDED.user_id, platform = EXCLUDED.platform, updated_at = now()`,
    [token, req.user.id, platform],
  );
  res.status(204).end();
});

// DELETE /api/devices  { token } — call on logout so this phone stops getting pushes
router.delete('/', async (req, res) => {
  const token = v.str(req.body?.token, 'token', { max: 4096 });
  await query('DELETE FROM device_tokens WHERE token = $1 AND user_id = $2', [token, req.user.id]);
  res.status(204).end();
});

module.exports = router;
