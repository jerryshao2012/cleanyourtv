import test from 'node:test';
import assert from 'node:assert/strict';
import { DatabaseSync } from 'node:sqlite';
import worker, { RegistrationCoordinator } from '../src/index.ts';

const FAMILY = '123e4567-e89b-42d3-a456-426614174000';
const DEVICE = '223e4567-e89b-42d3-a456-426614174000';
const SECRET = Buffer.alloc(32, 7).toString('base64url');
const SNAPSHOT = { schemaVersion: 2, familyId: FAMILY, deviceId: DEVICE, updatedAt: 1700000000000, records: [] };
function env() {
  const values = new Map();
  const counts = { get: 0, put: 0, delete: 0, list: 0, coordinator: 0 };
  const fault = { failDeleteAfter: null };
  const database = new DatabaseSync(':memory:');
  const storage = { sql: { exec: (query, ...args) => { const statement = database.prepare(query); if (/^\s*(SELECT|PRAGMA)/i.test(query)) return { toArray: () => statement.all(...args) }; statement.run(...args); return { toArray: () => [] }; } }, transactionSync: callback => { database.exec('BEGIN IMMEDIATE'); try { const result = callback(); database.exec('COMMIT'); return result; } catch (error) { database.exec('ROLLBACK'); throw error; } } };
  const coordinator = new RegistrationCoordinator({ storage });
  return { values, counts, database, coordinator, fault, JOIN_CODE_KEY: Buffer.alloc(32, 3).toString('base64url'),
    FETCH: (...args) => fetch(...args),
    REGISTRATION_COORDINATOR: { getByName() { return { fetch: (input, init) => { counts.coordinator++; return coordinator.fetch(new Request(input, init)); } }; } },
    R2_BUCKET: {
      async get(key) { counts.get++; const value = values.get(`r2:${key}`); return value == null ? null : { async json() { return JSON.parse(value); } }; },
      async put(key, value) { counts.put++; values.set(`r2:${key}`, await new Response(value).text()); },
      async delete(key) { counts.delete++; if (fault.failDeleteAfter === 0) { fault.failDeleteAfter = null; throw new Error('injected delete failure'); } if (fault.failDeleteAfter !== null) fault.failDeleteAfter--; values.delete(`r2:${key}`); },
      async list({ prefix, cursor } = {}) {
        counts.list++;
        const objects = [...values.keys()].filter(key => key.startsWith(`r2:${prefix}`)).sort().map(key => ({ key: key.slice(3), etag: 'test-etag' }));
        return { objects, truncated: false, cursor: undefined };
      }
    }
  };
}
async function call(e, path, { method = 'GET', body, auth = SECRET, ip = '192.0.2.4' } = {}) {
  return worker.fetch(new Request(`https://worker.test${path}`, { method, headers: { ...(body === undefined ? {} : { 'content-type': 'application/json' }), ...(auth ? { authorization: `Bearer ${auth}` } : {}), 'CF-Connecting-IP': ip }, body: body === undefined ? undefined : typeof body === 'string' ? body : JSON.stringify(body) }), e);
}
async function create(e, familyId, familySecret = SECRET, ip) {
  return call(e, '/v1/families', { method: 'POST', body: { familyId, familySecret }, auth: null, ...(ip ? { ip } : {}) });
}
function extractConfirmToken(html) {
  const match = /name="confirmToken"\s+value="([A-Za-z0-9_-]{43})"/.exec(html);
  assert.ok(match, 'Expected confirmToken hidden input in confirmation HTML');
  return match[1];
}
async function submitConfirm(e, confirmToken, { decision = 'confirm', ip = '192.0.2.4' } = {}) {
  return worker.fetch(new Request('https://worker.test/v1/family-auth/confirm', {
    method: 'POST',
    headers: { 'content-type': 'application/x-www-form-urlencoded', 'CF-Connecting-IP': ip },
    body: new URLSearchParams({ confirmToken, decision }).toString()
  }), e);
}
test('registers family idempotently and stores its hash only in Durable Object SQL', async () => {
  const e = env();
  assert.equal((await create(e, FAMILY)).status, 201);
  for (let n = 0; n < 15; n++) assert.equal((await create(e, FAMILY)).status, 200);
  assert.equal((await create(e, FAMILY, Buffer.alloc(32, 8).toString('base64url'))).status, 409);
  assert.equal([...e.values.values()].includes(SECRET), false);
  assert.match(e.database.prepare('SELECT secret_hash FROM families WHERE family_id = ?').get(FAMILY).secret_hash, /^[0-9a-f]{64}$/);
  assert.equal('FAMILY_AUTH' in e, false);
  e.database.close();
});
test('serializes concurrent conflicting registrations for one family', async () => {
  const e = env();
  const results = await Promise.all([
    create(e, FAMILY, SECRET, '192.0.2.11'),
    create(e, FAMILY, Buffer.alloc(32, 8).toString('base64url'), '192.0.2.12')
  ]);
  assert.deepEqual(results.map(r => r.status).sort(), [201, 409]);
  e.database.close();
});
test('denies Family A secret when requesting a Family B snapshot', async () => {
  const e = env();
  const familyB = '323e4567-e89b-42d3-a456-426614174010';
  const secretB = Buffer.alloc(32, 8).toString('base64url');
  assert.equal((await create(e, FAMILY, SECRET, '192.0.2.20')).status, 201);
  assert.equal((await create(e, familyB, secretB, '192.0.2.21')).status, 201);
  assert.equal((await call(e, `/v2/sync/${familyB}/${DEVICE}`, { auth: SECRET })).status, 401);
  assert.equal(e.counts.get, 0);
  e.database.close();
});
test('GET returns empty schema and performs exactly one R2 get', async () => {
  const e = env(); await create(e, FAMILY);
  const response = await call(e, `/v2/sync/${FAMILY}/${DEVICE}`);
  assert.equal(response.status, 200);
  assert.deepEqual(await response.json(), { schemaVersion: 2, familyId: FAMILY, deviceId: DEVICE, updatedAt: 0, records: [] });
  assert.deepEqual(e.counts, { get: 1, put: 0, delete: 0, list: 0, coordinator: 2 });
  e.database.close();
});
test('PUT then GET round trips while merging the current snapshot', async () => {
  const e = env(); await create(e, FAMILY);
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${DEVICE}`, { method: 'PUT', body: SNAPSHOT })).status, 204);
  const response = await call(e, `/v2/sync/${FAMILY}/${DEVICE}`);
  assert.deepEqual(await response.json(), SNAPSHOT);
  assert.deepEqual(e.counts, { get: 2, put: 1, delete: 0, list: 0, coordinator: 3 });
  e.database.close();
});

test('v2 sync orders rows by UTC time, logical counter, then device id', async () => {
  const e = env(); await create(e, FAMILY);
  const base = { id: 'episode-1', name: 'Clock test', episode: '第1集', progressInMillis: 1000, durationInMillis: 10000, createdAt: 1, modifiedAt: 100, videoPageUrl: '', detailPageUrl: '', posterUrl: '' };
  const v2 = (clockVersion, row = base) => ({ schemaVersion: 2, familyId: FAMILY, deviceId: DEVICE, updatedAt: clockVersion.utcMillis, records: [{ ...row, clockVersion }] });
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${DEVICE}`, { method: 'PUT', body: v2({ utcMillis: 1000, logicalCounter: 3, deviceId: DEVICE }) })).status, 204);
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${DEVICE}`, { method: 'PUT', body: v2({ utcMillis: 1000, logicalCounter: 2, deviceId: '323e4567-e89b-42d3-a456-426614174000' }, { ...base, episode: '第9集', progressInMillis: 9000 }) })).status, 204);
  let current = await (await call(e, `/v2/sync/${FAMILY}/${DEVICE}`)).json();
  assert.equal(current.records[0].episode, '第1集');
  assert.deepEqual(current.records[0].clockVersion, { utcMillis: 1000, logicalCounter: 3, deviceId: DEVICE });
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${DEVICE}`, { method: 'PUT', body: v2({ utcMillis: 1000, logicalCounter: 4, deviceId: DEVICE }, { ...base, episode: '第2集', progressInMillis: 2000 }) })).status, 204);
  current = await (await call(e, `/v2/sync/${FAMILY}/${DEVICE}`)).json();
  assert.equal(current.records[0].episode, '第2集');
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${DEVICE}`, { method: 'PUT', body: v2({ utcMillis: 1000, logicalCounter: 4, deviceId: '323e4567-e89b-42d3-a456-426614174000' }, { ...base, episode: '第3集', progressInMillis: 3000 }) })).status, 204);
  current = await (await call(e, `/v2/sync/${FAMILY}/${DEVICE}`)).json();
  assert.equal(current.records[0].episode, '第3集');
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${DEVICE}`, { method: 'PUT', body: v2({ utcMillis: 1000, logicalCounter: 4, deviceId: '323e4567-e89b-42d3-a456-426614174000' }, { ...base, episode: '第9集', progressInMillis: 9000 }) })).status, 204);
  current = await (await call(e, `/v2/sync/${FAMILY}/${DEVICE}`)).json();
  assert.equal(current.records[0].episode, '第3集', 'episode/progress cannot override an equal non-legacy version');
  e.database.close();
});

test('equal v2 version is idempotent even when episode or progress is larger', async () => {
  const e = env(); await create(e, FAMILY);
  const base = { id: 'episode-1', name: 'Equal version', episode: '第1集', progressInMillis: 1000, durationInMillis: 10000, createdAt: 1, modifiedAt: 100, videoPageUrl: '', detailPageUrl: '', posterUrl: '' };
  const version = { utcMillis: 1000, logicalCounter: 0, deviceId: DEVICE };
  const body = row => ({ schemaVersion: 2, familyId: FAMILY, deviceId: DEVICE, updatedAt: 1000, records: [{ ...row, clockVersion: version }] });
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${DEVICE}`, { method: 'PUT', body: body(base) })).status, 204);
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${DEVICE}`, { method: 'PUT', body: body({ ...base, episode: '第9集', progressInMillis: 9000 }) })).status, 204);
  const current = await (await call(e, `/v2/sync/${FAMILY}/${DEVICE}`)).json();
  assert.equal(current.records[0].episode, '第1集');
  assert.equal(current.records[0].progressInMillis, 1000);
  e.database.close();
});

