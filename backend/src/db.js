const { Pool } = require('pg');
const config = require('./config');

const isLocal = /@(localhost|127\.0\.0\.1)[:/]/.test(config.databaseUrl);

// Supabase requires SSL; a local Postgres usually does not.
const pool = new Pool({
  connectionString: config.databaseUrl,
  ssl: isLocal ? false : { rejectUnauthorized: false },
  max: 10,
});

pool.on('error', (err) => console.error('Postgres pool error:', err.message));

/** Runs a query and returns the rows. */
async function query(text, params) {
  const result = await pool.query(text, params);
  return result.rows;
}

/** Runs a query and returns the first row (or null). */
async function one(text, params) {
  const rows = await query(text, params);
  return rows[0] ?? null;
}

module.exports = { pool, query, one };
