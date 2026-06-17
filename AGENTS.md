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
core/           ← bootstrap only (main.js, router.js, config.js, theme.js)
src/
  assets/       ← static files, never imported as JS modules
  components/   ← reusable across 2+ features (layout/, ui/, shared/)
  feature/      ← one folder per feature or feature group
  js/
    data/       ← external fetch & cache only
    services/   ← stateful singletons (auth, state, business logic)
    utils/      ← pure functions only, no side effects
md/             ← documentation only, never imported
tools/          ← dev scripts, never imported
public/         ← static assets served directly
```

**Import direction is strict — never violate this:**

```
core/ → anything
services/ → utils/, data/
data/ → utils/
utils/ → nothing
feature/ → anything in src/js/
components/ → src/js/ only, never feature/
```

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

- Entry point of every feature must export `async function FeatureName()` returning a DOM element
- Helper files inside `js/` must be prefixed with `_` (e.g. `_render.js`, `_utils.js`)
- CSS files scoped to one feature go inside `src/feature/[name]/css/`
- CSS partials must be prefixed with `_` and injected via `injectStyle()` from the feature's JS
- Never put feature-specific logic inside `src/components/`
- Never put shared/reusable logic inside a single feature folder

### When adding a new feature

Follow this checklist in order:

1. Determine if the feature is standalone or belongs under an existing parent folder
2. Determine if it needs its own JSON or can reuse a shared one — check `md/Context.md` data map first
3. Scaffold the folder: `js/`, `css/`, `[name].js`, optionally `[name].json`
4. Write the entry point with `export async function`
5. Register the route in `core/router.js`
6. Update `md/` files — folder structure in `md/System-Design.md`, data map in `md/Context.md`, and index in `md/CONCLUSION.md` if a new JSON was added

### When adding a new component

- If used by 2+ features → `src/components/ui/` or `src/components/shared/`
- If used by 1 feature → keep it inside that feature's folder
- Components must be stateless unless placed in `shared/`
- Never import from `src/feature/` inside a component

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

- Shared data (2+ features) → stored in shared data folder, all consumers fetch from there
- Feature-specific data (1 feature only) → `src/feature/[name]/[name].json`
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
- [ ] No shared logic buried inside a single feature
- [ ] `CONCLUSION.md` and related `md/` files updated if architecture changed
- [ ] No framework or build tool introduced