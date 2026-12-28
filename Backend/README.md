# Liga Indonesia Backend

REST API berbasis Express.js, TypeScript, Prisma, dan PostgreSQL untuk aplikasi Flutter di folder `User`.

## Persyaratan

- Node.js 20+
- PostgreSQL 14+

## Menjalankan lokal

1. Masuk ke folder `Backend`, lalu jalankan `npm install`.
2. Salin `.env.example` menjadi `.env` dan sesuaikan `DATABASE_URL` serta `JWT_SECRET`.
3. Buat database PostgreSQL `liga_indonesia`.
4. Jalankan `npm run db:generate`, lalu `npm run db:deploy` untuk menerapkan migrasi yang tersedia.
5. Jalankan `npm run data:sync` untuk mengambil data dari situs resmi iLeague.
6. Jalankan `npm run dev`.

API tersedia di `http://localhost:3000`; `GET /health` memeriksa status server.

## Endpoint

Semua endpoint API menggunakan prefix `/api/v1`. Respons sukses dibungkus dalam `data`; endpoint koleksi berpaginasi juga mengembalikan `pagination`.

| Method | Path | Keterangan |
| --- | --- | --- |
| POST | `/auth/register` | Registrasi akun dan pembuatan tim fantasy awal |
| POST | `/auth/login` | Login dan penerbitan bearer token |
| POST | `/auth/admin/login` | Login khusus akun admin |
| GET | `/auth/me` | Profil pengguna (Bearer token) |
| GET | `/auth/admin/me` | Profil admin (Bearer token admin) |
| GET | `/competitions` | Daftar kompetisi |
| GET | `/clubs` | Daftar klub; dukung `search`, `competitionId`, `page`, `limit` |
| GET | `/clubs/:id` | Detail klub |
| GET | `/players` | Daftar pemain; dukung `search`, `clubId`, `position`, `page`, `limit` |
| GET | `/players/:id` | Detail pemain |
| GET | `/matches` | Jadwal/hasil; dukung `status`, `competitionId`, `date=YYYY-MM-DD`, `page`, `limit` |
| GET | `/standings` | Klasemen; dukung `competitionId` |
| GET | `/news` | Berita terpublikasi; dukung `category`, `search`, `page`, `limit` |
| GET | `/news/:id` | Detail berita terpublikasi |
| GET/PUT | `/fantasy/team` | Baca/simpan skuad pengguna (Bearer token) |
| GET/POST | `/fantasy/leagues` | Daftar/buat liga fantasy (Bearer token) |
| POST | `/fantasy/leagues/:id/join` | Bergabung ke liga, kirim `inviteCode` jika privat |

`position` memakai nilai `goalkeeper`, `defender`, `midfielder`, `forward`; `status` memakai `scheduled`, `live`, `finished`, `postponed`. Simpanan tim fantasy membatasi total 15 pemain, posisi 2/5/5/3, maksimal 3 pemain dari satu klub, dan budget 100.

Kategori berita: `liga1`, `liga2`, `national_team`, `transfer`. API hanya menampilkan artikel dengan `isPublished=true` dan `publishedAt` yang sudah tercapai. Buat dan publikasikan artikel melalui Prisma Studio atau alat administrasi.

Jika database sudah dimigrasikan sebelumnya, jalankan `npm run db:deploy` untuk menerapkan migrasi berita yang baru.

## Konfigurasi

- `DATABASE_URL`: URL koneksi PostgreSQL Prisma.
- `JWT_SECRET`: rahasia JWT minimal 32 karakter; gunakan nilai acak kuat untuk deployment.
- `JWT_EXPIRES_IN`: masa berlaku token (default `7d`).
- `CORS_ORIGINS`: origin yang dipisahkan koma. Nilai kosong mengizinkan semua origin (sesuaikan sebelum production).
- `PORT`, `NODE_ENV`: port server dan lingkungan.

Endpoint kompetisi, klub, jadwal/hasil, dan klasemen membaca database. Untuk mengisinya dari iLeague:

1. Pastikan `DATABASE_URL` sudah menunjuk ke database PostgreSQL.
2. Jalankan `npm run db:generate`, lalu `npm run db:deploy`.
3. Jalankan `npm run data:sync`. Script menemukan kompetisi BRI Super League terbaru dari homepage iLeague, lalu menyimpan klub, logo, klasemen, jadwal, dan hasil secara idempoten.

Sinkronisasi hanya mengambil halaman publik dari `https://www.ileague.id/`; API key atau layanan data lain tidak diperlukan. `ILEAGUE_COMPETITION_SLUG` bisa diatur secara opsional di `.env` untuk memilih slug kompetisi tertentu, misalnya `BRI_SUPER_LEAGUE_2026-27`. Untuk jadwal yang belum mencantumkan waktu, database menyimpan tanggal tanpa menampilkan waktu palsu.

Skuad pemain dan berita tidak diimpor: halaman iLeague yang tersedia tidak memberikan posisi pemain secara konsisten, sedangkan aplikasi memerlukannya untuk fitur fantasy. Posisi tidak ditebak. Sinkronisasi memerlukan koneksi internet serta database yang dapat diakses.

## Akun admin

Akun publik dari `/auth/register` selalu memiliki peran `USER`; endpoint registrasi tidak menerima atau mengatur peran admin. Terapkan perubahan skema dengan `npm run db:migrate -- --name admin_role`. Isi `ADMIN_EMAIL`, `ADMIN_NAME` (opsional), dan `ADMIN_PASSWORD` (minimal 12 karakter, maksimum 72) di file `.env` lokal, lalu jalankan `npm run admin:create` untuk membuat atau mempromosikan akun admin. `.env` sudah diabaikan Git; jangan commit atau membagikan file tersebut.

Login admin menggunakan `POST /api/v1/auth/admin/login` dengan body `{"email":"...","password":"..."}`. Token yang dikembalikan memuat role dan digunakan sebagai `Authorization: Bearer <token>` untuk `GET /api/v1/auth/admin/me`. Kredensial yang salah maupun akun non-admin sama-sama menerima respons `401`.
