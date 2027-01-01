// EcoGuide admin panel. Plain JavaScript, no build step.
const app = document.getElementById('app');
const TZ = 'Asia/Kuching';

// ---------- Small helpers ----------

// Builds an element. Text is always added as text, never as HTML, so nothing a
// user types in a report can run as code here.
function h(tag, props = {}, ...children) {
  const el = document.createElement(tag);
  for (const [key, value] of Object.entries(props)) {
    if (value === undefined || value === null || value === false) continue;
    if (key.startsWith('on')) el.addEventListener(key.slice(2), value);
    else if (key === 'class') el.className = value;
    else if (key === 'value') el.value = value;
    else el.setAttribute(key, value === true ? '' : value);
  }
  el.append(...children.flat().filter((c) => c !== null && c !== undefined && c !== false));
  return el;
}

const button = (text, kind, onclick, props = {}) => h('button', { type: 'button', class: `btn ${kind}`, onclick, ...props }, text);
const badge = (key, text) => h('span', { class: `badge ${key}` }, text);
const image = (name) => h('img', { src: `assets/${name}`, alt: '' });
const dateTime = (iso) => new Date(iso).toLocaleString('en-GB', { timeZone: TZ, day: 'numeric', month: 'short', year: 'numeric', hour: 'numeric', minute: '2-digit', hour12: true });
const toInput = (iso) => (iso ? new Date(iso).toLocaleString('sv-SE', { timeZone: TZ }).slice(0, 16).replace(' ', 'T') : '');
const fromInput = (value) => new Date(`${value}:00+08:00`).toISOString(); // Sibu time

let toastTimer;
function toast(text) {
  const el = document.getElementById('toast');
  el.textContent = text;
  el.classList.add('show');
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => el.classList.remove('show'), 3500);
}

function openDialog(title, ...content) {
  const dialog = h('dialog', { 'aria-labelledby': 'dialog-title', onclose: () => dialog.remove() },
    h('h2', { id: 'dialog-title' }, title), ...content);
  document.body.append(dialog);
  dialog.showModal();
  return dialog;
}

// Runs an API call from a button: disables it, then shows the error if it fails.
async function run(btn, errorEl, action) {
  btn.disabled = true;
  errorEl.textContent = '';
  try {
    await action();
  } catch (err) {
    errorEl.textContent = err.message;
  } finally {
    btn.disabled = false;
  }
}

function confirmDialog(title, text, actionText, kind, action) {
  const error = h('p', { class: 'error', role: 'alert' });
  const ok = button(actionText, kind, () => run(ok, error, async () => { await action(); dialog.close(); }));
  const dialog = openDialog(title, h('form', {}, h('p', {}, text), error,
    h('div', { class: 'end' }, button('Cancel', 'secondary', () => dialog.close()), ok)));
}

const state = (img, title, text, action) => h('div', { class: 'state' }, image(img), h('h2', {}, title), h('p', { class: 'muted' }, text), action);

// ---------- Labels (same wording as the app) ----------

const REPORT_TYPE = { illegal_dumping: 'Illegal dumping', overflowing_bin: 'Overflowing waste bin', incorrect_centre_info: 'Incorrect centre information', other: 'Other waste issue' };
const REPORT_STATUS = { submitted: 'Submitted', under_review: 'Under review', approved: 'Approved', rejected: 'Rejected' };
const DISPOSAL = { recyclable: 'Recyclable', conditional: 'Recyclable where accepted', special_handling: 'Special handling required', compostable: 'Compostable', general: 'General waste' };
let categories = [];
const categoryName = (id) => categories.find((c) => c.id === id)?.name ?? id;
const categoryNames = (ids) => ids.map(categoryName).join(', ');
const sample = (isSample) => isSample && badge('sample', 'Sample data');
const campaignState = (c) => {
  const now = Date.now();
  if (new Date(c.endsAt) <= now) return badge('ended', 'Ended');
  return new Date(c.startsAt) <= now ? badge('now', 'Happening now') : badge('upcoming', 'Upcoming');
};

// ---------- Pages that add, edit and delete ----------
// Limits match the backend's validation.

