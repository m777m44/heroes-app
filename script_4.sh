# خيار 1: Argo Rollouts (الأسرع)
kubectl argo rollouts undo core-api -n production

# خيار 2: Helm Rollback
helm rollback core-api -n production

# خيار 3: قاعدة البيانات (فقط إذا كانت الهجرات Backward Compatible)
# لا حاجة لrollback DB إذا اتبعنا Expand/Contract Pattern.