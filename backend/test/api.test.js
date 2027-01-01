/**
 * End-to-end checks against a real database.
 * Needs a .env pointing at a TEST database that has been set up with `npm run db:setup`.
 * Run: npm test
 */
// These checks expect the scanner to be off, even when .env has a real key.
process.env.GEMINI_API_KEY = '';

const { test, before, after } = require('node:test');
const assert = require('node:assert/strict');
const app = require('../src/app');
const { pool } = require('../src/db');
const { sendCampaignNotifications } = require('../src/services/campaigns');

let server;
let base;
let userToken;
let adminToken;
const email = `tester${Date.now()}@example.com`;

// Smallest valid PNG (1×1 pixel).
const PNG = Buffer.from(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
  'base64',
);

async function call(method, path, { token, json, form } = {}) {
  const headers = {};
  if (token) headers.Authorization = `Bearer ${token}`;
  let body;
  if (json !== undefined) {
    headers['Content-Type'] = 'application/json';
    body = JSON.stringify(json);
  } else if (form) {
    body = form;
  }
  const res = await fetch(`${base}${path}`, { method, headers, body });
  const text = await res.text();
  return { status: res.status, body: text ? JSON.parse(text) : null };
}

/** Multipart form like Dio sends it: the file is labelled application/octet-stream. */
function dioForm(fields, withImage = true) {
  const form = new FormData();
  for (const [k, val] of Object.entries(fields)) form.append(k, String(val));
  if (withImage) form.append('image', new Blob([PNG], { type: 'application/octet-stream' }), 'photo.png');
  return form;
}

before(async () => {
  server = app.listen(0);
  await new Promise((r) => server.once('listening', r));
  base = `http://127.0.0.1:${server.address().port}/api`;
});

after(async () => {
  await pool.query('DELETE FROM users WHERE email = $1', [email]);
  server.close();
  await pool.end();
});

test('health', async () => {
  const r = await call('GET', '/health');
  assert.equal(r.status, 200);
  assert.equal(r.body.database, 'connected');
});

test('register → 201 { token, user } with string id', async () => {
  const r = await call('POST', '/auth/register', {
    json: { fullName: 'Test User', email, password: 'Secret123' },
  });
  assert.equal(r.status, 201);
  assert.equal(typeof r.body.token, 'string');
  assert.equal(typeof r.body.user.id, 'string');
  assert.equal(r.body.user.fullName, 'Test User');
  userToken = r.body.token;
});

test('register duplicate email → 409 with message', async () => {
  const r = await call('POST', '/auth/register', {
    json: { fullName: 'Again', email: email.toUpperCase(), password: 'Secret123' },
  });
  assert.equal(r.status, 409);
  assert.match(r.body.message, /already exists/);
});

test('register weak password → 400', async () => {
  const r = await call('POST', '/auth/register', { json: { fullName: 'X Y', email: 'a@b.co', password: 'short' } });
  assert.equal(r.status, 400);
});

test('login wrong password → 401 WITH message (app shows it)', async () => {
  const r = await call('POST', '/auth/login', { json: { email, password: 'Wrong1234' } });
  assert.equal(r.status, 401);
  assert.ok(r.body.message);
});

test('login ok, demo + admin accounts work', async () => {
  const u = await call('POST', '/auth/login', { json: { email, password: 'Secret123' } });
  assert.equal(u.status, 200);
  const demo = await call('POST', '/auth/login', { json: { email: 'alex@ecoguide.demo', password: 'Eco12345' } });
  assert.equal(demo.status, 200);
  const admin = await call('POST', '/auth/login', { json: { email: 'admin@ecoguide.demo', password: 'Admin12345' } });
  assert.equal(admin.status, 200);
  assert.equal(admin.body.user.role, 'admin');
  adminToken = admin.body.token;
});

test('bad / missing token → 401 WITHOUT message (app auto-logs out)', async () => {
  for (const token of [undefined, 'garbage.token.here']) {
    const r = await call('GET', '/auth/me', { token });
    assert.equal(r.status, 401);
    assert.equal(r.body.message, undefined);
  }
});

