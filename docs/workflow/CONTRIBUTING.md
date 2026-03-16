# Panduan Berkontribusi (Contributing Guide)

Terima kasih atas ketertarikan Anda untuk berkontribusi pada DeFiVault! Untuk menjaga basis kode tetap bersih, aman, dan tanpa celah konflik (bug free/merge conflicts), harap ikuti *workflow* di bawah ini secara disiplin dari awal hingga akhir.

## 1. Siklus Pekerjaan (The Flow)

Diagram alur ini mewakili standar siklus kontribusi dari awal mengambil tugas hingga disetujui untuk masuk produksi:
1.  **Issue:** Temukan atau buat "Issue" (Ticketing Jira/GitHub) terkait bug atau fitur.
2.  **Branching:** Buat cabang lokal (local branch) baru dari `main`.
3.  **Development:** Tulis kode, tulis *unit tests*, dan jalankan linter secara lokal.
4.  **Commit:** Lakukan *commit* dengan konvensi *Conventional Commits*.
5.  **Pull Request (PR):** Buka PR ke `main`.
6.  **CI/CD Pipeline:** Tunggu GitHub Actions mengeksekusi otomatis (Lint, Builder, Security Scan).
7.  **Review:** Perbaiki kode berdasarkan masukan (feedback) sesama *developer*.
8.  **Merge:** Kode di-*merge* ke `main` dan CI/CD melanjutkan *deploy* otomoatis ke server.

## 2. Aturan Git Branching

Jangan pernah *commit* dan *push* langsung ke *branch* `main`. Selalu gunakan *branch* fitur:
*   Format nama branch: `<tipe>/<nama-singkat-issue>`
*   Contoh untuk fitur baru: `feat/cross-chain-bridge`
*   Contoh untuk perbaikan bug: `fix/reentrancy-vuln`
*   Contoh pembaruan dokumen: `docs/api-swagger`

## 3. Standar Pesan Commit (Conventional Commits)

Kami menggunakan format Semantic Commit. Pesan commit **harus** mengikuti format:
`<jenis>(opsional_ruang_lingkup): <pesan_singkat>`

Contoh yang benar:
*   `feat(contracts): implementasikan pola UUPS untuk vault`
*   `fix(frontend): perbaiki bug wallet disconnect saat refresh`
*   `test(api): tambah unit test deposit simulation`

Gunakan konvensi ini agar Changelog Rilis dapat dibuat otomatis oleh robot di ujung setiap *sprint*.

## 4. Proses Membuat Pull Request (PR)

1. Jalankan semua *tests* dan *linter* di laptop Anda sebelum mem-*push*.
   *Misal: `forge test` (Solidity), `cargo test` (Rust), `npm run test` (Frontend).*
2. Dorong (push) direktori cabang Anda ke Git repository:
   `git push origin feat/nama-fitur`
3. Singgah ke Github UI dan klik **"New Pull Request"**.
4. Isi **Deskripsi PR** menggunakan templat/kerangka otomatis yang disediakan (Sebutkan nomor "Issue" terkait, contoh: `Resolves #42`).
5. Jangan me-*merge* PR Anda sendiri. Mintalah **minimal 1 Code Reviewer** untuk memeriksa PR tersebut (Akan diblokir secara *default* oleh GitHub settings jika mem-bypass ini).

## 5. Security Checklist (Sebelum PR)

Karena ini Web3, keamanan tidak dapat ditawar. Sebelum rilis pastikan Anda mengecek:
*   [ ] Apakah nilai finansial ini bisa terkena *integer overflow/underflow*? (Solidity)
*   [ ] Apakah *statement Require/Checks* menahan penyerang sebelum melakukan *transfer* token (CEI Pattern)? (Solidity)
*   [ ] Apakah semua parameter dari POST API *body* sudah di-*validate* dengan skema ketat? (Rust Backend)
*   [ ] Tidak ada Private / Secret API keys yang tertumpah di *.env* yang dikomit? (All)

## 6. Apa yang terjadi jika CI/CD Error? (X Merah)

Jika GitHub Actions memberikan tanda silang (X) merah pada PR Anda (karena gagal compile atau celah keamanan ditangkap Slither):
1. Buka tab **Actions** di PR Anda dan baca log kesalahannya.
2. Perbaiki kode yang error di laptop lokal Anda.
3. Commit dan dorong (push) pembaruan tersebut.
4. Github Actions akan meruning-ulang (*re-run*) pipeline secara otomatis. Jika centang Hijau (✅) didapat, Code Reviewer dapat memberikan tanda setuju (Approved).
