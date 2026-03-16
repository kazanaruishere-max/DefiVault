# DeFiVault: Frontend (Next.js) Security Guide

Frontend adalah pintu gerbang pengguna berinteraksi dengan Smart Contract. Kerentanan di sini dapat menyebabkan pengguna tertipu untuk menandatangani transaksi berbahaya (Phishing/Injections).

## 1. Mencegah Cross-Site Scripting (XSS)

*   **React Output Escaping:** React dan Next.js secara otomatis melakukan *escape* pada teks sebelum me-render DOM. Selalu gunakan sintaks `{variable}` standar.
*   **Bahaya `dangerouslySetInnerHTML`:** Hindari properti ini. Jika Anda HARUS me-render HTML dari sumber yang tidak dipercaya, Anda WAJIB mem-parsing dan mensanitasinya terlebih dahulu menggunakan library **DOMPurify**.
*   **Validasi Link:** Jika merender link eksternal (`a href`), pastikan URL diawali dengan `http://` atau `https://` untuk menghindari serangan *javascript: URL*.

## 2. Content Security Policy (CSP)

Implementasikan CSP Header di `next.config.js` untuk membatasi sumber yang diizinkan untuk memuat aset (Script, Gambar, API).

```javascript
// next.config.js
const cspHeader = `
    default-src 'self';
    script-src 'self' 'unsafe-eval' 'unsafe-inline'; // Sesuaikan untuk Web3 wallets
    style-src 'self' 'unsafe-inline';
    img-src 'self' blob: data: https://*.pinata.cloud;
    font-src 'self';
    object-src 'none';
    base-uri 'self';
    form-action 'self';
    frame-ancestors 'none';
    connect-src 'self' https://*.llamarpc.com https://api.defivault.xyz;
`;

module.exports = {
  async headers() {
    return [
      {
        source: '/(.*)',
        headers: [
          {
            key: 'Content-Security-Policy',
            value: cspHeader.replace(/\n/g, ''),
          },
        ],
      },
    ]
  },
}
```

## 3. Mencegah Cross-Site Request Forgery (CSRF)

*   Karena DApp berinteraksi langsung dengan dompet pengguna (MetaMask, dll) melalui mekanisme penandatanganan kriptografi (EIP-712 Signatures), CSRF tradisional kurang relevan untuk aksi *on-chain*.
*   Namun, jika ada fitur autentikasi berbasis sesi statis (misal API untuk preferensi user), gunakan mekanisme *CSRF tokens* atau pastikan cookie menggunakan atribut `SameSite=Strict` dan `Secure`.

## 4. Keamanan Web3 Wallet & Interaksi Kontrak

*   **EIP-712 Typed Data Signatures:** Gunakan format `eth_signTypedData_v4` untuk pesan yang perlu ditandatangani pengguna. Format ini menampilkan data yang terstruktur dan mudah dibaca oleh manusia (termasuk nama kontrak dan *chain ID*), mencegah pengguna menandatangani pesan acak (blind signing) yang membingungkan.
*   **Slippage Tolerances:** Selalu sediakan dan hormati pengaturan toleransi *slippage* dari pengguna pada tampilan antarmuka sebelum menyiapkan *transaction payload*. Selalu set default yang masuk akal (misal 0.5%).
*   **Address Validation:** Saat meminta input berupa alamat Ethereum/EVM, gunakan utilitas `isAddress` dari `ethers.js` atau `viem` untuk mencegah input *malformed* memicu *error* tak terduga.

## 5. Perlindungan Obfuscation (Build & Deploy)

*   Gunakan fitur bawaan bundler (Webpack/Turbopack) untuk melakukan *Minification* dan *Code Mangling* pada tahap `next build`. Ini akan mengubah nama variabel/fungsi menjadi karakter pendek acak, sangat mempersulit upaya *Reverse Engineering*.
*   Pastikan pengaturan *Source Maps* dimatikan untuk *production build* agar struktur kode asli tidak bocor ke publik.
