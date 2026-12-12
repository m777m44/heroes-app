#!/usr/bin/env bash
# حل مشكلة: cd يفشل داخل الحاوية
resolve_workdir() {
  local p="${PROJECT_PATH:-/workspace}"
  [[ -d "$p" && -r "$p" ]] && { echo "$p"; return; }
  echo "/tmp/heroes-fallback"; mkdir -p /tmp/heroes-fallback
}
cd "$(resolve_workdir)" || exit 128
export PROJECT_PATH HEROES_PROJECT_ROOT PWD
exec "$@"