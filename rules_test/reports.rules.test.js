import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { after, before, beforeEach, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection,
  doc,
  getDoc,
  getDocs,
  query,
  setDoc,
  where,
} from 'firebase/firestore';

const projectId = 'demo-kiray-bet';
const testEnvPromise = (async () => {
  const rules = await readFile(new URL('../firestore.rules', import.meta.url), 'utf8');
  return initializeTestEnvironment({
    projectId,
    firestore: { host: '127.0.0.1', port: 8082, rules },
  });
})();

let testEnv;
before(async () => {
  testEnv = await testEnvPromise;
});

after(async () => {
  await testEnv?.cleanup();
});

beforeEach(async () => {
  await testEnv.clearFirestore();
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    await setDoc(doc(db, 'users', 'admin'), { role: 'admin' });
    await setDoc(doc(db, 'reports/own'), {
      listingId: 'listing-1',
      reporterId: 'reporter',
      reason: 'test report',
      resolved: false,
    });
    await setDoc(doc(db, 'reports/other'), {
      listingId: 'listing-2',
      reporterId: 'someone-else',
      reason: 'another report',
      resolved: false,
    });
  });
});

test('Reports get allows the reporter and admin, and denies unrelated users', async () => {
  const reporter = testEnv.authenticatedContext('reporter').firestore();
  const unrelated = testEnv.authenticatedContext('unrelated').firestore();
  const admin = testEnv.authenticatedContext('admin').firestore();

  await assertSucceeds(getDoc(doc(reporter, 'reports/own')));
  await assertFails(getDoc(doc(unrelated, 'reports/own')));
  await assertSucceeds(getDoc(doc(admin, 'reports/other')));
});

test('Reports list requires reporter filtering for users and permits admins', async () => {
  const reporter = testEnv.authenticatedContext('reporter').firestore();
  const unrelated = testEnv.authenticatedContext('unrelated').firestore();
  const admin = testEnv.authenticatedContext('admin').firestore();

  const ownReports = query(
    collection(reporter, 'reports'),
    where('reporterId', '==', 'reporter'),
  );
  await assertSucceeds(getDocs(ownReports));
  await assertFails(getDocs(collection(unrelated, 'reports')));

  const allReports = await assertSucceeds(getDocs(collection(admin, 'reports')));
  assert.equal(allReports.size, 2);
});
