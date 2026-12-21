const { badRequest } = require('./errors');

const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;

/** Trimmed string, or throws 400. Returns undefined when optional and missing. */
function str(value, field, { min = 1, max = 2000, optional = false } = {}) {
  if (value === undefined || value === null || value === '') {
    if (optional) return undefined;
    throw badRequest(`${field} is required.`);
  }
  if (typeof value !== 'string') throw badRequest(`${field} must be text.`);
  const v = value.trim();
  if (v.length < min) throw badRequest(`${field} must be at least ${min} characters.`);
  if (v.length > max) throw badRequest(`${field} must be at most ${max} characters.`);
  return v;
}

function email(value, { optional = false } = {}) {
  const v = str(value, 'Email', { max: 254, optional });
  if (v === undefined) return undefined;
  if (!EMAIL_RE.test(v)) throw badRequest('Please enter a valid email address.');
  return v.toLowerCase();
}

function password(value) {
  if (typeof value !== 'string' || value.length < 8) {
    throw badRequest('Password must be at least 8 characters.');
  }
  if (value.length > 128) throw badRequest('Password is too long.');
  if (!/[A-Za-z]/.test(value) || !/\d/.test(value)) {
    throw badRequest('Password must contain at least one letter and one number.');
  }
  return value;
}

function oneOf(value, field, allowed, { optional = false } = {}) {
  if (value === undefined || value === null || value === '') {
    if (optional) return undefined;
    throw badRequest(`${field} is required.`);
  }
  if (!allowed.includes(value)) {
    throw badRequest(`${field} must be one of: ${allowed.join(', ')}.`);
  }
  return value;
}

/** Number (multipart sends numbers as text). */
function num(value, field, { min = -Infinity, max = Infinity, optional = false } = {}) {
  if (value === undefined || value === null || value === '') {
    if (optional) return undefined;
    throw badRequest(`${field} is required.`);
  }
  const n = typeof value === 'number' ? value : Number(value);
  if (!Number.isFinite(n) || n < min || n > max) throw badRequest(`${field} is not a valid number.`);
  return n;
}

function strList(value, field, { optional = false } = {}) {
  if (value === undefined || value === null) {
    if (optional) return undefined;
    throw badRequest(`${field} is required.`);
  }
  if (!Array.isArray(value) || value.some((v) => typeof v !== 'string')) {
    throw badRequest(`${field} must be a list of text.`);
  }
  return value.map((v) => v.trim()).filter(Boolean);
}

function bool(value, field, { optional = false } = {}) {
  if (value === undefined || value === null) {
    if (optional) return undefined;
    throw badRequest(`${field} is required.`);
  }
  if (typeof value === 'boolean') return value;
  if (value === 'true' || value === 'false') return value === 'true';
  throw badRequest(`${field} must be true or false.`);
}

function date(value, field, { optional = false } = {}) {
  if (value === undefined || value === null || value === '') {
    if (optional) return undefined;
    throw badRequest(`${field} is required.`);
  }
  const d = new Date(value);
  if (Number.isNaN(d.getTime())) throw badRequest(`${field} must be a date (ISO 8601).`);
  return d;
}

module.exports = { str, email, password, oneOf, num, strList, bool, date };
