import assert from 'node:assert/strict';
import { after, before, describe, it } from 'node:test';

import { createApp } from '../src/app.js';
import { filterAreaStats, loadAreaStats, parseBedrooms } from '../src/area-stats.js';

describe('area statistics data', () => {
  it('has four bedroom counts for each of the 17 neighbourhoods', async () => {
    const stats = await loadAreaStats();
    assert.equal(stats.length, 17 * 4);
    for (const stat of stats) {
      assert.ok(stat.averageRentBirr > 0);
      assert.ok(stat.sampleCount > 0);
    }
  });

  it('filters by every given field, ignoring case', async () => {
    const stats = await loadAreaStats();
    assert.equal(filterAreaStats(stats, { subCity: 'bole' }).length, 12);
    assert.equal(
      filterAreaStats(stats, { neighbourhood: 'BOLE ATLAS', bedrooms: 2 }).length,
      1,
    );
    assert.equal(filterAreaStats(stats, { neighbourhood: 'Nowhere' }).length, 0);
    assert.equal(filterAreaStats(stats).length, stats.length);
  });

  it('parses bedroom counts', () => {
    assert.equal(parseBedrooms(undefined), undefined);
    assert.equal(parseBedrooms(''), undefined);
    assert.equal(parseBedrooms('3'), 3);
    assert.ok(Number.isNaN(parseBedrooms('0')));
    assert.ok(Number.isNaN(parseBedrooms('11')));
    assert.ok(Number.isNaN(parseBedrooms('two')));
    assert.ok(Number.isNaN(parseBedrooms('2.5')));
  });
});

describe('HTTP API', () => {
  let server;
  let base;

  before(async () => {
    server = createApp();
    await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
    base = `http://127.0.0.1:${server.address().port}`;
  });

  after(() => new Promise((resolve) => server.close(resolve)));

  it('answers the health check', async () => {
    const response = await fetch(`${base}/health`);
    assert.equal(response.status, 200);
    assert.deepEqual(await response.json(), { status: 'ok' });
  });

  it('lists all statistics without filters', async () => {
    const response = await fetch(`${base}/api/area-stats`);
    const body = await response.json();
    assert.equal(response.status, 200);
    assert.equal(body.count, 68);
    assert.equal(body.data.length, 68);
    assert.equal(response.headers.get('access-control-allow-origin'), '*');
  });

  it('filters by sub-city and bedrooms', async () => {
    const response = await fetch(`${base}/api/area-stats?subCity=Bole&bedrooms=2`);
    const body = await response.json();
    assert.equal(body.count, 3);
    for (const stat of body.data) {
      assert.equal(stat.subCity, 'Bole');
      assert.equal(stat.bedrooms, 2);
    }
  });

  it('returns an empty list, not an error, when nothing matches', async () => {
    const response = await fetch(`${base}/api/area-stats?neighbourhood=Nowhere`);
    assert.equal(response.status, 200);
    assert.deepEqual(await response.json(), { count: 0, data: [] });
  });

  it('rejects a bedroom count that is not a number', async () => {
    const response = await fetch(`${base}/api/area-stats?bedrooms=many`);
    const body = await response.json();
    assert.equal(response.status, 400);
    assert.equal(body.error.code, 'invalid_query');
  });

  it('returns one statistic by neighbourhood and bedrooms', async () => {
    const response = await fetch(`${base}/api/area-stats/Bole%20Atlas/2`);
    const body = await response.json();
    assert.equal(response.status, 200);
    assert.equal(body.neighbourhood, 'Bole Atlas');
    assert.equal(body.bedrooms, 2);
    assert.ok(body.averageRentBirr > 0);
  });

  it('answers 404 when there is no statistic for the area', async () => {
    const response = await fetch(`${base}/api/area-stats/Nowhere/2`);
    const body = await response.json();
    assert.equal(response.status, 404);
    assert.equal(body.error.code, 'not_found');
  });

  it('answers 404 for an unknown endpoint', async () => {
    const response = await fetch(`${base}/api/unknown`);
    assert.equal(response.status, 404);
  });

  it('only allows GET', async () => {
    const response = await fetch(`${base}/api/area-stats`, { method: 'POST' });
    assert.equal(response.status, 405);
  });

  it('answers the CORS preflight request', async () => {
    const response = await fetch(`${base}/api/area-stats`, { method: 'OPTIONS' });
    assert.equal(response.status, 204);
  });
});