const place = [
  { key: 'latitude', label: 'Latitude', type: 'number', min: -90, max: 90, required: true, half: true },
  { key: 'longitude', label: 'Longitude', type: 'number', min: -180, max: 180, required: true, half: true },
];

const PAGES = {
  guide: {
    api: 'waste-items', title: 'Waste Guide', icon: 'guide.png', one: 'waste item', text: 'Items people can search for in the app.',
    name: (r) => r.name, search: (r) => `${r.name} ${r.description}`,
    filters: () => categories.map((c) => [c.id, c.name]), matches: (r, f) => r.categoryId === f,
    columns: {
      Item: (r) => [h('strong', {}, r.name), h('span', { class: 'muted' }, r.description)],
      Category: (r) => categoryName(r.categoryId),
      Disposal: (r) => badge(r.disposalStatus, DISPOSAL[r.disposalStatus]),
    },
    fields: [
      { key: 'name', label: 'Item name', max: 120, required: true },
      { key: 'categoryId', label: 'Category', type: 'select', options: () => categories.map((c) => [c.id, c.name]), required: true, half: true },
      { key: 'disposalStatus', label: 'Disposal status', type: 'select', options: () => Object.entries(DISPOSAL), required: true, half: true },
      { key: 'description', label: 'Description', type: 'textarea', max: 2000 },
      { key: 'preparationSteps', label: 'How to prepare it', type: 'lines' },
      { key: 'disposalInstructions', label: 'How to dispose of it', type: 'lines' },
      { key: 'warnings', label: 'Safety warnings', type: 'lines' },
    ],
  },
  centres: {
    api: 'centres', title: 'Centres', icon: 'nearby.png', one: 'centre', text: 'Drop-off points shown under Nearby Centres.',
    name: (r) => r.name, search: (r) => `${r.name} ${r.address}`,
    filters: () => categories.map((c) => [c.id, c.name]), matches: (r, f) => r.acceptedCategoryIds.includes(f),
    columns: {
      Centre: (r) => [h('strong', {}, r.name), h('span', { class: 'muted' }, r.address), sample(r.isDemo)],
      Accepts: (r) => categoryNames(r.acceptedCategoryIds),
      'Opening hours': (r) => r.operatingHours,
    },
    fields: [
      { key: 'name', label: 'Centre name', max: 150, required: true },
      { key: 'address', label: 'Address', max: 300, required: true },
      ...place,
      { key: 'acceptedCategoryIds', label: 'Accepted categories', type: 'categories', required: true },
      { key: 'operatingHours', label: 'Opening hours', max: 2000, half: true },
      { key: 'contactNumber', label: 'Contact number', max: 2000, half: true },
      { key: 'description', label: 'Description', type: 'textarea', max: 2000 },
      { key: 'isDemo', label: 'This is sample data', type: 'check' },
    ],
  },
  schedules: {
    api: 'schedules', title: 'Collection Days', icon: 'reminder.png', one: 'collection day', text: 'Users get a reminder before each collection.',
    name: (r) => r.title, search: (r) => `${r.title} ${r.category} ${r.location ?? ''}`,
    columns: {
      Collection: (r) => [h('strong', {}, r.title), h('span', { class: 'muted' }, r.category), sample(r.source === 'demo')],
      'Date and time': (r) => dateTime(r.scheduledDateTime),
      Location: (r) => r.location ?? 'Not set',
    },
    fields: [
      { key: 'title', label: 'Title', max: 150, required: true },
      { key: 'scheduledDateTime', label: 'Date and time (Sibu)', type: 'datetime', required: true, half: true },
      { key: 'category', label: 'Type of waste', max: 60, half: true },
      { key: 'location', label: 'Location', max: 200 },
      { key: 'source', label: 'This is sample data', type: 'check', on: 'demo', off: 'official' },
    ],
  },
  campaigns: {
    api: 'campaigns', title: 'Campaigns', icon: 'campaign.png', one: 'campaign', text: 'Recycling events shown in the app.',
    note: 'Users are notified automatically before the campaign starts and when it begins. If it is already due, they are notified as soon as you save.',
    name: (r) => r.title, search: (r) => `${r.title} ${r.organiser} ${r.locationName}`,
    columns: {
      Campaign: (r) => [h('strong', {}, r.title), h('span', { class: 'muted' }, r.locationName), sample(r.isDemo)],
      Starts: (r) => dateTime(r.startsAt),
      Status: campaignState,
    },
    fields: [
      { key: 'title', label: 'Title', max: 150, required: true },
      { key: 'organiser', label: 'Organiser', max: 150, half: true },
      { key: 'contactNumber', label: 'Contact number', max: 60, half: true },
      { key: 'startsAt', label: 'Starts (Sibu time)', type: 'datetime', required: true, half: true },
      { key: 'endsAt', label: 'Ends (Sibu time)', type: 'datetime', required: true, half: true },
      { key: 'locationName', label: 'Location', max: 200, required: true },
      ...place,
      { key: 'acceptedCategoryIds', label: 'Accepted categories', type: 'categories' },
      { key: 'description', label: 'Description', type: 'textarea', max: 2000 },
      { key: 'isDemo', label: 'This is sample data', type: 'check' },
    ],
    check: (v) => (new Date(v.endsAt) <= new Date(v.startsAt) ? { endsAt: 'The end must be after the start.' } : {}),
  },
};