test('v1 sync endpoint is removed and v2 rejects legacy schema bodies', async () => {
  const e = env(); await create(e, FAMILY);
  assert.equal((await call(e, `/v1/sync/${FAMILY}/${DEVICE}`)).status, 404);
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${DEVICE}`, { method: 'PUT', body: { ...SNAPSHOT, schemaVersion: 1 } })).status, 400);
  assert.equal(e.counts.put, 0);
  e.database.close();
});

test('v2 sync rejects malformed logical clock metadata', async () => {
  const e = env(); await create(e, FAMILY);
  const row = { id: 'x', name: 'show', episode: '1', progressInMillis: 1, durationInMillis: 2, createdAt: 1, modifiedAt: 1, videoPageUrl: '', detailPageUrl: '', posterUrl: '', clockVersion: { utcMillis: 1, logicalCounter: -1, deviceId: DEVICE } };
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${DEVICE}`, { method: 'PUT', body: { schemaVersion: 2, familyId: FAMILY, deviceId: DEVICE, updatedAt: 1, records: [row] } })).status, 400);
  assert.equal(e.counts.put, 0);
  e.database.close();
});

test('creates reusable family join code, redeems it, and rotation revokes the old code', async () => {
  const e = env(); await create(e, FAMILY);
  const issued = await call(e, `/v1/families/${FAMILY}/join-code`, { method: 'POST' });
  assert.equal(issued.status, 201);
  const { joinCode } = await issued.json();
  assert.match(joinCode, /^[23456789ABCDEFGHJKLMNPQRSTUVWXYZ-]{19}$/);
  assert.equal(e.database.prepare('SELECT encrypted_payload FROM join_codes WHERE family_id = ?').get(FAMILY).encrypted_payload.includes(SECRET), false);
  assert.equal([...e.values.values()].includes(joinCode), false);
  const redeemed = await call(e, '/v1/families/join', { method: 'POST', body: { joinCode }, auth: null });
  assert.equal(redeemed.status, 200);
  assert.deepEqual(await redeemed.json(), { familyId: FAMILY, familySecret: SECRET, deviceIds: [] });
  const rotated = await call(e, `/v1/families/${FAMILY}/join-code`, { method: 'POST' });
  assert.equal(rotated.status, 201);
  assert.notEqual((await rotated.json()).joinCode, joinCode);
  assert.equal((await call(e, '/v1/families/join', { method: 'POST', body: { joinCode }, auth: null })).status, 404);
  e.database.close();
});
test('preserves join lookup rate limiting instead of reporting throttling as a bad code', async () => {
  const e = env(); await create(e, FAMILY);
  const issued = await call(e, `/v1/families/${FAMILY}/join-code`, { method: 'POST' });
  const { joinCode } = await issued.json();
  for (let i = 0; i < 30; i++) assert.equal((await call(e, '/v1/families/join', { method: 'POST', body: { joinCode: '2222-2222-2222-2222' }, auth: null })).status, 404);
  assert.equal((await call(e, '/v1/families/join', { method: 'POST', body: { joinCode }, auth: null })).status, 429);
  e.database.close();
});

test('refuses cleanup when the source family has no cloud snapshots to preserve', async () => {
  const e = env();
  const sourceFamily = '323e4567-e89b-42d3-a456-426614174010';
  const sourceSecret = Buffer.alloc(32, 8).toString('base64url');
  assert.equal((await create(e, FAMILY)).status, 201);
  assert.equal((await create(e, sourceFamily, sourceSecret)).status, 201);
  const issued = await call(e, `/v1/families/${sourceFamily}/join-code`, { method: 'POST', auth: sourceSecret });
  const { joinCode } = await issued.json();
  assert.equal((await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'copy', sourceCodes: [joinCode] } })).status, 200);
  const cleanup = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [joinCode], confirmed: true } });
  assert.equal(cleanup.status, 409);
  assert.equal((await cleanup.json()).error, 'source_snapshot_unavailable');
  assert.ok(e.database.prepare('SELECT family_id FROM families WHERE family_id = ?').get(sourceFamily));
  e.database.close();
});
test('copies every source snapshot into the canonical family and deletes source only after explicit cleanup', async () => {
  const e = env();
  const sourceFamily = '323e4567-e89b-42d3-a456-426614174010';
  const sourceSecret = Buffer.alloc(32, 8).toString('base64url');
  const sourceDevice = '423e4567-e89b-42d3-a456-426614174010';
  const sourceDevice2 = '523e4567-e89b-42d3-a456-426614174010';
  assert.equal((await create(e, FAMILY)).status, 201);
  assert.equal((await create(e, sourceFamily, sourceSecret)).status, 201);
  const codeResponse = await call(e, `/v1/families/${sourceFamily}/join-code`, { method: 'POST', auth: sourceSecret });
  const sourceCode = (await codeResponse.json()).joinCode;
  const sourceRow = { id: 'show-1', name: 'Test Show', episode: '第5集', progressInMillis: 2000, durationInMillis: 10000, createdAt: 1, modifiedAt: 5, videoPageUrl: '', detailPageUrl: '', posterUrl: '' };
  const sourceSnapshot = { schemaVersion: 2, familyId: sourceFamily, deviceId: sourceDevice, updatedAt: 20000,
    records: [{ ...sourceRow, clockVersion: { utcMillis: 20000, logicalCounter: 1, deviceId: sourceDevice } }] };
  const targetSnapshot = { schemaVersion: 2, familyId: FAMILY, deviceId: sourceDevice, updatedAt: 10000,
    records: [{ ...sourceRow, episode: '第9集', progressInMillis: 9000, modifiedAt: 999999,
      clockVersion: { utcMillis: 10000, logicalCounter: 1, deviceId: sourceDevice } }] };
  assert.equal((await call(e, `/v2/sync/${sourceFamily}/${sourceDevice}`, { method: 'PUT', body: sourceSnapshot, auth: sourceSecret })).status, 204);
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${sourceDevice}`, { method: 'PUT', body: targetSnapshot })).status, 204);
  const secondSourcePut = await call(e, `/v2/sync/${sourceFamily}/${sourceDevice2}`, { method: 'PUT', auth: sourceSecret,
    body: { ...sourceSnapshot, deviceId: sourceDevice2, records: [{ ...sourceSnapshot.records[0], id: 'show-2', name: 'Other Show', clockVersion: { ...sourceSnapshot.records[0].clockVersion, deviceId: sourceDevice2 } }] } });
  assert.equal(secondSourcePut.status, 204, await secondSourcePut.text());
  const joined = await call(e, '/v1/families/join', { method: 'POST', body: { joinCode: sourceCode }, auth: null });
  assert.deepEqual((await joined.json()).deviceIds, [sourceDevice, sourceDevice2].sort());
  const preview = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'preview', sourceCodes: [sourceCode] } });
  assert.equal(preview.status, 200);
  assert.deepEqual(await preview.json(), { families: 1, snapshots: 2, records: 2, deviceIds: [sourceDevice, sourceDevice2] });
  assert.equal((await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } })).status, 409);
  const copied = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'copy', sourceCodes: [sourceCode] } });
  assert.equal(copied.status, 200);
  const mergedSnapshot = await call(e, `/v2/sync/${FAMILY}/${sourceDevice}`, { auth: SECRET });
  assert.equal(mergedSnapshot.status, 200);
  assert.equal((await mergedSnapshot.json()).records[0].episode, '第5集');
  assert.equal((await call(e, `/v2/sync/${sourceFamily}/${sourceDevice}`, { auth: sourceSecret })).status, 200);
  assert.equal((await call(e, `/v2/sync/${sourceFamily}/${sourceDevice}`, { method: 'PUT', auth: sourceSecret,
    body: { ...SNAPSHOT, familyId: sourceFamily, deviceId: sourceDevice, records: [{ ...sourceRow, clockVersion: sourceSnapshot.records[0].clockVersion, progressInMillis: 3000, modifiedAt: 6 }] } })).status, 204);
  assert.equal((await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } })).status, 409);
  assert.equal((await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'copy', sourceCodes: [sourceCode] } })).status, 200);
  e.fault.failDeleteAfter = 1;
  assert.equal((await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } })).status, 500);
  const cleaned = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
  assert.equal(cleaned.status, 200);
  assert.equal((await call(e, `/v2/sync/${sourceFamily}/${sourceDevice}`, { auth: sourceSecret })).status, 401);
  assert.equal((await create(e, sourceFamily, sourceSecret)).status, 410);
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${sourceDevice}`, { auth: SECRET })).status, 200);
  e.database.close();
});
test('rejects invalid stored R2 schema and path identity', async () => {
  const e = env(); await create(e, FAMILY);
  e.values.set(`r2:v1/${FAMILY}/${DEVICE}.json`, JSON.stringify({ ...SNAPSHOT, familyId: DEVICE }));
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${DEVICE}`)).status, 500);
  assert.equal(e.counts.get, 1);
  e.values.set(`r2:v1/${FAMILY}/${DEVICE}.json`, '{broken');
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${DEVICE}`)).status, 500);
  assert.equal(e.counts.get, 2);
  e.database.close();
});
test('rejects bad auth, path mismatch, oversized payload and unknown routes', async () => {
  const e = env(); await create(e, FAMILY);
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${DEVICE}`, { auth: Buffer.alloc(32, 9).toString('base64url') })).status, 401);
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${DEVICE}`, { method: 'PUT', body: { ...SNAPSHOT, familyId: DEVICE } })).status, 400);
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${DEVICE}`, { method: 'PUT', body: 'x'.repeat(65537) })).status, 413);
  assert.equal((await call(e, '/not-a-route')).status, 404);
  assert.equal((await call(e, `/v2/sync/${FAMILY}/%ZZ`)).status, 400);
  assert.equal(e.counts.put, 0); assert.equal(e.counts.list, 0);
  e.database.close();
});
test('enforces ten registrations in a rolling hour, including across the hour boundary', async () => {
  const e = env();
  const originalNow = Date.now;
  try {
    Date.now = () => 1_800_000_000_000;
    for (let n = 0; n < 10; n++) {
      const id = `123e4567-e89b-42d3-a456-${String(n).padStart(12, '0')}`;
      assert.equal((await create(e, id, SECRET, '198.51.100.2')).status, 201);
    }
    Date.now = () => 1_800_003_599_000;
    assert.equal((await create(e, '323e4567-e89b-42d3-a456-000000000010', SECRET, '198.51.100.2')).status, 429);
    Date.now = () => 1_800_003_601_000;
    assert.equal((await create(e, '323e4567-e89b-42d3-a456-000000000010', SECRET, '198.51.100.2')).status, 201);
  } finally { Date.now = originalNow; e.database.close(); }
});
test('rejects negative progress, more than 20 records, and invalid URL schemes', async () => {
  const e = env(); await create(e, FAMILY);
  const invalid = { ...SNAPSHOT, records: [{ id: 'x', name: 'show', episode: '1', progressInMillis: -1, durationInMillis: 2, createdAt: 1, modifiedAt: 1, videoPageUrl: '', detailPageUrl: '', posterUrl: '', clockVersion: { utcMillis: 1, logicalCounter: 0, deviceId: DEVICE } }] };
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${DEVICE}`, { method: 'PUT', body: invalid })).status, 400);
  const many = { ...SNAPSHOT, records: Array.from({ length: 21 }, () => ({ ...invalid.records[0], progressInMillis: 1 })) };
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${DEVICE}`, { method: 'PUT', body: many })).status, 400);
  const badUrl = { ...SNAPSHOT, records: [{ ...invalid.records[0], progressInMillis: 1, videoPageUrl: 'javascript:alert(1)' }] };
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${DEVICE}`, { method: 'PUT', body: badUrl })).status, 400);
  assert.equal(e.counts.put, 0);
  e.database.close();
});

