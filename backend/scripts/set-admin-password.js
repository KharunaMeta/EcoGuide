/**
 * Sets a new password for an admin account.
 *   node scripts/set-admin-password.js            → admin@ecoguide.demo
 *   node scripts/set-admin-password.js <email>    → another admin
 *
 * The password is typed here, never shown on screen and never written to a file.
 * Only its bcrypt hash is saved in the database.
 */
const readline = require('node:readline');
const bcrypt = require('bcryptjs');
const { pool } = require('../src/db');

const rl = readline.createInterface({ input: process.stdin, output: process.stdout, terminal: true });

function askHidden(question) {
  return new Promise((resolve) => {
    console.log(question); // on its own line, because readline clears the current one
    rl._writeToOutput = () => {}; // do not show what is typed
    rl.question('', (answer) => {
      process.stdout.write('\n');
      resolve(answer);
    });
  });
}

async function main() {
  const email = (process.argv[2] || 'admin@ecoguide.demo').toLowerCase();
  try {
    console.log(`New password for ${email} (nothing shows while you type).`);
    const password = await askHidden('New password: ');
    if (password.length < 10 || !/[A-Za-z]/.test(password) || !/\d/.test(password)) {
      throw new Error('Use at least 10 characters, with a letter and a number.');
    }
    if (password !== (await askHidden('Type it again: '))) throw new Error('The two passwords are different.');

    const hash = await bcrypt.hash(password, 10);
    const result = await pool.query(
      `UPDATE users SET password_hash = $1, updated_at = now() WHERE lower(email) = $2 AND role = 'admin'`,
      [hash, email],
    );
    if (result.rowCount === 0) throw new Error(`No admin account found for ${email}.`);
    console.log('Done. The admin password was changed.');
  } catch (err) {
    console.error('Not changed:', err.message);
    process.exitCode = 1;
  } finally {
    rl.close();
    await pool.end();
  }
}

main();