// ---------- Form builder ----------

function makeField(f, value) {
  const id = `f-${f.key}`;
  const errorId = `${id}-error`;
  const error = h('p', { class: 'error', id: errorId });
  const common = { id, 'aria-describedby': errorId, 'aria-required': f.required && 'true' };
  const star = f.required && h('span', { class: 'req', 'aria-hidden': 'true' }, ' *');
  let input, read, node;

  if (f.type === 'check') {
    const on = f.on ?? true, off = f.off ?? false;
    input = h('input', { type: 'checkbox', id, checked: value === on });
    return { f, read: () => (input.checked ? on : off), setError() {}, node: h('div', {}, h('label', { class: 'check' }, input, f.label)) };
  }
  if (f.type === 'categories') {
    const boxes = categories.map((c) => h('input', { type: 'checkbox', value: c.id, checked: (value ?? []).includes(c.id) }));
    input = boxes[0];
    read = () => boxes.filter((b) => b.checked).map((b) => b.value);
    node = h('fieldset', { class: 'field', 'aria-describedby': errorId }, h('legend', {}, f.label, star),
      h('div', { class: 'checks' }, boxes.map((b, i) => h('label', { class: 'check' }, b, categories[i].name))), error);
  } else {
    if (f.type === 'select') {
      input = h('select', common, h('option', { value: '' }, 'Choose one'), f.options().map(([v, t]) => h('option', { value: v }, t)));
    } else if (f.type === 'textarea' || f.type === 'lines') {
      input = h('textarea', { ...common, maxlength: f.type === 'textarea' && f.max });
    } else {
      const type = { number: 'number', datetime: 'datetime-local' }[f.type] ?? 'text';
      input = h('input', { ...common, type, step: f.type === 'number' && 'any', maxlength: type === 'text' && f.max });
    }
    input.value = f.type === 'lines' ? (value ?? []).join('\n') : f.type === 'datetime' ? toInput(value) : value ?? '';
    read = () => {
      const v = input.value.trim();
      if (f.type === 'lines') return v.split('\n').map((s) => s.trim()).filter(Boolean);
      if (f.type === 'number') return v === '' ? '' : Number(v);
      if (f.type === 'datetime') return v && fromInput(v);
      return v;
    };
    node = h('div', { class: 'field' }, h('label', { for: id }, f.label, star, f.type === 'lines' && h('span', { class: 'muted' }, ' (one per line)')), input, error);
  }
  return {
    f, read, node, input,
    setError(text) {
      error.textContent = text ?? '';
      if (f.type !== 'categories') input.setAttribute('aria-invalid', text ? 'true' : 'false');
    },
  };
}

