// Menguji firestore.rules di Firebase Emulator, bukan di project asli.
// Cara menjalankan:
//   firebase emulators:exec --only firestore "node tool/test_rules.js"
const base =
  'http://127.0.0.1:8080/v1/projects/kebiasaanku-3d837/databases/(default)/documents';

// Emulator menerima token tanpa tanda tangan. Server asli menolaknya.
const encode = (data) => Buffer.from(JSON.stringify(data)).toString('base64url');
const tokenOf = (uid) =>
  `${encode({ alg: 'none' })}.${encode({ sub: uid, user_id: uid })}.`;

function toValue(value) {
  if (value === null) return { nullValue: null };
  if (typeof value === 'boolean') return { booleanValue: value };
  if (Number.isInteger(value)) return { integerValue: String(value) };
  return { stringValue: value };
}

async function send(method, path, uid, data) {
  const fields = {};
  for (const key in data) fields[key] = toValue(data[key]);
  const response = await fetch(`${base}/${path}`, {
    method,
    headers: uid ? { Authorization: `Bearer ${tokenOf(uid)}` } : {},
    body: data && JSON.stringify({ fields }),
  });
  return response.status;
}

const habit = {
  id: 'h1',
  name: 'Belajar',
  category: 'belajar',
  target_per_week: 5,
  reminder_minutes: null,
};
const check = { habit_id: 'h1', date: '2026-12-24', done: 1 };
const profile = { username: 'udin_01', age: 20 };
const habitPath = 'users/udin/habits/h1';
const checkPath = 'users/udin/checks/h1_2026-12-24';

// [nama, boleh atau tidak, metode, lokasi, uid, isi]
const cases = [
  ['pemilik menulis kebiasaan', true, 'PATCH', habitPath, 'udin', habit],
  ['pemilik menulis centang', true, 'PATCH', checkPath, 'udin', check],
  ['pemilik menyimpan token', true, 'PATCH', 'users/udin', 'udin', { fcm_token: 't' }],
  ['pemilik menghapus token', true, 'PATCH', 'users/udin', 'udin', { fcm_token: null }],
  ['pemilik menyimpan profil', true, 'PATCH', 'users/udin', 'udin', profile],
  ['profil bersama token', true, 'PATCH', 'users/udin', 'udin', { ...profile, fcm_token: 't' }],
  ['akun lain mengubah profil', false, 'PATCH', 'users/udin', 'lain', profile],
  ['username dengan spasi', false, 'PATCH', 'users/udin', 'udin', { ...profile, username: 'u din' }],
  ['umur 200', false, 'PATCH', 'users/udin', 'udin', { ...profile, age: 200 }],
  ['umur berupa tulisan', false, 'PATCH', 'users/udin', 'udin', { ...profile, age: '20' }],
  ['pemilik membaca daftar', true, 'GET', 'users/udin/habits', 'udin'],
  ['akun lain membaca kebiasaan', false, 'GET', habitPath, 'lain'],
  ['akun lain membaca daftar centang', false, 'GET', 'users/udin/checks', 'lain'],
  ['akun lain membaca token', false, 'GET', 'users/udin', 'lain'],
  ['akun lain menulis', false, 'PATCH', habitPath, 'lain', habit],
  ['akun lain menghapus', false, 'DELETE', habitPath, 'lain'],
  ['tanpa login membaca', false, 'GET', habitPath, null],
  ['tanpa login menulis', false, 'PATCH', habitPath, null, habit],
  ['target 8 hari', false, 'PATCH', habitPath, 'udin', { ...habit, target_per_week: 8 }],
  ['nama kosong', false, 'PATCH', habitPath, 'udin', { ...habit, name: '' }],
  ['jenis tidak dikenal', false, 'PATCH', habitPath, 'udin', { ...habit, category: 'x' }],
  ['field tambahan', false, 'PATCH', habitPath, 'udin', { ...habit, admin: true }],
  ['tanggal tidak cocok', false, 'PATCH', checkPath, 'udin', { ...check, date: '2026-12-25' }],
  ['koleksi lain', false, 'PATCH', 'lain/x', 'udin', { x: 1 }],
  ['pemilik menghapus', true, 'DELETE', habitPath, 'udin'],
];

async function main() {
  let failed = 0;
  for (const [name, allowed, ...request] of cases) {
    const status = await send(...request);
    const passed = status === (allowed ? 200 : 403);
    if (!passed) failed++;
    console.log(`${passed ? 'LULUS' : 'GAGAL'}  ${name} (${status})`);
  }
  console.log(`${cases.length - failed} dari ${cases.length} lulus`);
  process.exitCode = failed ? 1 : 0;
}

main();
