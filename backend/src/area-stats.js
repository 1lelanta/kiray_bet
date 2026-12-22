import { readFile } from 'node:fs/promises';

const DATA_FILE = new URL('../data/area-stats.json', import.meta.url);

/** Loads the area statistics from the JSON file next to the service. */
export async function loadAreaStats() {
  const text = await readFile(DATA_FILE, 'utf8');
  return JSON.parse(text).areaStats;
}

const same = (a, b) => a.trim().toLowerCase() === b.trim().toLowerCase();

/**
 * Returns the statistics that match every filter that is given.
 * Names are compared without regard to case.
 */
export function filterAreaStats(
  areaStats,
  { subCity, neighbourhood, bedrooms } = {},
) {
  return areaStats.filter(
    (stat) =>
      (subCity === undefined || same(stat.subCity, subCity)) &&
      (neighbourhood === undefined || same(stat.neighbourhood, neighbourhood)) &&
      (bedrooms === undefined || stat.bedrooms === bedrooms),
  );
}

/**
 * Parses a bedroom count from a query or path value.
 * Returns `undefined` when the value is missing and `NaN` when it is invalid.
 */
export function parseBedrooms(value) {
  if (value === undefined || value === null || value === '') return undefined;
  if (!/^\d+$/.test(value)) return NaN;
  const number = Number(value);
  return number >= 1 && number <= 10 ? number : NaN;
}