test('creates a short-lived TV sign-in session and keeps its polling secret separate', async () => {
  const e = env(); await create(e, FAMILY);
  const response = await call(e, `/v1/family-auth/sessions?familyId=${FAMILY}`, { method: 'POST' });
  assert.equal(response.status, 201);
  const session = await response.json();
  assert.match(session.sessionId, /^[A-Za-z0-9_-]{43}$/);
  assert.match(session.pollSecret, /^[A-Za-z0-9_-]{43}$/);
  assert.equal(new URL(session.url).pathname, `/auth/${session.sessionId}`);
  assert.equal((await call(e, `/v1/family-auth/sessions/${session.sessionId}`)).status, 401);
  assert.equal((await call(e, `/v1/family-auth/sessions/${session.sessionId}`, { auth: session.pollSecret })).status, 200);
  const qr = await call(e, `/auth/qr/${session.sessionId}.svg`);
  assert.equal(qr.headers.get('content-type'), 'image/svg+xml; charset=utf-8');
  const svg = await qr.text();
  assert.ok(svg.length > 1000);
  const dark = new Set([...svg.matchAll(/M(\d+) (\d+)h1v1h-1z/g)].map(([, x, y]) => `${x},${y}`));
  const at = (x, y) => dark.has(`${x},${y}`) ? 1 : 0;
  const bits = [...Array(6)].map((_, i) => at(8, i)).concat(at(8, 7), at(8, 8), at(7, 8), [...Array(6)].map((_, i) => at(5 - i, 8)));
  const actual = bits.reduce((value, bit, i) => value | (bit << i), 0);
  let remainder = 8;
  for (let i = 0; i < 10; i++) remainder = (remainder << 1) ^ (((remainder >>> 9) & 1) * 0x537);
  assert.equal(actual, ((8 << 10) | remainder) ^ 0x5412, 'format bits must declare QR error correction L and mask 0');
  e.database.close();
});

test('links Google and GitHub stable IDs and rejects a provider identity already linked elsewhere', async () => {
  const e = env(); await create(e, FAMILY);
  e.GOOGLE_CLIENT_ID = 'google-client'; e.GOOGLE_CLIENT_SECRET = 'google-secret';
  e.GITHUB_CLIENT_ID = 'github-client'; e.GITHUB_CLIENT_SECRET = 'github-secret';
  const session = await (await call(e, `/v1/family-auth/sessions?familyId=${FAMILY}`, { method: 'POST' })).json();
  assert.match(await (await call(e, `/auth/${session.sessionId}`)).text(), /Google/);
  assert.match(await (await call(e, `/auth/${session.sessionId}`)).text(), /GitHub/);
  e.FETCH = async input => String(input).includes('oauth2.googleapis.com/token') ? Response.json({ access_token: 'google-token' }) : Response.json({ sub: 'google-subject', name: 'Alice Example' });
  const googleStart = await call(e, `/v1/family-auth/sessions/${session.sessionId}/oauth/google`, { auth: null });
  const googleState = new URL(googleStart.headers.get('location')).searchParams.get('state');
  const googleCb = await call(e, `/v1/oauth/google/callback?code=good&state=${googleState}`, { auth: null });
  assert.equal(googleCb.status, 200);
  const googleConfirmHtml = await googleCb.text();
  assert.equal((await (await call(e, `/v1/family-auth/sessions/${session.sessionId}`, { auth: session.pollSecret })).json()).status, 'pending');
  assert.equal((await submitConfirm(e, extractConfirmToken(googleConfirmHtml))).status, 200);
  assert.equal((await call(e, `/v1/oauth/google/callback?code=good&state=${googleState}`, { auth: null })).status, 400);
  const linked = await (await call(e, `/v1/family-auth/sessions/${session.sessionId}`, { auth: session.pollSecret })).json();
  assert.deepEqual(Object.fromEntries(Object.entries(linked).filter(([key]) => key !== 'familyTicket' && key !== 'familyId')), { status: 'linked', provider: 'google', displayName: 'Alice Example' });

  const githubSession = await (await call(e, `/v1/family-auth/sessions?familyId=${FAMILY}`, { method: 'POST' })).json();
  e.FETCH = async input => String(input).includes('github.com/login/oauth/access_token') ? Response.json({ access_token: 'github-token' }) : Response.json({ id: 9876, name: 'Bob Example', login: 'bob' });
  const githubStart = await call(e, `/v1/family-auth/sessions/${githubSession.sessionId}/oauth/github`, { auth: null });
  const githubState = new URL(githubStart.headers.get('location')).searchParams.get('state');
  const githubCb = await call(e, `/v1/oauth/github/callback?code=good&state=${githubState}`, { auth: null });
  assert.equal(githubCb.status, 200);
  assert.equal((await submitConfirm(e, extractConfirmToken(await githubCb.text()))).status, 200);
  assert.deepEqual(await (await call(e, `/v1/families/${FAMILY}/accounts`)).json(), {
    accounts: [{ provider: 'github', displayName: 'Bob Example' }, { provider: 'google', displayName: 'Alice Example' }],
    providers: ['github', 'google']
  });

  const familyB = '323e4567-e89b-42d3-a456-426614174010', secretB = Buffer.alloc(32, 8).toString('base64url');
  await create(e, familyB, secretB);
  const second = await (await call(e, `/v1/family-auth/sessions?familyId=${familyB}`, { method: 'POST', auth: secretB })).json();
  const secondStart = await call(e, `/v1/family-auth/sessions/${second.sessionId}/oauth/github`, { auth: null });
  const secondState = new URL(secondStart.headers.get('location')).searchParams.get('state');
  assert.equal((await call(e, `/v1/oauth/github/callback?code=good&state=${secondState}`, { auth: null })).status, 409);
  e.database.close();
});

test('a later TV using the same provider identity claims the existing family once', async () => {
  const e = env(); await create(e, FAMILY);
  e.GOOGLE_CLIENT_ID = 'google-client'; e.GOOGLE_CLIENT_SECRET = 'google-secret';
  const signIn = async mode => {
    const session = await (await call(e, `/v1/family-auth/sessions?familyId=${FAMILY}&mode=${mode}`, { method: 'POST' })).json();
    const start = await call(e, `/v1/family-auth/sessions/${session.sessionId}/oauth/google`, { auth: null });
    const state = new URL(start.headers.get('location')).searchParams.get('state');
    e.FETCH = async input => String(input).includes('oauth2.googleapis.com/token') ? Response.json({ access_token: 'google-token' }) : Response.json({ sub: 'stable-household-account', name: 'Alice' });
    const cb = await call(e, `/v1/oauth/google/callback?code=ok&state=${state}`, { auth: null });
    assert.equal(cb.status, 200);
    assert.equal((await submitConfirm(e, extractConfirmToken(await cb.text()))).status, 200);
    const result = await (await call(e, `/v1/family-auth/sessions/${session.sessionId}`, { auth: session.pollSecret })).json();
    return { session, result, claimed: await call(e, `/v1/family-auth/sessions/${session.sessionId}/claim`, { method: 'POST', auth: result.familyTicket }) };
  };
  const first = await signIn('link');
  assert.equal(first.result.status, 'linked');
  assert.deepEqual(await first.claimed.json(), { familyId: FAMILY, familySecret: SECRET });
  const second = await signIn('join');
  assert.deepEqual(await second.claimed.json(), { familyId: FAMILY, familySecret: SECRET });
  assert.equal((await call(e, `/v1/family-auth/sessions/${second.session.sessionId}/claim`, { method: 'POST', auth: second.result.familyTicket })).status, 401);
  e.database.close();
});

