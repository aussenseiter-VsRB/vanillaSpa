#!/bin/bash
# tools/deleteModule.sh — Delete a module and clean up all references
# Usage: ./tools/deleteModule.sh <module-name>
# Example: ./tools/deleteModule.sh home
#   Removes the module folder, all child pages, every router import/route
#   entry, and the DATA_PATHS entry in core/config.js.
#
# Children are auto-discovered from the filesystem (no need to pass them).

set -e

MODULE_NAME="$1"

if [ -z "$MODULE_NAME" ]; then
  echo "Usage: ./tools/deleteModule.sh <module-name>"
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

# ---- Validate module exists ----
if [ ! -d "$MODULE_DIR" ]; then
  echo "Error: module directory '${MODULE_DIR}' does not exist."
  exit 1
fi

# ---- Auto-discover children (subdirectories, max 1 level) ----
# Exclude module-level support folders (components/, services/) which are
# not child pages.
CHILDREN=()
for entry in "${MODULE_DIR}"/*/; do
  [ -d "$entry" ] || continue
  child=$(basename "$entry")
  [ "$child" = "components" ] && continue
  [ "$child" = "services" ] && continue
  CHILDREN+=("$child")
done

# ---- Preview ----
echo "Deleting module: ${MODULE_NAME} (${PASCAL_NAME}Page)"
echo "  folder : ${MODULE_DIR}/"
if [ ${#CHILDREN[@]} -gt 0 ]; then
  echo "  children: ${CHILDREN[*]}"
fi
echo ""
echo "This will also remove from core/router.js:"
echo "  - import { ${PASCAL_NAME}Page }"
for CHILD in "${CHILDREN[@]}"; do
  CHILD_PASCAL=$(to_pascal "$CHILD")
  echo "  - import { ${CHILD_PASCAL}Page } (child: ${CHILD})"
done
echo "And from core/config.js:"
echo "  - DATA_PATHS.${UPPER_NAME}"
echo ""

read -r -p "Are you sure? [y/N] " answer
case "$answer" in
  [yY][eE][sS]|[yY]) ;;
  *) echo "Aborted."; exit 0 ;;
esac

# ---- Delete the module folder ----
rm -rf "$MODULE_DIR"
echo "  [done] Removed ${MODULE_DIR}/"

# ---- Clean up core/router.js ----
ROUTER="core/router.js"
remove_router_entries() {
  local pascal="$1"
  # Remove import line (path-agnostic, matches by function name)
  if grep -q "import { ${pascal}Page }" "$ROUTER" 2>/dev/null; then
    sed -i "/import { ${pascal}Page }/d" "$ROUTER"
    echo "  [done] Removed import { ${pascal}Page } from router"
  fi
  # Remove route entry line (matches any path, by function name)
  if grep -q "${pascal}Page," "$ROUTER" 2>/dev/null; then
    sed -i "/${pascal}Page,/d" "$ROUTER"
    echo "  [done] Removed route entry for ${pascal}Page from router"
  fi
}

remove_router_entries "$PASCAL_NAME"
for CHILD in "${CHILDREN[@]}"; do
  CHILD_PASCAL=$(to_pascal "$CHILD")
  remove_router_entries "$CHILD_PASCAL"
done

# ---- Clean up core/config.js ----
CONFIG="core/config.js"
if grep -qF "${UPPER_NAME}:" "$CONFIG" 2>/dev/null; then
  sed -i "/${UPPER_NAME}:/d" "$CONFIG"
  echo "  [done] Removed DATA_PATHS.${UPPER_NAME} from config"
fi

# ---- Safety check: any lingering references? ----
LEFTOVERS=$(grep -rn "${MODULE_NAME}" core/ src/ --include=*.js --include=*.json 2>/dev/null | grep -v "node_modules" || true)
if [ -n "$LEFTOVERS" ]; then
  echo ""
  echo "⚠️  Possible lingering references to '${MODULE_NAME}':"
  echo "$LEFTOVERS"
fi

echo ""
echo "✅ Module '${MODULE_NAME}' deleted successfully"
