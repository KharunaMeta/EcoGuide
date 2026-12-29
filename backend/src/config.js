require('dotenv').config();

function required(name) {
  const value = process.env[name];
  if (!value) {
    console.error(`Missing ${name}. Copy .env.example to .env and fill it in.`);
    process.exit(1);
  }
  return value;
}

const config = {
  port: Number(process.env.PORT) || 3000,
  databaseUrl: required('DATABASE_URL'),
  jwtSecret: required('JWT_SECRET'),
  jwtExpiresIn: process.env.JWT_EXPIRES_IN || '1d',

  publicBaseUrl: (process.env.PUBLIC_BASE_URL || '').replace(/\/$/, ''),
  supabaseUrl: process.env.SUPABASE_URL || '',
  supabaseServiceRoleKey: process.env.SUPABASE_SERVICE_ROLE_KEY || '',
  supabaseBucket: process.env.SUPABASE_BUCKET || 'report-images',

  geminiApiKey: process.env.GEMINI_API_KEY || '',
  geminiModel: process.env.GEMINI_MODEL || 'gemini-3.8-flash',

  firebaseServiceAccount: process.env.FIREBASE_SERVICE_ACCOUNT || '',

  reminderCheckMinutes: Number(process.env.REMINDER_CHECK_MINUTES) || 15,
  reminderLeadHours: Number(process.env.REMINDER_LEAD_HOURS) || 24,

  campaignLeadHours: Number(process.env.CAMPAIGN_LEAD_HOURS) || 72,

  maxImageBytes: 10 * 1024 * 1024,
};

if (config.jwtSecret.length < 32 || config.jwtSecret.startsWith('change-me')) {
  console.warn('WARNING: JWT_SECRET is weak. Use a long random string (see .env.example).');
}

module.exports = config;
