# Kiray Bet area statistics service

A small REST service that returns average area rent and proxies rental listing
description requests to Gemini. The Gemini key stays on this server and must
never be added to Flutter, Git, or a checked-in config file.

The figures in `data/area-stats.json` are **illustrative sample data** for the
course project, not real market figures. The service has no dependencies:
Node 18 or newer is enough.

## Run it

```bash
cd backend
npm start          # listens on port 8080 (set PORT to change it)
npm test           # runs the tests with the built-in Node test runner
```

On the Android emulator the host computer is `10.0.2.2`, which is the default
base URL of the app (`AppConfig.apiBaseUrl`). For a real phone or a hosted
service pass the address when you run the app:

```bash
flutter run --dart-define=API_BASE_URL=https://your-service.example.com
```
https://your-service.example.com is only a placeholder, not a working backend address.
## Endpoints

| Method and path | Answer |
|---|---|
| `GET /health` | `200 {"status":"ok"}` |
| `GET /api/area-stats?subCity=&neighbourhood=&bedrooms=` | `200 {"count": n, "data": [...]}`. Every filter is optional; no match gives an empty list. `400` when `bedrooms` is not a whole number from 1 to 10. |
| `GET /api/area-stats/{neighbourhood}/{bedrooms}` | `200` with one statistic, or `404 {"error": {"code": "not_found", ...}}` |
| `POST /api/generate-description` | Validates listing details and returns `{"description": "...", "model": "..."}`. A provider refusal is returned as `{"status":"refused","refused":true}`. |

The description endpoint reads `GEMINI_API_KEY` from the server environment.
If it is absent, the endpoint returns `503`; the Flutter app then uses its
offline description template. `GEMINI_MODEL` is optional and defaults to
`gemini-3.8-flash`. The app asks for consent before sending listing details to
the backend.

### Set the Gemini key on Render

In the Render dashboard, open the deployed Kiray Bet backend service, choose
**Environment**, then add:

| Key | Value |
|---|---|
| `GEMINI_API_KEY` | Paste your Google AI Studio Gemini API key here |
| `GEMINI_MODEL` | `gemini-3.8-flash` (optional; this is the default) |

Save the environment changes to restart/redeploy the service. Do not put the
key in `backend/`, `firebase_options.dart`, a `--dart-define`, or a Flutter
build command. For local development, set `GEMINI_API_KEY` in the shell
environment before running `npm start`; no `.env` file is loaded by this
service.

Try the endpoint without a real key by sending a request to your own local
server only after setting the environment variable:

```bash
curl -X POST http://localhost:8080/api/generate-description \
  -H 'Content-Type: application/json' \
  -d '{"language":"en","data":{"subCity":"Bole","neighbourhood":"Bole Atlas","monthlyRentBirr":32000,"bedrooms":2,"bathrooms":1,"amenities":["Water","Parking"]}}'
```

A statistic looks like this:

```json
{
  "subCity": "Bole",
  "neighbourhood": "Bole Atlas",
  "bedrooms": 2,
  "averageRentBirr": 32500,
  "sampleCount": 14,
  "updatedAt": "2026-12-01T00:00:00Z"
}
```

Errors always have the form `{"error": {"code": "...", "message": "..."}}`.
Names are compared without regard to case.

## Try it

```bash
curl "http://localhost:8080/api/area-stats?subCity=Bole&bedrooms=2"
curl "http://localhost:8080/api/area-stats/Bole%20Atlas/2"
```

## Deploy it (free, no payment card)

Any host that runs Node 18 can run `npm start` in this folder. `render.yaml`
is a ready blueprint for Render's free web service: create a new Blueprint
from the GitHub repository and Render reads the file. (plans change). Free
services go to sleep when idle, so the first request after a pause can take
about a minute; open `/health` once before a demo.

If no host works for you, the fallback is a static file: put a copy of
`data/area-stats.json` on GitHub Pages and point the app at it. The Flutter
client needs the same JSON shape, so tell the author of the client PR first.

## Update the sample data

Edit `data/area-stats.json` (one object per neighbourhood and bedroom count) and
run `npm test`: it checks that every neighbourhood still has four bedroom
counts.
