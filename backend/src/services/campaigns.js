const config = require('../config');
const { query } = require('../db');
const { notifyAllUsers } = require('./notify');

const formatDate = (d) =>
  new Date(d).toLocaleString('en-MY', {
    timeZone: 'Asia/Kuching',
    weekday: 'short',
    day: 'numeric',
    month: 'short',
    hour: 'numeric',
    minute: '2-digit',
  });

/**
 * Tells every user about recycling campaigns, at most twice per campaign:
 *   1. "coming soon"  once it starts within CAMPAIGN_LEAD_HOURS
 *   2. "happening now" once it has started
 * The UPDATE marks the campaign and returns it in one step, so two checks
 * running at the same time can never announce it twice.
 */
async function sendCampaignNotifications() {
  const started = await query(
    `UPDATE campaigns SET started_notified_at = now()
      WHERE started_notified_at IS NULL AND starts_at <= now() AND ends_at > now()
      RETURNING *`,
  );
  const upcoming = await query(
    `UPDATE campaigns SET upcoming_notified_at = now()
      WHERE upcoming_notified_at IS NULL
        AND starts_at > now()
        AND starts_at <= now() + make_interval(hours => $1)
      RETURNING *`,
    [config.campaignLeadHours],
  );
  for (const c of upcoming) await announceCampaign(c, 'upcoming');
  for (const c of started) await announceCampaign(c, 'ongoing');
  return upcoming.length + started.length;
}

async function announceCampaign(campaign, phase) {
  const ongoing = phase === 'ongoing';
  await notifyAllUsers({
    title: ongoing ? 'Recycling campaign happening now' : 'Recycling campaign coming soon',
    message: ongoing
      ? `${campaign.title} is on until ${formatDate(campaign.ends_at)} at ${campaign.location_name}.`
      : `${campaign.title} starts ${formatDate(campaign.starts_at)} at ${campaign.location_name}.`,
    type: 'campaign',
    relatedEntityId: campaign.id,
  });
}

module.exports = { sendCampaignNotifications, announceCampaign };
