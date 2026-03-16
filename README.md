# DeFiVault 🛡️💸

**Enterprise Web3 Cross-Chain Yield Aggregator**

DeFiVault adalah agregator *yield* cerdas yang melacak, memanen, dan menginvestasikan ulang aset kripto Anda secara otomatis lintas jaringan (Ethereum, Polygon, Arbitrum) untuk APY maksimal dengan biaya transaksi minimal (hingga Rp 0 berkat Testnet/Free Tier arsitektur).

## 📚 Dokumentasi Proyek (End-to-End Workflow)

Proyek ini terstruktur sedemikian rupa agar seluruh tim (Frontend, Backend, Smart Contract, DevOps) dapat bekerja secara harmonis. Silakan baca dokumentasi berikut secara berurutan untuk memahami siklus penuh proyek:

### 1. Product & Architecture (Apa yang kita bangun)
*   [Product Requirements Document (PRD)](./docs/product/PRD.md) - *Visi, Fitur MVP, dan KPI.*
*   [Web3 Architecture Overview](./docs/architecture/DeFiVault-Web3-Architecture.md) - *Ringkasan Sistem dan inovasi utama.*
*   [System Design Document](./docs/architecture/DESIGN_DOC.md) - *Diagram arsitektur sistem dan database.*
*   [Tech Stack Reference](./docs/architecture/TECH_STACK.md) - *Daftar pustaka, bahasa, dan SaaS gratis yang digunakan.*
*   [Project Structure](./docs/architecture/PROJECT_STRUCTURE.md) - *Panduan struktur folder di dalam repositori.*

### 2. Development Setup & Rules (Bagaimana cara kita bekerja)
*   [Local Development Setup (SETUP)](./docs/setup/LOCAL_DEV_ENV.md) - **Mulai dari sini!** *Cara menginstal proyek di laptop Anda.*
*   [CI/CD & Git Workflow](./docs/workflow/WORKFLOW-CICD.md) - *Aturan Push, Git Branching, dan otomatisasi deployment GitHub Actions.*
*   [Contributing Guide](./docs/workflow/CONTRIBUTING.md) - *Langkah-langkah baku dari mengambil tiket (Issue) hingga membuat PR.*

### 3. Security Hardening (Bagaimana menjaga keamanan dana)
*   [Smart Contract Security](./docs/security/SECURITY-SmartContracts.md) - *Mitigasi Reentrancy, Flash Loans.*
*   [Backend Security](./docs/security/SECURITY-Backend.md) - *Proteksi SQLi, Rate Limiting.*
*   [Frontend Security](./docs/security/SECURITY-Frontend.md) - *Pencegahan XSS, CSP Headers.*
*   [Workflow Security Automation](./docs/security/DeFiVault-Security-Workflow-Guide.md) - *Integrasi scanner dan perlindungan ekstra.*

---

## 🛠️ Tech Stack Utuma
*   **Smart Contracts:** Solidity, Foundry (Forge/Cast), OpenZeppelin
*   **Backend & Indexer:** Rust, Actix-Web, ethers-rs, SQLx
*   **Frontend (DApp):** Next.js 15, React, wagmi, viem, TailwindCSS
*   **Analytics:** Python, Scikit-Learn
*   **Database:** Supabase (PostgreSQL), Upstash (Redis)

---
*Built with ❤️ for Web3 Mass Adoption.*
