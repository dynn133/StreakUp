// Menguji firestore.rules pada Firebase Emulator (bukan project asli).
// Jalankan emulator lebih dulu, lalu: node tool/test_rules.js
const base =
  'http://127.0.0.1:8080/v1/projects/kebiasaanku-3d837/databases/(default)/documents';
const b64 = (o) => Buffer.from(JSON.stringify(o)).toString('base64url');
// Emulator menerima token tanpa tanda tangan; server asli menolaknya.
const token = (uid) => `${b64({ alg: 'none' })}.${b64({ sub: uid, user_id: uid })}.`;

const value = (v) =>
  v === null ? { nullValue: null }
  : typeof v === 'boolean' ? { booleanValue: v }
  : Number.isInteger(v) ? { integerValue: String(v) }
  : Array.isArray(v) ? { arrayValue: { values: v.map(value) } }
  : { stringValue: v };
const fields = (o) =>
  Object.fromEntries(Object.entries(o).map(([k, v]) => [k, value(v)]));

async function call(method, path, uid, data) {
  const res = await fetch(`${base}/${path}`, {
    method,
    headers: uid ? { Authorization: `Bearer ${token(uid)}` } : {},
    body: data && JSON.stringify({ fields: fields(data) }),
  });
  return res.status;
}

const habit = { id: 'h1', name: 'Belajar', targetPerWeek: 5, reminderMinutes: null };
const log = { habitId: 'h1', date: '2026-12-23', done: true };
const H = 'users/a/habits/h1';
const L = 'users/a/logs/h1_2026-12-23';

const cases = [
  ['pemilik menulis kebiasaan', true, 'PATCH', H, 'a', habit],
  ['pemilik menulis centang', true, 'PATCH', L, 'a', log],
  ['pemilik menyimpan token', true, 'PATCH', 'users/a', 'a', { fcmTokens: ['t'] }],
  ['pemilik membaca kebiasaan', true, 'GET', H, 'a'],
  ['pemilik membaca daftar', true, 'GET', 'users/a/habits', 'a'],
  ['akun lain membaca kebiasaan', false, 'GET', H, 'b'],
  ['akun lain membaca daftar', false, 'GET', 'users/a/logs', 'b'],
  ['akun lain membaca token', false, 'GET', 'users/a', 'b'],
  ['akun lain menulis', false, 'PATCH', H, 'b', habit],
  ['akun lain menghapus', false, 'DELETE', H, 'b'],
  ['tanpa login membaca', false, 'GET', H, null],
  ['tanpa login menulis', false, 'PATCH', H, null, habit],
  ['target 8 hari', false, 'PATCH', H, 'a', { ...habit, targetPerWeek: 8 }],
  ['nama kosong', false, 'PATCH', H, 'a', { ...habit, name: '' }],
  ['field tambahan', false, 'PATCH', H, 'a', { ...habit, admin: true }],
  ['id tidak cocok', false, 'PATCH', H, 'a', { ...habit, id: 'lain' }],
  ['tanggal tidak cocok', false, 'PATCH', L, 'a', { ...log, date: '2026-12-24' }],
  ['koleksi di luar aturan', false, 'PATCH', 'lain/x', 'a', { x: 1 }],
  ['pemilik menghapus', true, 'DELETE', H, 'a'],
];

(async () => {
  let failed = 0;
  for (const [name, allowed, ...args] of cases) {
    const status = await call(...args);
    const ok = allowed ? status === 200 : status === 403;
    if (!ok) failed++;
    console.log(`${ok ? 'LULUS' : 'GAGAL'}  ${allowed ? 'boleh  ' : 'ditolak'}  ${name} (${status})`);
  }
  console.log(`${cases.length - failed} dari ${cases.length} lulus`);
  process.exit(failed ? 1 : 0);
})();
