# DeFiVault: CI/CD Pipeline & GitHub Workflow Guide

Sistem CI/CD (Continuous Integration & Continuous Deployment) otomatis adalah lapis pertahanan pertama untuk menjaga kualitas kode dan efisiensi waktu developer. Kita akan memanfaatkan **GitHub Actions** (gratis untuk repositori publik dan ada *free tier* bulanan untuk privat).

## 1. Arsitektur CI/CD Repository Secara Umum

Disarankan menggunakan arsitektur *Monorepo* (misalnya di-manage dengan Turborepo atau workspaces yarn/npm) jika tim kecil, atau *Multi-repo* jika dibagi per-spesialisasi. Asumsi konfigurasi berikut berlaku secara modular.

## 2. CI Pipeline (Integration & Testing)

Pipeline ini akan berjalan secara otomatis **setiap kali** ada *Push* atau *Pull Request (PR)* ke *branch* `main` atau `develop`.

### A. Smart Contract CI (`.github/workflows/contracts.yml`)
1.  **Environment:** Linux (Ubuntu latest).
2.  **Dependencies:** Install Foundry/Hardhat.
3.  **Langkah-langkah:**
    *   `forge fmt --check` (Memastikan kode rapi).
    *   `forge build` (Memastikan kode dapat di-compile tanpa *error* sintaks).
    *   `forge test` (Menjalankan *Unit Tests* dan *Fuzzing Tests*).
    *   *Slither Analysis* (Menggunakan *action* khusus penyedia *security scan*).

### B. Backend Rust CI (`.github/workflows/backend.yml`)
1.  **Environment:** Linux (Ubuntu latest) dengan cache *Cargo registries* untuk mempercepat build.
2.  **Langkah-langkah:**
    *   `cargo fmt --all -- --check` (Cek format kode Rust).
    *   `cargo clippy --all-targets --all-features -- -D warnings` (Menjalankan *Linter* Clippy dan *fail* jika ada peringatan).
    *   `cargo test --all-features` (Menjalankan semua test Rust).

### C. Frontend Next.js CI (`.github/workflows/frontend.yml`)
1.  **Environment:** Linux (Ubuntu latest) dengan Node.js.
2.  **Langkah-langkah:**
    *   `npm ci` (Install dependensi dari *lock file* secara presisi).
    *   `npm run lint` (Menjalankan *ESLint*).
    *   `npm run format:check` (Menjalankan *Prettier*).
    *   `npm run type-check` (Menjalankan pengecekan TypeScript `tsc --noEmit`).
    *   `npm run build` (Mencoba *build* proyek Next.js memastikan tidak ada error saat kompilasi).

## 3. CD Pipeline (Deployment)

Pipeline ini berjalan **hanya jika** kode di-*merge* ke *branch* `main`.

### A. Deployment Frontend (Vercel)
*   **Pendekatan Optimal (Tanpa config Action rumit):** Hubungkan langsung Repositori GitHub Anda dengan Vercel Dashboard. Vercel memiliki integrasi otomatis yang luar biasa (*Zero-Cost* & *Zero-Config*).
*   **Fitur Bawaan Vercel:**
    *   **Preview Deployments:** Setiap PR akan otomatis mendapatkan URL sementara unik untuk ditinjau oleh QA/Tim sebelum PR di *merge*.
    *   **Production Deployment:** Setelah merge ke `main`, Vercel otomatis me-deploy versi terbaru ke domain utama (misal: *defivault.xyz*).

### B. Deployment Backend (Render / Railway / Fly.io - Free Tier)
*   Gunakan GitHub Actions untuk membangun Docker API image dan *push* ke Container Registry (seperti GitHub Packages/GHCR).
*   Gunakan webhook atau provider-specific GitHub Action untuk memerintahkan platform PaaS (Render/Fly.io) melakukan *pull* image terbaru dan *redeploy* service otomatis.

### C. Deployment Smart Contract
*   *Smart Contract* **TIDAK** di-deploy secara otomatis melalui CI/CD standar untuk rilis jaringan publik (Mainnet/Testnet). Ini berisiko tinggi (*private key mismanagement*).
*   Deployment kontrak harus melalui proses manual yang diaudit (menggunakan *dedicated deployer script* / Foundry scripting) yang ditandatangani oleh dompet MultiSig pengembang secara terpisah.

## 4. Efisiensi Workflow: Branching & Commits

*   **Trunk-based Development:** Semua developer bekerja di *feature branches* (misal: `feat/cross-chain-bridge`) yang pendek umurnya. Merge sering dilakukan ke branch utama (`main`). 
*   **Branch Protection Rule (GitHub):** Wajibkan PR sebelum merge ke `main`. Wajibkan semua *status checks* (CI Test, Linting) sukses sebelum tombol *Merge* bisa ditekan. Wajibkan minimal 1 *Approve* Review dari developer lain.
*   **Conventional Commits:** Gunakan prefix seperti `feat:`, `fix:`, `docs:`, `chore:`, `refactor:`. Hal ini memungkinkan generasi *Changelog* ototis. (Pertimbangkan untuk menggunakan tools seperti Husky dan *commitlint*).
