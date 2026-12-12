# Changelog
## [2.0.0] - إصدار الترقية والإصلاح الشامل
### Fixed
- حماية .env في .gitignore وإزالته من Git عند تتبعه، و.env.example مفرّغ دائماً بلا تسريب أسرار
- إصلاح datetime.utcnow() إلى datetime.now(timezone.utc) مع إضافة الاستيراد تلقائياً
- إصلاح collections ABCs إلى collections.abc (كسر Python 3.10+)
- إصلاح new Buffer() غير الآمنة إلى Buffer.from()
- إزالة تكرار requirements.txt وفرزها، وإضافة engines إلى package.json
- تنظيف BOM والمسافات الزائدة وضمان نهاية سطر في كل ملف نصي
- تصنيف كل المشاكل P0-P3 في FIX_REPORT.md وfix_report.json وissue_register.csv
### Added
- كشف Stacks تلقائياً، فحص أسرار/TODO/Lockfile/اعتماديات/Lint، ترقية Patch/Minor أولاً
  وMajor فقط بـ --allow-major، نسخ .backup/ قبل كل تعديل، CI وEditorConfig عند غيابهما

# Heroes Upgrade & Fix Doctor v2.0.0
أداة: فحص ← تصنيف P0-P3 ← إصلاح آمن ← ترقية تدريجية ← تقرير وRollback