test('repeat linked status polls overwrite ticket_hash while unclaimed and stop issuing after claim', async () => {
  const e = env(); await create(e, FAMILY);
  e.GOOGLE_CLIENT_ID = 'google-client'; e.GOOGLE_CLIENT_SECRET = 'google-secret';
  const session = await (await call(e, `/v1/family-auth/sessions?familyId=${FAMILY}&mode=join`, { method: 'POST' })).json();
  const start = await call(e, `/v1/family-auth/sessions/${session.sessionId}/oauth/google`, { auth: null });
  const state = new URL(start.headers.get('location')).searchParams.get('state');
  e.FETCH = async input => String(input).includes('oauth2.googleapis.com/token') ? Response.json({ access_token: 'google-token' }) : Response.json({ sub: 'repeat-poll-user', name: 'Carol' });
  const cb = await call(e, `/v1/oauth/google/callback?code=ok&state=${state}`, { auth: null });
  assert.equal(cb.status, 200);
  assert.equal((await submitConfirm(e, extractConfirmToken(await cb.text()))).status, 200);

  const poll1 = await (await call(e, `/v1/family-auth/sessions/${session.sessionId}`, { auth: session.pollSecret })).json();
  const poll2 = await (await call(e, `/v1/family-auth/sessions/${session.sessionId}`, { auth: session.pollSecret })).json();
  assert.equal(poll1.status, 'linked');
  assert.equal(poll2.status, 'linked');
  assert.ok(typeof poll1.familyTicket === 'string' && poll1.familyTicket.length === 43);
  assert.ok(typeof poll2.familyTicket === 'string' && poll2.familyTicket.length === 43);
  assert.notEqual(poll1.familyTicket, poll2.familyTicket);

  // Latest returned ticket must succeed; superseded earlier ticket must be rejected
  assert.equal((await call(e, `/v1/family-auth/sessions/${session.sessionId}/claim`, { method: 'POST', auth: poll1.familyTicket })).status, 401);
  const claimed = await call(e, `/v1/family-auth/sessions/${session.sessionId}/claim`, { method: 'POST', auth: poll2.familyTicket });
  assert.equal(claimed.status, 200);
  assert.deepEqual(await claimed.json(), { familyId: FAMILY, familySecret: SECRET });

  // Replay and post-claim status polls cannot mint or reuse tickets
  assert.equal((await call(e, `/v1/family-auth/sessions/${session.sessionId}/claim`, { method: 'POST', auth: poll2.familyTicket })).status, 401);
  const poll3 = await (await call(e, `/v1/family-auth/sessions/${session.sessionId}`, { auth: session.pollSecret })).json();
  assert.equal(poll3.status, 'linked');
  assert.equal(poll3.familyTicket, undefined);
  e.database.close();
});

test('lists only linked provider names for the authenticated family', async () => {
  const e = env(); await create(e, FAMILY);
  const otherFamily = '323e4567-e89b-42d3-a456-426614174010';
  const otherSecret = Buffer.alloc(32, 8).toString('base64url');
  await create(e, otherFamily, otherSecret, '192.0.2.99');
  e.database.prepare('INSERT INTO family_provider_links (provider,subject,family_id,linked_at,display_name) VALUES (?,?,?,?,?)').run('google', 'private-google-id', FAMILY, Date.now(), 'Alice');
  e.database.prepare('INSERT INTO family_provider_links (provider,subject,family_id,linked_at,display_name) VALUES (?,?,?,?,?)').run('github', 'private-github-id', FAMILY, Date.now(), 'Bob');
  assert.deepEqual(await (await call(e, `/v1/families/${FAMILY}/accounts`)).json(), {
    accounts: [{ provider: 'github', displayName: 'Bob' }, { provider: 'google', displayName: 'Alice' }],
    providers: ['github', 'google']
  });
  assert.equal((await call(e, `/v1/families/${FAMILY}/accounts`, { auth: otherSecret })).status, 401);
  assert.equal((await call(e, `/v1/families/${FAMILY}/accounts`, { auth: null })).status, 401);
  e.database.close();
});

test('expires and cancels sessions; rejects a missing provider configuration', async () => {
  const e = env(); await create(e, FAMILY);
  const oldNow = Date.now;
  try {
    Date.now = () => 2_000_000_000_000;
    const session = await (await call(e, `/v1/family-auth/sessions?familyId=${FAMILY}`, { method: 'POST' })).json();
    assert.equal((await call(e, `/v1/family-auth/sessions/${session.sessionId}/oauth/google`, { auth: null })).status, 503);
    Date.now = () => 2_000_000_000_100;
    const pending = await (await call(e, `/v1/family-auth/sessions?familyId=${FAMILY}`, { method: 'POST' })).json();
    assert.equal((await call(e, `/v1/family-auth/sessions/${pending.sessionId}/cancel`, { method: 'POST', auth: pending.pollSecret })).status, 200);
    assert.equal((await (await call(e, `/v1/family-auth/sessions/${pending.sessionId}`, { auth: pending.pollSecret })).json()).status, 'cancelled');
    Date.now = () => 2_000_000_300_200;
    assert.equal((await (await call(e, `/v1/family-auth/sessions/${session.sessionId}`, { auth: session.pollSecret })).json()).status, 'expired');
  } finally { Date.now = oldNow; e.database.close(); }
});

test('shows a recoverable provider error and does not link an account when token exchange fails', async () => {
  const e = env(); await create(e, FAMILY);
  e.GOOGLE_CLIENT_ID = 'google-client'; e.GOOGLE_CLIENT_SECRET = 'google-secret';
  const session = await (await call(e, `/v1/family-auth/sessions?familyId=${FAMILY}`, { method: 'POST' })).json();
  const start = await call(e, `/v1/family-auth/sessions/${session.sessionId}/oauth/google`, { auth: null });
  const state = new URL(start.headers.get('location')).searchParams.get('state');
  e.FETCH = async () => new Response('{}', { status: 401 });
  const callback = await call(e, `/v1/oauth/google/callback?code=bad&state=${state}`, { auth: null });
  assert.equal(callback.status, 400);
  assert.match(await callback.text(), /could not be completed/);
  assert.equal((await (await call(e, `/v1/family-auth/sessions/${session.sessionId}`, { auth: session.pollSecret })).json()).status, 'pending');
  e.database.close();
});

test('passes AbortSignal timeout to Google and GitHub OAuth fetches and fails safely on timeout', async () => {
  for (const provider of ['google', 'github']) {
    const e = env(); await create(e, FAMILY);
    e.GOOGLE_CLIENT_ID = 'google-client'; e.GOOGLE_CLIENT_SECRET = 'google-secret';
    e.GITHUB_CLIENT_ID = 'github-client'; e.GITHUB_CLIENT_SECRET = 'github-secret';
    const session = await (await call(e, `/v1/family-auth/sessions?familyId=${FAMILY}`, { method: 'POST' })).json();
    const start = await call(e, `/v1/family-auth/sessions/${session.sessionId}/oauth/${provider}`, { auth: null });
    const state = new URL(start.headers.get('location')).searchParams.get('state');
    const seenSignals = [];
    e.FETCH = async (input, init) => {
      seenSignals.push({ url: String(input), hasSignal: init?.signal instanceof AbortSignal });
      if (String(input).includes('token')) return Response.json({ access_token: 'tok-123' });
      return provider === 'google'
        ? Response.json({ sub: 'sub-timeout-ok', name: 'Alice' })
        : Response.json({ id: 98765, name: 'Bob', login: 'bob' });
    };
    const ok = await call(e, `/v1/oauth/${provider}/callback?code=ok&state=${state}`, { auth: null });
    assert.equal(ok.status, 200);
    assert.equal(seenSignals.length, 2);
    assert.ok(seenSignals.every(s => s.hasSignal), `Expected AbortSignal on both ${provider} OAuth fetches`);

    // Timeout / abort error must return recoverable 400 and leave session pending
    const session2 = await (await call(e, `/v1/family-auth/sessions?familyId=${FAMILY}`, { method: 'POST' })).json();
    const start2 = await call(e, `/v1/family-auth/sessions/${session2.sessionId}/oauth/${provider}`, { auth: null });
    const state2 = new URL(start2.headers.get('location')).searchParams.get('state');
    e.FETCH = async (_input, init) => {
      assert.ok(init?.signal instanceof AbortSignal);
      throw new DOMException('The operation was aborted due to timeout', 'TimeoutError');
    };
    const timedOut = await call(e, `/v1/oauth/${provider}/callback?code=slow&state=${state2}`, { auth: null });
    assert.equal(timedOut.status, 400);
    assert.match(await timedOut.text(), /could not be completed/);
    assert.equal((await (await call(e, `/v1/family-auth/sessions/${session2.sessionId}`, { auth: session2.pollSecret })).json()).status, 'pending');
    e.database.close();
  }
});

