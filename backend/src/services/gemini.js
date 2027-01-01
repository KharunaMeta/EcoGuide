const config = require('../config');

/**
 * Asks Gemini what waste item is in the photo, choosing from EcoGuide's own
 * categories and waste items so the app can show verified disposal guidance.
 * For items that are not in the guide, Gemini also writes short disposal steps;
 * the app shows those with an "AI-written, may not be accurate" disclaimer.
 * The API key stays on the server — it is never shipped inside the app.
 */
let ai = null;
if (config.geminiApiKey) {
  const { GoogleGenAI } = require('@google/genai');
  ai = new GoogleGenAI({ apiKey: config.geminiApiKey });
}

const geminiEnabled = () => ai !== null;

const MAX_STEPS = 5;
const MAX_WARNINGS = 3;

/** Keeps only non-empty text lines, so a badly shaped AI answer cannot break the app. */
function textLines(value, max) {
  if (!Array.isArray(value)) return [];
  return value
    .filter((line) => typeof line === 'string')
    .map((line) => line.trim().slice(0, 300))
    .filter(Boolean)
    .slice(0, max);
}

function buildPrompt(categories, items) {
  const categoryList = categories.map((c) => `- ${c.id}: ${c.name}`).join('\n');
  const itemList = items.map((i) => `- ${i.id}: ${i.name} (category ${i.category_id})`).join('\n');
  return `You help residents of Sibu, Malaysia sort their waste.
Look at the photo and identify the single main item someone wants to throw away.

Waste categories (id: name):
${categoryList}

Known waste items in our guide (id: name):
${itemList}

Reply with JSON only, in this exact shape:
{"identified": true or false, "suggestedItem": "short item name", "categoryId": "one category id from the list", "matchedWasteItemId": "an item id from the list, or null", "disposalSteps": ["step"], "warnings": ["warning"]}

Rules:
- If the photo does not clearly show a disposable item, reply {"identified": false}.
- categoryId MUST be one of the category ids above.
- Only set matchedWasteItemId when the item really matches a known item; otherwise null.
- If matchedWasteItemId is set, disposalSteps and warnings MUST be empty lists: our guide already covers that item.
- If matchedWasteItemId is null, write 2 to ${MAX_STEPS} short, simple disposalSteps (one sentence each) that a resident can follow, and up to ${MAX_WARNINGS} safety warnings if the item can cause harm.
- Never name a specific recycling centre, address, phone number or collection day. Tell people to check with a local collection point instead.`;
}

// If the main model is busy (error 503), the next one is tried.
const MODELS = [...new Set([config.geminiModel, 'gemini-3.5-flash-lite', 'gemini-3.8-flash'])];

async function askGemini(request) {
  let lastError;
  for (const model of MODELS) {
    try {
      return await ai.models.generateContent({ model, ...request });
    } catch (err) {
      console.error(`${model} failed:`, err.message);
      lastError = err;
    }
  }
  throw lastError;
}

/**
 * @returns {Promise<{identified:boolean, suggestedItem?:string, categoryId?:string, matchedWasteItemId?:string|null, disposalSteps?:string[], warnings?:string[]}>}
 */
async function identifyWaste(image, categories, items) {
  if (!ai) throw new Error('Gemini is not configured');

  const response = await askGemini({
    contents: [
      {
        role: 'user',
        parts: [
          { inlineData: { mimeType: image.mime, data: image.buffer.toString('base64') } },
          { text: buildPrompt(categories, items) },
        ],
      },
    ],
    config: { responseMimeType: 'application/json' },
  });

  const text = (response.text || '').replace(/^```(?:json)?\s*|\s*```$/g, '').trim();
  const parsed = JSON.parse(text);

  if (!parsed || parsed.identified !== true) return { identified: false };

  const categoryIds = new Set(categories.map((c) => c.id));
  const itemIds = new Set(items.map((i) => i.id));
  const categoryId = categoryIds.has(parsed.categoryId) ? parsed.categoryId : 'general';
  const matched = itemIds.has(parsed.matchedWasteItemId) ? parsed.matchedWasteItemId : null;

  return {
    identified: true,
    suggestedItem: String(parsed.suggestedItem || 'Unknown item').slice(0, 120),
    categoryId,
    matchedWasteItemId: matched,
    // Items in our guide always use the guide's own steps.
    disposalSteps: matched ? [] : textLines(parsed.disposalSteps, MAX_STEPS),
    warnings: matched ? [] : textLines(parsed.warnings, MAX_WARNINGS),
  };
}

module.exports = { identifyWaste, geminiEnabled };
