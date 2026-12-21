const fs = require('node:fs/promises');
const path = require('node:path');
const crypto = require('node:crypto');
const config = require('../config');

const UPLOAD_DIR = path.join(__dirname, '..', '..', 'uploads');

let supabase = null;
if (config.supabaseUrl && config.supabaseServiceRoleKey) {
  const { createClient } = require('@supabase/supabase-js');
  supabase = createClient(config.supabaseUrl, config.supabaseServiceRoleKey, {
    auth: { persistSession: false },
  });
}

const usingSupabase = () => supabase !== null;

/**
 * Saves an uploaded image and returns its public URL.
 * Supabase Storage when configured, otherwise the local ./uploads folder.
 */
async function saveImage(image, folder, req) {
  const name = `${folder}/${Date.now()}-${crypto.randomUUID()}.${image.ext}`;

  if (supabase) {
    const { error } = await supabase.storage
      .from(config.supabaseBucket)
      .upload(name, image.buffer, { contentType: image.mime, upsert: false });
    if (error) throw new Error(`Supabase upload failed: ${error.message}`);
    return supabase.storage.from(config.supabaseBucket).getPublicUrl(name).data.publicUrl;
  }

  const filePath = path.join(UPLOAD_DIR, name);
  await fs.mkdir(path.dirname(filePath), { recursive: true });
  await fs.writeFile(filePath, image.buffer);
  const base = config.publicBaseUrl || `${req.protocol}://${req.get('host')}`;
  return `${base}/uploads/${name}`;
}

module.exports = { saveImage, usingSupabase, UPLOAD_DIR };
