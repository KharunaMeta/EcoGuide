const express = require('express');
const { one, query } = require('../db');
const v = require('../utils/validate');
const map = require('../utils/mappers');
const { HttpError, badRequest, notFound } = require('../utils/errors');
const { requireAuth, requireAdmin } = require('../middleware/auth');

const router = express.Router();
router.use(requireAuth);

// PATCH /api/users/me  { fullName?, email?, preferredLocation? } → { user }
router.patch('/me', async (req, res) => {
  const body = req.body ?? {};
  const fullName = v.str(body.fullName, 'Your name', { min: 2, max: 100, optional: true });
  const email = v.email(body.email, { optional: true });
  const preferredLocation = v.str(body.preferredLocation, 'Preferred location', { max: 100, optional: true });

  if (fullName === undefined && email === undefined && preferredLocation === undefined) {
    throw badRequest('Nothing to update.');
  }
  if (email && email !== req.user.email.toLowerCase()) {
    const taken = await one('SELECT 1 FROM users WHERE lower(email) = $1 AND id <> $2', [email, req.user.id]);
    if (taken) throw new HttpError(409, 'An account with this email already exists.', 'email_taken');
  }

  const user = await one(
    `UPDATE users SET
       full_name          = COALESCE($2, full_name),
       email              = COALESCE($3, email),
       preferred_location = COALESCE($4, preferred_location),
       updated_at         = now()
     WHERE id = $1 RETURNING *`,
    [req.user.id, fullName ?? null, email ?? null, preferredLocation ?? null],
  );
  res.json({ user: map.user(user) });
});

// --- Admin ----------------------------------------------------------------

// GET /api/users  (admin) → list of users
router.get('/', requireAdmin, async (req, res) => {
  const rows = await query('SELECT * FROM users ORDER BY created_at DESC');
  res.json(rows.map((r) => ({ ...map.user(r), createdAt: r.created_at })));
});

// PATCH /api/users/:id/role  (admin) { role: "user" | "admin" }
router.patch('/:id/role', requireAdmin, async (req, res) => {
  const role = v.oneOf(req.body?.role, 'role', ['user', 'admin']);
  const user = await one('UPDATE users SET role = $2, updated_at = now() WHERE id = $1 RETURNING *', [
    req.params.id,
    role,
  ]);
  if (!user) throw notFound('User not found.');
  res.json({ user: map.user(user) });
});

module.exports = router;
