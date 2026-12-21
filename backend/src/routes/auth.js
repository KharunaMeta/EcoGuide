const express = require('express');
const bcrypt = require('bcryptjs');
const { one } = require('../db');
const v = require('../utils/validate');
const map = require('../utils/mappers');
const { HttpError } = require('../utils/errors');
const { signToken, requireAuth } = require('../middleware/auth');
const { notifyUser } = require('../services/notify');

const router = express.Router();

// POST /api/auth/register  { fullName, email, password } → 201 { token, user }
router.post('/register', async (req, res) => {
  const body = req.body ?? {};
  const fullName = v.str(body.fullName, 'Your name', { min: 2, max: 100 });
  const email = v.email(body.email);
  const password = v.password(body.password);

  const exists = await one('SELECT 1 FROM users WHERE lower(email) = $1', [email]);
  if (exists) {
    throw new HttpError(409, 'An account with this email already exists. Try logging in instead.', 'email_taken');
  }

  const hash = await bcrypt.hash(password, 10);
  const user = await one(
    `INSERT INTO users (full_name, email, password_hash, preferred_location)
     VALUES ($1, $2, $3, 'Sibu, Sarawak') RETURNING *`,
    [fullName, email, hash],
  );

  await notifyUser(user.id, {
    title: `Welcome to EcoGuide, ${fullName.split(/\s+/)[0]}!`,
    message: 'Scan an item, browse the waste guide or find a centre to get started.',
    type: 'announcement',
  });

  res.status(201).json({ token: signToken(user), user: map.user(user) });
});

// POST /api/auth/login  { email, password } → { token, user }
router.post('/login', async (req, res) => {
  const body = req.body ?? {};
  const email = v.email(body.email);
  if (typeof body.password !== 'string' || body.password.length === 0) {
    throw new HttpError(400, 'Enter your password.');
  }

  const user = await one('SELECT * FROM users WHERE lower(email) = $1', [email]);
  // Same message whether the email or the password is wrong, so attackers
  // cannot find out which emails are registered.
  const ok = user && (await bcrypt.compare(body.password, user.password_hash));
  if (!ok) {
    throw new HttpError(401, 'Email or password is incorrect. Please check your details and try again.', 'invalid_credentials');
  }

  res.json({ token: signToken(user), user: map.user(user) });
});

// GET /api/auth/me → { user }   (used by the app on start-up to restore the session)
router.get('/me', requireAuth, (req, res) => {
  res.json({ user: map.user(req.user) });
});

module.exports = router;
