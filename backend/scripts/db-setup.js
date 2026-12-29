/**
 * Creates the tables and fills in starter data.
 *   npm run db:setup   → create missing tables + seed (safe to run again)
 *   npm run db:reset   → DELETE ALL DATA, then create + seed
 *
 * Also creates two accounts:
 *   demo user : alex@ecoguide.demo  / Eco12345   (same as the app's demo login)
 *   admin     : admin@ecoguide.demo / Admin12345 (change this password!)
 */
const fs = require('node:fs');
const path = require('node:path');
const bcrypt = require('bcryptjs');
const { pool } = require('../src/db');

const sql = (file) => fs.readFileSync(path.join(__dirname, '..', 'sql', file), 'utf8');

const TABLES = [
  'device_tokens', 'scans', 'recycling_activities', 'collection_schedules', 'notifications',
  'reports', 'campaigns', 'recycling_centres', 'waste_items', 'waste_categories', 'tips', 'users',
];

async function ensureUser(client, { fullName, email, password, role }) {
  const existing = await client.query('SELECT id FROM users WHERE lower(email) = $1', [email]);
  if (existing.rows[0]) return { id: existing.rows[0].id, created: false };
  const hash = await bcrypt.hash(password, 10);
  const res = await client.query(
    `INSERT INTO users (full_name, email, password_hash, preferred_location, role)
     VALUES ($1, $2, $3, 'Sibu, Sarawak', $4) RETURNING id`,
    [fullName, email, hash, role],
  );
  return { id: res.rows[0].id, created: true };
}

async function main() {
  const reset = process.argv.includes('--reset');
  const client = await pool.connect();
  try {
    await client.query('BEGIN');

    if (reset) {
      console.log('Dropping all EcoGuide tables…');
      await client.query(`DROP TABLE IF EXISTS ${TABLES.join(', ')} CASCADE`);
      await client.query('DROP SEQUENCE IF EXISTS reports_id_seq CASCADE');
    }

    console.log('Creating tables…');
    await client.query(sql('schema.sql'));
    console.log('Adding starter data…');
    await client.query(sql('seed.sql'));

    const demo = await ensureUser(client, {
      fullName: 'Alex Tan', email: 'alex@ecoguide.demo', password: 'Eco12345', role: 'user',
    });
    await ensureUser(client, {
      fullName: 'EcoGuide Admin', email: 'admin@ecoguide.demo', password: 'Admin12345', role: 'admin',
    });

    // Give the demo account some history so the home screen is not empty.
    if (demo.created) {
      await client.query(
        `INSERT INTO recycling_activities (user_id, waste_item_id, activity_type, created_at) VALUES
           ($1, 'w1', 'scanned',             now() - interval '3 hours'),
           ($1, 'w1', 'confirmed_recycling', now() - interval '2 hours'),
           ($1, 'w6', 'scanned',             now() - interval '1 day'),
           ($1, 'w3', 'confirmed_recycling', now() - interval '2 days'),
           ($1, 'w7', 'scanned',             now() - interval '4 days'),
           ($1, 'w4', 'confirmed_recycling', now() - interval '6 days')`,
        [demo.id],
      );
      await client.query(
        `INSERT INTO reports (user_id, category, description, location_description, status, latitude, longitude, created_at, updated_at)
         VALUES ($1, 'overflowing_bin', 'The public bin near the bus stop has been overflowing for two days.',
                 'Near the bus stop (sample location)', 'submitted', 2.2881, 111.8312, now() - interval '6 hours', now() - interval '6 hours')`,
        [demo.id],
      );
      await client.query(
        `INSERT INTO notifications (user_id, title, message, type) VALUES
           ($1, 'Welcome to EcoGuide, Alex!', 'Scan an item, browse the waste guide or find a centre to get started.', 'announcement')`,
        [demo.id],
      );
    }

    await client.query('COMMIT');
    console.log('Done ✔');
    console.log('  Demo login : alex@ecoguide.demo / Eco12345');
    console.log('  Admin login: admin@ecoguide.demo / Admin12345  ← change this before sharing the server');
  } catch (err) {
    await client.query('ROLLBACK');
    console.error('Setup failed:', err.message);
    process.exitCode = 1;
  } finally {
    client.release();
    await pool.end();
  }
}

main();