test('me + update profile', async () => {
  const me = await call('GET', '/auth/me', { token: userToken });
  assert.equal(me.body.user.email, email);
  const upd = await call('PATCH', '/users/me', { token: userToken, json: { fullName: 'Renamed Person' } });
  assert.equal(upd.status, 200);
  assert.equal(upd.body.user.fullName, 'Renamed Person');
});

test('categories + waste items match app models', async () => {
  const cats = await call('GET', '/categories');
  assert.equal(cats.body.length, 9);
  for (const k of ['id', 'name', 'description', 'iconKey', 'colourKey']) assert.ok(k in cats.body[0]);

  const items = await call('GET', '/waste-items');
  assert.equal(items.body.length, 15);
  const w1 = items.body.find((i) => i.id === 'w1');
  assert.ok(Array.isArray(w1.disposalInstructions) && w1.disposalInstructions.length > 0);
  assert.equal(w1.disposalStatus, 'conditional');
  assert.ok(!Number.isNaN(Date.parse(w1.updatedAt)));

  const filtered = await call('GET', '/waste-items?categoryId=hazardous');
  assert.ok(filtered.body.every((i) => i.categoryId === 'hazardous'));
  const one = await call('GET', '/waste-items/w6');
  assert.equal(one.body.name, 'Used battery');
  assert.equal((await call('GET', '/waste-items/nope')).status, 404);
});

test('centres: list, nearest-first with distance, filters', async () => {
  const all = await call('GET', '/centres');
  assert.equal(all.body.length, 11);
  assert.equal(typeof all.body[0].latitude, 'number');

  const near = await call('GET', '/centres?lat=2.2873&lng=111.8305');
  assert.equal(near.body[0].id, 'c1');
  assert.equal(near.body[0].distanceKm, 0);
  for (let i = 1; i < near.body.length; i++) assert.ok(near.body[i].distanceKm >= near.body[i - 1].distanceKm);

  const ew = await call('GET', '/centres?lat=2.2873&lng=111.8305&categoryId=ewaste&radiusKm=3');
  assert.ok(ew.body.length > 0 && ew.body.every((c) => c.acceptedCategoryIds.includes('ewaste') && c.distanceKm <= 3));
  assert.equal((await call('GET', '/centres?lat=2')).status, 400);
});

let reportId;
test('submit report with photo (Dio-style multipart)', async () => {
  const r = await call('POST', '/reports', {
    token: userToken,
    form: dioForm({
      category: 'illegal_dumping',
      description: 'Rubbish bags dumped behind the shops.',
      locationDescription: 'Behind the shop lots',
      latitude: 2.29,
      longitude: 111.83,
    }),
  });
  assert.equal(r.status, 201, JSON.stringify(r.body));
  assert.equal(r.body.status, 'submitted');
  assert.equal(r.body.latitude, 2.29);
  assert.match(r.body.imageUrl, /\/uploads\/reports\/.+\.png$/);
  reportId = r.body.id;

  const img = await fetch(r.body.imageUrl);
  assert.equal(img.status, 200);
});

test('report validation: bad category, short description, non-image file', async () => {
  const bad = await call('POST', '/reports', {
    token: userToken,
    form: dioForm({ category: 'aliens', description: 'Long enough text here', locationDescription: 'x' }, false),
  });
  assert.equal(bad.status, 400);
  const short = await call('POST', '/reports', {
    token: userToken,
    form: dioForm({ category: 'other', description: 'short', locationDescription: 'x' }, false),
  });
  assert.equal(short.status, 400);

  const form = dioForm({ category: 'other', description: 'This is a text file pretending.', locationDescription: 'x' }, false);
  form.append('image', new Blob(['hello world, not an image'], { type: 'image/png' }), 'fake.png');
  const fake = await call('POST', '/reports', { token: userToken, form });
  assert.equal(fake.status, 400);
});

