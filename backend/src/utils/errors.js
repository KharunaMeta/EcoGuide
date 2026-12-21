/**
 * Error with an HTTP status. The Flutter ApiClient reads `message` from the body
 * and shows it to the user, so keep messages short and friendly.
 */
class HttpError extends Error {
  constructor(status, message, code) {
    super(message);
    this.status = status;
    this.code = code;
  }
}

const badRequest = (message) => new HttpError(400, message, 'bad_request');
const notFound = (message = 'Not found.') => new HttpError(404, message, 'not_found');
const forbidden = (message = 'You do not have permission to do that.') =>
  new HttpError(403, message, 'forbidden');

module.exports = { HttpError, badRequest, notFound, forbidden };