function problem(f, value, before) {
  const empty = value === '' || (Array.isArray(value) && !value.length);
  if (f.required && empty) return f.type === 'categories' ? 'Choose at least one.' : f.type === 'select' ? 'Choose one.' : 'This field is required.';
  // The API ignores empty text when updating, so say so instead of pretending it was cleared.
  if (empty && typeof before === 'string' && before) return 'This can be changed but not cleared.';
  if (f.type === 'number' && !empty && (value < f.min || value > f.max)) return `Enter a number from ${f.min} to ${f.max}.`;
  return null;
}

function openForm(page, record, reload) {
  const fields = page.fields.map((f) => makeField(f, record?.[f.key]));
  const before = Object.fromEntries(fields.map((x) => [x.f.key, x.read()]));
  const error = h('p', { class: 'error', role: 'alert' });
  const save = h('button', { type: 'submit', class: 'btn primary' }, record ? 'Save changes' : `Add ${page.one}`);

  const nodes = [];
  for (let i = 0; i < fields.length; i++) {
    if (fields[i].f.half && fields[i + 1]?.f.half) nodes.push(h('div', { class: 'pair' }, fields[i].node, fields[++i].node));
    else nodes.push(fields[i].node);
  }

  const form = h('form', {
    novalidate: true,
    onsubmit: (e) => {
      e.preventDefault();
      const values = Object.fromEntries(fields.map((x) => [x.f.key, x.read()]));
      const errors = Object.fromEntries(fields.map((x) => [x.f.key, problem(x.f, values[x.f.key], record && before[x.f.key])]));
      if (!Object.values(errors).some(Boolean)) Object.assign(errors, page.check?.(values));
      fields.forEach((x) => x.setError(errors[x.f.key]));
      const first = fields.find((x) => errors[x.f.key]);
      if (first) return first.input.focus();

      // When editing, send only what changed.
      const body = Object.fromEntries(Object.entries(values).filter(([k, v]) =>
        v !== '' && (!record || JSON.stringify(v) !== JSON.stringify(before[k]))));
      run(save, error, async () => {
        if (record && !Object.keys(body).length) return dialog.close();
        await (record ? api.update(page.api, record.id, body) : api.create(page.api, body));
        dialog.close();
        toast(record ? 'Changes saved.' : 'Added.');
        reload();
      });
    },
  }, page.note && h('p', { class: 'banner', style: 'margin:0' }, page.note), nodes, error,
  h('div', { class: 'end' }, button('Cancel', 'secondary', () => dialog.close()), save));

  const dialog = openDialog(record ? `Edit ${page.one}` : `Add ${page.one}`, form);
}

// ---------- List with search, filter and table ----------

function listView({ rows, columns, search, filters, filter = '', matches, actions, emptyText }) {
  let query = '', active = filter;
  const result = h('div', { class: 'card' });
  const draw = () => {
    const shown = rows.filter((r) => (!active || matches(r, active)) && (!query || search(r).toLowerCase().includes(query)));
    result.replaceChildren(shown.length
      ? h('table', {},
        h('thead', {}, h('tr', {}, Object.keys(columns).map((c) => h('th', { scope: 'col' }, c)), h('th', { scope: 'col' }, 'Actions'))),
        h('tbody', {}, shown.map((r) => h('tr', {}, Object.values(columns).map((c) => h('td', {}, c(r))), h('td', { class: 'actions' }, actions(r))))))
      : rows.length
        ? state('sprout_think.png', 'No matches', 'Try another search or filter.', button('Show all', 'secondary', () => { query = ''; active = ''; box.value = ''; drawChips(); draw(); }))
        : state('sprout_empty.png', 'Nothing here yet', emptyText));
  };
  const box = h('input', { type: 'search', placeholder: 'Search', 'aria-label': 'Search', oninput: () => { query = box.value.trim().toLowerCase(); draw(); } });
  const chips = h('div', { class: 'chips', role: 'group', 'aria-label': 'Filter' });
  const drawChips = () => chips.replaceChildren(...[['', 'All'], ...filters].map(([value, text]) =>
    h('button', { type: 'button', class: 'chip', 'aria-pressed': String(active === value), onclick: () => { active = value; drawChips(); draw(); chips.querySelector('[aria-pressed=true]').focus(); } }, text)));
  if (filters) drawChips();
  draw();
  return [h('div', { class: 'tools' }, box, filters && chips), result];
}

