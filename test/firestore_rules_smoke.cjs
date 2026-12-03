// Run with Auth and Firestore emulators only; no production URL is accepted.
const assert = require('node:assert/strict');
const project = 'demo-flutter-bonus-2220067';
const authPort = process.env.AUTH_EMULATOR_PORT ?? '9099';
const firestorePort = process.env.FIRESTORE_EMULATOR_PORT ?? '8080';
const database = `projects/${project}/databases/(default)`;
const firestore = `http://127.0.0.1:${firestorePort}/v1/${database}`;
const auth = `http://127.0.0.1:${authPort}/identitytoolkit.googleapis.com/v1`;

async function request(url, status, { method = 'GET', token, body } = {}) {
  const response = await fetch(url, {
    method,
    headers: {
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
      ...(body ? { 'Content-Type': 'application/json' } : {}),
    },
    ...(body ? { body: JSON.stringify(body) } : {}),
  });
  const result = await response.text();
  assert.equal(response.status, status, `${method} ${url}: ${result}`);
  return result ? JSON.parse(result) : null;
}

async function main() {
  const suffix = Date.now();
  async function account(label) {
    const email = `${label}-${suffix}@example.test`;
    const body = { email, password: 'emulator-test-password', returnSecureToken: true };
    await request(`${auth}/accounts:signUp?key=fake-api-key`, 200, {
      method: 'POST', body,
    });
    return request(`${auth}/accounts:signInWithPassword?key=fake-api-key`, 200, {
      method: 'POST', body,
    });
  }

  const [owner, other] = await Promise.all([account('owner'), account('other')]);
  const collection = `users/${owner.localId}/students`;
  const doc = `${collection}/test-student`;
  const documentUrl = `${firestore}/documents/${doc}`;
  const fields = {
    id: { integerValue: '2345678' },
    name: { stringValue: 'Demo Student' },
    department: { stringValue: 'CSE' },
    cgpa: { doubleValue: 3.5 },
  };
  const write = {
    update: { name: `${database}/documents/${doc}`, fields },
    updateTransforms: [{ fieldPath: 'createdAt', setToServerValue: 'REQUEST_TIME' }],
    currentDocument: { exists: false },
  };
  const commit = (token, status, writes) =>
    request(`${firestore}/documents:commit`, status, {
      method: 'POST', token, body: { writes },
    });
  await commit(other.idToken, 403, [write]);
  await commit(owner.idToken, 200, [write]);
  try {
    const url = `${firestore}/documents/${collection}?orderBy=createdAt%20desc`;
    await request(url, 403);
    await request(url, 403, { token: other.idToken });
    const list = await request(url, 200, { token: owner.idToken });
    assert.equal(list.documents.length, 1);
    await request(documentUrl, 403, { token: other.idToken });
    async function update(token, status, field, value) {
      return request(`${documentUrl}?updateMask.fieldPaths=${field}`, status, {
        method: 'PATCH', token, body: { fields: value ? { [field]: value } : {} },
      });
    }
    await update(other.idToken, 403, 'cgpa', { doubleValue: 3.9 });
    await update(owner.idToken, 403, 'cgpa', { doubleValue: 4.1 });
    await update(owner.idToken, 403, 'name', { stringValue: 'A'.repeat(121) });
    await update(owner.idToken, 403, 'id', { stringValue: '2345678' });
    await update(owner.idToken, 403, 'department');
    await update(owner.idToken, 403, 'role', { stringValue: 'admin' });
    await update(owner.idToken, 403, 'createdAt', { timestampValue: '2000-01-01T00:00:00Z' });
    await update(owner.idToken, 200, 'cgpa', { doubleValue: 3.9 });
    await request(documentUrl, 403, { method: 'DELETE', token: other.idToken });
  } finally {
    await request(documentUrl, 200, { method: 'DELETE', token: owner.idToken });
  }
  console.log('Email/password, private CRUD, and Firestore validation passed.');
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
