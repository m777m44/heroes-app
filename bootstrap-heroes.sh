$WORKSPACE/ (جذر المشروع على المضيف)
├── bootstrap-heroes.sh      # 1. سكريبت التهيئة (يشغل على المضيف/Host)
├── run-heroes.sh            # 2. غلاف تشغيل PRoot (يشغل على المضيف)
├── install_tools.sh         # 3. مثبت الأدوات (kubectl, helm, argo) - يدخل للساندبوكس
├── test-heroes.sh           # 4. مجموعة اختبارات التحقق
└── .heroes/                 # 5. بيئة التشغيل (تنشئها bootstrap)
    ├── entrypoint.sh        #    نقطة الدخول الرئيسية (PID 1 داخل الساندبوكس)
    ├── config/
    │   └── sandbox.yaml     #    إعدادات اختيارية
    ├── scripts/
    │   ├── pre-hook.sh      #    قبل أمر المستخدم
    │   └── post-hook.sh     #    بعد أمر المستخدم (تنظيف)
    └── bin/
        └── realpath         #    Polyfill يدعم -m (أولوية في PATH)