test('my reports, ownership, admin status update → notification', async () => {
  const mine = await call('GET', '/reports/me', { token: userToken });
  assert.equal(mine.body.length, 1);

  const demo = await call('POST', '/auth/login', { json: { email: 'alex@ecoguide.demo', password: 'Eco12345' } });
  assert.equal((await call('GET', `/reports/${reportId}`, { token: demo.body.token })).status, 403);
  assert.equal((await call('GET', '/reports', { token: userToken })).status, 403);

  const upd = await call('PATCH', `/reports/${reportId}/status`, {
    token: adminToken,
    json: { status: 'under_review', adminResponse: 'We are checking this.' },
  });
  assert.equal(upd.status, 200);
  assert.equal(upd.body.status, 'under_review');

  const notes = await call('GET', '/notifications', { token: userToken });
  const n = notes.body.find((x) => x.relatedEntityId === reportId && /under review/.test(x.message));
  assert.ok(n, 'report update notification exists');
  assert.equal(n.type, 'report_update');
  assert.equal(n.isRead, false);

  const read = await call('PATCH', `/notifications/${n.id}/read`, { token: userToken });
  assert.equal(read.body.isRead, true);
});

test('schedules + admin create + manual notify', async () => {
  const list = await call('GET', '/schedules');
  assert.ok(list.body.length >= 3);
  assert.equal(list.body[0].isEnabled, true);
  assert.ok(!Number.isNaN(Date.parse(list.body[0].scheduledDateTime)));

  const created = await call('POST', '/schedules', {
    token: adminToken,
    json: { title: 'Test collection', scheduledDateTime: new Date(Date.now() + 3600e3).toISOString(), category: 'Recyclables' },
  });
  assert.equal(created.status, 201);
  assert.equal(created.body.source, 'official');

  const run = await call('POST', '/schedules/run-reminders', { token: adminToken });
  assert.ok(run.body.announced >= 1);
  const notes = await call('GET', '/notifications', { token: userToken });
  assert.ok(notes.body.some((x) => x.type === 'collection_reminder'));

  assert.equal((await call('DELETE', `/schedules/${created.body.id}`, { token: adminToken })).status, 204);
});

test('campaigns: public list, validation, admin only', async () => {
  const now = await call('POST', '/campaigns', { token: adminToken, json: campaignJson(-1, 1) });
  const later = await call('POST', '/campaigns', { token: adminToken, json: campaignJson(24 * 30, 24 * 31) });
  const list = await call('GET', '/campaigns');
  assert.equal(list.status, 200);
  assert.ok(list.body.every((c) => !c.isDemo), 'starter data has no made-up campaigns');
  for (const k of ['id', 'title', 'locationName', 'latitude', 'startsAt', 'endsAt', 'isDemo']) assert.ok(k in list.body[0]);

  const ongoing = await call('GET', '/campaigns?status=ongoing');
  assert.deepEqual(ongoing.body.map((c) => c.id).filter((id) => !id.startsWith('tzuchi-')), [now.body.id]);
  assert.ok(ongoing.body.every((c) => Date.parse(c.startsAt) <= Date.now() && Date.parse(c.endsAt) > Date.now()));
  const upcoming = await call('GET', '/campaigns?status=upcoming');
  assert.ok(upcoming.body.some((c) => c.id === later.body.id));
  assert.ok(upcoming.body.every((c) => Date.parse(c.startsAt) > Date.now()));
  for (const c of [now, later]) await call('DELETE', `/campaigns/${c.body.id}`, { token: adminToken });

  // Farley: 3rd Sunday, 8:00-11:00 in Sibu (UTC+8), so midnight to 03:00 UTC.
  const farley = (await call('GET', '/campaigns?all=true')).body.filter((c) => c.id.startsWith('tzuchi-farley-'));
  for (const c of farley) {
    const start = new Date(c.startsAt);
    assert.equal(start.getUTCDay(), 0);
    assert.ok(start.getUTCDate() >= 15 && start.getUTCDate() <= 21);
    assert.equal(start.getUTCHours(), 0);
    assert.equal(new Date(c.endsAt).getUTCHours(), 3);
  }

  assert.equal((await call('POST', '/campaigns', { token: userToken, json: {} })).status, 403);
  const backwards = await call('POST', '/campaigns', { token: adminToken, json: campaignJson(48, 24) });
  assert.equal(backwards.status, 400);
});

const hoursFromNow = (h) => new Date(Date.now() + h * 3600e3).toISOString();
const campaignJson = (startH, endH) => ({
  title: 'Test campaign', locationName: 'Test hall', latitude: 2.29, longitude: 111.83,
  startsAt: hoursFromNow(startH), endsAt: hoursFromNow(endH), acceptedCategoryIds: ['ewaste'],
});

