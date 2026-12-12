# 1. تطبيق الإصلاحات فوراً
chmod +x install_tools.sh launch_sandbox.sh .heroes/entrypoint.sh

# 2. اختبار محلي سريع
./install_tools.sh                    # يجب أن يطبع: "جميع الأدوات جاهزة."
./launch_sandbox.sh --project-path "$(pwd)" -- pwd  # يجب أن يطبع: /workspace

# 3. اختبار أوامر Kubernetes/Argo داخل الساندبوكس
./launch_sandbox.sh --project-path "$(pwd)" -- kubectl version --client
./launch_sandbox.sh --project-path "$(pwd)" -- argo version
./launch_sandbox.sh --project-path "$(pwd)" -- kubectl argo version

# 4. تشغيل سكريبتك الأصلي المعدل
./launch_sandbox.sh --project-path "$(pwd)" -- .heroes/run_1jt2helwrz.sh