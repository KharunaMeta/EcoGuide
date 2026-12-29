const express = require('express');
const cors = require('cors');
const { pool } = require('./db');
const { HttpError } = require('./utils/errors');
const { UPLOAD_DIR, usingSupabase } = require('./services/storage');
const { geminiEnabled } = require('./services/gemini');
const { pushEnabled } = require('./services/push');

const app = express();
app.set('trust proxy', 1); // correct https URLs behind Render's proxy
app.use(cors()); // the admin web panel runs on another origin
app.use(express.json({ limit: '1mb' }));

// Report photos saved locally (only used when Supabase Storage is not configured).
app.use('/uploads', express.static(UPLOAD_DIR, { maxAge: '7d' }));

const api = express.Router();

// GET /api/health → is the server and database up? Open this before a demo.
api.get('/health', async (req, res) => {
  await pool.query('SELECT 1');
  res.json({
    status: 'ok',
    database: 'connected',
    storage: usingSupabase() ? 'supabase' : 'local',
    ai: geminiEnabled() ? 'gemini' : 'disabled',
    push: pushEnabled() ? 'fcm' : 'disabled',
  });
});

api.use('/auth', require('./routes/auth'));
api.use('/users', require('./routes/users'));
api.use('/dashboard', require('./routes/dashboard'));
const guide = require('./routes/wasteGuide');
api.use('/categories', guide.categories);
api.use('/waste-items', guide.items);
api.use('/centres', require('./routes/centres'));
api.use('/campaigns', require('./routes/campaigns'));
api.use('/scan', require('./routes/scan'));
api.use('/reports', require('./routes/reports'));
api.use('/notifications', require('./routes/notifications'));
api.use('/schedules', require('./routes/schedules'));
api.use('/history', require('./routes/history'));
api.use('/devices', require('./routes/devices'));

app.use('/api', api);

app.get('/', (req, res) => res.json({ name: 'EcoGuide API', health: '/api/health' }));

// Unknown route
app.use((req, res) => res.status(404).json({ error: 'not_found', message: 'Endpoint not found.' }));

// Central error handler. Express 5 forwards errors thrown in async handlers here.
// eslint-disable-next-line no-unused-vars
app.use((err, req, res, next) => {
  if (err instanceof HttpError) {
    return res.status(err.status).json({ error: err.code ?? 'error', message: err.message });
  }
  if (err.type === 'entity.parse.failed') {
    return res.status(400).json({ error: 'bad_json', message: 'Request body is not valid JSON.' });
  }
  if (err.code === '23505') {
    return res.status(409).json({ error: 'duplicate', message: 'This item already exists.' });
  }
  if (err.code === '23503') {
    return res.status(400).json({ error: 'bad_reference', message: 'A referenced item does not exist.' });
  }
  console.error(err);
  res.status(500).json({ error: 'server_error', message: 'Something went wrong on our side. Please try again in a moment.' });
});

module.exports = app;
