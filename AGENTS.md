# AGENTS.md

File ini ditulis untuk asisten AI (Claude, Cursor, Copilot, dll.). Baca ini sebelum menghasilkan kode, file, atau saran arsitektur apa pun untuk proyek ini.

---

## Langkah 1 — Baca `md/CONCLUSION.md` Terlebih Dahulu

Sebelum melakukan apa pun, baca `md/CONCLUSION.md` secara lengkap.
Ini adalah indeks dan sumber kebenaran. Segala isi di file ini tunduk padanya.

Dokumentasi dipecah ke beberapa file fokus di dalam `md/`:

| File | Kapan dibaca |
|---|---|
| `md/CONCLUSION.md` | Selalu — indeks + aturan meta |
| `md/System-Design.md` | Arsitektur, pohon folder, komponen, layering |
| `md/Design.md` | Aturan CSS, library yang diizinkan, kebijakan jQuery |
| `md/Plan.md` | Cara menambah halaman/komponen, delivery checklist |
| `md/Context.md` | Aturan data JSON, routing, konstanta config, aturan penting |

Jika instruksi user bertentangan dengan `CONCLUSION.md`:
1. Sebutkan aturan mana yang dilanggar
2. Minta konfirmasi eksplisit sebelum melanjutkan
3. Jangan mematuhi instruksi yang melanggar aturan secara diam-diam

---

## Langkah 2 — Pahami Struktur Folder

```txt
core/             ← hanya bootstrap (main.js, router.js, config.js, theme.js)
src/
  assets/         ← file statis, tidak pernah diimpor sebagai modul JS
  modules/        ← satu folder per modul, flat (maks 1 sub-level)
    [module]/
      module.js   ← entry point: export async function ModulePage()
      module.css
      module.json ← hanya jika data spesifik modul ini
      components/ ← komponen khusus modul
      services/   ← service khusus modul
      [child]/    ← sub-page (maks 1 level dalam)
        page.js
        page.css
        page.json
  shared/
    components/   ← reusable lintas 2+ modul
      layout/     ← navbar, footer, top-bar, bottom-bar
      ui/         ← UI stateless yang reusable
    js/
      utils/      ← pure functions saja (api.js, dom.js, url.js, format.js)
      services/   ← singleton stateful (auth, state, business logic)
      data/       ← fetch & cache eksternal saja
md/               ← hanya dokumentasi, tidak pernah diimpor
tools/            ← dev script, tidak pernah diimpor
public/           ← aset statis yang di-serve langsung (shared JSON, gambar, dll.)
```

**Arah import ketat — jangan dilanggar:**

```txt
core/ → apa pun
shared/js/services/ → shared/js/utils/, shared/js/data/
shared/js/data/     → shared/js/utils/
shared/js/utils/    → tidak ada
modules/*/          → shared/js/*, core/
shared/components/  → shared/js/* saja, tidak pernah modules/*/
```

**Aturan maksimal nesting:** Sebuah modul boleh punya sub-page, tapi tidak boleh lebih dalam dari 1 level:
- ✅ `src/modules/profile/edit/page.js`
- ❌ `src/modules/profile/edit/avatar/crop/page.js`

Untuk pohon folder lengkap, kategori komponen, dan aturan layering, baca `md/System-Design.md`.

---

## Langkah 3 — Aturan Membaca Codebase

Saat diminta membaca atau memahami proyek:

- Mulai dari `core/router.js` untuk memahami halaman apa saja yang ada
- Baca `core/config.js` untuk memahami semua key, path, dan konstanta — jangan hardcode nilai yang sudah didefinisikan di sana
- Untuk fitur apa pun, baca entry point-nya (`[fitur].js`) dulu, lalu `js/_render.js`, lalu `js/_utils.js`
- Cek `md/Context.md` untuk kepemilikan data — siapa membaca JSON mana — sebelum menyentuh file data
- Jangan asumsikan nilai (breakpoint, storage key, path, limit) — cari di `core/config.js`

---

## Aturan Menghasilkan Kode

### Umum

- Selalu gunakan ES Modules (`import`/`export`) — jangan `require()`
- Jangan gunakan `var` — gunakan `const` dan `let` saja
- Jangan hardcode string yang seharusnya ada di `core/config.js` (storage key, path, breakpoint, limit)
- Jangan menulis inline style — selalu gunakan class CSS
- Jangan menggunakan `id` pada komponen yang reusable — gunakan atribut `data-*` atau seleksi berbasis class
- Selalu tangani error — setiap fungsi `async` harus punya `try/catch`
- Selalu kembalikan elemen DOM dari fungsi entry page — jangan manipulasi `#main` secara langsung

### Aturan pembuatan file

- Entry point setiap modul harus `export async function ModuleName()` yang mengembalikan elemen DOM
- Untuk child page, entry point harus `export async function ChildName()` yang mengembalikan elemen DOM
- File CSS ditaruh di sebelah file JS-nya (tanpa sub-direktori `css/`): `src/modules/[nama]/[nama].css`
- CSS partial harus di-prefix dengan `_` dan di-inject via `injectStyle()`
- Jangan taruh logic khusus modul di dalam `src/shared/`
- Jangan taruh logic shared/reusable di dalam satu folder modul

