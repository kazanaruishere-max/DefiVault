# DeFiVault: Backend (Rust/Actix-Web) Security Guide

Backend Rust bertindak sebagai jembatan antara Frontend, Database, dan Blockchain (Indexer). Keamanannya sama pentingnya dengan Smart Contract.

## 1. Memory Safety & Concurrency
*   **Rust Ownership Model:** Rust secara desain mencegah serangan berbasis memori seperti *buffer overflow*, *use-after-free*, dan *data races*.
*   **Unsafe Code:** Hindari penggunaan blok `unsafe` sebisa mungkin. Jika terpaksa (misal: *FFI* atau *hardware optimization*), audit blok tersebut dengan sangat ketat.
*   **Deadlocks:** Hati-hati saat menggunakan `Mutex` atau `RwLock` dari `std::sync` di dalam konteks *async* (Actix-Web). Lebih baik gunakan struktur data dari `tokio::sync` untuk menghindari *thread blocking*.

## 2. Database Security (Supabase/PostgreSQL)

### A. Mencegah SQL Injection
*   Gunakan **SQLx Macros** (`query!`, `query_as!`). Macro ini melakukan verifikasi sintaks SQL saat *compile-time* dan selalu menggunakan **Parameterized Queries** saat *runtime*.
*   Jangan pernah membangun *query string* menggunakan interpolasi (`format!`) jika mengandung input dari eksekusi user.

### B. Data Exposure
*   Jangan mengekspos ID internal database (seperti *auto-incrementing integer / SERIAL*). Gunakan **UUIDv4** untuk *public-facing routes*.
*   Enkripsi data sensitif (jika ada) di level aplikasi *sebelum* disimpan ke database (Encryption at Rest).

## 3. Network & API Security

### A. Rate Limiting (Anti-DoS / Brute Force)
*   Implementasikan middleware `actix-governor`.
*   Terapkan *limit* ketat pada rute publik yang memakan resource tinggi (misal: `/simulate` atau rute yang melakukan *RPC call* ke node blockchain).
*   Gunakan *Upstash Redis* untuk state *rate limiter* jika backend di-deploy *multi-instance*.

### B. Payload Validation
*   Jangan percaya input klien (*Zero Trust*).
*   Gunakan crate `validator` untuk memastikan JSON payload sesuai skema (panjang string, batasan angka, format alamat Ethereum).
*   Kombinasikan dengan Actix-Web `web::Json<T>` extractor yang secara otomatis akan menolak JSON yang tidak *well-formed*.

### C. Error Handling
*   Jangan pernah membocorkan detail *error* internal (seperti *stack trace* atau pesan *error* SQL) ke dalam respon HTTP.
*   Gunakan *custom error handler* di Actix-Web yang mengembalikan respon JSON standar (misal: `{"error": "Internal Server Error"}`) dan melakukan *logging error* asli ke server secara internal (misal menggunakan crate `tracing`).

## 4. Blockchain RPC Security
*   **Provider Fallback:** Jangan bergantung pada satu penyedia RPC (misal: hanya LlamaRPC). Buat sistem *fallback* URL (seperti Alchemy atau Infura *Free Tier*) jika URL utama *down* atau terkena *rate limit*.
*   **Key Management:** Jangan simpan *private key* untuk transaksi *admin/keeper* di dalam *source code* lokal atau di `.env` yang tidak terkelola. Gunakan layanan *Secret Manager* dari platform hosting.
