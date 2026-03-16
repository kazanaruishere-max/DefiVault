# DeFiVault: Smart Contract Security Guide

## 1. Core Principles
*   **Defense in Depth:** Jangan bergantung pada satu lapis keamanan. Kombinasikan *modifiers*, *require statements*, dan arsitektur yang aman.
*   **Checks-Effects-Interactions (CEI):** Pola wajib untuk mencegah *Reentrancy*.
    *   **Checks:** Verifikasi kondisi (misal: `require(balance >= amount)`).
    *   **Effects:** Update state internal (misal: `balance -= amount`).
    *   **Interactions:** Panggil *external contract* (misal: `token.transfer()`).
*   **Fail Safe:** Sediakan mekanisme *pause* (Circuit Breaker) pada kontrak jika terdeteksi anomali.

## 2. Pencegahan Kerentanan Kritis

### A. Reentrancy
*   Selalu gunakan `ReentrancyGuard` dari OpenZeppelin (`nonReentrant` modifier) pada fungsi `deposit`, `withdraw`, `harvest`, dan fungsi lain yang memindahkan aset.
*   Terapkan pola CEI secara ketat.

### B. Flash Loan & Oracle Manipulation
*   **Jangan gunakan spot price dari single DEX (misal: Uniswap V2 reserve) untuk kalkulasi nilai TVL atau share price.**
*   Gunakan **Chainlink Price Feeds** sebagai sumber kebenaran utama.
*   Sebagai *fallback*, gunakan **TWAP (Time-Weighted Average Price)** dari Uniswap V3 dengan interval minimal 30 menit.

### C. Integer Overflow / Underflow
*   Gunakan Solidity versi `^0.8.20`. Versi `>= 0.8.0` secara otomatis melakukan *checking* terhadap *overflow/underflow* dan akan *revert* jika terjadi.

### D. Frontrunning & Sandwich Attacks (Slippage)
*   Pada interaksi dengan DEX (Router), selalu sediakan parameter `minAmountOut` (Slippage Tolerance) yang masuk akal (misal: 0.5% - 1%).
*   Jangan pernah menggunakan `amountOutMinimum = 0` di *production*.

## 3. Automated Security Testing (Zero-Cost)

### A. Static Analysis dengan Slither
Slither menganalisis *source code* Solidity tanpa mengeksekusinya untuk mencari *anti-patterns* dan celah umum.
*   **Integrasi:** Tambahkan ke GitHub Actions.
*   **Command:** `slither . --exclude-dependencies`

### B. Fuzzing dengan Foundry (Forge)
Fuzzing mencoba memecahkan kontrak Anda dengan memberikan ribuan input acak.
*   **Setup:** Tulis test case di Solidity menggunakan framework Foundry.
*   **Contoh:** Uji fungsi `deposit(uint256 amount)` dengan `amount` dari `0` hingga `type(uint256).max`.
*   **Invariant Testing:** Pastikan kondisi dasar selalu bernilai benar (misal: `Total Assets >= Total Supply * PricePerShare`).

### C. Symbolic Execution dengan Mythril
Mencari *under/overflows*, *reentrancy*, dan celah logika dengan mengeksplorasi semua kemungkinan jalur eksekusi.
*   **Catatan:** Waktu eksekusi lama, cocok dijalankan pada *nightly build* atau sebelum rilis.

## 4. Deployment & Upgradeability
*   Gunakan pola **UUPS (Universal Upgradeable Proxy Standard)** untuk fleksibilitas *patching bug* tanpa memindahkan likuiditas.
*   Lindungi fungsi `upgradeTo` dengan *Access Control* yang ketat (Timelock Controller + MultiSig Wallet).
*   Gunakan *deterministic deployment* (`CREATE2`) menggunakan *factory*.