const head = (title, text, action) => h('div', { class: 'head' }, h('div', {}, h('h1', {}, title), h('p', { class: 'muted' }, text)), action);

async function managePage(page, reload) {
  const rows = await api.list(page.api);
  return [
    head(page.title, page.text, button(`Add ${page.one}`, 'primary', () => openForm(page, null, reload))),
    ...listView({
      rows, columns: page.columns, search: page.search, filters: page.filters?.(), matches: page.matches, emptyText: `Add the first ${page.one} to get started.`,
      actions: (r) => [
        button('Edit', 'secondary small', () => openForm(page, r, reload), { 'aria-label': `Edit ${page.name(r)}` }),
        button('Delete', 'secondary small delete', () => confirmDialog(`Delete this ${page.one}?`, `"${page.name(r)}" will be removed from the app. This cannot be undone.`, 'Delete', 'danger', async () => {
          await api.remove(page.api, r.id);
          toast('Deleted.');
          reload();
        }), { 'aria-label': `Delete ${page.name(r)}` }),
      ],
    }),
  ];
}

// ---------- Reports ----------

function openReport(r, reload) {
  const status = h('select', { id: 'status' }, Object.entries(REPORT_STATUS).map(([v, t]) => h('option', { value: v }, t)));
  status.value = r.status;
  const reply = h('textarea', { id: 'reply', maxlength: 1000 });
  const error = h('p', { class: 'error', role: 'alert' });
  const save = h('button', { type: 'submit', class: 'btn primary' }, 'Update report');
  const photo = /^https?:\/\//.test(r.imageUrl ?? '') && h('a', { href: r.imageUrl, target: '_blank', rel: 'noopener' }, h('img', { class: 'photo', src: r.imageUrl, alt: `Photo for report ECO-${r.id}` }));
  const map = r.latitude !== null && r.longitude !== null &&
    h('a', { href: `https://www.google.com/maps/search/?api=1&query=${r.latitude},${r.longitude}`, target: '_blank', rel: 'noopener' }, 'Open in Maps');
  const line = (label, ...value) => [h('dt', {}, label), h('dd', {}, ...value)];

  const dialog = openDialog(`ECO-${r.id}: ${REPORT_TYPE[r.category]}`,
    h('dl', {},
      line('Status', badge(r.status, REPORT_STATUS[r.status])),
      line('Reported by', `${r.reporterName} (${r.reporterEmail})`),
      line('Date', dateTime(r.createdAt)),
      line('Location', r.locationDescription, map && ' · ', map),
      line('Description', r.description),
      line('Photo', photo || 'No photo'),
      r.adminResponse && line('Last reply', r.adminResponse)),
    h('form', {
      onsubmit: (e) => {
        e.preventDefault();
        const adminResponse = reply.value.trim();
        if (status.value === r.status && !adminResponse) { error.textContent = 'Change the status or write a reply first.'; return; }
        run(save, error, async () => {
          await api.setReportStatus(r.id, { status: status.value, ...(adminResponse && { adminResponse }) });
          dialog.close();
          toast(api.isDemo ? 'Report updated.' : 'Report updated. The reporter has been notified.');
          reload();
        });
      },
    },
    h('div', { class: 'field' }, h('label', { for: 'status' }, 'New status'), status),
    h('div', { class: 'field' }, h('label', { for: 'reply' }, 'Reply to the reporter', h('span', { class: 'muted' }, ' (optional)')), reply),
    h('p', { class: 'muted' }, 'The reporter gets a notification when you update the report.'),
    error,
    h('div', { class: 'end' }, button('Close', 'secondary', () => dialog.close()), save)));
}

