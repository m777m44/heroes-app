#!/usr/bin/env bash
# launch_sandbox.sh — 호스트 사이드 샌드박스 런처
# Usage: launch_sandbox.sh [--project-path <path>] [--rootfs <dir>] [--proot <bin>] -- <명령> [인자...]
# Exit: 0=성공, 1=인자오류, 2=프로젝트경로오류, 3=PRoot실패

set -euo pipefail
IFS=$'\n\t'

# ─── 기본값 (환경변수 > 플래그 > PWD 우선순위) ────────────────────────────
PROJECT_PATH="${HEROES_PROJECT_ROOT:-${PROJECT_PATH:-}}"
PROOT_ROOTFS="${HEROES_PROOT_ROOTFS:-/opt/heroes/alpine-rootfs}"
PROOT_BIN="${HEROES_PROOT_BIN:-/usr/bin/proot}"
readonly WORKDIR_IN_SANDBOX="/workspace"
readonly ENTRYPOINT_IN_SANDBOX="/.heroes/entrypoint.sh"

log()  { printf '\033[1;32m[HEROES]\033[0m %s\n' "$*" >&2; }
err()  { printf '\033[1;31m[HEROES ERROR]\033[0m %s\n' "$*" >&2; }
die()  { err "$*"; exit "${2:-1}"; }

usage() {
    cat <<'EOF' >&2
Usage: launch_sandbox.sh [OPTIONS] -- <command> [args...]
Options:
  --project-path <path>   호스트 프로젝트 루트 (기본: $HEROES_PROJECT_ROOT/$PROJECT_PATH/PWD)
  --rootfs <path>         Alpine rootfs 경로 (기본: /opt/heroes/alpine-rootfs)
  --proot <path>          PRoot 바이너리 경로 (기본: /usr/bin/proot)
  -h, --help              도움말
Env:
  HEROES_PROJECT_ROOT     최우선 프로젝트 루트
  PROJECT_PATH            차선 프로젝트 루트
EOF
    exit 1
}

# ─── 인자 파싱 ────────────────────────────────────────────────────────────
USER_ARGS=()
while [[ $# -gt 0 ]]; do
    case $1 in
        --project-path) PROJECT_PATH="${2:-}"; shift 2 ;;
        --rootfs)       PROOT_ROOTFS="${2:-}"; shift 2 ;;
        --proot)        PROOT_BIN="${2:-}"; shift 2 ;;
        -h|--help)      usage ;;
        --)             shift; USER_ARGS=("$@"); break ;;
        *)              die "알 수 없는 옵션: $1" 1 ;;
    esac
done

# ─── 프로젝트 경로 확정 (호스트 사이드 — FAST FAIL) ──────────────────────
PROJECT_PATH="${PROJECT_PATH:-${HEROES_PROJECT_ROOT:-${PROJECT_PATH:-$(pwd)}}}"
PROJECT_PATH="$(realpath -m "$PROJECT_PATH" 2>/dev/null || die "realpath 명령 없음")"
[[ -d "$PROJECT_PATH" ]] || die "프로젝트 경로 없음: $PROJECT_PATH" 2
[[ -r "$PROJECT_PATH" ]] || die "프로젝트 경로 읽기 불가: $PROJECT_PATH" 2
log "프로젝트 루트: $PROJECT_PATH"
log "샌드박스 작업디렉터리: $WORKDIR_IN_SANDBOX"

# ─── PRoot 루트파일시스템 검증 ───────────────────────────────────────────
[[ -d "$PROOT_ROOTFS" ]] || die "Rootfs 없음: $PROOT_ROOTFS (HEROES_PROOT_ROOTFS 설정)" 2
[[ -x "$PROOT_BIN" ]]    || die "PRoot 실행 불가: $PROOT_BIN" 2

# ─── 바인드 마운트 구성 ───────────────────────────────────────────────────
BIND_MOUNTS=(-b "$PROJECT_PATH:$WORKDIR_IN_SANDBOX")
[[ -d "$HOME/.cache" ]]     && BIND_MOUNTS+=(-b "$HOME/.cache:/home/user/.cache")
[[ -d "$HOME/.config" ]]    && BIND_MOUNTS+=(-b "$HOME/.config:/home/user/.config")
[[ -n "${SSH_AUTH_SOCK:-}" && -S "$SSH_AUTH_SOCK" ]] && \
    BIND_MOUNTS+=(-b "$SSH_AUTH_SOCK:/ssh-agent" -e "SSH_AUTH_SOCK=/ssh-agent")

# ─── PRoot 실행 (작업디렉터리 -w 로 선설정) ───────────────────────────────
exec "$PROOT_BIN" \
    -0 \
    -r "$PROOT_ROOTFS" \
    "${BIND_MOUNTS[@]}" \
    -w "$WORKDIR_IN_SANDBOX" \
    --kill-on-exit \
    "$ENTRYPOINT_IN_SANDBOX" "${USER_ARGS[@]}"