test('merge cleanup persists deletedSources across partial deletion and skips already-deleted sources on retry', async () => {
  const e = env();
  const sourceA = '323e4567-e89b-42d3-a456-426614174011';
  const sourceB = '423e4567-e89b-42d3-a456-426614174012';
  const secretA = Buffer.alloc(32, 11).toString('base64url');
  const secretB = Buffer.alloc(32, 12).toString('base64url');
  const devA = '523e4567-e89b-42d3-a456-426614174011';
  const devB = '623e4567-e89b-42d3-a456-426614174012';
  assert.equal((await create(e, FAMILY)).status, 201);
  assert.equal((await create(e, sourceA, secretA)).status, 201);
  assert.equal((await create(e, sourceB, secretB)).status, 201);
  const codeA = (await (await call(e, `/v1/families/${sourceA}/join-code`, { method: 'POST', auth: secretA })).json()).joinCode;
  const codeB = (await (await call(e, `/v1/families/${sourceB}/join-code`, { method: 'POST', auth: secretB })).json()).joinCode;
  const row = (id, name, dev) => ({ id, name, episode: '第1集', progressInMillis: 1000, durationInMillis: 10000, createdAt: 1, modifiedAt: 100, videoPageUrl: '', detailPageUrl: '', posterUrl: '', clockVersion: { utcMillis: 100, logicalCounter: 1, deviceId: dev } });
  assert.equal((await call(e, `/v2/sync/${sourceA}/${devA}`, { method: 'PUT', auth: secretA, body: { schemaVersion: 2, familyId: sourceA, deviceId: devA, updatedAt: 100, records: [row('a1', 'ShowA', devA)] } })).status, 204);
  assert.equal((await call(e, `/v2/sync/${sourceB}/${devB}`, { method: 'PUT', auth: secretB, body: { schemaVersion: 2, familyId: sourceB, deviceId: devB, updatedAt: 100, records: [row('b1', 'ShowB', devB)] } })).status, 204);
  assert.equal((await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'copy', sourceCodes: [codeA, codeB] } })).status, 200);

  // First cleanup attempt deletes sourceA's snapshot, marks sourceA deleted, then fails deleting sourceB
  e.fault.failDeleteAfter = 1;
  const partial = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [codeA, codeB], confirmed: true } });
  assert.equal(partial.status, 500);
  assert.equal((await partial.json()).error, 'merge_cleanup_failed');
  const manifestRow = e.database.prepare('SELECT deleted_sources FROM merge_manifests WHERE target_family_id = ?').get(FAMILY);
  assert.deepEqual(JSON.parse(manifestRow.deleted_sources), [sourceA]);

  // Retry must skip already-deleted sourceA (only 1 R2 list and 1 R2 delete for sourceB) and succeed
  const listBefore = e.counts.list;
  const deleteBefore = e.counts.delete;
  const retry = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [codeA, codeB], confirmed: true } });
  assert.equal(retry.status, 200);
  assert.deepEqual(await retry.json(), { cleanedFamilies: [sourceA, sourceB] });
  assert.equal(e.counts.list - listBefore, 1, 'Retry should skip listing already-deleted sourceA');
  assert.equal(e.counts.delete - deleteBefore, 1, 'Retry should skip deleting already-deleted sourceA');
  assert.equal(e.database.prepare('SELECT target_family_id FROM merge_manifests WHERE target_family_id = ?').get(FAMILY), undefined);
  assert.equal((await call(e, `/v2/sync/${sourceA}/${devA}`, { auth: secretA })).status, 401);
  assert.equal((await call(e, `/v2/sync/${sourceB}/${devB}`, { auth: secretB })).status, 401);
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${devA}`, { auth: SECRET })).status, 200);
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${devB}`, { auth: SECRET })).status, 200);
  e.database.close();
});

test('TV OAuth QR flow displays userCode and deviceName, requires explicit POST confirmation, supports cancel, logs audit, and rate-limits transfers', async () => {
  const e = env();
  const familyB = '323e4567-e89b-42d3-a456-426614174099';
  const secretB = Buffer.alloc(32, 22).toString('base64url');
  assert.equal((await create(e, FAMILY)).status, 201);
  assert.equal((await create(e, familyB, secretB)).status, 201);
  e.GOOGLE_CLIENT_ID = 'google-client'; e.GOOGLE_CLIENT_SECRET = 'google-secret';
  e.FETCH = async input => String(input).includes('oauth2.googleapis.com/token')
    ? Response.json({ access_token: 'tok' })
    : Response.json({ sub: 'phish-protected-user', name: 'Dana' });

  // 1. Backward-compatible session creation without deviceName defaults to TV and returns 6-char unambiguous userCode
  const legacySess = await (await call(e, `/v1/family-auth/sessions?familyId=${FAMILY}`, { method: 'POST' })).json();
  assert.match(legacySess.userCode, /^[23456789ABCDEFGHJKLMNPQRSTUVWXYZ]{3}-[23456789ABCDEFGHJKLMNPQRSTUVWXYZ]{3}$/);
  assert.equal(legacySess.deviceName, 'TV');

  // 2. Device label passed via deviceName appears on landing & confirmation pages with userCode
  const s1 = await (await call(e, `/v1/family-auth/sessions?familyId=${FAMILY}&mode=link&deviceName=${encodeURIComponent('BRAVIA 4K UR3')}`, { method: 'POST' })).json();
  assert.equal(s1.deviceName, 'BRAVIA 4K UR3');
  const landing = await call(e, `/auth/${s1.sessionId}`, { auth: null });
  const landingHtml = await landing.text();
  assert.match(landingHtml, /BRAVIA 4K UR3/);
  assert.ok(landingHtml.includes(s1.userCode));

  const start1 = await call(e, `/v1/family-auth/sessions/${s1.sessionId}/oauth/google`, { auth: null });
  const state1 = new URL(start1.headers.get('location')).searchParams.get('state');
  const cb1 = await call(e, `/v1/oauth/google/callback?code=ok&state=${state1}`, { auth: null });
  assert.equal(cb1.status, 200);
  assert.match(cb1.headers.get('content-security-policy'), /form-action 'self'/);
  const cb1Html = await cb1.text();
  assert.ok(cb1Html.includes(s1.userCode));
  assert.match(cb1Html, /BRAVIA 4K UR3/);
  assert.match(cb1Html, /Link this TV/);
  // Still pending until explicit POST confirmation!
  assert.equal((await (await call(e, `/v1/family-auth/sessions/${s1.sessionId}`, { auth: s1.pollSecret })).json()).status, 'pending');
  // Bad token rejected
  assert.equal((await submitConfirm(e, 'A'.repeat(43))).status, 400);
  const tok1 = extractConfirmToken(cb1Html);
  assert.equal((await submitConfirm(e, tok1)).status, 200);
  // Replayed token rejected
  assert.equal((await submitConfirm(e, tok1)).status, 400);
  assert.equal((await (await call(e, `/v1/family-auth/sessions/${s1.sessionId}`, { auth: s1.pollSecret })).json()).status, 'linked');

  // 3. Second TV joining existing family shows "Join existing family" and supports Cancel
  const sCancel = await (await call(e, `/v1/family-auth/sessions?familyId=${familyB}&mode=join`, { method: 'POST', auth: secretB, body: { deviceName: 'MiBox Living Room' } })).json();
  assert.equal(sCancel.deviceName, 'MiBox Living Room');
  const startCancel = await call(e, `/v1/family-auth/sessions/${sCancel.sessionId}/oauth/google`, { auth: null });
  const stateCancel = new URL(startCancel.headers.get('location')).searchParams.get('state');
  const cbCancel = await call(e, `/v1/oauth/google/callback?code=ok&state=${stateCancel}`, { auth: null });
  const cbCancelHtml = await cbCancel.text();
  assert.match(cbCancelHtml, /Join existing family/);
  assert.match(cbCancelHtml, /MiBox Living Room/);
  assert.ok(cbCancelHtml.includes(sCancel.userCode));
  assert.equal((await submitConfirm(e, extractConfirmToken(cbCancelHtml), { decision: 'cancel' })).status, 200);
  assert.equal((await (await call(e, `/v1/family-auth/sessions/${sCancel.sessionId}`, { auth: sCancel.pollSecret })).json()).status, 'cancelled');

  // 4. Confirming a join transfers the TV to FAMILY and writes sanitized audit rows (no raw subject/secret)
  const sJoin = await (await call(e, `/v1/family-auth/sessions?familyId=${familyB}&mode=join&deviceName=HisenseTV`, { method: 'POST', auth: secretB })).json();
  const startJoin = await call(e, `/v1/family-auth/sessions/${sJoin.sessionId}/oauth/google`, { auth: null });
  const stateJoin = new URL(startJoin.headers.get('location')).searchParams.get('state');
  const cbJoin = await call(e, `/v1/oauth/google/callback?code=ok&state=${stateJoin}`, { auth: null });
  assert.equal((await submitConfirm(e, extractConfirmToken(await cbJoin.text()))).status, 200);
  const pollJoin = await (await call(e, `/v1/family-auth/sessions/${sJoin.sessionId}`, { auth: sJoin.pollSecret })).json();
  assert.equal(pollJoin.status, 'linked');
  assert.equal(pollJoin.familyId, FAMILY);
  const auditRows = e.database.prepare('SELECT event, provider, subject_hash, source_family_id, target_family_id, device_name, ip_hash FROM family_auth_audit ORDER BY id').all();
  assert.deepEqual(auditRows.map(r => r.event), ['link_confirmed', 'confirm_cancelled', 'transfer_confirmed']);
  assert.equal(auditRows[2].source_family_id, familyB);
  assert.equal(auditRows[2].target_family_id, FAMILY);
  assert.equal(auditRows[2].device_name, 'HisenseTV');
  for (const r of auditRows) {
    assert.match(r.subject_hash, /^[0-9a-f]{64}$/);
    assert.match(r.ip_hash, /^[0-9a-f]{64}$/);
    assert.equal(JSON.stringify(r).includes('phish-protected-user'), false);
    assert.equal(JSON.stringify(r).includes(SECRET), false);
  }

  // 5. QR-driven family transfers are rate-limited after 10 transfers/hour per account (even across different IPs)
  for (let i = 0; i < 9; i++) {
    const ip = `198.51.100.${10 + i}`;
    const s = await (await call(e, `/v1/family-auth/sessions?familyId=${familyB}&mode=join&deviceName=TV${i}`, { method: 'POST', auth: secretB, ip })).json();
    const st = new URL((await call(e, `/v1/family-auth/sessions/${s.sessionId}/oauth/google`, { auth: null, ip })).headers.get('location')).searchParams.get('state');
    const cb = await call(e, `/v1/oauth/google/callback?code=ok&state=${st}`, { auth: null, ip });
    assert.equal((await submitConfirm(e, extractConfirmToken(await cb.text()), { ip })).status, 200);
  }
  const sLimited = await (await call(e, `/v1/family-auth/sessions?familyId=${familyB}&mode=join&deviceName=TV10`, { method: 'POST', auth: secretB, ip: '198.51.100.99' })).json();
  const stLimited = new URL((await call(e, `/v1/family-auth/sessions/${sLimited.sessionId}/oauth/google`, { auth: null, ip: '198.51.100.99' })).headers.get('location')).searchParams.get('state');
  const cbLimited = await call(e, `/v1/oauth/google/callback?code=ok&state=${stLimited}`, { auth: null, ip: '198.51.100.99' });
  const limitedResp = await submitConfirm(e, extractConfirmToken(await cbLimited.text()), { ip: '198.51.100.99' });
  assert.equal(limitedResp.status, 429);
  e.database.close();
});