async function reportsPage(reload) {
  const rows = await api.list('reports');
  return [
    head('Reports', 'Waste problems sent in by users.'),
    ...listView({
      rows, emptyText: 'Reports from users will show up here.',
      search: (r) => `ECO-${r.id} ${REPORT_TYPE[r.category]} ${r.description} ${r.locationDescription} ${r.reporterName}`,
      filters: Object.entries(REPORT_STATUS), matches: (r, f) => r.status === f,
      columns: {
        Report: (r) => [h('strong', {}, REPORT_TYPE[r.category]), h('span', { class: 'muted' }, `ECO-${r.id} · ${r.locationDescription}`)],
        'Reported by': (r) => r.reporterName,
        Date: (r) => dateTime(r.createdAt),
        Status: (r) => badge(r.status, REPORT_STATUS[r.status]),
      },
      actions: (r) => button('Review', 'secondary small', () => openReport(r, reload), { 'aria-label': `Review ECO-${r.id}` }),
    }),
  ];
}

// ---------- Overview ----------

async function overviewPage(reload) {
  const [reports, items, centres, schedules, campaigns] = await Promise.all(['reports', 'waste-items', 'centres', 'schedules', 'campaigns'].map(api.list));
  const waiting = reports.filter((r) => r.status === 'submitted');
  const now = Date.now();
  const coming = [
    ...schedules.map((s) => ({ title: s.title, date: s.scheduledDateTime, kind: 'Collection' })),
    ...campaigns.map((c) => ({ title: c.title, date: c.startsAt, kind: 'Campaign' })),
  ].filter((x) => new Date(x.date) > now).sort((a, b) => new Date(a.date) - new Date(b.date));
  const stat = (href, icon, number, text) => h('a', { class: 'card stat', href }, image(icon), h('span', {}, h('b', {}, String(number)), text));

  return [
    head('Overview', 'What needs your attention today.'),
    h('div', { class: 'stats' },
      stat('#reports', 'report.png', waiting.length, 'New reports'),
      stat('#guide', 'guide.png', items.length, 'Waste items'),
      stat('#centres', 'nearby.png', centres.length, 'Centres'),
      stat('#campaigns', 'campaign.png', campaigns.filter((c) => new Date(c.endsAt) > now).length, 'Open campaigns')),
    h('div', { class: 'two' },
      h('section', { class: 'card panel' }, h('h2', {}, 'Reports to review'),
        waiting.length
          ? waiting.slice(0, 5).map((r) => h('div', { class: 'row' },
            h('div', {}, h('strong', {}, REPORT_TYPE[r.category]), h('span', { class: 'muted' }, `ECO-${r.id} · ${dateTime(r.createdAt)}`)),
            button('Review', 'secondary small', () => openReport(r, reload), { 'aria-label': `Review ECO-${r.id}` })))
          : h('p', { class: 'muted' }, 'All caught up. There are no new reports.')),
      h('section', { class: 'card panel' }, h('h2', {}, 'Coming up'),
        coming.length
          ? coming.slice(0, 4).map((x) => h('div', { class: 'row' }, h('div', {}, h('strong', {}, x.title), h('span', { class: 'muted' }, `${x.kind} · ${dateTime(x.date)}`))))
          : h('p', { class: 'muted' }, 'No collections or campaigns are planned.'))),
  ];
}

// ---------- Announcements ----------

async function announcePage() {
  const fields = [
    makeField({ key: 'title', label: 'Title', max: 100, required: true }, ''),
    makeField({ key: 'message', label: 'Message', type: 'textarea', max: 500, required: true }, ''),
  ];
  return [
    head('Announcements', 'Send a notification to every EcoGuide user.'),
    h('form', {
      class: 'card narrow', novalidate: true,
      onsubmit: (e) => {
        e.preventDefault();
        const form = e.currentTarget;
        const [title, message] = fields.map((x) => x.read());
        fields.forEach((x) => x.setError(problem(x.f, x.read())));
        const first = fields.find((x) => problem(x.f, x.read()));
        if (first) return first.input.focus();
        confirmDialog('Send to every user?', `"${title}" will be sent to all users. It cannot be taken back.`, 'Send', 'primary', async () => {
          const { sentTo } = await api.broadcast({ title, message });
          form.reset();
          toast(api.isDemo ? 'Demo mode: nothing was sent.' : `Sent to ${sentTo} users.`);
        });
      },
    }, fields.map((x) => x.node), h('div', { class: 'end' }, h('button', { type: 'submit', class: 'btn primary' }, 'Send announcement'))),
  ];
}

// ---------- Login, menu and routing ----------

