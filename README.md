# Joint Savings Tracker 🏡💰
A high-fidelity, real-world, production-ready joint savings application for couples. Built with React, TypeScript, Tailwind CSS (v4), and Supabase as a Backend-as-a-Service.

Designed with a digital banking dark glassmorphism aesthetic, featuring animated financial statistics, member contribution canvas charts, savings calendars, daily streaks, unlocked medals/badges, and full real-time database sync out-of-the-box!

---

## 🚀 Fitur Utama
* **Fintech Dashboard**: Balance metrics, percentage progress bars, dynamic contribution rings.
* **Smart ETA**: Projections of days/weeks remaining based on historical savings speed.
* **Canvas Contribution Chart**: An elegant custom HTML5 canvas rendering engine, 100% free of charting library dependencies.
* **Savings Calendar**: Light-up calendar days that map out active deposit schedules.
* **Achievements & Badges**: Gamified milestones like "Langkah Awal", "Penabung Konsisten", and "Setengah Jalan".
* **Daily Saving Streak**: High-fidelity glowing flame tracking system.
* **CSV Data Portability**: Export/Import records as `.csv` spreadsheets.
* **PDF Financial Mutasi Report**: Print and save beautiful financial records via browser media queries.
* **Supabase Live Sync**: Real-time subscriptions for instant sync across devices.
* **Pre-baked Sandbox Demo Mode**: Automatically works locally if Supabase keys are absent, making preview sandbox immediately operational!

---

## 🛠️ Panduan Penyusunan & Deployment

### 1. Cara Membuat Project Supabase
1. Buka [Supabase Dashboard](https://supabase.com) dan login/register menggunakan akun GitHub Anda.
2. Klik **New Project** di halaman utama dashboard Anda.
3. Pilih organisasi Anda, masukkan nama project (contoh: `Joint Savings Tracker`), buat kata sandi database yang kuat, dan pilih region terdekat (misalnya: `Singapore - ap-southeast-1`).
4. Klik **Create New Project**. Tunggu beberapa menit hingga database provision selesai.

### 2. Cara Menjalankan SQL di Supabase
1. Buka file `/supabase/database.sql` di repositori Anda. Salin (copy) seluruh teks di dalamnya.
2. Di dashboard project Supabase Anda, cari menu **SQL Editor** pada navigasi sebelah kiri (ikon terminal dengan tulisan `SQL`).
3. Klik **New Query** (atau tanda plus `+`) untuk membuka tab query baru.
4. Tempel (paste) kode SQL yang telah disalin sebelumnya ke editor query.
5. Klik **Run** (atau tekan tombol `Ctrl + Enter` / `Cmd + Enter`).
6. Periksa bagian output log di bawahnya; pastikan status menampilkan pesan sukses pembuatan tabel, indeks, trigger, dan kebijakan keamanan RLS.

### 3. Cara Mengatur Environment Variables
Di root project Anda terdapat file `.env.example`. Silakan isi variabel ini di panel Netlify atau file `.env` lokal Anda:

```env
# Alamat URL Server Supabase Anda (Dapatkan dari Project Settings > API)
VITE_SUPABASE_URL="https://your-supabase-project.supabase.co"

# Token Kunci Anonim Publik Supabase Anda (Dapatkan dari Project Settings > API)
VITE_SUPABASE_ANON_KEY="your-anon-public-key"
```

Untuk memperoleh nilai ini dari Supabase:
1. Masuk ke project Supabase Anda, pilih menu **Project Settings** (ikon gerigi roda di sudut kiri bawah).
2. Pilih submenu **API**.
3. Di bagian **Project API keys**, salin nilai `Project URL` ke `VITE_SUPABASE_URL` dan salin nilai `anon public` ke `VITE_SUPABASE_ANON_KEY`.

---

### 4. Cara Menghubungkan & Deploy ke Netlify
Aplikasi ini sudah dikonfigurasi menggunakan `/netlify.toml` agar dapat langsung dideteksi oleh Netlify tanpa konfigurasi tambahan.

#### Langkah Deploy Lewat GitHub (Rekomendasi):
1. Buat repositori baru di akun **GitHub** Anda dan unggah seluruh file source code ini.
2. Buka dashboard [Netlify](https://www.netlify.com) dan lakukan login/register.
3. Klik **Add new site** > **Import from Git**.
4. Pilih **GitHub** dan hubungkan akun Anda, lalu cari repositori aplikasi Joint Savings Anda.
5. Netlify secara otomatis mendeteksi pengaturan build:
   - **Build Command**: `npm run build`
   - **Publish Directory**: `dist`
6. Sebelum mengklik Deploy, cari tombol **Advanced build settings** atau pilih menu **Site configuration** > **Environment Variables**.
7. Masukkan kedua kunci variabel lingkungan di atas:
   - `VITE_SUPABASE_URL`
   - `VITE_SUPABASE_ANON_KEY`
8. Klik **Deploy site**. Aplikasi Anda akan aktif dan online dalam waktu di bawah 1 menit!

---

### 5. Cara Backup Database Supabase
Keamanan data finansial Anda adalah prioritas utama. Untuk membuat cadangan (backup) berkala:

#### Opsi Manual (Mudah):
1. Masuk ke project Supabase Anda.
2. Di menu navigasi sebelah kiri, buka **Database** (ikon silinder database).
3. Pilih submenu **Backups**.
4. Di bagian **Daily Backups**, Supabase secara otomatis mencadangkan database Anda setiap hari secara gratis (tersimpan selama 7 hari terakhir). Anda dapat mengklik tombol **Download** untuk mengunduh cadangan SQL fisik ke komputer Anda kapan saja.

#### Opsi Migrasi CLI (Bagi Developer):
Anda dapat mengunduh seluruh skema data fisik dan isinya menggunakan Supabase CLI di komputer lokal Anda:
```bash
# Login ke akun Supabase Anda lewat terminal
supabase login

# Jalankan dump schema dan data ke dalam file sql lokal
supabase db dump --project-ref <id_project_anda> -f backup_savings_db.sql
```
