# Vanilla SPA

Single Page Application tanpa dependensi dan tanpa framework, dibangun dengan **ES Modules native** dan **hash routing**. Tidak ada build step, tidak ada bundler — cukup jalankan dengan static file server.

## Fitur

- **Murni Vanilla JS** — tanpa React/Vue/Svelte, tanpa bundler
- **ES Modules native** dimuat via `<script type="module">`
- **Hash routing** (`#/route`) untuk kompatibilitas penuh dengan static hosting
- **Arsitektur berbasis modul** — setiap fitur adalah folder yang self-contained
- **Halaman data-driven** — konten berasal dari JSON, tidak pernah di-hardcode di JS
- **CLI scaffolding** — tambah/hapus modul dengan `tools/*.sh`

## Prasyarat

- Browser modern
- Static server apa pun yang bisa menyajikan folder (ES Modules + `fetch` butuh `http://`, bukan `file://`)
- `bash` (untuk tool scaffolding modul)

## Cara Memulai

```bash
# 1. Clone
git clone <url-repo-anda>
cd vanillaSpa

# 2. Sajikan dengan static server apa pun (pilih satu)
python3 -m http.server 3000        # lalu buka http://localhost:3000
# atau
npx serve .                         # lalu buka URL yang dicetak
# atau
php -S localhost:3000
```

Selesai — tidak ada `npm install`, tidak ada build step. Edit file lalu refresh.

> Aplikasi boot dari `index.html` → `core/main.js`, yang mem-mount layout dan menjalankan router. Route default `/` me-render modul `home`.

## Struktur Proyek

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
    components/   ← reusable lintas 2+ modul (layout/, ui/)
    js/
      utils/      ← pure functions (api.js, dom.js, url.js, format.js)
      services/   ← singleton stateful (auth, state, business logic)
      data/       ← fetch & cache eksternal saja
md/               ← hanya dokumentasi, tidak pernah diimpor
tools/            ← dev script, tidak pernah diimpor
public/           ← aset statis yang di-serve langsung (shared JSON, gambar, dll.)
```

### Arah import (ketat — jangan dilanggar)

```txt
core/                → apa pun
shared/js/services/  → shared/js/utils/, shared/js/data/
shared/js/data/      → shared/js/utils/
shared/js/utils/     → tidak ada
modules/*/           → shared/js/*, core/
shared/components/   → shared/js/* saja, tidak pernah modules/*/
```

## Alur Pengembangan

### Menambah modul baru

```bash
./tools/newModule.sh <nama-modul> [child1 child2 ...]
# Contoh: ./tools/newModule.sh profile edit settings
```

Ini scaffold folder + boilerplate dan **auto-wire**:
- Route di `core/router.js` (`/profile`, `/profile/edit`, `/profile/settings`)
- Entry `DATA_PATHS` di `core/config.js`

Lalu tambahkan link navigasi di komponen layout:

```html
<a href="/profile" data-link>Profile</a>
```

### Menghapus modul

```bash
./tools/deleteModule.sh <nama-modul>
# Contoh: ./tools/deleteModule.sh profile
```

Ini menghapus folder modul dan **auto-clean** setiap referensi — import/route di `router.js` dan entry `DATA_PATHS` di `config.js` — lengkap dengan pengecekan grep keamanan di akhir. Child ditemukan otomatis, jadi tidak perlu menuliskannya.

## Routing

- **Hash routing**: `http://localhost:3000/#/profile`
- Tabel route tunggal berada di `core/router.js`
- Navigasi dari JS gunakan `navigateTo('/profile')` (dari `src/shared/js/utils/url.js`) — jangan sentuh `location.hash` secara langsung
- Komponen layout mendengarkan event `route-change` untuk menyinkronkan state aktif

## Konfigurasi

Semua konstanta bersama (storage key, data path, limit, breakpoint) berada di `core/config.js` sebagai named exports (`STORAGE_KEYS`, `DATA_PATHS`, `LIMITS`, `TIMING`, `MOBILE_BREAKPOINT`, `DEFAULTS`). **Impor nilainya — jangan di-hardcode.**

`window.BASE` (didefinisikan di `index.html`) di-prefix ke path aset statis agar SPA bekerja baik di lokal (`''`) maupun GitHub Pages (`'/repo-name'`). `fetchData()` dan `injectStyle()` menerapkannya secara otomatis.

## Aturan Praktis

- Setiap entry point modul harus `export async function ModuleName()` dan **mengembalikan elemen DOM** (jangan mutasi `#main` secara langsung)
- Setiap fungsi `async` butuh `try/catch`
- Satu properti per baris di CSS; jaga file di bawah batas line-nya (CSS fitur ~100 baris, partial `_*.css` ~150)
- Tidak ada `!important`, tidak ada inline `style=""`, tidak ada `id` pada komponen reusable
- Data shared → `public/data/`. Data spesifik modul → `src/modules/[nama]/[nama].json`. Jangan duplikasi field yang sudah ada di tempat lain.

Untuk arsitektur lengkap, data map, dan konvensi CSS, baca file di `md/`:

| File | Isi |
|---|---|
| `md/CONCLUSION.md` | Indeks + aturan meta permanen (baca pertama) |
| `md/System-Design.md` | Pohon folder, komponen, layering |
| `md/Design.md` | Aturan CSS, library yang diizinkan |
| `md/Plan.md` | Cara tambah/hapus halaman & komponen, delivery checklist |
| `md/Context.md` | Aturan data JSON, routing, konstanta config |