function showLogin(message = '') {
  document.querySelectorAll('dialog').forEach((d) => d.close());
  const error = h('p', { class: 'error', role: 'alert' }, message);
  const enter = () => { location.hash = '#overview'; render(); };
  let form;
  if (api.isDemo) {
    form = [
      h('p', { class: 'banner', style: 'margin:0' }, 'Demo mode uses sample data, so no password is needed. Changes reset when you refresh the page.'),
      button('Open the demo', 'primary', () => { api.enterDemo(); enter(); }),
    ];
  } else {
    const email = h('input', { id: 'email', type: 'email', autocomplete: 'username', required: true });
    const password = h('input', { id: 'password', type: 'password', autocomplete: 'current-password', required: true });
    const show = h('input', { type: 'checkbox', onchange: () => { password.type = show.checked ? 'text' : 'password'; } });
    const submit = h('button', { type: 'submit', class: 'btn primary' }, 'Log in');
    form = h('form', {
      onsubmit: (e) => {
        e.preventDefault();
        run(submit, error, async () => { await api.login(email.value.trim(), password.value); enter(); });
      },
    },
    h('div', { class: 'field' }, h('label', { for: 'email' }, 'Email'), email),
    h('div', { class: 'field' }, h('label', { for: 'password' }, 'Password'), password, h('label', {}, show, ' Show password')),
    error, submit,
    h('p', { class: 'muted' }, 'The first login can take about a minute while the server wakes up.'));
  }
  app.replaceChildren(h('div', { class: 'login' }, h('div', { class: 'login-art' }),
    h('main', { class: 'login-main' }, h('div', { class: 'login-box' }, image('sprout_head.png'),
      h('div', {}, h('h1', {}, 'EcoGuide Admin'), h('p', { class: 'muted' }, 'Manage the guide, centres and reports.')), form))));
}

const ROUTES = {
  overview: { title: 'Overview', icon: 'home.png', view: overviewPage },
  reports: { title: 'Reports', icon: 'report.png', view: reportsPage },
  ...Object.fromEntries(Object.entries(PAGES).map(([key, page]) => [key, { title: page.title, icon: page.icon, view: (reload) => managePage(page, reload) }])),
  announcements: { title: 'Announcements', icon: 'bell.png', view: announcePage },
};

let visit = 0;
async function render() {
  if (!api.loggedIn()) return showLogin();
  const key = ROUTES[location.hash.slice(1)] ? location.hash.slice(1) : 'overview';
  const current = ++visit;
  document.title = `${ROUTES[key].title} · EcoGuide Admin`;
  const main = h('main', { tabindex: '-1' }, h('p', { class: 'muted', role: 'status' }, 'Loading…'));
  app.replaceChildren(h('div', { class: 'shell' },
    h('aside', { class: 'side' },
      h('div', { class: 'brand' }, image('sprout_head.png'), h('span', {}, 'EcoGuide', h('small', {}, 'Admin'))),
      h('nav', { 'aria-label': 'Main' }, Object.entries(ROUTES).map(([k, r]) => h('a', { href: `#${k}`, 'aria-current': k === key && 'page' }, image(r.icon), r.title))),
      button('Log out', 'secondary small', () => confirmDialog('Log out?', 'You will need to log in again to manage EcoGuide.', 'Log out', 'primary', () => { api.logout(); showLogin(); }))),
    main));
  const demo = api.isDemo && h('p', { class: 'banner' }, 'Demo mode: sample data only. Changes reset when you refresh the page.');
  try {
    if (!categories.length) categories = await api.list('categories');
    const content = await ROUTES[key].view(render);
    if (current === visit) main.replaceChildren(...[demo, ...content].filter(Boolean));
  } catch (err) {
    if (current === visit && api.loggedIn()) main.replaceChildren(state('sprout_error.png', 'This page could not load', err.message, button('Try again', 'primary', render)));
  }
}

window.addEventListener('hashchange', () => { scrollTo(0, 0); render().then(() => app.querySelector('main')?.focus({ preventScroll: true })); });
window.addEventListener('session-expired', () => showLogin('Your session has expired. Please log in again.'));
render();
