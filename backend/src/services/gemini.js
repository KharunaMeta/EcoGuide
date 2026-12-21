const config = require('../config');

/**
 * Asks Gemini what waste item is in the photo, choosing from EcoGuide's own
 * categories and waste items so the app can show verified disposal guidance.
 * The API key stays on the server — it is never shipped inside the app.
 */
let ai = null;
if (config.geminiApiKey) {
  const { GoogleGenAI } = require('@google/genai');
  ai = new GoogleGenAI({ apiKey: config.geminiApiKey });
}

const geminiEnabled = () => ai !== null;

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
{"identified": true or false, "suggestedItem": "short item name", "categoryId": "one category id from the list", "matchedWasteItemId": "an item id from the list, or null"}

Rules:
- If the photo does not clearly show a disposable item, reply {"identified": false}.
- categoryId MUST be one of the category ids above.
- Only set matchedWasteItemId when the item really matches a known item; otherwise null.`;
}

/**
 * @returns {Promise<{identified:boolean, suggestedItem?:string, categoryId?:string, matchedWasteItemId?:string|null}>}
 */
async function identifyWaste(image, categories, items) {
  if (!ai) throw new Error('Gemini is not configured');

  const response = await ai.models.generateContent({
    model: config.geminiModel,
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
  };
}

module.exports = { identifyWaste, geminiEnabled };
