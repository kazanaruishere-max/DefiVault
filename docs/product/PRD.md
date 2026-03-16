# Product Requirements Document (PRD) - DeFiVault

## 1. Executive Summary
**DeFiVault** adalah platform agregator *yield* lintas-jaringan (cross-chain) kelas *Enterprise* yang dirancang untuk mengoptimalkan pengembalian (*return*) aset kripto pengguna secara otomatis dan aman, dengan biaya transaksi minimum. Visi utama produk ini adalah "Set it, forget it", memberikan kenyamanan berinvestasi DeFi tanpa pusing memantau grafik dan biaya gas.

## 2. Problem Statement
Pengguna DeFi saat ini menghadapi masalah:
1.  **Inefisiensi Waktu & Biaya:** Pemindahan dana (*vault switching*) manual memerlukan waktu pemantauan terus-menerus dan memakan biaya *gas* (fee jaringan) yang sangat mahal, terutama di jaringan Ethereum layer 1.
2.  **Impermanent Loss (IL):** Kerugian akibat fluktuasi harga aset di *liquidity pool* yang tidak disadari atau tidak terkelola dengan baik.
3.  **Kesempatan Hilang (Opportunity Cost):** Ketidakmampuan memindahkan dana ke jaringan lain (*cross-chain*) yang sedang menawarkan APY (Annual Percentage Yield) jauh lebih tinggi.
4.  **Risiko Keamanan:** Maraknya peretasan *smart contract* dan penipuan (*rug pull*) yang dapat menguras habis dana pengguna.

## 3. Goals & Objectives
*   **Business Goal:** Menarik Total Value Locked (TVL) signifikan dengan menawarkan *yield* 15-25% lebih tinggi dibandingkan protokol *single-chain* melalui optimasi lintas-jaringan.
*   **User Goal:** Memaksimalkan keuntungan (yield) pasif tanpa kerumitan teknis (zero maintenance), dengan kendali dana penuh di tangan pengguna (Non-Custodial).
*   **Technical Goal:** Membangun *backend* super cepat, *smart contract* yang kebal serangan, dan *frontend* yang responsif dengan infrastruktur Rp 0 (Free Tier/Testnet).

## 4. Target Audience
*   Investor Kripto Ritel (pemula hingga menengah) yang mencari penghasilan pasif.
*   *Yield Farmers* DeGens yang ingin mengotomatiskan strategi panen (harvest) harian mereka tanpa biaya gas berlebihan.
*   Pemegang *Stablecoin* (Institusi kecil/DAO) yang menginginkan imbal hasil stabil dan terhindar dari inflasi.

## 5. Core Features & Requirements

### 5.1 Auto-Compounding Vaults
*   **Deskripsi:** Sistem yang secara otomatis memanen (*harvest*) imbal hasil dari protokol pihak ketiga (misal: Aave, Compound) lalu menginvestasikan kembali (re-invest) pokok + bunga ke dalam *vault*.
*   **Requirement:** Pengelompokan transaksi (*batched transactions*) untuk membagi biaya *gas* (Gas-efficient auto-harvest).

### 5.2 Cross-Chain Yield Optimizer
*   **Deskripsi:** Algoritma yang mendeteksi APY tertinggi di berbagai blockchain (Ethereum, Polygon, Arbitrum, Optimism) dan memindahkan likuiditas *vault* menggunakan *bridge* secara mulus.
*   **Requirement:** Integrasi dengan protokol *bridge* handal (seperti Stargate atau LayerZero) dan oracle lintas jaringan (*Cross-Chain Oracle*).

### 5.3 Impermanent Loss (IL) Protection
*   **Deskripsi:** Fitur perlindungan modal dari kerugian fluktuasi harga token di Liquidity Pool (LP).
*   **Requirement:** Bot otomatis yang memonitor divergensi harga *real-time* via Chainlink Oracle dan memicu *auto-rebalancing* jika indikator IL melewati ambang batas 5%.

### 5.4 Smart Contract Security Scanner
*   **Deskripsi:** Sistem peringatan dini (*early warning system*) yang menganalisis keamanan protokol target sebelum dana disetorkan.
*   **Requirement:** Modul Machine Learning (Python) yang mendeteksi pola *rug pull*.

### 5.5 MEV Protection
*   **Deskripsi:** Perlindungan dari bot *arbitrage/sandwich attack* yang mencoba "menyela" transaksi pengguna.
*   **Requirement:** Mengarahkan transaksi *deposit/withdraw* pengguna lewat *private mempool relay* (seperti Flashbots).

## 6. Out of Scope (V1 / MVP)
Hal-hal berikut TIDAK akan dibangun pada fase pertama:
*   Penerbitan Token Tata Kelola (Governance Token: $VAULT) sendiri.
*   Fitur peminjaman kripto (Lending/Borrowing) mandiri (hanya sebagai agregator protokol yang sudah ada).
*   Perdagangan aset *Leverage* atau *Perpetual Futures*.

## 7. Metrik Sukses (KPIs)
*   **Metrik Bisnis:** Pertumbuhan TVL bulanan (MoM).
*   **Metrik Pengguna:** *Daily Active Wallets* (DAW) dan *Retention Rate*.
*   **Metrik Teknis:** Waktu aktif sistem (*Uptime* 99.9%), 0 insiden keamanan kritis, kecepatan *load time* UI < 2 detik.
