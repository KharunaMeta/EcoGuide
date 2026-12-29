const config = require('../config');
const { query } = require('../db');
const { notifyAllUsers } = require('./notify');
const { sendCampaignNotifications } = require('./campaigns');

/**
 * Collection-day reminders: every few minutes, find schedules starting within
 * the lead time that have not been announced yet, notify every user, and mark
 * them as sent. (On Render's free plan the server sleeps when idle, so the job
 * only runs while the server is awake — an admin can also trigger it manually.)
 */
async function sendDueReminders() {
  const due = await query(
    `UPDATE collection_schedules
        SET notified_at = now()
      WHERE notified_at IS NULL
        AND scheduled_at > now()
        AND scheduled_at <= now() + make_interval(hours => $1)
      RETURNING *`,
    [config.reminderLeadHours],
  );
  for (const s of due) await announceSchedule(s);
  return due.length;
}

async function announceSchedule(schedule) {
  const when = new Date(schedule.scheduled_at).toLocaleString('en-MY', {
    timeZone: 'Asia/Kuching',
    weekday: 'short',
    day: 'numeric',
    month: 'short',
    hour: 'numeric',
    minute: '2-digit',
  });
  await notifyAllUsers({
    title: 'Collection reminder',
    message: `${schedule.title}: ${when}${schedule.location ? ` at ${schedule.location}` : ''}.`,
    type: 'collection_reminder',
    relatedEntityId: String(schedule.id),
  });
}

function startReminderJob() {
  const run = () => {
    sendDueReminders().catch((err) => console.error('Reminder job failed:', err.message));
    sendCampaignNotifications().catch((err) => console.error('Campaign job failed:', err.message));
  };
  run();
  const timer = setInterval(run, config.reminderCheckMinutes * 60 * 1000);
  timer.unref();
  return timer;
}

module.exports = { startReminderJob, sendDueReminders, announceSchedule };
