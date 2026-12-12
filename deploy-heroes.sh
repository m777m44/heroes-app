cat > deploy-heroes.sh << 'DEPLOY_EOF'
#!/bin/sh
# deploy-heroes.sh — نشر كامل لإصلاح HEROES Sandbox
# الاستخدام: ./deploy-heroes.sh [مسار_المشروع]

set -eu
WORKSPACE="${1:-${PWD}}"
log() { printf '[deploy] %s\n' "$*"; }

# ── 1. bootstrap-heroes.sh (تهيئة المضيف) ─────────────────────────────
cat > "${WORKSPACE}/bootstrap-heroes.sh" << 'BOOT_EOF'
#!/bin/sh
# bootstrap-heroes.sh — تهيئة هيكل .heroes/ على المضيف قبل PRoot
set -eu
WORKSPACE="${1:-${PWD}}"
HEROES_DIR="${WORKSPACE}/.heroes"
BIN_DIR="${HEROES_DIR}/bin"
SCRIPTS_DIR="${HEROES_DIR}/scripts"
CONFIG_DIR="${HEROES_DIR}/config"
log() { printf '[bootstrap] %s\n' "$*"; }

mkdir -p "${BIN_DIR}" "${SCRIPTS_DIR}" "${CONFIG_DIR}"
log "تم إنشاء .heroes/{bin,scripts,config}"

# ── entrypoint.sh (PID 1 داخل الساندبوكس) ────────────────────────────
cat > "${HEROES_DIR}/entrypoint.sh" << 'EP_EOF'
#!/bin/sh
# .heroes/entrypoint.sh — نقطة دخول الساندبوكس (متوافقة مع BusyBox ash)
set -eu
export PATH="/.heroes/bin:${PATH}"
[ -r /etc/profile ] && . /etc/profile 2>/dev/null || true
[ -r "${HOME:-/root}/.profile" ] && . "${HOME:-/root}/.profile" 2>/dev/null || true

CHILD_PID=0
cleanup() {
  if [ ${CHILD_PID} -ne 0 ]; then kill -TERM "${CHILD_PID}" 2>/dev/null || true; wait "${CHILD_PID}" 2>/dev/null || true; fi
  [ -x /.heroes/scripts/post-hook.sh ] && /.heroes/scripts/post-hook.sh || true
}
trap cleanup INT TERM EXIT

[ -x /.heroes/scripts/pre-hook.sh ] && /.heroes/scripts/pre-hook.sh || true

