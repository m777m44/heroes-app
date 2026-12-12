#!/usr/bin/env bash
# الاستخدام: ./run_upgrade.sh /path/to/project
set -euo pipefail
TARGET="${1:-.}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "== خطوة الأمان: Tag للنسخة الحالية قبل أي تغيير =="
if git -C "$TARGET" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git -C "$TARGET" tag "pre-upgrade-$(date +%Y%m%d-%H%M%S)" || true
fi

echo "== 1) فحص Dry-Run (لا تعديل) =="
python3 "$SCRIPT_DIR/upgrade_fix.py" --target "$TARGET" --dry-run || true

read -r -p "تطبيق الإصلاحات والترقية التدريجية؟ اكتب RUN للمتابعة: " CONFIRM
[ "$CONFIRM" = "RUN" ] || { echo "تم الإلغاء بأمان."; exit 0; }

echo "== 2) تطبيق الإصلاحات + ترقية Patch/Minor =="
python3 "$SCRIPT_DIR/upgrade_fix.py" --target "$TARGET" --apply --apply-upgrades

echo "== 3) راجع FIX_REPORT.md ثم شغّل اختبارات مشروعك وبناءه =="
echo "Rollback: git -C $TARGET checkout -- .  ثم العودة لآخر Tag"