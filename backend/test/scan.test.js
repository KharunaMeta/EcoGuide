/**
 * Scanner checks against a real database and a fake Gemini server, so no API key
 * is needed and nothing is sent to Google. Needs the same .env as api.test.js.
 */
const http = require('node:http');
const { test, before, after, beforeEach } = require('node:test');
const assert = require('node:assert/strict');

let server;
let fakeGemini;
let base;
let pool;
let token;
let otherToken;
let answer; // what the fake Gemini replies with
let lastPrompt;
const emails = [`scan-a${Date.now()}@example.com`, `scan-b${Date.now()}@example.com`];

const PNG = Buffer.from(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
  'base64',
);

const listen = async (s) => {
  if (!s.listening) await new Promise((r) => s.once('listening', r));
  return s.address().port;
};

async function call(method, path, { as = token, json, form } = {}) {
  const headers = as ? { Authorization: `Bearer ${as}` } : {};
  if (json) headers['Content-Type'] = 'application/json';
  const res = await fetch(`${base}${path}`, { method, headers, body: json ? JSON.stringify(json) : form });
  return { status: res.status, body: await res.json() };
}

function scan() {
  const form = new FormData();
  form.append('image', new Blob([PNG], { type: 'application/octet-stream' }), 'photo.png');
  return call('POST', '/scan', { form });
}

before(async () => {
  fakeGemini = http.createServer(async (req, res) => {
    let raw = '';
    for await (const chunk of req) raw += chunk;
    lastPrompt = JSON.parse(raw).contents[0].parts[1].text;
    res.setHeader('Content-Type', 'application/json');
    res.end(JSON.stringify({ candidates: [{ content: { role: 'model', parts: [{ text: answer }] } }] }));
  }).listen(0, '127.0.0.1');
  process.env.GOOGLE_GEMINI_BASE_URL = `http://127.0.0.1:${await listen(fakeGemini)}`;
  process.env.GEMINI_API_KEY = 'fake-key-for-tests';

  // Loaded here because the Gemini settings above are read on load.
  const app = require('../src/app');
  pool = require('../src/db').pool;
  server = app.listen(0);
  base = `http://127.0.0.1:${await listen(server)}/api`;

  const tokens = [];
  for (const email of emails) {
    const r = await call('POST', '/auth/register', { as: null, json: { fullName: 'Scan Tester', email, password: 'Secret123' } });
    assert.equal(r.status, 201);
    tokens.push(r.body.token);
  }
  [token, otherToken] = tokens;
});

beforeEach(() => {
  answer = JSON.stringify({
    identified: true,
    suggestedItem: 'Umbrella',
    categoryId: 'general',
    matchedWasteItemId: null,
    disposalSteps: ['Remove the fabric.', '  ', 42, 'Take the metal frame to a collection point.'],
    warnings: ['Broken ribs can be sharp.'],
  });
});

after(async () => {
  await pool.query('DELETE FROM users WHERE email = ANY($1)', [emails]);
  server.close();
  fakeGemini.close();
  await pool.end();
});

test('item not in the guide → AI-written steps, bad lines dropped', async () => {
  const r = await scan();
  assert.equal(r.status, 200);
  assert.equal(r.body.suggestedItem, 'Umbrella');
  assert.equal(r.body.suggestedCategory, 'General waste');
  assert.equal(r.body.matchedWasteItemId, null);
  assert.deepEqual(r.body.aiDisposalSteps, ['Remove the fabric.', 'Take the metal frame to a collection point.']);
  assert.deepEqual(r.body.aiWarnings, ['Broken ribs can be sharp.']);
  assert.match(lastPrompt, /w1: Plastic water bottle/);
});

test('item in the guide → never AI-written steps, even if Gemini sends some', async () => {
  answer = JSON.stringify({
    identified: true, suggestedItem: 'Battery', categoryId: 'hazardous', matchedWasteItemId: 'w6', disposalSteps: ['Bin it.'],
  });
  const r = await scan();
  assert.equal(r.body.matchedWasteItemId, 'w6');
  assert.deepEqual(r.body.aiDisposalSteps, []);
});

test('nothing recognised → identified false; unreadable answer → friendly 422', async () => {
  answer = '{"identified": false}';
  assert.deepEqual((await scan()).body, { identified: false });
  answer = 'sorry, no JSON today';
  const r = await scan();
  assert.equal(r.status, 422);
  assert.match(r.body.message, /unavailable/);
});

test("saving the user's answer", async () => {
  const { id } = (await scan()).body;
  const patch = (json, opts = {}) => call('PATCH', `/scan/${opts.id ?? id}`, { json, as: opts.as });

  assert.equal((await patch({ confirmationStatus: 'confirmed' })).body.confirmationStatus, 'confirmed');
  const fixed = await patch({ confirmationStatus: 'corrected', wasteItemId: 'w4' });
  assert.equal(fixed.body.confirmationStatus, 'corrected');
  assert.equal(fixed.body.matchedWasteItemId, 'w4');
  assert.equal(fixed.body.suggestedItem, 'Umbrella'); // the AI's own answer is kept

  assert.equal((await patch({ confirmationStatus: 'corrected' })).status, 400);
  assert.equal((await patch({ confirmationStatus: 'corrected', wasteItemId: 'nope' })).status, 400);
  assert.equal((await patch({ confirmationStatus: 'pending' })).status, 400);
  assert.equal((await patch({ confirmationStatus: 'confirmed' }, { as: otherToken })).status, 404);
  assert.equal((await patch({ confirmationStatus: 'confirmed' }, { id: 'abc' })).status, 404);
});
