// apps/api/src/telemetry.ts — أول استيراد في main.ts
import { NodeSDK } from '@opentelemetry/sdk-node';
import { getNodeAutoInstrumentations } from '@opentelemetry/auto-instrumentations-node';
// ... إعداد OTLP Exporters لـ Tempo (Traces), Mimir (Metrics), Loki (Logs)