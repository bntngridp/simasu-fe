# Menjalankan SIMASU dengan Docker Compose

Gunakan Docker dengan Linux containers dan Compose. Pastikan port lokal `80` dan `5001` tersedia.

Clone kedua repositori pada branch `devops/uas-docker` dari direktori yang sama.

```sh
git clone --branch devops/uas-docker https://github.com/bntngridp/simasu-fe.git
git clone --branch devops/uas-docker https://github.com/bntngridp/simasu-be.git
cd simasu-fe/docker
cp .env.example .env
```

Isi `.env` dengan `APP_KEY` Laravel dan `JWT_SECRET_KEY` backend. Buat masing-masing kunci dengan perintah berikut dan simpan nilainya secara lokal.

```sh
printf 'base64:%s\n' "$(openssl rand -base64 32)"
openssl rand -hex 32
```

Untuk membuat admin demo pada database baru, isi `SEED_ADMIN_EMAIL` dan `SEED_ADMIN_PASSWORD`, lalu atur `SEED_ADMIN_ENABLED=true`. Password minimal 12 karakter dan maksimal 72 byte. Setelah login pertama berhasil, atur `SEED_ADMIN_ENABLED=false`, kosongkan password di `.env`, dan jalankan kembali Compose agar konfigurasi baru diterapkan. Akun admin tetap tersimpan di volume SQLite backend.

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

Frontend mengakses API melalui `http://backend:5001` di jaringan Compose. SQLite menyimpan data FE di `/data/database.sqlite` dan data BE di `/data/simasu.db`, pada volume masing-masing. File unggahan BE berada di `/data/uploads`. Jalankan `docker compose down` untuk menghentikan aplikasi dan mempertahankan volume.
