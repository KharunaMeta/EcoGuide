// The only file that talks to the backend. In demo mode the same calls read and
// change the sample data in memory, so the pages never need to know which is used.
(() => {
  const { USE_MOCK_DATA, API_BASE_URL } = window.CONFIG;
  const KEY = USE_MOCK_DATA ? 'eco-admin-demo' : 'eco-admin-token';
  const token = () => sessionStorage.getItem(KEY);

  async function http(method, path, body) {
    let res;
    try {
      res = await fetch(API_BASE_URL + path, {
        method,
        headers: {
          ...(body && { 'Content-Type': 'application/json' }),
          ...(token() && { Authorization: `Bearer ${token()}` }),
        },
        body: body && JSON.stringify(body),
      });
    } catch {
      throw new Error('Could not reach the server. Check your connection and try again.');
    }
    if (res.status === 204) return null;
    const data = await res.json().catch(() => ({}));
    if (res.ok) return data;
    // The API sends 401 without a message when the session has expired.
    if (res.status === 401 && !data.message) {
      sessionStorage.removeItem(KEY);
      window.dispatchEvent(new Event('session-expired'));
      throw new Error('Your session has expired. Please log in again.');
    }
    throw new Error(data.message || 'Something went wrong. Please try again.');
  }

  async function mock(method, path, body) {
    await new Promise((r) => setTimeout(r, 200));
    const [, name, id] = path.split('?')[0].split('/');
    if (name === 'notifications') return { sentTo: 1 };
    const rows = window.MOCK[name];
    const index = rows.findIndex((r) => r.id === id);
    if (method === 'GET') return structuredClone(rows);
    if (method === 'POST') { rows.push({ id: `new-${Date.now()}`, ...body }); return null; }
    if (method === 'DELETE') { rows.splice(index, 1); return null; }
    Object.assign(rows[index], body);
    return null;
  }

  const call = USE_MOCK_DATA ? mock : http;

  window.api = {
    isDemo: USE_MOCK_DATA,
    loggedIn: () => Boolean(token()),
    logout: () => sessionStorage.removeItem(KEY),
    enterDemo: () => sessionStorage.setItem(KEY, 'demo'),
    async login(email, password) {
      const data = await http('POST', '/auth/login', { email, password });
      if (data.user.role !== 'admin') throw new Error('This account does not have admin access.');
      sessionStorage.setItem(KEY, data.token);
    },
    list: (name) => call('GET', `/${name}${name === 'schedules' || name === 'campaigns' ? '?all=true' : ''}`),
    create: (name, body) => call('POST', `/${name}`, body),
    update: (name, id, body) => call('PATCH', `/${name}/${encodeURIComponent(id)}`, body),
    remove: (name, id) => call('DELETE', `/${name}/${encodeURIComponent(id)}`),
    setReportStatus: (id, body) => call('PATCH', `/reports/${encodeURIComponent(id)}/status`, body),
    broadcast: (body) => call('POST', '/notifications/broadcast', body),
  };
})();
