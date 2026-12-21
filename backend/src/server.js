const config = require('./config');
const app = require('./app');
const { startReminderJob } = require('./services/reminders');

app.listen(config.port, '0.0.0.0', () => {
  console.log(`EcoGuide API running on http://localhost:${config.port}/api`);
  console.log(`Android emulator URL: http://10.0.2.2:${config.port}/api`);
  startReminderJob();
});
