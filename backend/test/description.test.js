import assert from 'node:assert/strict';
import { describe, it } from 'node:test';

import {
  createGeminiDescriptionGenerator,
  validateDescriptionRequest,
} from '../src/description.js';

describe('Gemini description service', () => {
  it('sends the fixed instruction and listing data to the official API', async () => {
    let requestUrl;
    let requestBody;
    const generate = createGeminiDescriptionGenerator({
      apiKey: 'test-only-key',
      fetchImpl: async (url, options) => {
        requestUrl = new URL(url);
        requestBody = JSON.parse(options.body);
        return new Response(JSON.stringify({
          candidates: [{ content: { parts: [{ text: 'A factual rental home.' }] } }],
        }), { status: 200 });
      },
    });

    const result = await generate(validateDescriptionRequest({
      language: 'en',
      data: { neighbourhood: 'Bole Atlas', bedrooms: 2 },
    }));

    assert.equal(requestUrl.hostname, 'generativelanguage.googleapis.com');
    assert.equal(requestUrl.searchParams.get('key'), 'test-only-key');
    assert.equal(requestBody.systemInstruction.parts[0].text.includes('Do not invent facts'), true);
    assert.match(requestBody.contents[0].parts[0].text, /Bole Atlas/);
    assert.deepEqual(result, {
      description: 'A factual rental home.',
      model: 'gemini-3.8-flash',
    });
  });

  it('does not call Gemini when the server key is missing', async () => {
    const generate = createGeminiDescriptionGenerator({ apiKey: '' });
    await assert.rejects(
      generate(validateDescriptionRequest({ data: { bedrooms: 2 } })),
      (error) => error.code === 'not_configured',
    );
  });

  it('returns a refusal when Gemini blocks the request for safety', async () => {
    const generate = createGeminiDescriptionGenerator({
      apiKey: 'test-only-key',
      fetchImpl: async () => new Response(JSON.stringify({
        candidates: [{ finishReason: 'SAFETY' }],
      }), { status: 200 }),
    });
    assert.deepEqual(
      await generate(validateDescriptionRequest({ data: { bedrooms: 2 } })),
      { refused: true },
    );
  });
});
