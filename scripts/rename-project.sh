#!/usr/bin/env bash
# Rename the template: replaces `myapp` (identifiers, resource names) and `My App` (display name)
# in every tracked text file. Run once, right after creating your repo from the template.
#
#   scripts/rename-project.sh acme            # → acme / Acme
#   scripts/rename-project.sh acme "Acme Inc" # custom display name
set -euo pipefail

new_slug="${1:-}"
new_display="${2:-}"

if [[ ! "$new_slug" =~ ^[a-z][a-z0-9-]{1,20}$ ]]; then
  echo "usage: $0 <slug> [display name]   (slug: lowercase, digits, dashes; 2-21 chars)" >&2
  exit 1
fi
[[ -n "$new_display" ]] || new_display="$(tr '[:lower:]' '[:upper:]' <<<"${new_slug:0:1}")${new_slug:1}"
new_python="${new_slug//-/_}"

cd "$(git rev-parse --show-toplevel)"

# Python package/dist names cannot have dashes; everything else keeps the slug as given.
git ls-files -z | while IFS= read -r -d '' file; do
  [[ "$file" == "scripts/rename-project.sh" ]] && continue
  grep -Iq . "$file" 2>/dev/null || continue # skip binaries
  grep -q -e 'myapp' -e 'My App' "$file" || continue
  if [[ "$file" == back/* && ( "$file" == *.py || "$file" == back/pyproject.toml || "$file" == back/uv.lock ) ]]; then
    sed -i -e "s/My App/${new_display}/g" -e "s/myapp/${new_python}/g" "$file"
  else
    sed -i -e "s/My App/${new_display}/g" -e "s/myapp/${new_slug}/g" "$file"
  fi
  echo "renamed: $file"
done

echo
echo "Done. Next: review 'git diff', then 'make install' (regenerates lock files if needed)."
