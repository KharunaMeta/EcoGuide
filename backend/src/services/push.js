const config = require('../config');
const { query } = require('../db');

/**
 * Firebase Cloud Messaging. Optional: without FIREBASE_SERVICE_ACCOUNT the
 * server still works and in-app notifications are still stored; only the
 * phone push is skipped.
 */
let messaging = null;

function parseServiceAccount(raw) {
  const text = raw.trim().startsWith('{') ? raw : Buffer.from(raw, 'base64').toString('utf8');
  return JSON.parse(text);
}

if (config.firebaseServiceAccount) {
  try {
    const admin = require('firebase-admin');
    admin.initializeApp({ credential: admin.credential.cert(parseServiceAccount(config.firebaseServiceAccount)) });
    messaging = admin.messaging();
    console.log('FCM push notifications: enabled');
  } catch (err) {
    console.error('FCM disabled — could not read FIREBASE_SERVICE_ACCOUNT:', err.message);
  }
} else {
  console.log('FCM push notifications: disabled (FIREBASE_SERVICE_ACCOUNT not set)');
}

const DEAD_TOKEN_CODES = new Set([
  'messaging/registration-token-not-registered',
  'messaging/invalid-registration-token',
  'messaging/invalid-argument',
]);

/**
 * Sends a push to every registered device of the given users.
 * `data` values must be strings (FCM rule).
 */
async function pushToUsers(userIds, { title, body, data = {} }) {
  if (!messaging || userIds.length === 0) return { sent: 0 };

  const rows = await query('SELECT token FROM device_tokens WHERE user_id = ANY($1::bigint[])', [userIds]);
  const tokens = rows.map((r) => r.token);
  if (tokens.length === 0) return { sent: 0 };

  let sent = 0;
  const dead = [];
  for (let i = 0; i < tokens.length; i += 500) {
    const batch = tokens.slice(i, i + 500);
    const res = await messaging.sendEachForMulticast({
      tokens: batch,
      notification: { title, body },
      data,
      android: { priority: 'high' },
    });
    sent += res.successCount;
    res.responses.forEach((r, idx) => {
      if (!r.success && DEAD_TOKEN_CODES.has(r.error?.code)) dead.push(batch[idx]);
    });
  }
  if (dead.length) await query('DELETE FROM device_tokens WHERE token = ANY($1::text[])', [dead]);
  return { sent };
}

module.exports = { pushToUsers, pushEnabled: () => messaging !== null };
