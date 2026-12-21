const multer = require('multer');
const config = require('../config');
const { badRequest } = require('../utils/errors');
const { sniffImage } = require('../utils/image');

// Keep the file in memory; services/storage.js decides where it ends up.
const multerSingle = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: config.maxImageBytes, files: 1 },
}).single('image');

/**
 * Accepts one optional multipart file named "image" and checks that it is
 * really a JPEG/PNG/WebP/HEIC. Sets req.image = { buffer, mime, ext } or null.
 */
function imageUpload(req, res, next) {
  multerSingle(req, res, (err) => {
    if (err) {
      if (err.code === 'LIMIT_FILE_SIZE') return next(badRequest('Image is too large (max 10 MB).'));
      if (err.code === 'LIMIT_UNEXPECTED_FILE') return next(badRequest('Upload the photo in a field named "image".'));
      return next(err);
    }
    if (!req.file) {
      req.image = null;
      return next();
    }
    const type = sniffImage(req.file.buffer);
    if (!type) return next(badRequest('Please upload a JPG, PNG, WebP or HEIC image.'));
    req.image = { buffer: req.file.buffer, ...type };
    next();
  });
}

module.exports = { imageUpload };
