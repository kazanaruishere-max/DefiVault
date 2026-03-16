# System Design Document - DeFiVault

## 1. Introduction
Dokumen ini merinci arsitektur perangkat lunak DeFiVault, sebuah aplikasi web terdesentralisasi (dApp) agregator *yield* lintas jaringan. Dokumen mencakup pola desain, arsitektur komponen, lapisan penyimpanan data, dan diagram aliran data.

## 2. Architecture Overview
DeFiVault mengadopsi arsitektur 4-lapisan (*4-tier architecture*):
1.  **Frontend (Presentation Layer):** Antarmuka pengguna (UI/UX) untuk berinteraksi dengan kontrak pintar.
2.  **Backend (API & Indexing Layer):** Server perantara berkinerja tinggi untuk memberikan data agregasi dengan cepat.
3.  **Analytics & ML Layer:** Modul *background worker* terpisah (Python) untuk kalkulasi harga berat dan *Machine Learning*.
4.  **Blockchain (Smart Contract Layer):** Lapisan dasar kebenaran (*Source of Truth*) yang tersebar di multi-jaringan.

## 3. High-Level Component Diagram

```mermaid
graph TD;
    Client[Web Browser/Mobile] <-->|HTTPS/WSS| Frontend[Next.js App];
    Frontend <-->|JSON-RPC| Backend[Actix-Web Rust Server];
    Frontend <-->|Web3 Provider| Blockchain[EVM Blockchains];

    Backend -->|Read/Write| DB[(Supabase PostgreSQL)];
    Backend -->|Cache| Cache[(Upstash Redis)];
    Backend <-->|RPC Events| Indexer[Rust Blockchain Indexer];
    
    Indexer -->|Query| Blockchain;
    
    ML[Python ML/Analytics Service] -->|Predict/Analyze| DB;
    ML -->|Fetch Price| Oracle[Cross-Chain Oracle];
    Oracle -->|Chainlink/Pyth| Blockchain;
    
    Blockchain <--> ExternalDeFi[Aave/Compound/Uniswap];
```

## 4. Component Details

### 4.1 Frontend Layer
*   **Framework:** Next.js 15 (React) dengan App Router untuk *rendering* optimal (SSR/SSG).
*   **Web3 Integration:** 
    *   `wagmi` + `viem`: Untuk interaksi langsung baca/tulis ke *Smart Contract*.
    *   `RainbowKit`: Antarmuka koneksi dompet instan (Mendukung MetaMask, WalletConnect, Coinbase Wallet).
*   **State Management:** React Query (`@tanstack/react-query`) mengatur penarikan data asinkron dari API Backend dan caching UI otomatis.
*   **Styling:** Tailwind CSS (Atau desain kustom sesuai estetika *premium/glassmorphism*).

### 4.2 Backend Layer (Rust)
*   **Web Framework:** Actix-Web (Sangat cepat dan irit memori).
*   **ORM / Database Access:** `sqlx` (Cek kueri SQL saat kompilasi).
*   **Tugas Utama:** 
    *   Menyediakan API `/vaults` untuk menampilkan daftar *pool* ke *frontend*.
    *   Menyediakan `/positions` untuk melihat portofolio historis pengguna.
*   **Blockchain Indexer:** *Microservice* internal menggunakan `ethers-rs` (atau `alloy`) yang mendengarkan *event logs* di *blockchain* secara *real-time* dan menyimpannya ke *database* relasional.

### 4.3 Analytics & ML Layer (Python)
*   **Framework:** FastAPI atau *cron script* pekerja latar belakang (*background workers*).
*   **Machine Learning (AI):** TensorFlow/PyTorch dengan integrasi *Scikit-Learn*.
*   **Tugas:**
    *   *Time-series forecasting (LSTM):* Memprediksi kejatuhan/kenaikan APY (*yield*).
    *   *Rug Pull Detection:* Mendeteksi kode penipuan dalam kontrak protokol target.
    *   Menyimpan hasil ke Supabase agar API Actix-Web dapat menyajikannya dengan cepat ke pelanggan.

### 4.4 Smart Contract Layer (Solidity)
*   **Pola Desain Vault:** Implementasi ERC-4626 Tokenized Vault Standard (standar industri emas untuk *yield bearing tokens*).
*   **Arsitektur Upgrade:** UUPS (Universal Upgradeable Proxy Standard).
*   **Modularitas:** Memisahkan kontrak inti (`DeFiVault.sol`) dari strategi pemanenan (`StrategyAaveV3.sol`). Ini memungkinkan menambahkan strategi investasi baru tanpa mengubah kontrak penyimpanan dana utama.

## 5. Data Flow: Deposit Action
1.  **User (Frontend):** Menekan tombol "Deposit 100 USDC".
2.  **Wallet (Metamask):** Meminta *Approval* (izin transaksi jaringan) dan tanda tangan pengguna.
3.  **Blockchain:** Transaksi dikirim dan divalidasi oleh penambang.
4.  **Indexer (Backend):** Mendeteksi log `Event Deposit(User, 100)`.
5.  **Database:** Indexer menambahkan catatan deposit 100 USDC tersebut ke tabel `user_positions` di Supabase.
6.  **Frontend:** UI secara reaktif ter-update (melalui Websocket/Polling) menampilkan saldo baru pengguna.

## 6. Database Schema Design (Supabase)
Tabel-tabel kunci (*key tables*):
*   `Vaults`: `(id, contract_address, chain_id, name, current_tvl, current_apy)`
*   `UserPositions`: `(id, wallet_address, vault_id, shares_balance, underlying_balance)`
*   `YieldHistory`: `(id, vault_id, timestamp, recorded_apy)`
*   `RiskAssessments`: `(id, protocol_name, risk_score, ml_confidence_level)`
