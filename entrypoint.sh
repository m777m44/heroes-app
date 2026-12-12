#!/usr/bin/env bash
# entrypoint.sh — 컨테이너 사이드 엔트리포인트 (PRoot/Alpine 내부에서 실행)
# /.heroes/entrypoint.sh 위치에 배치 (read-only 마운트 권장)

set -euo pipefail
IFS=$'\n\t'

readonly CANONICAL_WORKDIR="/workspace"
readonly FALLBACK_WORKDIR="/tmp/heroes-workspace"
readonly LOG_PREFIX="[HEROES-entrypoint]"

log()  { printf '%s %s\n' "$LOG_PREFIX" "$*" >&2; }
err()  { printf '%s ERROR: %s\n' "$LOG_PREFIX" "$*" >&2; }
die()  { err "$*"; exit "${2:-127}"; }

# ─── 경로 해결기 (단일 진실 공급원) ──────────────────────────────────────
resolve_workdir() {
    local candidate="${PROJECT_PATH:-${HEROES_PROJECT_ROOT:-$CANONICAL_WORKDIR}}"
    candidate="$(realpath -m "$candidate" 2>/dev/null || echo "$candidate")"

    if [[ -d "$candidate" && -r "$candidate" ]]; then
        printf '%s\n' "$candidate"; return 0
    fi

    if [[ "$candidate" != "$CANONICAL_WORKDIR" && -d "$CANONICAL_WORKDIR" && -r "$CANONICAL_WORKDIR" ]]; then
        log "PROJECT_PATH('$candidate') 없음 → 기본값 $CANONICAL_WORKDIR 폴백"
        printf '%s\n' "$CANONICAL_WORKDIR"; return 0
    fi

    log "유효 경로 없음 → 임시 작업공간 생성: $FALLBACK_WORKDIR"
    mkdir -p "$FALLBACK_WORKDIR" || die "임시 디렉터리 생성 실패" 127
    printf '%s\n' "$FALLBACK_WORKDIR"
}

# ─── 메인 ────────────────────────────────────────────────────────────────
main() {
    [[ $# -gt 0 ]] || die "실행할 명령이 없음" 1

    local workdir
    workdir="$(resolve_workdir)" || exit $?

    log "확정된 작업디렉터리: $workdir"
    cd "$workdir" || die "cd '$workdir' 실패" 128

    # Git 환경변수 정리 (오염 방지)
    unset GIT_DIR GIT_WORK_TREE 2>/dev/null || true

    # 자식 프로세스용 익스포트
    export PROJECT_PATH="$workdir"
    export HEROES_PROJECT_ROOT="$workdir"
    export PWD="$workdir"

    log "실행: $*"
    exec "$@"
}

main "$@"