# Technology Stack Reference - DeFiVault

Dokumen ini merinci teknologi, alat, kerangka kerja (frameworks), dan layanan SaaS yang dipilih untuk membangun proyek DeFiVault. Pilihan teknologi ini difokuskan pada tiga pilar: **Performa Tingkat Enterprise**, **Keamanan Maksimal**, dan **Biaya Infrastruktur Rp 0 (Free Tier/Testnet)**.

## 1. Smart Contract & Blockchain Layer (Web3)

Teknologi ini menangani logika keuangan on-chain, penyimpanan dana, dan eksekusi lintas-jaringan (cross-chain).

| Kategori | Teknologi/Layanan | Alasan Penggunaan | Opsi Biaya (Rp 0) |
| :--- | :--- | :--- | :--- |
| **Basa Pemrograman** | Solidity (`^0.8.20`) | Standar industri untuk kontrak pintar EVM (Ethereum Virtual Machine). | Open Source |
| **Framework Developer**| Foundry (Forge/Cast)| Cepat (ditulis dengan Rust), testing menggunakan Solidity (bukan JS/TS), *built-in Fuzzing*. | Open Source |
| **Standar Kontrak** | OpenZeppelin | *Library* kode kontrak yang diaudit dengan ketat (ERC20, ERC4626 Vaults, UUPS Proxy). | Open Source |
| **RPC/Node Provider** | LlamaRPC / Alchemy / Infura | Menghubungkan DApp ke jaringan blockchain. | ✅ Free Tier yang sangat murah hati |
| **Oracle Harga** | Chainlink Price Feeds | Sumber data harga aset terdesentralisasi anti-manipulasi. | Gratis di Testnet jaringan |
| **Jaringan Target** | Ethereum (Sepolia), Polygon (Amoy), Arbitrum (Sepolia) | Menggunakan Testnet untuk testing nol-rupiah sebelum rilis ke Mainnet. | ✅ Testnet Gas Gratis |

## 2. Backend & Indexing Layer (High-Performance Server)

Menyajikan data yang ditarik dari blockchain (on-chain) ke frontend dengan waktu respon (*latency*) di bawah 100ms.

| Kategori | Teknologi/Layanan | Alasan Penggunaan | Opsi Biaya (Rp 0) |
| :--- | :--- | :--- | :--- |
| **Basa Pemrograman** | Rust | Kebal serangan memori (Memory Safe), kecepatan setara C++, pemakaian RAM/CPU sangat mungil (cocok untuk Free Tier). | Open Source |
| **Web Framework** | Actix-Web | Framework API paling tangguh dan cepat di ekosistem Rust. | Open Source |
| **Web3 Library** | `ethers-rs` (Atau `alloy`) | Library interaksi Ethereum/EVM untuk Rust (Blockchain Indexer). | Open Source |
| **ORM / SQL Builder** | `sqlx` (Rust) | Mengecek kesalahan *query SQL* saat di-compile (*compile-time checked*) + perlindungan langsung dari *SQL Injection*. | Open Source |
| **Database (Relasional)**| Supabase (PostgreSQL) | Solusi Backend-as-a-Service (BaaS) *open-source*. Kuat, skala mudah. | ✅ Free Tier 500MB DB Size |
| **Cache (In-Memory)** | Upstash (Redis) | Database kilat Serverless untuk menyimpan sementara data API yang sering diakses (seperti *APY Rate*). | ✅ Free Tier 10K request/hari |
| **Hosting (Server)** | Render / Fly.io / Railway | Penyedia Platform-as-a-Service untuk me-deploy aplikasi Docker Rust secara gratis. | ✅ Free Tier (Instances kecil) |

## 3. Frontend Layer (User Interface & Experience)

Tempat pengguna berinteraksi (DApp interface). Berfokus pada desain "Premium & Memukau", cepat dimuat (SEO Web Vitals), dan kebal kerentanan web.

| Kategori | Teknologi/Layanan | Alasan Penggunaan | Opsi Biaya (Rp 0) |
| :--- | :--- | :--- | :--- |
| **Basis / Framework** | Next.js 15 (App Router)| *React Framework* modern yang menyediakan *Server-Side Rendering (SSR)* dan SEO yang siap (*out of the box*). | Open Source |
| **Library Web3 Koneksi**| `wagmi` + `viem` | Pengelolaan status (*hooks*) interaksi blockchain yang jauh lebih ringan dan modern ketimbang `ethers.js` murni. | Open Source |
| **Koneksi Wallet** | RainbowKit | Antarmuka popup pemilihan Wallet Web3 termudah, menawan, dan bisa dikustomisasi (MetaMask, WalletConnect). | Open Source |
| **Styling/UI** | Tailwind CSS v4 / Vanilla CSS | Responsif luar biasa, mudah dimaintain. Digabung dengan aset SVG kustom. | Open Source |
| **Komponen UI** | Radix UI / Shadcn UI | Komponen minim tampilan dasar namun 100% *accessible* (A11y), memudahkan desain antarmuka *glassemorphism*. | Open Source |
| **State Management** | React Query (TanStack) | Mengambil asinkron dari API, otomatis me-refresh data bila di latar belakang. | Open Source |
| **Hosting Website** | Vercel | Pembuat Next.js (optimasi 100% sempurna). Git push otomatis men-deploy web secara instan. | ✅ Hobby/Free Tier Gratis |

## 4. Analytics & Machine Learning Layer (Data Science)

Mengelola prediksi tren persentase *yield* dan menganalisis kode *smart contract* untuk menyingkirkan *rug pull*.

| Kategori | Teknologi/Layanan | Alasan Penggunaan | Opsi Biaya (Rp 0) |
| :--- | :--- | :--- | :--- |
| **Basa Pemrograman** | Python 3 | Pilihan nomor #1 untuk data sciencce dan machine learning. | Open Source |
| **Framework AI/ML** | TensorFlow / PyTorch + Scikit-Learn | Melatih *Time-Series Forecasting Model* (misal: LSTM) untuk tren arah APY. | Open Source |
| **Pustaka Data** | Pandas, NumPy | Manipulasi data historis log APY dari Supabase. | Open Source |

## 5. Security & DevOps/Workflow (Otomatisasi)

Alat pendukung otomasi, audit (testing), dan pelaporan (Monitoring).

| Kategori | Teknologi/Layanan | Alasan Penggunaan | Opsi Biaya (Rp 0) |
| :--- | :--- | :--- | :--- |
| **CI/CD Pipeline** | GitHub Actions | Mengotomatiskan eksekusi Unit Test, Linting, dan Deployment langsung dari repositori. | ✅ Gratis (Repo Publik) |
| **Static Analyzer Code**| Slither (Solidity) | Alat audit kode gratis standar industri dari Trail of Bits. | Open Source / Free |
| **Desentralisasi File** | Pinata (IPFS) | Upload file berukuran besar/aset (jika NFT/File statis) terdesentralisasi. | ✅ Free Tier 1GB Storage |
