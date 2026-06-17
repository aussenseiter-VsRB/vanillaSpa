# System Design

> Struktur folder, komponen, pengelompokan fitur, dan sistem 4 lapis `src/js/`. Sumber kebenaran tertinggi adalah `CONCLUSION.md` — file ini hanya memisahkan bagian arsitektur dari index.

---

## Struktur Folder

```txt
project-root/
├── AGENTS.md                     # Panduan untuk AI agent
├── index.html                    # Entry point — window.BASE, theme FOUC guard, Bootstrap Icons
├── package.json
├── .gitignore
├── LICENSE
├── README.md
├── core/                         # Bootstrap & infrastruktur inti aplikasi
│   ├── config.js                 # Named exports: STORAGE_KEYS, DATA_PATHS, CSS_PATHS, LIMITS, dll
│   ├── main.js                   # Bootstrap: mount layout sequential, normalize hash, init router
│   ├── router.js                 # Static imports, route table, auth guard, route-change event
│   └── theme.js                  # get/set/toggle/init theme, dispatch theme-change event
├── md/                           # Dokumentasi proyek
│   ├── CONCLUSION.md             # Index + meta rules (file ini)
│   ├── Context.md                # Data JSON, routing, config, aturan penting
│   ├── Design.md                 # CSS rules, library yang diizinkan
│   ├── Plan.md                   # Cara kerja coding ke depan
│   ├── SKILLS.md                 # Skill & konvensi tim
│   └── System-Design.md          # Struktur folder, komponen, arsitektur (file ini)
├── public/                       # Static assets yang di-serve langsung
│   └── data/                     # Shared JSON — dipakai 2+ fitur
├── tools/
│   └── newFeature.sh             # CLI helper untuk scaffold fitur baru
└── src/
    ├── assets/                   # Static assets (favicon, logo, gambar)
    ├── components/               # Komponen yang dipakai oleh 2+ fitur
    │   ├── layout/               # Komponen struktur halaman (mount sekali di main.js)
    │   │   ├── navbar/
    │   │   │   ├── navbar.js     # Navigasi desktop — data-link, route-change listener
    │   │   │   └── navbar.css
    │   │   ├── footer/
    │   │   │   ├── footer.js     # Footer — route-change listener untuk visibility
    │   │   │   └── footer.css
    │   │   ├── top-bar/
    │   │   │   ├── top-bar.js    # Navigasi mobile — top bar
    │   │   │   └── top-bar.css
    │   │   └── bottom-bar/
    │   │       ├── bottom-bar.js # Navigasi mobile — bottom tab bar
    │   │       └── bottom-bar.css
    │   ├── ui/                   # Komponen UI reusable (stateless, data-driven)
    │   └── shared/               # Komponen shared dengan logic ringan
    ├── feature/                  # Satu folder per fitur — JS, CSS, JSON spesifik fitur
    │   ├── home/                 # Halaman default landing
    │   │   ├── css/
    │   │   ├── js/
    │   │   └── home.js           # fetchData, injectStyle, DATA_PATHS
    │   └── [feature-name]/
    │       ├── js/
    │       │   ├── _cards.js
    │       │   ├── _handlers.js
    │       │   ├── _render.js
    │       │   └── _utils.js
    │       ├── css/
    │       │   └── [feature].css
    │       ├── [feature].js      # Entry point — export async function FeatureName()
    │       └── [feature].json    # Hanya jika data spesifik fitur ini
    └── js/                       # Shared JS — tidak spesifik fitur
        ├── data/                 # Data-access layer — fetch & cache eksternal
        ├── services/             # Singleton stateful — state & business logic
        └── utils/                # Pure functions — tidak ada state, tidak ada side effect
            ├── url.js            # getHashPath, getHashParams, navigateTo, asset (BASE-aware)
            ├── api.js            # fetchData — prepend window.BASE otomatis
            ├── styleLoader.js    # injectStyle — dedup via Set, prepend window.BASE
            ├── dom.js            # qs, qsa, createElement, empty helpers
            └── format.js         # timeAgo, formatDate, formatTime, escapeHtml
```

---

## Organisasi `src/components/`

Setiap komponen memiliki subfolder sendiri berisi `[name].js` dan `[name].css` — pola subfolder ini memudahkan penambahan file partial tanpa mengganggu komponen lain.

### Tiga Kategori

| Folder | Isi | Ciri khas |
|---|---|---|
| `components/layout/` | navbar, top-bar, bottom-bar, footer | Di-mount sekali di `core/main.js`, tidak pernah di-render ulang |
| `components/ui/` | card, form-field, avatar | Stateless, menerima data sebagai parameter |
| `components/shared/` | page-header, interest-recommendations | Boleh punya state ringan, dipakai 2+ fitur |

### Kapan Membuat Komponen Baru

- Dipakai oleh **2+ fitur yang berbeda** → buat di `src/components/` (kategori yang sesuai)
- Hanya dipakai **1 fitur** → simpan di dalam folder fitur tersebut
- Ada **3+ komponen spesifik fitur** → buat subfolder `components/` di dalam folder fitur

---

## Konvensi Pengelompokan Fitur

### Prinsip Pengelompokan

Fitur yang **erat secara domain** (berbagi data, flow, atau UX) dikelompokkan dalam satu parent folder. Fitur yang **berdiri sendiri** tetap flat di `src/feature/`.

| Kondisi | Pola |
|---|---|
| Fitur memiliki sub-halaman | Buat subfolder di dalam folder fitur |
| Dua fitur berbagi canonical data dan UX-nya terkait | Kelompokkan dalam parent folder |
| Fitur berdiri sendiri tanpa relasi erat ke fitur lain | Tetap flat di `src/feature/` |

### Contoh Pengelompokan yang Benar

```txt
# BENAR — sub-halaman dikelompokkan dalam parent
src/feature/forum/
├── landing/
│   ├── js/ + css/
│   └── forum.js
└── interior/
    ├── js/ + css/
    └── forum-interior.js

# BENAR — fitur berbagi domain & data dikelompokkan
src/feature/chat/
├── chat/
│   ├── js/ + css/
│   └── chat.js
└── dm/
    ├── js/ + css/
    └── dm.js

# BENAR — fitur standalone tetap flat
src/feature/about/
├── js/
├── css/about.css
├── about.js
└── about.json
```

### Contoh yang Salah

```txt
# SALAH — sub-halaman tidak dikelompokkan
src/feature/forum/forum.js
src/feature/forum-interior/forum-interior.js   ← seharusnya di dalam src/feature/forum/interior/

# SALAH — fitur domain sama tapi terpisah
src/feature/chat/chat.js
src/feature/dm/dm.js                           ← seharusnya di dalam src/feature/chat/dm/
```

---

## Organisasi `src/js/`

### Empat Lapisan

| Folder | Isi | Boleh import dari |
|---|---|---|
| `core/` | Bootstrap & infrastruktur (main, router, theme) | utils, services |
| `src/js/services/` | Singleton stateful — auth, state, business logic | utils, data |
| `src/js/data/` | Data-access layer — fetch & cache ke sumber eksternal | utils |
| `src/js/utils/` | Pure functions — tidak ada state, tidak ada side effect | — (tidak boleh import dari layer lain) |

### Aturan Dependency

- `utils/` tidak boleh mengimport dari `services/`, `data/`, atau `core/`
- `data/` hanya boleh mengimport dari `utils/`
- `services/` boleh mengimport dari `utils/` dan `data/`
- `core/` boleh mengimport dari semua layer
- `src/feature/` boleh mengimport dari semua layer di `src/js/`
