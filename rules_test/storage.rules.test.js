import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { after, before, beforeEach, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import { getBytes, ref, uploadBytes } from 'firebase/storage';

const projectId = 'demo-kiray-bet';
const rules = await readFile(new URL('../storage.rules', import.meta.url), 'utf8');
const testEnvPromise = initializeTestEnvironment({
  projectId,
  storage: { host: '127.0.0.1', port: 9199, rules },
});
let testEnv;

before(async () => {
  testEnv = await testEnvPromise;
});

after(async () => {
  await testEnv?.cleanup();
});

beforeEach(async () => {
  await testEnv.clearStorage();
});

test('listing photos are readable and only the owner can upload images', async () => {
  const owner = testEnv.authenticatedContext('owner-1').storage();
  const otherOwner = testEnv.authenticatedContext('owner-2').storage();
  const path = 'listing_photos/owner-1/listing-1/front.jpg';
  const bytes = new Uint8Array([0xff, 0xd8, 0xff]);

  const uploaded = await assertSucceeds(
    uploadBytes(ref(owner, path), bytes, { contentType: 'image/jpeg' }),
  );
  const downloaded = new Uint8Array(
    await assertSucceeds(getBytes(uploaded.ref)),
  );
  assert.deepEqual(downloaded, bytes);
  await assertFails(
    uploadBytes(ref(otherOwner, path), bytes, { contentType: 'image/jpeg' }),
  );
});

test('listing photo uploads reject unsupported content types', async () => {
  const owner = testEnv.authenticatedContext('owner-1').storage();
  await assertFails(
    uploadBytes(
      ref(owner, 'listing_photos/owner-1/listing-1/script.txt'),
      new Uint8Array([1, 2, 3]),
      { contentType: 'text/plain' },
    ),
  );
});