async function setupCopiedMerge(e, sourceFamily, sourceSecret, sourceDevice) {
  assert.equal((await create(e, FAMILY)).status, 201);
  assert.equal((await create(e, sourceFamily, sourceSecret)).status, 201);
  const code = (await (await call(e, `/v1/families/${sourceFamily}/join-code`, { method: 'POST', auth: sourceSecret })).json()).joinCode;
  const row = { id: 'm1', name: 'ShowM', episode: '第1集', progressInMillis: 1000, durationInMillis: 10000, createdAt: 1, modifiedAt: 100, videoPageUrl: '', detailPageUrl: '', posterUrl: '', clockVersion: { utcMillis: 100, logicalCounter: 1, deviceId: sourceDevice } };
  assert.equal((await call(e, `/v2/sync/${sourceFamily}/${sourceDevice}`, { method: 'PUT', auth: sourceSecret, body: { schemaVersion: 2, familyId: sourceFamily, deviceId: sourceDevice, updatedAt: 100, records: [row] } })).status, 204);
  assert.equal((await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'copy', sourceCodes: [code] } })).status, 200);
  return code;
}

test('merge cleanup retries cleanly when family/revoke-many fails before committing, then atomically revokes and clears manifest', async () => {
  const e = env();
  const sourceFamily = '323e4567-e89b-42d3-a456-426614174051';
  const sourceSecret = Buffer.alloc(32, 31).toString('base64url');
  const sourceDevice = '423e4567-e89b-42d3-a456-426614174051';
  const sourceCode = await setupCopiedMerge(e, sourceFamily, sourceSecret, sourceDevice);

  const seenPaths = [];
  let failRevokeOnce = true;
  const origGetByName = e.REGISTRATION_COORDINATOR.getByName.bind(e.REGISTRATION_COORDINATOR);
  e.REGISTRATION_COORDINATOR = {
    getByName(name) {
      const stub = origGetByName(name);
      return {
        async fetch(input, init) {
          const path = new URL(String(input)).pathname;
          seenPaths.push(path);
          if (path === '/family/revoke-many' && failRevokeOnce) {
            failRevokeOnce = false;
            return new Response(JSON.stringify({ error: 'injected_revoke_failure' }), { status: 500 });
          }
          return stub.fetch(input, init);
        }
      };
    }
  };

  const first = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
  assert.equal(first.status, 500);
  assert.equal((await first.json()).error, 'merge_cleanup_failed');
  assert.ok(e.database.prepare('SELECT family_id FROM families WHERE family_id = ?').get(sourceFamily));
  assert.ok(e.database.prepare('SELECT target_family_id FROM merge_manifests WHERE target_family_id = ?').get(FAMILY));

  seenPaths.length = 0;
  const retry = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
  assert.equal(retry.status, 200);
  assert.deepEqual(await retry.json(), { cleanedFamilies: [sourceFamily] });
  assert.equal(seenPaths.includes('/merge/clear'), false, 'Atomic revoke-many should clear manifest without a second merge/clear RPC');
  assert.equal(e.database.prepare('SELECT target_family_id FROM merge_manifests WHERE target_family_id = ?').get(FAMILY), undefined);
  assert.equal((await call(e, `/v2/sync/${sourceFamily}/${sourceDevice}`, { auth: sourceSecret })).status, 401);
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${sourceDevice}`, { auth: SECRET })).status, 200);
  e.database.close();
});

test('merge cleanup succeeds with warning if post-revoke fallback merge/clear returns non-200 or throws', async () => {
  for (const mode of ['non200', 'throw']) {
    const e = env();
    const sourceFamily = '323e4567-e89b-42d3-a456-426614174052';
    const sourceSecret = Buffer.alloc(32, 32).toString('base64url');
    const sourceDevice = '423e4567-e89b-42d3-a456-426614174052';
    const sourceCode = await setupCopiedMerge(e, sourceFamily, sourceSecret, sourceDevice);

    let mergeClearCalls = 0;
    const warnings = [];
    const origWarn = console.warn;
    console.warn = (...args) => warnings.push(args.join(' '));
    const origGetByName = e.REGISTRATION_COORDINATOR.getByName.bind(e.REGISTRATION_COORDINATOR);
    e.REGISTRATION_COORDINATOR = {
      getByName(name) {
        const stub = origGetByName(name);
        return {
          async fetch(input, init) {
            const path = new URL(String(input)).pathname;
            if (path === '/family/revoke-many') {
              // Simulate a coordinator that revoked without atomic clear (returns { revoked: true } only)
              const parsed = JSON.parse(String(init?.body ?? '{}'));
              delete parsed.clearMergeForTargetFamilyId;
              return stub.fetch(input, { ...init, body: JSON.stringify(parsed) });
            }
            if (path === '/merge/clear') {
              mergeClearCalls++;
              if (mode === 'non200') return new Response(JSON.stringify({ error: 'clear_boom' }), { status: 500 });
              throw new Error('injected merge/clear exception');
            }
            return stub.fetch(input, init);
          }
        };
      }
    };

    try {
      const cleaned = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
      assert.equal(cleaned.status, 200, `mode=${mode} must not fail after source revocation committed`);
      assert.deepEqual(await cleaned.json(), { cleanedFamilies: [sourceFamily] });
      assert.equal(mergeClearCalls, 1);
      assert.equal(warnings.length, 1);
      assert.match(warnings[0], /merge_clear_failed/);
      assert.equal((await call(e, `/v2/sync/${sourceFamily}/${sourceDevice}`, { auth: sourceSecret })).status, 401);
      assert.equal((await call(e, `/v2/sync/${FAMILY}/${sourceDevice}`, { auth: SECRET })).status, 200);
    } finally {
      console.warn = origWarn;
      e.database.close();
    }
  }
});

test('merge cleanup recovers immediately when family/revoke-many commits in DO then throws', async () => {
  const e = env();
  const sourceFamily = '323e4567-e89b-42d3-a456-426614174053';
  const sourceSecret = Buffer.alloc(32, 33).toString('base64url');
  const sourceDevice = '423e4567-e89b-42d3-a456-426614174053';
  const sourceCode = await setupCopiedMerge(e, sourceFamily, sourceSecret, sourceDevice);

  const origGetByName = e.REGISTRATION_COORDINATOR.getByName.bind(e.REGISTRATION_COORDINATOR);
  e.REGISTRATION_COORDINATOR = {
    getByName(name) {
      const stub = origGetByName(name);
      return {
        async fetch(input, init) {
          const path = new URL(String(input)).pathname;
          if (path === '/family/revoke-many') {
            const committed = await stub.fetch(input, init);
            assert.equal(committed.status, 200);
            throw new Error('simulated post-commit RPC loss');
          }
          return stub.fetch(input, init);
        }
      };
    }
  };

  const cleaned = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
  assert.equal(cleaned.status, 200);
  assert.deepEqual(await cleaned.json(), { cleanedFamilies: [sourceFamily] });
  assert.equal(e.database.prepare('SELECT family_id FROM families WHERE family_id = ?').get(sourceFamily), undefined);
  assert.equal(e.database.prepare('SELECT target_family_id FROM merge_manifests WHERE target_family_id = ?').get(FAMILY), undefined);
  const completedRows = e.database.prepare('SELECT cleanup_key, target_family_id, cleaned_families FROM completed_merge_cleanups').all();
  assert.equal(completedRows.length, 1);
  assert.match(completedRows[0].cleanup_key, /^[0-9a-f]{64}$/);
  assert.equal(JSON.stringify(completedRows[0]).includes(sourceCode.replace(/-/g, '')), false);
  assert.equal((await call(e, `/v2/sync/${sourceFamily}/${sourceDevice}`, { auth: sourceSecret })).status, 401);
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${sourceDevice}`, { auth: SECRET })).status, 200);
  e.database.close();
});

test('merge cleanup returns 500 merge_cleanup_failed if revoke-many and status probe both throw after commit, then client retry succeeds idempotently', async () => {
  const e = env();
  const sourceFamily = '323e4567-e89b-42d3-a456-426614174054';
  const sourceSecret = Buffer.alloc(32, 34).toString('base64url');
  const sourceDevice = '423e4567-e89b-42d3-a456-426614174054';
  const sourceCode = await setupCopiedMerge(e, sourceFamily, sourceSecret, sourceDevice);

  let revokeCommitted = false;
  let failStatusProbeOnce = true;
  const origGetByName = e.REGISTRATION_COORDINATOR.getByName.bind(e.REGISTRATION_COORDINATOR);
  e.REGISTRATION_COORDINATOR = {
    getByName(name) {
      const stub = origGetByName(name);
      return {
        async fetch(input, init) {
          const path = new URL(String(input)).pathname;
          if (path === '/family/revoke-many') {
            const committed = await stub.fetch(input, init);
            assert.equal(committed.status, 200);
            revokeCommitted = true;
            throw new Error('simulated post-commit RPC loss');
          }
          if (path === '/merge/cleanup-status' && revokeCommitted && failStatusProbeOnce) {
            failStatusProbeOnce = false;
            throw new Error('simulated transient status probe outage');
          }
          return stub.fetch(input, init);
        }
      };
    }
  };

  const first = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
  assert.equal(revokeCommitted, true);
  assert.equal(first.status, 500);
  assert.equal((await first.json()).error, 'merge_cleanup_failed');

  // Client retries with the exact same sourceCodes: must return 200 idempotently (NOT 404 invalid_join_code)
  const retry = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
  assert.equal(retry.status, 200);
  assert.deepEqual(await retry.json(), { cleanedFamilies: [sourceFamily] });

  // Bogus/never-merged sourceCodes still returns 404 invalid_join_code
  const bogus = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: ['2222-2222-2222-2222'], confirmed: true } });
  assert.equal(bogus.status, 404);
  assert.equal((await bogus.json()).error, 'invalid_join_code');
  e.database.close();
});

