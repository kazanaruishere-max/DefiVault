# Panduan Setup Pengembangan Lokal (Local Dev Env)

Dokumen ini memandu *developer* baru untuk menyiapkan dan menjalankan proyek DeFiVault di laptop / komputer lokal mereka sebelum mulai menulis kode.

## 1. Prasyarat Sistem (Prerequisites)
Pastikan alat-alat berikut telah terinstal dan berada di `PATH` sistem Anda:
*   [Git](https://git-scm.com/)
*   [Node.js](https://nodejs.org/) (Versi 20+ LTS) & package manager `npm`/`pnpm`
*   [Rust & Cargo](https://rustup.rs/) (Versi *stable* terbaru)
*   [Foundry](https://getfoundry.sh/) (Toolkit untuk Solidity: `forge`, `cast`, `anvil`)
*   [Python 3.10+](https://www.python.org/) & `pip` (Khusus staf ML)
*   [Docker Desktop](https://www.docker.com/) (Untuk meruning database Supabase dan Redis di lokal)

## 2. Kloning Repositori
```bash
git clone https://github.com/YourOrg/DeFiVault.git
cd DeFiVault
```

## 3. Setup Lingkungan per Bagian

### A. Infrastruktur (Database & Cache Lokal)
Alih-alih menyambung ke platform Cloud Production, gunakan Docker untuk menjalankan Supabase (PostgreSQL) dan Redis versi lokal.

1. Buka terminal baru dan jalankan Docker Compose (disediakan di `docker-compose.yml` nantinya):
   ```bash
   docker-compose up -d
   ```
2. Pastikan database berjalan di `localhost:5432` dan Redis di `localhost:6379`.

### B. Smart Contracts (`packages/contracts`)
1. Masuk ke direktori kontrak:
   ```bash
   cd packages/contracts
   ```
2. Instal pustaka Solidity (OpenZeppelin dll):
   ```bash
   forge install
   ```
3. Lakukan *build* dan pastikan tidak ada *error*:
   ```bash
   forge build
   ```

### C. Backend Rust Server (`apps/api`)
1. Buka terminal baru, masuk ke direktori *backend*:
   ```bash
   cd apps/api
   ```
2. Duplikat file `.env.example` ke `.env` dan sesuaikan URL Database Lokal & penyedia RPC Testnet gratis (misal RPC Sepolia dari Infura/Alchemy).
   ```bash
   cp .env.example .env
   ```
3. Lakukan Migrasi Database SQL:
   ```bash
   cargo sqlx database setup
   ```
4. Jalankan *server* dalam mode *watch* (misal pakai `cargo watch`):
   ```bash
   cargo run
   ```
   *API akan menyala di `http://localhost:8080`*

### D. Frontend Next.js (`apps/web`)
1. Buka terminal baru, dari direktori utama (root) install dependensi web:
   ```bash
   npm install
   ```
2. Masuk ke web folder:
   ```bash
   cd apps/web
   ```
3. Copy `.env.local.example` ke `.env.local`
4. Jalankan *frontend* server:
   ```bash
   npm run dev
   ```
   *DApp bisa diakses di browser pada `http://localhost:3000`*

## 4. Kesimpulan
Sekarang Anda memiliki DApp di port 3000, API server di port 8080, Smart Contract Environment yang siap pakai, serta Database lokal yang aman untuk diujicoba (sandboxed). Selamat berkontribusi! 🚀
