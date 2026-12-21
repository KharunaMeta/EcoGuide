const { query } = require('../db');
const { pushToUsers } = require('./push');

/**
 * Stores an in-app notification for each user and sends a phone push.
 * The push runs in the background so a slow FCM call never delays the API reply.
 */
async function notifyUsers(userIds, { title, message, type = 'announcement', relatedEntityId = null }) {
  if (userIds.length === 0) return [];
  const rows = await query(
    `INSERT INTO notifications (user_id, title, message, type, related_entity_id)
     SELECT uid, $2, $3, $4, $5 FROM unnest($1::bigint[]) AS uid
     RETURNING *`,
    [userIds, title, message, type, relatedEntityId],
  );

  pushToUsers(userIds, {
    title,
    body: message,
    data: { type, ...(relatedEntityId ? { relatedEntityId: String(relatedEntityId) } : {}) },
  }).catch((err) => console.error('Push failed:', err.message));

  return rows;
}

const notifyUser = (userId, payload) => notifyUsers([userId], payload);

async function notifyAllUsers(payload) {
  const users = await query('SELECT id FROM users');
  return notifyUsers(users.map((u) => u.id), payload);
}

module.exports = { notifyUser, notifyUsers, notifyAllUsers };