test('merge cleanup returns 500 merge_cleanup_failed when family/revoke-many throws before committing and retry completes normally', async () => {
  const e = env();
  const sourceFamily = '323e4567-e89b-42d3-a456-426614174055';
  const sourceSecret = Buffer.alloc(32, 35).toString('base64url');
  const sourceDevice = '423e4567-e89b-42d3-a456-426614174055';
  const sourceCode = await setupCopiedMerge(e, sourceFamily, sourceSecret, sourceDevice);

  let throwBeforeCommitOnce = true;
  const origGetByName = e.REGISTRATION_COORDINATOR.getByName.bind(e.REGISTRATION_COORDINATOR);
  e.REGISTRATION_COORDINATOR = {
    getByName(name) {
      const stub = origGetByName(name);
      return {
        async fetch(input, init) {
          const path = new URL(String(input)).pathname;
          if (path === '/family/revoke-many' && throwBeforeCommitOnce) {
            throwBeforeCommitOnce = false;
            throw new Error('simulated pre-commit RPC failure');
          }
          return stub.fetch(input, init);
        }
      };
    }
  };

  const first = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
  assert.equal(first.status, 500);
  assert.equal((await first.json()).error, 'merge_cleanup_failed');
  assert.ok(e.database.prepare('SELECT family_id FROM families WHERE family_id = ?').get(sourceFamily));
  assert.ok(e.database.prepare('SELECT target_family_id FROM merge_manifests WHERE target_family_id = ?').get(FAMILY));

  const retry = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
  assert.equal(retry.status, 200);
  assert.deepEqual(await retry.json(), { cleanedFamilies: [sourceFamily] });
  assert.equal(e.database.prepare('SELECT family_id FROM families WHERE family_id = ?').get(sourceFamily), undefined);
  assert.equal(e.database.prepare('SELECT target_family_id FROM merge_manifests WHERE target_family_id = ?').get(FAMILY), undefined);
  e.database.close();
});

test('merge cleanup rejects bogus never-merged sourceCodes with 404 invalid_join_code', async () => {
  const e = env();
  assert.equal((await create(e, FAMILY)).status, 201);
  const res = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: ['3333-4444-5555-6666'], confirmed: true } });
  assert.equal(res.status, 404);
  assert.equal((await res.json()).error, 'invalid_join_code');
  e.database.close();
});

test('merge cleanup retry returns 500 merge_cleanup_failed when /merge/cleanup-status returns 503 Response, then 200 on recovery', async () => {
  const e = env();
  const sourceFamily = '323e4567-e89b-42d3-a456-426614174056';
  const sourceSecret = Buffer.alloc(32, 36).toString('base64url');
  const sourceDevice = '423e4567-e89b-42d3-a456-426614174056';
  const sourceCode = await setupCopiedMerge(e, sourceFamily, sourceSecret, sourceDevice);

  const initial = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
  assert.equal(initial.status, 200);
  assert.deepEqual(await initial.json(), { cleanedFamilies: [sourceFamily] });

  let statusMode = 'prelookup-503';
  let statusCalls = 0;
  const origGetByName = e.REGISTRATION_COORDINATOR.getByName.bind(e.REGISTRATION_COORDINATOR);
  e.REGISTRATION_COORDINATOR = {
    getByName(name) {
      const stub = origGetByName(name);
      return {
        async fetch(input, init) {
          const path = new URL(String(input)).pathname;
          if (path === '/merge/cleanup-status') {
            statusCalls++;
            if (statusMode === 'prelookup-503') return new Response(JSON.stringify({ error: 'unavailable' }), { status: 503 });
            if (statusMode === 'fallback-503') {
              // Simulate concurrent race: pre-lookup misses, lookupJoinCode misses, fallback probe gets 503
              if (statusCalls === 1) return Response.json({ completed: false });
              return new Response(JSON.stringify({ error: 'unavailable' }), { status: 503 });
            }
          }
          return stub.fetch(input, init);
        }
      };
    }
  };

  const prelookupOutage = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
  assert.equal(prelookupOutage.status, 500);
  assert.equal((await prelookupOutage.json()).error, 'merge_cleanup_failed');

  statusMode = 'fallback-503';
  statusCalls = 0;
  const fallbackOutage = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
  assert.equal(fallbackOutage.status, 500);
  assert.equal((await fallbackOutage.json()).error, 'merge_cleanup_failed');
  assert.equal(statusCalls, 2);

  statusMode = 'ok';
  const recovered = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
  assert.equal(recovered.status, 200);
  assert.deepEqual(await recovered.json(), { cleanedFamilies: [sourceFamily] });
  e.database.close();
});

test('merge cleanup returns 500 merge_cleanup_failed when /merge/cleanup-status returns 503 Response during post-revoke-many-throw recovery', async () => {
  const e = env();
  const sourceFamily = '323e4567-e89b-42d3-a456-426614174057';
  const sourceSecret = Buffer.alloc(32, 37).toString('base64url');
  const sourceDevice = '423e4567-e89b-42d3-a456-426614174057';
  const sourceCode = await setupCopiedMerge(e, sourceFamily, sourceSecret, sourceDevice);

  let revokeCommitted = false;
  let return503AfterRevoke = true;
  const origGetByName = e.REGISTRATION_COORDINATOR.getByName.bind(e.REGISTRATION_COORDINATOR);
  e.REGISTRATION_COORDINATOR = {
    getByName(name) {
      const stub = origGetByName(name);
      return {
        async fetch(input, init) {
          const path = new URL(String(input)).pathname;
          if (path === '/family/revoke-many') {
            const committed = await stub.fetch(input, init);
            assert.equal(committed.status, 200);
            revokeCommitted = true;
            throw new Error('simulated post-commit RPC loss');
          }
          if (path === '/merge/cleanup-status' && revokeCommitted && return503AfterRevoke) {
            return503AfterRevoke = false;
            return new Response(JSON.stringify({ error: 'unavailable' }), { status: 503 });
          }
          return stub.fetch(input, init);
        }
      };
    }
  };

  const first = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
  assert.equal(revokeCommitted, true);
  assert.equal(first.status, 500);
  assert.equal((await first.json()).error, 'merge_cleanup_failed');

  const retry = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
  assert.equal(retry.status, 200);
  assert.deepEqual(await retry.json(), { cleanedFamilies: [sourceFamily] });
  e.database.close();
});

test('merge cleanup retry returns 200 idempotently even when IP join-code lookup rate limit is exhausted', async () => {
  const e = env();
  const sourceFamily = '323e4567-e89b-42d3-a456-426614174058';
  const sourceSecret = Buffer.alloc(32, 38).toString('base64url');
  const sourceDevice = '423e4567-e89b-42d3-a456-426614174058';
  const sourceCode = await setupCopiedMerge(e, sourceFamily, sourceSecret, sourceDevice);

  const initial = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
  assert.equal(initial.status, 200);
  assert.deepEqual(await initial.json(), { cleanedFamilies: [sourceFamily] });

  // Exhaust the 30/hour IP lookup limit on the same IP
  for (let i = 0; i < 30; i++) {
    const res = await call(e, '/v1/families/join', { method: 'POST', body: { joinCode: '2222-2222-2222-2222' }, auth: null });
    if (res.status === 429) break;
  }
  assert.equal((await call(e, '/v1/families/join', { method: 'POST', body: { joinCode: '2222-2222-2222-2222' }, auth: null })).status, 429);

  let lookupCalls = 0;
  const origGetByName = e.REGISTRATION_COORDINATOR.getByName.bind(e.REGISTRATION_COORDINATOR);
  e.REGISTRATION_COORDINATOR = {
    getByName(name) {
      const stub = origGetByName(name);
      return {
        async fetch(input, init) {
          if (new URL(String(input)).pathname === '/join-code/lookup') lookupCalls++;
          return stub.fetch(input, init);
        }
      };
    }
  };

  const retry = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
  assert.equal(retry.status, 200);
  assert.deepEqual(await retry.json(), { cleanedFamilies: [sourceFamily] });
  assert.equal(lookupCalls, 0, 'Completed cleanup retry must not hit /join-code/lookup');
  e.database.close();
});

test('/merge/cleanup-status opportunistically prunes expired completed_merge_cleanups rows', async () => {
  const e = env();
  const now = Date.now();
  const expiredKey = 'a'.repeat(64);
  const activeKey = 'b'.repeat(64);
  const probeKey = 'c'.repeat(64);
  e.database.prepare('INSERT INTO completed_merge_cleanups (cleanup_key, target_family_id, cleaned_families, expires_at) VALUES (?, ?, ?, ?)').run(expiredKey, FAMILY, JSON.stringify(['323e4567-e89b-42d3-a456-426614174059']), now - 1000);
  e.database.prepare('INSERT INTO completed_merge_cleanups (cleanup_key, target_family_id, cleaned_families, expires_at) VALUES (?, ?, ?, ?)').run(activeKey, FAMILY, JSON.stringify(['323e4567-e89b-42d3-a456-426614174060']), now + 60_000);

  const probe = await e.coordinator.fetch(new Request('https://coordinator/merge/cleanup-status', {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ targetFamilyId: FAMILY, cleanupKey: probeKey })
  }));
  assert.equal(probe.status, 200);
  assert.deepEqual(await probe.json(), { completed: false });

  const remaining = e.database.prepare('SELECT cleanup_key FROM completed_merge_cleanups ORDER BY cleanup_key').all();
  assert.deepEqual(remaining.map(r => r.cleanup_key), [activeKey]);
  e.database.close();
});

