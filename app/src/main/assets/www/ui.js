/* مكونات واجهة المستخدم وتحديث DOM */
const UI = {
  elements: {},

  cache() {
    this.elements = {
      mainClock: document.getElementById("main-clock"),
      mainSeconds: document.getElementById("main-seconds"),
      mainDate: document.getElementById("main-date"),
      mainHijri: document.getElementById("main-hijri"),
      mainTemp: document.getElementById("main-temp"),
      weatherIcon: document.getElementById("weather-icon"),
      weatherDesc: document.getElementById("weather-desc"),
      weatherLoc: document.getElementById("weather-location"),
      weatherUpdated: document.getElementById("weather-updated"),
      detailHumidity: document.getElementById("detail-humidity"),
      detailPressure: document.getElementById("detail-pressure"),
      detailWind: document.getElementById("detail-wind"),
      lockClock: document.getElementById("lock-clock"),
      lockDate: document.getElementById("lock-date"),
      lockWeatherIcon: document.getElementById("lock-weather-icon"),
      lockWeatherTemp: document.getElementById("lock-weather-temp"),
      lockWeatherDesc: document.getElementById("lock-weather-desc"),
      bgLayer: document.getElementById("bg-layer"),
      bgGlow: document.getElementById("bg-glow"),
      html: document.documentElement,
      toast: document.getElementById("toast"),
      toggleDark: document.getElementById("toggle-dark"),
      selectLang: document.getElementById("select-lang"),
      inputCity: document.getElementById("input-city"),
      settingsPanel: document.getElementById("settings-panel"),
      homeScreen: document.getElementById("home-screen"),
      lockScreen: document.getElementById("lock-screen")
    };
  },

  // تحديث الساعة والتاريخ على الشاشتين
  updateClock(date = new Date()) {
    const timeStr = Utils.formatTime24(date);
    const dateStr = Utils.formatDateFull(date);
    const hijriStr = Utils.formatHijri(date);

    if (this.elements.mainClock) this.elements.mainClock.textContent = timeStr.slice(0, 5);
    if (this.elements.mainSeconds) this.elements.mainSeconds.textContent = timeStr.slice(6, 8);
    if (this.elements.mainDate) this.elements.mainDate.textContent = dateStr;
    if (this.elements.mainHijri) this.elements.mainHijri.textContent = hijriStr;

    if (this.elements.lockClock) this.elements.lockClock.textContent = timeStr.slice(0, 5);
    if (this.elements.lockDate) this.elements.lockDate.textContent = dateStr;
  },

  // تحديث بطاقة الطقس
  updateWeather(data) {
    const el = this.elements;
    if (!el) return;

    if (el.mainTemp) el.mainTemp.textContent = data.temperature;
    if (el.weatherIcon) el.weatherIcon.textContent = this.iconFor(data.condition);
    if (el.weatherDesc) el.weatherDesc.textContent = this.descAr(data.condition);
    if (el.weatherLoc) el.weatherLoc.textContent = data.location;
    if (el.weatherUpdated) el.weatherUpdated.textContent = `آخر تحديث: ${data.updated}`;
    if (el.detailHumidity) el.detailHumidity.textContent = `${data.humidity}%`;
    if (el.detailPressure) el.detailPressure.textContent = `${data.pressure} hPa`;
    if (el.detailWind) el.detailWind.textContent = `${data.wind} كم/س`;

    if (el.lockWeatherTemp) el.lockWeatherTemp.textContent = `${data.temperature}°`;
    if (el.lockWeatherIcon) el.lockWeatherIcon.textContent = this.iconFor(data.condition);
    if (el.lockWeatherDesc) el.lockWeatherDesc.textContent = this.descAr(data.condition);

    // تغيير تدرج الخلفية حسب الطقس
    el.html.setAttribute("data-weather", data.condition);
    if (el.bgLayer) {
      el.bgLayer.style.background = this.gradientFor(data.condition);
    }
  },

  iconFor(condition) {
    const map = {
      sunny: "☀️",
      "clear-night": "🌙",
      cloudy: "☁️",
      rainy: "🌧️",
      stormy: "⛈️",
      snowy: "❄️",
      default: "🌤️"
    };
    return map[condition] || map.default;
  },

  descAr(condition) {
    const map = {
      sunny: "مشمس",
      "clear-night": "ليل صافٍ",
      cloudy: "غائم",
      rainy: "ماطر",
      stormy: "عاصف",
      snowy: "مثلج",
      default: "طقس معتدل"
    };
    return map[condition] || map.default;
  },

  gradientFor(condition) {
    const map = {
      sunny: "linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%)",
      "clear-night": "linear-gradient(135deg, #0f172a 0%, #1e293b 100%)",
      cloudy: "linear-gradient(135deg, #1e293b 0%, #334155 100%)",
      rainy: "linear-gradient(135deg, #0f172a 0%, #1e3a8a 100%)",
      stormy: "linear-gradient(135deg, #1e1b4b 0%, #312e81 100%)",
      snowy: "linear-gradient(135deg, #f1f5f9 0%, #cbd5e1 100%)",
      default: "linear-gradient(135deg, #0b0f19 0%, #1e293b 100%)"
    };
    return map[condition] || map.default;
  },

  showToast(message, duration = 2000) {
    const el = this.elements.toast;
    if (!el) return;
    el.textContent = message;
    el.classList.add("show");
    setTimeout(() => el.classList.remove("show"), duration);
  },

  toggleScreen(screenId) {
    const home = this.elements.homeScreen;
    const lock = this.elements.lockScreen;
    if (screenId === "home") {
      home.classList.remove("hidden");
      lock.classList.add("hidden");
    } else {
      home.classList.add("hidden");
      lock.classList.remove("hidden");
    }
  },

  toggleSettings(show) {
    const panel = this.elements.settingsPanel;
    if (show) panel.classList.remove("hidden");
    else panel.classList.add("hidden");
  }
};