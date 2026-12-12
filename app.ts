// Application Layer: Command Handler مع Idempotency & Outbox
@CommandHandler(CreateUserCommand)
export class CreateUserHandler {
  async execute(cmd: CreateUserCommand): Promise<Result<User>> {
    // 1. تحقق Idempotency (Redis)
    // 2. تحقق Domain (Email VO)
    // 3. تحقق انفرادية (DB)
    // 4. إنشاء كيان域 (Domain Entity) -> يطلق DomainEvent
    // 5. حفظ (Repo) -> يكتب في Outbox Table نفس المعاملة
    // 6. تخزين مفتاح Idempotency
    // 7. نشر الأحداث (Kafka) عبر Relay منفصل
  }
}