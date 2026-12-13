# Menjalankan SIMASU dengan Docker Compose (PostgreSQL)

Gunakan Docker dengan Linux containers dan Compose. Pastikan port lokal `80` dan `5001` tersedia.

Clone kedua repositori dari direktori yang sama.

```sh
git clone https://github.com/bntngridp/simasu-fe.git
git clone https://github.com/bntngridp/simasu-be.git
cd simasu-fe/docker
cp .env.example .env
```

Isi `.env` dengan `APP_KEY` Laravel, `JWT_SECRET_KEY` backend, dan `POSTGRES_PASSWORD` database. Buat nilai acak dengan perintah berikut dan simpan secara lokal.

```sh
printf 'base64:%s\n' "$(openssl rand -base64 32)"
openssl rand -hex 32
openssl rand -hex 24
```

Untuk membuat admin demo pada database baru, isi `SEED_ADMIN_EMAIL` dan `SEED_ADMIN_PASSWORD`, lalu atur `SEED_ADMIN_ENABLED=true`. Password minimal 12 karakter dan maksimal 72 byte. Setelah login pertama berhasil, atur `SEED_ADMIN_ENABLED=false`, kosongkan password di `.env`, dan jalankan kembali Compose agar konfigurasi baru diterapkan. Akun admin tetap tersimpan di volume PostgreSQL.

```sh
docker compose config --quiet
docker compose up -d --build --wait
docker compose ps
```

| Layanan | Akses lokal |
|---|---|
| Frontend | `http://localhost` |
| Frontend health check | `http://localhost/up` |
| Backend Swagger | `http://localhost:5001/docs` |
| Database PostgreSQL | Internal jaringan Compose (`postgres:5432`) |

Frontend mengakses API melalui `http://backend:5001` dan kedua aplikasi terhubung ke service `postgres:5432` pada jaringan Compose. Data database tersimpan di volume `postgres_data` (`/var/lib/postgresql/data`) dan file unggahan backend berada di volume `backend_data` (`/data/uploads`). Jalankan `docker compose down` untuk menghentikan aplikasi sambil mempertahankan volume.

## Image PostgreSQL di Docker Hub

GitHub Actions membangun `docker/postgres/Dockerfile` untuk Linux AMD64 dan ARM64, lalu memublikasikan `bntngridp/simasu-db` dari branch `main`. Compose memakai tag `16-alpine` secara default. Untuk memakai build tertentu, atur `POSTGRES_IMAGE` di `.env` ke `bntngridp/simasu-db:sha-<commit>` dari hasil workflow. Kredensial PostgreSQL diberikan melalui environment saat container dijalankan.
