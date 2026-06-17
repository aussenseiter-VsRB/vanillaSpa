# Plan

> Cara menambah halaman baru, komponen baru, mendaftarkan route, MD update rule, dan delivery checklist. Sumber kebenaran tertinggi adalah `CONCLUSION.md` — file ini hanya memisahkan bagian tata kerja dari index.

---

## 1. Tambah Halaman Baru

Gunakan `tools/newFeature.sh` untuk scaffold otomatis, atau buat manual:

```txt
src/feature/[nama]/
├── js/
│   ├── _cards.js
│   ├── _handlers.js
│   ├── _render.js
│   └── _utils.js
├── css/
│   └── [nama].css
├── [nama].js
└── [nama].json    ← hanya jika data spesifik fitur ini
```

Fungsi utama harus `export async function NamaHalaman()` yang mengembalikan DOM element:

```js
import { fetchData } from '../../js/utils/api.js';
import { injectStyle } from '../../js/utils/styleLoader.js';

export async function FeatureName() {
  injectStyle('/src/feature/[nama]/css/[nama].css');
  const container = document.createElement('div');
  container.innerHTML = '<div class="loading">Loading...</div>';
  try {
    const data = await fetchData('/src/feature/[nama]/[nama].json');
    const isMobile = window.innerWidth <= MOBILE_BREAKPOINT;
    container.replaceChildren(isMobile ? renderMobile(data) : renderDesktop(data));
  } catch {
    container.innerHTML = '<div class="error">Failed to load.</div>';
  }
  return container;
}
```

### 2. Daftarkan ke Router

```js
// core/router.js
import { FeatureName } from '../src/feature/[nama]/[nama].js';

const routes = {
  '/[nama]': FeatureName,
};
```

### 3. Tambahkan Link Navigasi

```html
<a href="/[nama]" data-link>[Label]</a>
```

---

## MD Update Rule

Setiap response yang membuat fitur baru, halaman, komponen, utility, atau perubahan arsitektur HARUS juga mengupdate bagian yang relevan di `md/`. Jangan deliver perubahan kode tanpa update dokumentasi.

---

## Delivery Checklist

Sebelum mengeluarkan kode, verifikasi:

- [ ] Import paths mengikuti aturan dependency direction
- [ ] Tidak ada hardcoded values yang seharusnya di `config.js`
- [ ] Setiap async function punya error handling
- [ ] CSS tetap dalam batas line limits
- [ ] Tidak ada feature logic yang bocor ke `components/`
- [ ] Tidak ada shared logic yang terkubur di dalam satu feature
- [ ] `CONCLUSION.md` dan file `md/` terkait diupdate jika arsitektur berubah
- [ ] Tidak ada framework atau build tool yang diperkenalkan
