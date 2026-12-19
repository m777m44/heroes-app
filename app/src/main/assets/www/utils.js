/* أدوات مساعدة مشتركة */
const Utils = {
  // تنسيق التاريخ بالعربية (تقويم ميلادي وهجري تقريبي عبر Intl)
  formatDateFull(date = new Date()) {
    return new Intl.DateTimeFormat("ar-SA", {
      weekday: "long",
      year: "numeric",
      month: "long",
      day: "numeric"
    }).format(date);
  },

  formatTime24(date = new Date()) {
    return new Intl.DateTimeFormat("ar-SA", {
      hour: "2-digit",
      minute: "2-digit",
      second: "2-digit",
      hour12: false
    }).format(date);
  },

  formatHijri(date = new Date()) {
    try {
      return new Intl.DateTimeFormat("ar-SA", {
        calendar: "islamic-umalqura",
        year: "numeric",
        month: "long",
        day: "numeric"
      }).format(date);
    } catch (e) {
      return "التاريخ الهجري";
    }
  },

  // اهتزاز الجهاز إذا كانت واجهة الويب تدعمه
  vibrate(pattern = 30) {
    if (navigator.vibrate) navigator.vibrate(pattern);
  },

  // تشغيل نغمة بسيطة باستخدام Web Audio API (بدون ملفات خارجية)
  playTone(frequency = 800, duration = 60, type = "sine") {
    try {
      const AudioContext = window.AudioContext || window.webkitAudioContext;
      if (!AudioContext) return;
      const ctx = new AudioContext();
      const osc = ctx.createOscillator();
      const gain = ctx.createGain();
      osc.type = type;
      osc.frequency.setValueAtTime(frequency, ctx.currentTime);
      gain.gain.setValueAtTime(0.08, ctx.currentTime);
      gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + duration / 1000);
      osc.connect(gain);
      gain.connect(ctx.destination);
      osc.start();
      osc.stop(ctx.currentTime + duration / 1000);
    } catch (e) {
      // تجاهل إذا كان الصوت ممنوعاً من المتصفح
    }
  },

  // تخزين محلي آمن
  save(key, value) {
    try { localStorage.setItem(key, JSON.stringify(value)); } catch (e) {}
  },

  load(key, defaultValue = null) {
    try {
      const raw = localStorage.getItem(key);
      return raw ? JSON.parse(raw) : defaultValue;
    } catch (e) {
      return defaultValue;
    }
  },

  // توليد لون تدرج based on weather condition
  weatherColor(condition) {
    const map = {
      sunny: "#fbbf24",
      "clear-night": "#6366f1",
      cloudy: "#94a3b8",
      rainy: "#60a5fa",
      stormy: "#818cf8",
      snowy: "#e2e8f0"
    };
    return map[condition] || map.default || "#3b82f6";
  }
};