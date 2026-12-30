import http from 'node:http';

import { filterAreaStats, loadAreaStats, parseBedrooms } from './area-stats.js';
import {
  createGeminiDescriptionGenerator,
  DescriptionInputError,
  validateDescriptionRequest,
} from './description.js';

const MAX_DESCRIPTION_REQUEST_BYTES = 16 * 1024;

const JSON_HEADERS = {
  'Content-Type': 'application/json; charset=utf-8',
  // The Flutter web build calls the service from another origin.
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type',
};

function send(response, status, body) {
  response.writeHead(status, JSON_HEADERS);
  response.end(JSON.stringify(body));
}

function sendError(response, status, code, message) {
  send(response, status, { error: { code, message } });
}

async function readJsonBody(request) {
  let raw = '';
  for await (const chunk of request) {
    raw += chunk;
    if (Buffer.byteLength(raw) > MAX_DESCRIPTION_REQUEST_BYTES) {
      const error = new DescriptionInputError('Request body is too large.');
      error.status = 413;
      throw error;
    }
  }
  try {
    return JSON.parse(raw);
  } catch {
    throw new DescriptionInputError('Request body must be valid JSON.');
  }
}

/**
 * Creates the HTTP server.
 *
 * Endpoints:
 *   GET /health
 *   GET /api/area-stats?subCity=&neighbourhood=&bedrooms=
 *   GET /api/area-stats/{neighbourhood}/{bedrooms}
 *   POST /api/generate-description
 */
export function createApp({ areaStats, generateDescription } = {}) {
  let cached = areaStats;
  const generate = generateDescription ?? createGeminiDescriptionGenerator();

  return http.createServer(async (request, response) => {
    try {
      if (request.method === 'OPTIONS') {
        response.writeHead(204, JSON_HEADERS);
        response.end();
        return;
      }

      const url = new URL(request.url ?? '/', 'http://localhost');
      const parts = url.pathname.split('/').filter(Boolean).map(decodeURIComponent);

      if (request.method === 'POST' && url.pathname === '/api/generate-description') {
        const body = await readJsonBody(request);
        const input = validateDescriptionRequest(body);
        try {
          const result = await generate(input);
          if (result.refused) {
            send(response, 200, { status: 'refused', refused: true });
            return;
          }
          send(response, 200, {
            description: result.description,
            model: result.model,
          });
        } catch (error) {
          if (error.code === 'not_configured') {
            sendError(response, 503, 'not_configured', 'Description generation is not configured.');
          } else {
            sendError(response, 502, 'upstream_error', 'The description service is temporarily unavailable.');
          }
        }
        return;
      }

      if (request.method !== 'GET') {
        sendError(response, 405, 'method_not_allowed', 'Only GET and the documented POST are supported.');
        return;
      }

      if (parts.length === 1 && parts[0] === 'health') {
        send(response, 200, { status: 'ok' });
        return;
      }

      if (parts[0] === 'api' && parts[1] === 'area-stats') {
        cached ??= await loadAreaStats();

        // GET /api/area-stats/{neighbourhood}/{bedrooms}
        if (parts.length === 4) {
          const bedrooms = parseBedrooms(parts[3]);
          if (Number.isNaN(bedrooms) || bedrooms === undefined) {
            sendError(response, 400, 'invalid_query', 'bedrooms must be a whole number from 1 to 10.');
            return;
          }
          const [stat] = filterAreaStats(cached, { neighbourhood: parts[2], bedrooms });
          if (!stat) {
            sendError(response, 404, 'not_found', 'There is no data for this area.');
            return;
          }
          send(response, 200, stat);
          return;
        }

        // GET /api/area-stats?subCity=&neighbourhood=&bedrooms=
        if (parts.length === 2) {
          const bedrooms = parseBedrooms(url.searchParams.get('bedrooms') ?? undefined);
          if (Number.isNaN(bedrooms)) {
            sendError(response, 400, 'invalid_query', 'bedrooms must be a whole number from 1 to 10.');
            return;
          }
          const data = filterAreaStats(cached, {
            subCity: url.searchParams.get('subCity') ?? undefined,
            neighbourhood: url.searchParams.get('neighbourhood') ?? undefined,
            bedrooms,
          });
          send(response, 200, { count: data.length, data });
          return;
        }
      }

      sendError(response, 404, 'not_found', 'Unknown endpoint.');
    } catch (error) {
      if (error instanceof DescriptionInputError) {
        sendError(response, error.status ?? 400, 'invalid_request', error.message);
        return;
      }
      console.error('Request failed:', error instanceof Error ? error.message : 'Unknown error');
      sendError(response, 500, 'server_error', 'Something went wrong on the server.');
    }
  });
}
