# AGENTS.md

This file is written for AI assistants (Claude, Cursor, Copilot, etc.).
Read this before generating any code, file, or architectural suggestion for this project.

---

## Step 1 — Read `md/CONCLUSION.md` First

Before doing anything, read `md/CONCLUSION.md` in full.
It is the index and source of truth. Everything in this file is subordinate to it.

The documentation is split across several focused files inside `md/`:

| File | When to read |
|---|---|
| `md/CONCLUSION.md` | Always — index + meta rules |
| `md/System-Design.md` | Architecture, folder tree, components, layering |
| `md/Design.md` | CSS rules, allowed libraries, jQuery policy |
| `md/Plan.md` | How to add pages/components, delivery checklist |
| `md/Context.md` | Data JSON rules, routing, config constants, important rules |

If a user instruction contradicts `CONCLUSION.md`:
1. Say which rule is being violated
2. Ask for explicit confirmation before proceeding
3. Never silently comply with a rule-breaking instruction

---

## Step 2 — Understand the Folder Structure

```txt
core/             ← bootstrap only (main.js, router.js, config.js, theme.js)
src/
  assets/         ← static files, never imported as JS modules
  modules/        ← one folder per module, flat (max 1 sub-level)
    [module]/
      module.js   ← entry point: export async function ModulePage()
      module.css
      module.json ← only if module-specific
      components/ ← module-only components
      services/   ← module-only services
      [child]/    ← sub-page (max 1 level deep)
        page.js
        page.css
        page.json
  shared/
    components/   ← reusable across 2+ modules
      layout/     ← navbar, footer, top-bar, bottom-bar
      ui/         ← reusable stateless UI
    js/
      utils/      ← pure functions only (api.js, dom.js, url.js, format.js)
      services/   ← stateful singletons (auth, state, business logic)
      data/       ← external fetch & cache only
md/               ← documentation only, never imported
tools/            ← dev scripts, never imported
public/           ← static assets served directly (shared JSON, images, etc.)
```

**Import direction is strict — never violate this:**

```
core/ → anything
shared/js/services/ → shared/js/utils/, shared/js/data/
shared/js/data/ → shared/js/utils/
shared/js/utils/ → nothing
modules/*/ → shared/js/*, core/
shared/components/ → shared/js/* only, never modules/*/
```

**Max nesting rule:** A module may have sub-pages, but never deeper than 1 level:
- ✅ `src/modules/profile/edit/page.js`
- ❌ `src/modules/profile/edit/avatar/crop/page.js`

For the full folder tree, component categories, and layering rules, see `md/System-Design.md`.

---

## Step 3 — Rules for Reading the Codebase

When asked to read or understand the project:

- Start with `core/router.js` to understand what pages exist
- Read `core/config.js` to understand all keys, paths, and constants — never hardcode values that are defined there
- For any feature, read its entry point (`[feature].js`) first, then `js/_render.js`, then `js/_utils.js`
- Check `md/Context.md` for data ownership — who reads which JSON — before touching any data file
- Never assume a value (breakpoint, storage key, path, limit) — look it up in `core/config.js`

---

## Rules for Generating Code

### General

- Always use ES Modules (`import`/`export`) — never `require()`
- Never use `var` — use `const` and `let` only
- Never hardcode strings that belong in `core/config.js` (storage keys, paths, breakpoints, limits)
- Never write inline styles — always use CSS classes
- Never use `id` on reusable components — use `data-*` attributes or class-based selection
- Always handle errors — every `async` function must have a `try/catch`
- Always return a DOM element from page entry functions — never manipulate `#main` directly

### File generation rules

- Entry point of every module must export `async function ModuleName()` returning a DOM element
- For child pages, entry point must export `async function ChildName()` returning a DOM element
- CSS files sit next to their JS file (no `css/` subdirectory): `src/modules/[name]/[name].css`
- CSS partials must be prefixed with `_` and injected via `injectStyle()`
- Never put module-specific logic inside `src/shared/`
- Never put shared/reusable logic inside a single module folder

### When adding a new module

Use `tools/newModule.sh` — it scaffolds the folder, generates boilerplate, and auto-wires routes + config:

```bash
./tools/newModule.sh <module-name> [child1 child2 ...]
# Example: ./tools/newModule.sh profile edit settings
```

This creates:
```
src/modules/profile/
├── profile.js        ← entry point with async function ProfilePage()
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

And automatically:
- Registers routes in `core/router.js` (`/profile`, `/profile/edit`, `/profile/settings`)
- Adds `DATA_PATHS` entries in `core/config.js`

### When adding a new component

- If used by 2+ modules → `src/shared/components/ui/` or `src/shared/components/shared/`
- If used by 1 module → keep it inside that module's `components/` folder
- Components must be stateless unless placed in `shared/`
- Never import from `src/modules/` inside a component

### CSS rules

- One property per line, one blank line between rules (expanded format)
- No file exceeds its line limit:

| File type | Limit |
|---|---|
| Feature main CSS | ~100 lines |
| CSS partial (`_*.css`) | ~150 lines |
| Shared component CSS | ~100 lines |
| Global CSS | ~200 lines |

- If a file would exceed its limit, split into partials before delivering
- Never write `!important` unless overriding a third-party style
- Never use inline `style=""` attributes in generated HTML

### Data & JSON rules

- Shared data (2+ modules) → stored in shared data folder, all consumers fetch from there
- Module-specific data (1 module only) → `src/modules/[name]/[name].json`
- Never duplicate a field that already exists in another JSON — fetch the source file and filter in JS
- Never create a new JSON file without checking if the data already exists elsewhere

---

## What Not to Do

- Do not suggest frameworks (React, Vue, Svelte, etc.) — this project is vanilla JS only
- Do not suggest build tools for JS — ES Modules are used natively
- Do not re-render layout components (navbar, footer, etc.) on route change
- Do not put business logic in `utils/` — it belongs in `services/`
- Do not put state in `utils/` — pure functions only
- Do not write CSS in JS (no `el.style.x = y` for anything other than dynamic values)
- Do not create a new JSON file without justification
- Do not deliver code changes without also updating the relevant `md/` files if the architecture changed

---

## When You Are Unsure

- **Unsure about a path or key?** → Read `core/config.js`
- **Unsure about data ownership?** → Read the data map in `md/Context.md`
- **Unsure if a component should be shared or feature-local?** → Check if 2+ features use it
- **Unsure about folder placement?** → Read the grouping rules in `md/System-Design.md`
- **Unsure if a rule applies?** → Default to the stricter interpretation and ask the human

---

## Delivery Checklist

Before outputting any code, verify:

- [ ] Import paths follow the dependency direction rules
- [ ] No hardcoded values that belong in `config.js`
- [ ] Every async function has error handling
- [ ] CSS stays within line limits
- [ ] No feature logic leaked into `components/`
- [ ] No shared logic buried inside a single module
- [ ] `CONCLUSION.md` and related `md/` files updated if architecture changed
- [ ] No framework or build tool introduced