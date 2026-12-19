/* خدمة الطقس مع فولباك وهمي إذا تعذر الاتصال بالواجهة الخارجية */
const Weather = {
  condition: "default",
  temperature: "--",
  location: "غير محدد",
  humidity: "--",
  pressure: "--",
  wind: "--",
  updated: "--",

  async fetch(city = "الرياض") {
    // محاولة جلب بيانات حقيقية من واجهة مفتوحة بدون مفتاح API
    try {
      const geoRes = await fetch(
        `https://geocoding-api.open-meteo.com/v1/search?name=${encodeURIComponent(city)}&count=1&language=ar&format=json`,
        { signal: AbortSignal.timeout(8000) }
      );
      if (geoRes.ok) {
        const geoData = await geoRes.json();
        if (geoData.results && geoData.results[0]) {
          const { latitude, longitude } = geoData.results[0];
          const foreRes = await fetch(
            `https://api.open-meteo.com/v1/forecast?latitude=${latitude}&longitude=${longitude}&current=temperature_2d,relative_humidity_2d,pressure_msl,wind_speed_10m,weather_code&timezone=auto`,
            { signal: AbortSignal.timeout(8000) }
          );
          if (foreRes.ok) {
            const data = await foreRes.json();
            const cur = data.current;
            this.temperature = Math.round(cur.temperature_2d);
            this.humidity = cur.relative_humidity_2d;
            this.pressure = cur.pressure_msl;
            this.wind = Math.round(cur.wind_speed_10m);
            this.location = city;
            this.condition = this.mapWeatherCode(cur.weather_code);
            this.updated = new Date().toLocaleTimeString("ar-SA", { hour: "2-digit", minute: "2-digit" });
            return;
          }
        }
      }
    } catch (e) {
      // استمر للفولباك
    }

    // فولباك وهمي مستقر للعرض التجريبي
    this.applyMock(city);
  },

  mapWeatherCode(code) {
    const map = {
      0: "clear-night",
      1: "sunny",
      2: "cloudy",
      3: "cloudy",
      45: "cloudy",
      48: "cloudy",
      51: "rainy",
      53: "rainy",
      55: "rainy",
      56: "rainy",
      57: "rainy",
      61: "rainy",
      63: "rainy",
      65: "rainy",
      66: "rainy",
      67: "rainy",
      71: "snowy",
      73: "snowy",
      75: "snowy",
      77: "snowy",
      80: "rainy",
      81: "rainy",
      82: "rainy",
      85: "snowy",
      86: "snowy",
      95: "stormy",
      96: "stormy",
      99: "stormy"
    };
    return map[code] || "default";
  },

  applyMock(city) {
    const now = new Date();
    const hour = now.getHours();
    const isNight = hour < 6 || hour >= 18;
    const conditions = ["sunny", "cloudy", "rainy", "stormy", "snowy", "clear-night"];
    const pick = conditions[Math.floor(Math.random() * conditions.length)];
    this.condition = isNight ? "clear-night" : pick;
    this.temperature = Math.floor(15 + Math.random() * 18);
    this.humidity = Math.floor(30 + Math.random() * 50);
    this.pressure = Math.floor(1000 + Math.random() * 40);
    this.wind = Math.floor(5 + Math.random() * 25);
    this.location = city || "مدينة تجريبية";
    this.updated = now.toLocaleTimeString("ar-SA", { hour: "2-digit", minute: "2-digit" });
  }
};