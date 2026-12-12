#!/usr/bin/env bash
# lib/path_resolver.sh — 순수 경로 해결 로직 (사이드 이펙트 없음)
# 사용: source /path/to/lib/path_resolver.sh

# resolve_project_path [명시적경로] [환경변수명...]
# 성공 시 절대경로 stdout 출력, 실패 시 return 1
resolve_project_path() {
    local explicit="${1:-}"
    shift || true
    local env_vars=("$@")
    local candidate=""

    if [[ -n "$explicit" ]]; then
        candidate="$explicit"
    else
        for var in "${env_vars[@]}"; do
            candidate="${!var:-}"
            [[ -n "$candidate" ]] && break
        done
    fi

    [[ -n "$candidate" ]] || candidate="/workspace"
    candidate="$(realpath -m "$candidate" 2>/dev/null || echo "$candidate")"

    if [[ -d "$candidate" && -r "$candidate" ]]; then
        printf '%s\n' "$candidate"; return 0
    fi
    return 1
}

# ensure_dir_exists <경로> [모드]
ensure_dir_exists() {
    local path="${1:?경로 필수}"
    local mode="${2:-0755}"
    [[ -d "$path" ]] && return 0
    mkdir -p -m "$mode" "$path" 2>/dev/null
}