test('campaign notifications: soon, then started, once each', async () => {
  const notesFor = async (id) => {
    const r = await call('GET', '/notifications', { token: userToken });
    return r.body.filter((n) => n.type === 'campaign' && n.relatedEntityId === id);
  };

  // Far away: nobody is told yet.
  const c = await call('POST', '/campaigns', { token: adminToken, json: campaignJson(24 * 30, 24 * 31) });
  assert.equal(c.status, 201);
  const id = c.body.id;
  assert.equal((await notesFor(id)).length, 0);

  // Moved to tomorrow: "coming soon", and an unrelated edit does not repeat it.
  await call('PATCH', `/campaigns/${id}`, { token: adminToken, json: { startsAt: hoursFromNow(24), endsAt: hoursFromNow(30) } });
  await call('PATCH', `/campaigns/${id}`, { token: adminToken, json: { description: 'Edited' } });
  let notes = await notesFor(id);
  assert.equal(notes.length, 1);
  assert.match(notes[0].title, /coming soon/);

  // Started: "happening now", once even when two checks run together.
  await pool.query("UPDATE campaigns SET starts_at = now() - interval '1 minute' WHERE id = $1", [id]);
  await Promise.all([sendCampaignNotifications(), sendCampaignNotifications()]);
  notes = await notesFor(id);
  assert.equal(notes.length, 2);
  assert.ok(notes.some((n) => /happening now/.test(n.title)));

  assert.equal((await call('PATCH', `/campaigns/${id}`, { token: adminToken, json: { endsAt: hoursFromNow(-5) } })).status, 400);

  // Ended: hidden from the default list, still in ?all=true.
  await pool.query("UPDATE campaigns SET starts_at = now() - interval '2 days', ends_at = now() - interval '1 day' WHERE id = $1", [id]);
  assert.ok(!(await call('GET', '/campaigns')).body.some((x) => x.id === id));
  assert.ok((await call('GET', '/campaigns?all=true')).body.some((x) => x.id === id));
  assert.equal((await call('POST', `/campaigns/${id}/notify`, { token: adminToken })).status, 400);
  assert.equal((await call('DELETE', `/campaigns/${id}`, { token: adminToken })).status, 204);
});

test('history + dashboard counts', async () => {
  const add = await call('POST', '/history', { token: userToken, json: { wasteItemId: 'w4', activityType: 'scanned' } });
  assert.equal(add.status, 201);
  await call('POST', '/history', { token: userToken, json: { wasteItemId: 'w4', activityType: 'confirmed_recycling' } });
  assert.equal((await call('POST', '/history', { token: userToken, json: { wasteItemId: 'zzz', activityType: 'scanned' } })).status, 400);

  const hist = await call('GET', '/history', { token: userToken });
  assert.equal(hist.body.length, 2);

  const dash = await call('GET', '/dashboard', { token: userToken });
  assert.equal(dash.status, 200);
  assert.equal(dash.body.itemsScanned, 1);
  assert.equal(dash.body.confirmedRecycling, 1);
  assert.equal(dash.body.reportsSubmitted, 1);
  assert.ok(dash.body.tipBody.length > 0);
  assert.ok(dash.body.nextReminder && dash.body.nextReminder.title);
});

test('scan without Gemini key → 422 friendly message', async () => {
  const r = await call('POST', '/scan', { token: userToken, form: dioForm({}) });
  assert.equal(r.status, 422);
  assert.match(r.body.message, /unavailable/);
});

test('device token register + admin-only routes protected', async () => {
  assert.equal((await call('POST', '/devices', { token: userToken, json: { token: 'fcm-test-token' } })).status, 204);
  assert.equal((await call('POST', '/centres', { token: userToken, json: {} })).status, 403);
  const c = await call('POST', '/centres', {
    token: adminToken,
    json: { name: 'Test Centre', address: 'Somewhere', latitude: 2.3, longitude: 111.8, acceptedCategoryIds: ['paper'] },
  });
  assert.equal(c.status, 201);
  assert.equal((await call('DELETE', `/centres/${c.body.id}`, { token: adminToken })).status, 204);
});
