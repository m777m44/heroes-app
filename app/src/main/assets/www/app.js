/* منطق التطبيق الرئيسي – khởi动، حلقة الساعة، الإعدادات، الطقس */
const App = {
  city: "الرياض",
  tickEnabled: true,
  vibeEnabled: true,

  async init() {
    UI.cache();

    // استعادة الإعدادات المحفوظة
    const saved = {
      dark: Utils.load("hero-dark", false),
      lang: Utils.load("hero-lang", "ar"),
      city: Utils.load("hero-city", "الرياض"),
      tick: Utils.load("hero-tick", true),
      vibe: Utils.load("hero-vibe", true)
    };

    this.city = saved.city;
    this.tickEnabled = saved.tick;
    this.vibeEnabled = saved.vibe;

    if (saved.dark) {
      document.documentElement.setAttribute("data-theme", "dark");
      if (UI.elements.toggleDark) UI.elements.toggleDark.checked = true;
    }
    if (UI.elements.selectLang) UI.elements.selectLang.value = saved.lang;
    if (UI.elements.inputCity) UI.elements.inputCity.value = saved.city;

    // بدء الحلقة الزمنية cada ثانية
    setInterval(() => UI.updateClock(), 1000);
    UI.updateClock();

    // جلب الطقس أول مرة
    await this.refreshWeather();

    // تحديث الطقس كل 10 دقائق
    setInterval(() => this.refreshWeather(), 10 * 60 * 1000);

    // ربط الأحداث
    this.bindEvents();

    // إظهار الشاشة الرئيسية بعد لحظة من شاشة القفل
    setTimeout(() => {
      UI.toggleScreen("home");
      if (this.vibeEnabled) Utils.vibrate([20, 20, 20]);
    }, 2500);
  },

  bindEvents() {
    const els = UI.elements;

    // فتح الإعدادات
    const btnSettings = document.getElementById("btn-settings");
    if (btnSettings) btnSettings.addEventListener("click", () => UI.toggleSettings(true));

    const btnSettingsClose = document.getElementById("btn-settings-close");
    if (btnSettingsClose) btnSettingsClose.addEventListener("click", () => UI.toggleSettings(false));

    // القفل手动
    const btnLock = document.getElementById("btn-lock");
    if (btnLock) btnLock.addEventListener("click", () => {
      UI.toggleScreen("lock");
      UI.showToast("تم تفعيل شاشة القفل", 1500);
    });

    // فتح القفل
    const btnUnlock = document.getElementById("btn-unlock");
    if (btnUnlock) btnUnlock.addEventListener("click", () => {
      UI.toggleScreen("home");
      if (this.vibeEnabled) Utils.vibrate(40);
      UI.showToast("مرحباً بعودتك", 1500);
    });

    // تحديث الطقس hand动
    const btnRefresh = document.getElementById("btn-refresh");
    if (btnRefresh) btnRefresh.addEventListener("click", () => this.refreshWeather());

    // تبديل الوضع الليلي
    if (els.toggleDark) {
      els.toggleDark.addEventListener("change", (e) => {
        const isDark = e.target.checked;
        if (isDark) document.documentElement.setAttribute("data-theme", "dark");
        else document.documentElement.removeAttribute("data-theme");
        Utils.save("hero-dark", isDark);
        if (this.vibeEnabled) Utils.vibrate(20);
      });
    }

    // تغيير اللغة
    if (els.selectLang) {
      els.selectLang.addEventListener("change", (e) => {
        Utils.save("hero-lang", e.target.value);
        UI.showToast(`تم اختيار اللغة: ${e.target.value === "ar" ? "العربية" : "English"}`, 1500);
      });
    }

    // حفظ المدينة
    const btnSaveCity = document.getElementById("btn-save-city");
    if (btnSaveCity) {
      btnSaveCity.addEventListener("click", () => {
        const city = els.inputCity.value.trim();
        if (!city) {
          UI.showToast("يرجى إدخال اسم المدينة", 1500);
          return;
        }
        this.city = city;
        Utils.save("hero-city", city);
        this.refreshWeather();
        UI.showToast("تم تحديث المدينة", 1500);
      });
    }

    // تفعيل/إيقاف صوت الت détermin
    const toggleTick = document.getElementById("toggle-tick");
    if (toggleTick) {
      toggleTick.addEventListener("change", (e) => {
        this.tickEnabled = e.target.checked;
        Utils.save("hero-tick", this.tickEnabled);
      });
    }

    // تفعيل/إيقاف الاهتزاز
    const toggleVibe = document.getElementById("toggle-vibe");
    if (toggleVibe) {
      toggleVibe.addEventListener("change", (e) => {
        this.vibeEnabled = e.target.checked;
        Utils.save("hero-vibe", this.vibeEnabled);
      });
    }

    // إعادة الضبط
    const btnReset = document.getElementById("btn-reset");
    if (btnReset) {
      btnReset.addEventListener("click", () => {
        if (!confirm("هل تريد إعادة جميع الإعدادات إلى القيم الافتراضية؟")) return;
        localStorage.clear();
        location.reload();
      });
    }

    // صوت عقارب الساعة عند كل ثانية (اختياري وخفيف)
    let lastSecond = -1;
    setInterval(() => {
      const s = new Date().getSeconds();
      if (s !== lastSecond && this.tickEnabled) {
        lastSecond = s;
        // تشغيل صوت very light فقط عند 전환 الدقيقة لتقليل الإزعاج
        if (s === 0) Utils.playTone(600, 40, "sine");
      }
    }, 1000);
  },

  async refreshWeather() {
    try {
      await Weather.fetch(this.city);
      UI.updateWeather(Weather);
    } catch (e) {
      Weather.applyMock(this.city);
      UI.updateWeather(Weather);
      UI.showToast("تم استخدام بيانات تجريبية (غير متاح الاتصال بالإنترنت)", 2500);
    }
  }
};

// بدء التطبيق عند اكتمال تحميل DOM
if (document.readyState === "loading") {
  document.addEventListener("DOMContentLoaded", () => App.init());
} else {
  App.init();
}