test('/merge/mark and /merge/clear opportunistically prune expired completed_merge_cleanups rows', async () => {
  const e = env();
  const now = Date.now();
  const expiredMarkKey = 'd'.repeat(64);
  const expiredClearKey = 'e'.repeat(64);
  const activeKey = 'f'.repeat(64);
  const sourceFamily = '323e4567-e89b-42d3-a456-426614174069';
  const sourceDevice = '423e4567-e89b-42d3-a456-426614174069';
  e.database.prepare('INSERT INTO completed_merge_cleanups (cleanup_key, target_family_id, cleaned_families, expires_at) VALUES (?, ?, ?, ?)').run(expiredMarkKey, FAMILY, JSON.stringify([sourceFamily]), now - 1000);
  e.database.prepare('INSERT INTO completed_merge_cleanups (cleanup_key, target_family_id, cleaned_families, expires_at) VALUES (?, ?, ?, ?)').run(activeKey, FAMILY, JSON.stringify(['323e4567-e89b-42d3-a456-426614174070']), now + 60_000);

  const mark = await e.coordinator.fetch(new Request('https://coordinator/merge/mark', {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({
      targetFamilyId: FAMILY,
      sourceFamilies: [sourceFamily],
      sourceSnapshotHashes: [`${sourceFamily}:${sourceDevice}:${'1'.repeat(64)}`]
    })
  }));
  assert.equal(mark.status, 200);
  assert.deepEqual(await mark.json(), { saved: true });
  assert.deepEqual(
    e.database.prepare('SELECT cleanup_key FROM completed_merge_cleanups ORDER BY cleanup_key').all().map(r => r.cleanup_key),
    [activeKey]
  );

  e.database.prepare('INSERT INTO completed_merge_cleanups (cleanup_key, target_family_id, cleaned_families, expires_at) VALUES (?, ?, ?, ?)').run(expiredClearKey, FAMILY, JSON.stringify([sourceFamily]), now - 1000);
  const clear = await e.coordinator.fetch(new Request('https://coordinator/merge/clear', {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ targetFamilyId: FAMILY })
  }));
  assert.equal(clear.status, 200);
  assert.deepEqual(await clear.json(), { cleared: true });
  assert.deepEqual(
    e.database.prepare('SELECT cleanup_key FROM completed_merge_cleanups ORDER BY cleanup_key').all().map(r => r.cleanup_key),
    [activeKey]
  );
  e.database.close();
});

test('merge cleanup treats legacy coordinator 404 on /merge/cleanup-status as absent and falls back to /merge/clear while 503 still fails closed', async () => {
  const e = env();
  const sourceFamily = '323e4567-e89b-42d3-a456-426614174061';
  const sourceSecret = Buffer.alloc(32, 39).toString('base64url');
  const sourceDevice = '423e4567-e89b-42d3-a456-426614174061';
  const sourceCode = await setupCopiedMerge(e, sourceFamily, sourceSecret, sourceDevice);

  assert.ok(
    e.database.prepare("SELECT name FROM sqlite_master WHERE type = 'index' AND name = 'idx_completed_merge_cleanups_expires_at'").get(),
    'Expected expires_at index on completed_merge_cleanups'
  );

  let statusCode = 503;
  let mergeClearCalls = 0;
  const origGetByName = e.REGISTRATION_COORDINATOR.getByName.bind(e.REGISTRATION_COORDINATOR);
  e.REGISTRATION_COORDINATOR = {
    getByName(name) {
      const stub = origGetByName(name);
      return {
        async fetch(input, init) {
          const path = new URL(String(input)).pathname;
          if (path === '/merge/cleanup-status') {
            return new Response(JSON.stringify({ error: statusCode === 404 ? 'not_found' : 'unavailable' }), { status: statusCode });
          }
          if (path === '/family/revoke-many') {
            const parsed = JSON.parse(String(init?.body ?? '{}'));
            delete parsed.clearMergeForTargetFamilyId;
            delete parsed.cleanupKey;
            return stub.fetch(input, { ...init, body: JSON.stringify(parsed) });
          }
          if (path === '/merge/clear') mergeClearCalls++;
          return stub.fetch(input, init);
        }
      };
    }
  };

  // Non-404 status errors (e.g. 503) must still fail closed with 500 merge_cleanup_failed
  const outage = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
  assert.equal(outage.status, 500);
  assert.equal((await outage.json()).error, 'merge_cleanup_failed');
  assert.ok(e.database.prepare('SELECT family_id FROM families WHERE family_id = ?').get(sourceFamily));
  assert.ok(e.database.prepare('SELECT target_family_id FROM merge_manifests WHERE target_family_id = ?').get(FAMILY));

  // Legacy coordinator returning 404 on /merge/cleanup-status and omitting cleared: true on revoke-many must still complete cleanup via /merge/clear fallback
  statusCode = 404;
  const cleaned = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
  assert.equal(cleaned.status, 200);
  assert.deepEqual(await cleaned.json(), { cleanedFamilies: [sourceFamily] });
  assert.equal(mergeClearCalls, 1);
  assert.equal(e.database.prepare('SELECT family_id FROM families WHERE family_id = ?').get(sourceFamily), undefined);
  assert.equal(e.database.prepare('SELECT target_family_id FROM merge_manifests WHERE target_family_id = ?').get(FAMILY), undefined);
  assert.equal((await call(e, `/v2/sync/${sourceFamily}/${sourceDevice}`, { auth: sourceSecret })).status, 401);
  assert.equal((await call(e, `/v2/sync/${FAMILY}/${sourceDevice}`, { auth: SECRET })).status, 200);
  e.database.close();
});

test('concurrent cleanup completing before merge/get returns 200 idempotently, genuine missing manifest returns 409, and 503 fails closed with 500', async () => {
  // 1. Concurrent cleanup commits after lookupJoinCode/verifySecret and before merge/get -> second request gets 200 { cleanedFamilies }
  {
    const e = env();
    const sourceFamily = '323e4567-e89b-42d3-a456-426614174062';
    const sourceSecret = Buffer.alloc(32, 40).toString('base64url');
    const sourceDevice = '423e4567-e89b-42d3-a456-426614174062';
    const sourceCode = await setupCopiedMerge(e, sourceFamily, sourceSecret, sourceDevice);

    let triggerConcurrentWinner = true;
    const origGetByName = e.REGISTRATION_COORDINATOR.getByName.bind(e.REGISTRATION_COORDINATOR);
    e.REGISTRATION_COORDINATOR = {
      getByName(name) {
        const stub = origGetByName(name);
        return {
          async fetch(input, init) {
            const path = new URL(String(input)).pathname;
            if (path === '/merge/get' && triggerConcurrentWinner) {
              triggerConcurrentWinner = false;
              const winner = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
              assert.equal(winner.status, 200);
              assert.deepEqual(await winner.json(), { cleanedFamilies: [sourceFamily] });
            }
            return stub.fetch(input, init);
          }
        };
      }
    };

    const second = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
    assert.equal(second.status, 200);
    assert.deepEqual(await second.json(), { cleanedFamilies: [sourceFamily] });
    e.database.close();
  }

  // 2. Genuine missing manifest (never copied, no completed cleanup) still returns 409 merge_copy_required
  {
    const e = env();
    const sourceFamily = '323e4567-e89b-42d3-a456-426614174063';
    const sourceSecret = Buffer.alloc(32, 41).toString('base64url');
    assert.equal((await create(e, FAMILY)).status, 201);
    assert.equal((await create(e, sourceFamily, sourceSecret)).status, 201);
    const sourceCode = (await (await call(e, `/v1/families/${sourceFamily}/join-code`, { method: 'POST', auth: sourceSecret })).json()).joinCode;

    const res = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
    assert.equal(res.status, 409);
    assert.equal((await res.json()).error, 'merge_copy_required');
    e.database.close();
  }

  // 3. 503 from /merge/cleanup-status during the merge/get-miss check fails closed with 500 merge_cleanup_failed
  {
    const e = env();
    const sourceFamily = '323e4567-e89b-42d3-a456-426614174064';
    const sourceSecret = Buffer.alloc(32, 42).toString('base64url');
    const sourceDevice = '423e4567-e89b-42d3-a456-426614174064';
    const sourceCode = await setupCopiedMerge(e, sourceFamily, sourceSecret, sourceDevice);

    let afterMergeGetMiss = false;
    const origGetByName = e.REGISTRATION_COORDINATOR.getByName.bind(e.REGISTRATION_COORDINATOR);
    e.REGISTRATION_COORDINATOR = {
      getByName(name) {
        const stub = origGetByName(name);
        return {
          async fetch(input, init) {
            const path = new URL(String(input)).pathname;
            if (path === '/merge/get') {
              afterMergeGetMiss = true;
              return new Response(JSON.stringify({ error: 'not_found' }), { status: 404 });
            }
            if (path === '/merge/cleanup-status' && afterMergeGetMiss) {
              return new Response(JSON.stringify({ error: 'unavailable' }), { status: 503 });
            }
            return stub.fetch(input, init);
          }
        };
      }
    };

    const res = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
    assert.equal(res.status, 500);
    assert.equal((await res.json()).error, 'merge_cleanup_failed');
    e.database.close();
  }

  // 4. Concurrent cleanup completing before merge/mark-deleted also returns 200 idempotently
  {
    const e = env();
    const sourceFamily = '323e4567-e89b-42d3-a456-426614174065';
    const sourceSecret = Buffer.alloc(32, 43).toString('base64url');
    const sourceDevice = '423e4567-e89b-42d3-a456-426614174065';
    const sourceCode = await setupCopiedMerge(e, sourceFamily, sourceSecret, sourceDevice);

    let triggerConcurrentWinner = true;
    const origGetByName = e.REGISTRATION_COORDINATOR.getByName.bind(e.REGISTRATION_COORDINATOR);
    e.REGISTRATION_COORDINATOR = {
      getByName(name) {
        const stub = origGetByName(name);
        return {
          async fetch(input, init) {
            const path = new URL(String(input)).pathname;
            if (path === '/merge/mark-deleted' && triggerConcurrentWinner) {
              triggerConcurrentWinner = false;
              const winner = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
              assert.equal(winner.status, 200);
              assert.deepEqual(await winner.json(), { cleanedFamilies: [sourceFamily] });
            }
            return stub.fetch(input, init);
          }
        };
      }
    };

    const second = await call(e, `/v1/families/${FAMILY}/merge`, { method: 'POST', body: { action: 'cleanup', sourceCodes: [sourceCode], confirmed: true } });
    assert.equal(second.status, 200);
    assert.deepEqual(await second.json(), { cleanedFamilies: [sourceFamily] });
    e.database.close();
  }
});