if [ $# -eq 0 ]; then exec /bin/sh -l; else exec "$@" & CHILD_PID=$!; wait ${CHILD_PID}; EXIT_CODE=$?; CHILD_PID=0; exit ${EXIT_CODE}; fi
EP_EOF
chmod +x "${HEROES_DIR}/entrypoint.sh"

# ── realpath polyfill (يدعم -m) ──────────────────────────────────────
cat > "${BIN_DIR}/realpath" << 'RP_EOF'
#!/bin/sh
# realpath polyfill — دعم GNU -m لـ BusyBox/ash
set -eu
MODE="strict"
while [ $# -gt 0 ]; do case "$1" in -m) MODE="missing"; shift ;; --) shift; break ;; -*) printf 'realpath: invalid option %s\n' "$1" >&2; exit 1 ;; *) break ;; esac; done
[ $# -eq 0 ] && { printf 'realpath: missing operand\n' >&2; exit 1; }
for TARGET in "$@"; do
  [ -z "${TARGET}" ] && { printf 'realpath: empty path\n' >&2; exit 1; }
  DIR=$(dirname -- "${TARGET}"); BASE=$(basename -- "${TARGET}")
  if [ -d "${DIR}" ]; then RESOLVED_DIR=$(cd -- "${DIR}" && pwd -P); else PARENT="${DIR}"; MISSING=""; while [ ! -d "${PARENT}" ] && [ "${PARENT}" != "/" ]; do MISSING="$(basename -- "${PARENT}")/${MISSING}"; PARENT=$(dirname -- "${PARENT}"); done; RESOLVED_DIR=$(cd -- "${PARENT}" && pwd -P); [ -n "${MISSING}" ] && RESOLVED_DIR="${RESOLVED_DIR}/${MISSING%/}"; fi
  if [ "${MODE}" = "missing" ]; then printf '%s/%s\n' "${RESOLVED_DIR}" "${BASE}"; else [ -e "${RESOLVED_DIR}/${BASE}" ] && printf '%s/%s\n' "${RESOLVED_DIR}" "${BASE}" || exit 1; fi
done
RP_EOF
chmod +x "${BIN_DIR}/realpath"

# ── Hooks افتراضية ───────────────────────────────────────────────────
cat > "${SCRIPTS_DIR}/pre-hook.sh" << 'PH_EOF'
#!/bin/sh; exit 0
PH_EOF
cat > "${SCRIPTS_DIR}/post-hook.sh" << 'POH_EOF'
#!/bin/sh; exit 0
POH_EOF
chmod +x "${SCRIPTS_DIR}/pre-hook.sh" "${SCRIPTS_DIR}/post-hook.sh"

# ── إعدادات ──────────────────────────────────────────────────────────
cat > "${CONFIG_DIR}/sandbox.yaml" << 'CFG_EOF'
# version: 1
# limits: { cpu: "2000m", memory: "4Gi", pids: 1024 }
# env: { TERM: "xterm-256color", LANG: "C.UTF-8" }
CFG_EOF

log "اكتملت التهيئة. هيكل .heroes/ جاهز."
BOOT_EOF
chmod +x "${WORKSPACE}/bootstrap-heroes.sh"

# ── 2. run-heroes.sh (غلاف تشغيل PRoot) ───────────────────────────────
cat > "${WORKSPACE}/run-heroes.sh" << 'RUN_EOF'
#!/bin/sh
# run-heroes.sh — تشغيل الساندبوكس مع تهيئة تلقائية
set -eu
WORKSPACE="${1:-${PWD}}"; shift || true
[ "$1" = "--" ] && shift
./bootstrap-heroes.sh "${WORKSPACE}"
[ $# -eq 0 ] && set -- /bin/sh -l
exec proot \
  --bind="${WORKSPACE}:/workspace" \
  --bind="${WORKSPACE}/.heroes:/.heroes" \
  --rootfs=/ \
  --kill-on-exit \
  --link2symlink \
  /.heroes/entrypoint.sh "$@"
RUN_EOF
chmod +x "${WORKSPACE}/run-heroes.sh"

# ── 3. install_tools.sh (تثبيت kubectl, helm, argo داخل الساندبوكس) ──
cat > "${WORKSPACE}/install_tools.sh" << 'TOOLS_EOF'
#!/bin/sh
# install_tools.sh — ضمان وجود الأدوات في Alpine PRoot
set -eu
log() { printf '[%s] %s\n' "$(date -u +'%Y-%m-%dT%H:%M:%SZ')" "$*"; }

install_via_apk() {
    log "تحديث فهارس APK..."; apk update >/dev/null
    log "تثبيت kubectl و helm عبر apk..."; apk add --no-cache kubectl helm
}

install_via_curl() {
    local arch="$(uname -m)"
    case "$arch" in x86_64) arch="amd64" ;; aarch64) arch="arm64" ;; *) log "معمارية غير مدعومة: $arch"; return 1 ;; esac
    local k8s_ver; k8s_ver="$(curl -fsSL https://dl.k8s.io/release/stable.txt)"
    log "تنزيل kubectl ${k8s_ver}..."; curl -fsSLo /usr/local/bin/kubectl "https://dl.k8s.io/release/${k8s_ver}/bin/linux/${arch}/kubectl"; chmod +x /usr/local/bin/kubectl
    local helm_ver="v3.14.3"; log "تنزيل helm ${helm_ver}..."; curl -fsSL "https://get.helm.sh/helm-${helm_ver}-linux-${arch}.tar.gz" | tar -xzO "linux-${arch}/helm" > /usr/local/bin/helm; chmod +x /usr/local/bin/helm
    # Argo CLI
    log "تنزيل argo CLI..."; curl -fsSLo /usr/local/bin/argo "https://github.com/argoproj/argo-workflows/releases/download/v3.5.5/argo-linux-${arch}.gz"; gunzip -f /usr/local/bin/argo.gz; chmod +x /usr/local/bin/argo
    # kubectl-argo plugin
    log "تنزيل kubectl-argo plugin..."; curl -fsSLo /usr/local/bin/kubectl-argo "https://github.com/argoproj/argo-workflows/releases/download/v3.5.5/kubectl-argo-linux-${arch}.gz"; gunzip -f /usr/local/bin/kubectl-argo.gz; chmod +x /usr/local/bin/kubectl-argo
}

verify() {
    log "التحقق من التثبيت..."; kubectl version --client --output=yaml | grep gitVersion; helm version --short; argo version --client; kubectl-argo version --client
}

main() {
    if install_via_apk; then log "تثبيت APK نجح."; else log "فشل APK — محاولة الاحتياط..."; install_via_curl || { log "فشل الاحتياط."; exit 1; }; fi
    verify; log "جميع الأدوات جاهزة."
}
main "$@"
TOOLS_EOF
chmod +x "${WORKSPACE}/install_tools.sh"

# ── 4. test-heroes.sh (اختبار polyfill) ───────────────────────────────
cat > "${WORKSPACE}/test-heroes.sh" << 'TEST_EOF'
#!/bin/sh
set -eu
REALPATH="/.heroes/bin/realpath"; PASS=0; FAIL=0
test_case() { local n="$1" e="$2" o="$3"; shift 3; set +e; out=$("$REALPATH" "$@" 2>/dev/null); ec=$?; set -e; if [ $ec -eq $e ] && { [ $e -ne 0 ] || [ "$out" = "$o" ]; }; then printf '✅ PASS: %s\n' "$n"; PASS=$((PASS+1)); else printf '❌ FAIL: %s (ec=%d exp=%d)\n  got: %s\n  exp: %s\n' "$n" $ec $e "$out" "$o"; FAIL=$((FAIL+1)); fi; }
PWD_ABS=$(pwd -P)
test_case "Existing file" 0 "/etc/alpine-release" /etc/alpine-release
test_case "Symlink /bin/sh" 0 "/bin/busybox" /bin/sh
test_case "Current dir" 0 "${PWD_ABS}" .
test_case "-m missing file" 0 "${PWD_ABS}/x.txt" -m "${PWD_ABS}/x.txt"
test_case "-m nested missing" 0 "${PWD_ABS}/a/b/c/f" -m "${PWD_ABS}/a/b/c/f"
test_case "-m absolute" 0 "/ws/build/out" -m /ws/build/out
test_case "Strict missing fail" 1 "" /nonexistent/x
test_case "Strict nested fail" 1 "" /ws/missing/x
test_case "Root" 0 "/" /
printf '\n%s passed, %s failed\n' "$PASS" "$FAIL"; [ $FAIL -eq 0 ]
TEST_EOF
chmod +x "${WORKSPACE}/test-heroes.sh"

log "اكتمل النشر. الملفات المنشأة:"
ls -la "${WORKSPACE}/"*.sh
log ""
log "الخطوات التالية:"
log "  1. cd ${WORKSPACE}"
log "  2. ./bootstrap-heroes.sh              # تجهيز .heroes/"
log "  3. ./run-heroes.sh -- echo ok         # اختبار إقلاع الساندبوكس"
log "  4. ./run-heroes.sh -- /.heroes/bin/realpath -m /workspace/build/artifact.bin  # اختبار realpath -m"
log "  5. ./run-heroes.sh -- /.heroes/bin/test-heroes.sh  # تشغيل كل الاختبارات"
log "  6. ./run-heroes.sh -- ./install_tools.sh  # تثبيت kubectl, helm, argo"
DEPLOY_EOF
chmod +x deploy-heroes.sh