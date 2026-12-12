#!/bin/sh
# install_tools.sh
# الغرض: ضمان وجود kubectl و helm في بيئة Alpine PRoot
# الاستراتيجية: apk (أساسي) → ثنائي ثابت (fallback)
# رموز الخروج: 0 = نجاح، 1 = فشل الطريقتين

set -eu

# ------------------------------------------------------------
# مساعد: سجل مع طابع زمني
# ------------------------------------------------------------
log() { printf '[%s] %s\n' "$(date -u +'%Y-%m-%dT%H:%M:%SZ')" "$*"; }

# ------------------------------------------------------------
# 1. الطريقة الأساسية: APK
# ------------------------------------------------------------
install_via_apk() {
    log "تحديث فهارس APK…"
    apk update >/dev/null

    log "تثبيت kubectl و helm عبر apk…"
    apk add --no-cache kubectl helm
}

# ------------------------------------------------------------
# 2. طريقة الاحتياط: ثنائيات رسمية ثابتة
# ------------------------------------------------------------
install_via_curl() {
    local arch="$(uname -m)"
    case "$arch" in
        x86_64)   arch="amd64" ;;
        aarch64)  arch="arm64" ;;
        *) log "معمارية غير مدعومة للـ fallback: $arch"; return 1 ;;
    esac

    # ---- kubectl ----
    local k8s_ver
    k8s_ver="$(curl -fsSL https://dl.k8s.io/release/stable.txt)"
    log "تنزيل kubectl ${k8s_ver}…"
    curl -fsSLo /usr/local/bin/kubectl \
        "https://dl.k8s.io/release/${k8s_ver}/bin/linux/${arch}/kubectl"
    chmod +x /usr/local/bin/kubectl

    # ---- helm ----
    local helm_ver="v3.14.3"   # إصدار مثبت معروف؛ حدّث عند الحاجة
    log "تنزيل helm ${helm_ver}…"
    curl -fsSL "https://get.helm.sh/helm-${helm_ver}-linux-${arch}.tar.gz" \
        | tar -xzO "linux-${arch}/helm" > /usr/local/bin/helm
    chmod +x /usr/local/bin/helm
}

# ------------------------------------------------------------
# 3. التحقق
# ------------------------------------------------------------
verify() {
    log "التحقق من التثبيت…"
    kubectl version --client --output=yaml | grep gitVersion
    helm version --short
}

# ------------------------------------------------------------
# الرئيسي
# ------------------------------------------------------------
main() {
    if install_via_apk; then
        log "تثبيت APK نجح."
    else
        log "تثبيت APK فشل — محاولة الاحتياط…"
        install_via_curl || { log "الاحتياط فشل."; exit 1; }
    fi
    verify
    log "جميع الأدوات جاهزة."
}

main "$@"