const jwt = require('jsonwebtoken');
const config = require('../config');
const { one } = require('../db');
const { forbidden } = require('../utils/errors');

function signToken(user) {
  return jwt.sign({ sub: String(user.id), role: user.role }, config.jwtSecret, {
    expiresIn: config.jwtExpiresIn,
  });
}

/**
 * IMPORTANT for the Flutter app: a 401 *without* a "message" field means
 * "session expired" and logs the user out automatically. A 401 *with* a message
 * is shown as a wrong-password error. So token failures send no message.
 */
function sessionExpired(res) {
  return res.status(401).json({ error: 'session_expired' });
}

async function requireAuth(req, res, next) {
  const header = req.get('authorization') || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : null;
  if (!token) return sessionExpired(res);

  let payload;
  try {
    payload = jwt.verify(token, config.jwtSecret);
  } catch {
    return sessionExpired(res); // expired or tampered token → auto logout
  }

  const user = await one('SELECT * FROM users WHERE id = $1', [payload.sub]);
  if (!user) return sessionExpired(res); // account deleted
  req.user = user;
  next();
}

function requireAdmin(req, res, next) {
  if (req.user?.role !== 'admin') return next(forbidden('Admin access only.'));
  next();
}

module.exports = { signToken, requireAuth, requireAdmin };
