#!/bin/bash
# tools/newModule.sh — Scaffold a new module with optional child pages
# Usage: ./tools/newModule.sh <module-name> [child1 child2 ...]
# Example: ./tools/newModule.sh profile edit settings
#   Creates /profile as main page, /profile/edit and /profile/settings as children
#
# Auto-wires:
#   - Registers routes in core/router.js (import + route entry)
#   - Adds DATA_PATHS entry in core/config.js

set -e

MODULE_NAME="$1"
shift
CHILDREN=("$@")

if [ -z "$MODULE_NAME" ]; then
  echo "Usage: ./tools/newModule.sh <module-name> [child1 child2 ...]"
  exit 1
fi

# Convert to PascalCase: "profile-edit" -> "ProfileEdit"
to_pascal() {
  echo "$1" | sed 's/[-_]/ /g' | sed 's/\b\(.\)/\u\1/g' | sed 's/ //g'
}

# Convert to UPPER_SNAKE: "profile-edit" -> "PROFILE_EDIT"
to_upper_snake() {
  echo "$1" | sed 's/[-]/_/g' | tr '[:lower:]' '[:upper:]'
}

PASCAL_NAME=$(to_pascal "$MODULE_NAME")
UPPER_NAME=$(to_upper_snake "$MODULE_NAME")
MODULE_DIR="src/modules/${MODULE_NAME}"

echo "Creating module: ${MODULE_NAME} (${PASCAL_NAME}Page)"
echo "  at: ${MODULE_DIR}"
echo ""

mkdir -p "${MODULE_DIR}/components"
mkdir -p "${MODULE_DIR}/services"

# ---- Entry point ----
cat > "${MODULE_DIR}/${MODULE_NAME}.js" << JS_EOF
import { injectStyle } from '../../shared/js/utils/styleLoader.js';
import { fetchData } from '../../shared/js/utils/api.js';

export async function ${PASCAL_NAME}Page() {
  injectStyle('/src/modules/${MODULE_NAME}/${MODULE_NAME}.css');
  const container = document.createElement('div');
  container.className = '${MODULE_NAME}-page';

  try {
    const data = await fetchData('/src/modules/${MODULE_NAME}/${MODULE_NAME}.json');
    container.innerHTML = \`
      <section class="container section">
        <h1>\${data.title || '${PASCAL_NAME}'}</h1>
        <p>\${data.description || ''}</p>
      </section>
    \`;
    return container;
  } catch {
    container.innerHTML = '<div class="error container section">Failed to load page.</div>';
    return container;
  }
}
JS_EOF
echo "  [done] ${MODULE_NAME}.js"

# ---- CSS ----
cat > "${MODULE_DIR}/${MODULE_NAME}.css" << CSS_EOF
.${MODULE_NAME}-page {
  min-height: 100vh;
}

.${MODULE_NAME}-page .container {
  max-width: 1200px;
  margin: 0 auto;
  padding: 2rem 1rem;
}
CSS_EOF
echo "  [done] ${MODULE_NAME}.css"

# ---- JSON ----
cat > "${MODULE_DIR}/${MODULE_NAME}.json" << JSON_EOF
{
  "title": "${PASCAL_NAME}",
  "description": ""
}
JSON_EOF
echo "  [done] ${MODULE_NAME}.json"

# ---- Child pages ----
for CHILD in "${CHILDREN[@]}"; do
  CHILD_PASCAL=$(to_pascal "$CHILD")
  CHILD_DIR="${MODULE_DIR}/${CHILD}"

  mkdir -p "${CHILD_DIR}/components"
  mkdir -p "${CHILD_DIR}/services"

  cat > "${CHILD_DIR}/page.js" << CHILD_JS_EOF
import { injectStyle } from '../../../shared/js/utils/styleLoader.js';
import { fetchData } from '../../../shared/js/utils/api.js';

export async function ${CHILD_PASCAL}Page() {
  injectStyle('/src/modules/${MODULE_NAME}/${CHILD}/page.css');
  const container = document.createElement('div');
  container.className = '${MODULE_NAME}-${CHILD}-page';

  try {
    const data = await fetchData('/src/modules/${MODULE_NAME}/${CHILD}/page.json');
    container.innerHTML = \`
      <section class="container section">
        <h1>\${data.title || '${CHILD_PASCAL}'}</h1>
        <p>\${data.description || ''}</p>
      </section>
    \`;
    return container;
  } catch {
    container.innerHTML = '<div class="error container section">Failed to load page.</div>';
    return container;
  }
}
CHILD_JS_EOF

  cat > "${CHILD_DIR}/page.css" << CHILD_CSS_EOF
.${MODULE_NAME}-${CHILD}-page {
  min-height: 100vh;
}

.${MODULE_NAME}-${CHILD}-page .container {
  max-width: 1200px;
  margin: 0 auto;
  padding: 2rem 1rem;
}
CHILD_CSS_EOF

  cat > "${CHILD_DIR}/page.json" << CHILD_JSON_EOF
{
  "title": "${CHILD_PASCAL}",
  "description": ""
}
CHILD_JSON_EOF

  echo "  [done] ${CHILD}/ (child)"
done

# ---- Auto-wire router.js ----
ROUTER="core/router.js"
IMPORT_LINE="import { ${PASCAL_NAME}Page } from '../src/modules/${MODULE_NAME}/${MODULE_NAME}.js';"
ROUTE_LINE="  '/${MODULE_NAME}': ${PASCAL_NAME}Page,"

if grep -qF "${PASCAL_NAME}Page" "$ROUTER" 2>/dev/null; then
  echo "  [skip] Route import already exists in router"
else
  # Insert import before 'const routes = {'
  sed -i "s|^const routes = {$|${IMPORT_LINE}\n&|" "$ROUTER"
  # Insert route entry after 'const routes = {'
  sed -i "s|^const routes = {$|&\n${ROUTE_LINE}|" "$ROUTER"
  echo "  [done] Route /${MODULE_NAME} registered in router"
fi

for CHILD in "${CHILDREN[@]}"; do
  CHILD_PASCAL=$(to_pascal "$CHILD")
  CHILD_IMPORT="import { ${CHILD_PASCAL}Page } from '../src/modules/${MODULE_NAME}/${CHILD}/page.js';"
  CHILD_ROUTE="  '/${MODULE_NAME}/${CHILD}': ${CHILD_PASCAL}Page,"

  if grep -qF "${CHILD_PASCAL}Page" "$ROUTER" 2>/dev/null; then
    echo "  [skip] Child route ${CHILD} already exists in router"
  else
    sed -i "s|^const routes = {$|${CHILD_IMPORT}\n&|" "$ROUTER"
    sed -i "s|^const routes = {$|&\n${CHILD_ROUTE}|" "$ROUTER"
    echo "  [done] Route /${MODULE_NAME}/${CHILD} registered in router"
  fi
done

# ---- Auto-wire config.js ----
CONFIG="core/config.js"
DATA_LINE="  ${UPPER_NAME}: '/src/modules/${MODULE_NAME}/${MODULE_NAME}.json',"

if grep -qF "${UPPER_NAME}:" "$CONFIG" 2>/dev/null; then
  echo "  [skip] DATA_PATHS entry already exists in config"
else
  sed -i "s|^export const DATA_PATHS = {$|&\n${DATA_LINE}|" "$CONFIG"
  echo "  [done] Config entry ${UPPER_NAME} added"
fi

echo ""
echo "✅ Module '${MODULE_NAME}' created successfully"
echo ""
echo "Next:"
echo "  1. Add navigation link in the appropriate layout component"
echo "  2. (Optional) Update md/ docs if this is a major module"