### Menambah modul baru

Gunakan `tools/newModule.sh` — skrip ini scaffold folder, generate boilerplate, dan auto-wire route + config:

```bash
./tools/newModule.sh <nama-modul> [child1 child2 ...]
# Contoh: ./tools/newModule.sh profile edit settings
```

Ini membuat:
```txt
src/modules/profile/
├── profile.js        ← entry point dengan async function ProfilePage()
├── profile.css
├── profile.json
├── components/
├── services/
├── edit/             ← child page
│   ├── page.js      ← async function EditPage()
│   ├── page.css
│   └── page.json
└── settings/         ← child page
    ├── page.js
    ├── page.css
    └── page.json
```

Dan secara otomatis:
- Mendaftarkan route di `core/router.js` (`/profile`, `/profile/edit`, `/profile/settings`)
- Menambahkan entry `DATA_PATHS` di `core/config.js`

### Menghapus modul

Gunakan `tools/deleteModule.sh` — skrip ini menghapus folder modul dan membersihkan setiap referensinya sehingga tidak ada dead code yang tertinggal:

```bash
./tools/deleteModule.sh <nama-modul>
# Contoh: ./tools/deleteModule.sh profile
```

Secara otomatis:
- Menghapus seluruh folder `src/modules/<nama-modul>/` (termasuk semua child page)
- Menghapus setiap import + route entry yang cocok dari `core/router.js` (dicocokkan berdasarkan nama fungsi, jadi override path manual seperti `'/'` tetap terbersihkan)
- Menghapus entry `DATA_PATHS.<MODULE>` dari `core/config.js`
- Menjalankan pengecekan grep akhir dan memperingatkan jika ada referensi tersisa

Child page ditemukan otomatis dari filesystem — **jangan** dilewatkan sebagai argumen. Skrip meminta konfirmasi `y/N` sebelum menghapus; `components/` dan `services/` dikecualikan dari penemuan child (keduanya adalah folder pendukung level-modul, bukan child page).

### Menambah komponen baru

- Jika dipakai 2+ modul → `src/shared/components/ui/` atau `src/shared/components/shared/`
- Jika hanya dipakai 1 modul → simpan di dalam folder `components/` modul tersebut
- Komponen harus stateless kecuali ditaruh di `shared/`
- Jangan import dari `src/modules/` di dalam komponen

### Aturan CSS

- Satu properti per baris, satu baris kosong antar rule (format expanded)
- Tidak ada file yang melebihi batas line-nya:

| Tipe file | Batas |
|---|---|
| CSS fitur utama | ~100 baris |
| CSS partial (`_*.css`) | ~150 baris |
| CSS komponen shared | ~100 baris |
| Global CSS | ~200 baris |

- Jika file akan melebihi batasnya, pecah ke partial sebelum mengirim
- Jangan tulis `!important` kecuali menimpa style pihak ketiga
- Jangan gunakan atribut inline `style=""` di HTML yang di-generate

### Aturan Data & JSON

- Data shared (2+ modul) → simpan di shared data folder, semua konsumen fetch dari sana
- Data spesifik satu modul → `src/modules/[nama]/[nama].json`
- Jangan duplikasi field yang sudah ada di JSON lain — fetch file sumber lalu filter di JS
- Jangan buat file JSON baru tanpa mengecek apakah datanya sudah ada di tempat lain

---

## Yang Tidak Boleh Dilakukan

- Jangan sarankan framework (React, Vue, Svelte, dll.) — proyek ini vanilla JS saja
- Jangan sarankan build tool untuk JS — ES Modules digunakan secara native
- Jangan re-render komponen layout (navbar, footer, dll.) saat route berubah
- Jangan taruh business logic di `utils/` — itu tempatnya di `services/`
- Jangan taruh state di `utils/` — pure functions saja
- Jangan tulis CSS di JS (tidak ada `el.style.x = y` kecuali untuk nilai dinamis)
- Jangan buat file JSON baru tanpa justifikasi
- Jangan kirim perubahan kode tanpa juga mengupdate file `md/` terkait jika arsitektur berubah

---

## Saat Anda Ragu

- **Ragu soal path atau key?** → Baca `core/config.js`
- **Ragu soal kepemilikan data?** → Baca data map di `md/Context.md`
- **Ragu apakah komponen harus shared atau lokal-fitur?** → Cek apakah 2+ fitur menggunakannya
- **Ragu soal penempatan folder?** → Baca aturan pengelompokan di `md/System-Design.md`
- **Ragu apakah suatu aturan berlaku?** → Default ke interpretasi paling ketat dan tanyakan manusia

---

## Delivery Checklist

Sebelum mengeluarkan kode apa pun, verifikasi:

- [ ] Path import mengikuti aturan arah dependency
- [ ] Tidak ada hardcoded value yang seharusnya di `config.js`
- [ ] Setiap fungsi async punya error handling
- [ ] CSS tetap dalam batas line limit
- [ ] Tidak ada logic fitur yang bocor ke `components/`
- [ ] Tidak ada logic shared yang terkubur di dalam satu modul
- [ ] `CONCLUSION.md` dan file `md/` terkait diupdate jika arsitektur berubah
- [ ] Tidak ada framework atau build tool yang diperkenalkan
