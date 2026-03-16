# Panduan Struktur Repositori (Project Structure)

Untuk mengelola sistem yang kompleks yang mencakup Smart Contract, Backend, Frontend, dan AI, kita menggunakan arsitektur **Monorepo**. Ini berarti seluruh kode berada dalam satu repositori Git, dengan pembagian folder tingkat atas (`root`) sebagai berikut:

```text
defivault/
├── apps/                        # Folder utama untuk aplikasi klien & server
│   ├── web/                     # Frontend Next.js (DApp)
│   ├── api/                     # Backend Rust Server (Actix-Web)
│   └── ml-service/              # Worker Python untuk Prediksi AI
│
├── packages/                    # Modul/Pustaka yang di-share antar aplikasi
│   ├── contracts/               # Solidity Smart Contracts (Foundry project)
│   ├── database/                # Skema DB SQL, Migrations, Tipe Data
│   └── shared-types/            # Tipe TypeScript/Rust yang digunakan bersama
│
├── docs/                        # Dokumentasi Proyek (Markdown)
│   ├── architecture/            # Dokumen arsitektur, tech stack, PRD
│   ├── product/                 # Dokumen kebutuhan bisnis
│   ├── security/                # Panduan keamanan sistem
│   ├── setup/                   # Panduan instalasi lokal
│   └── workflow/                # Pedoman CI/CD & Kontribusi
│
├── .github/                     # Konfigurasi GitHub
│   ├── workflows/               # File Actions (.yml) untuk CI/CD
│   └── pull_request_template.md # Template standar saat membuat PR
│
├── README.md                    # Halaman depan / Peta repositori
└── turbo.json / package.json    # Konfigurasi Monorepo (misal: Turborepo)
```

## Penjelasan Per Komponen Utama

### 1. `apps/web/` (Frontend)
Area ini hanya berisi kode presentasi UI/UX. Semua panggilan (fetch) data ditujukan ke `apps/api/` atau langsung ke blockchain via Web3 Provider. Struktur di dalamnya mengikuti konvensi Next.js `app/` router tradisional.

### 2. `apps/api/` (Backend RPC & Indexer)
Ditulis dalam Rust. Bertugas mendengarkan (indexing) event dari blockchain (menggunakan file `.abi` dari folder `packages/contracts`) dan melayani request HTTP dari `apps/web`. API dilarang mengimpor pustaka UI.

### 3. `packages/contracts/`
Hanya berisi *Smart Contract* murni dan *test script* Foundry. Proses kompilasi di sini akan menghasilkan file ABI (Application Binary Interface) yang akan diekspor dan digunakan oleh `apps/web` dan `apps/api`.

## Menjalankan Monorepo
Jika menggunakan alat manajemen monorepo (seperti Turborepo atau Yarn Workspaces), menjalankan *seluruh* aplikasi lokal cukup dengan satu perintah dari pangkal folder:
`npm run dev` atau `npx turbo run dev`
