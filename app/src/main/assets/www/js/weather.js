const WeatherService = {
  async fetchWeather(city) {
    try {
      const response = await fetch(
        `https://api.openweathermap.org/data/2.5/weather?q=${encodeURIComponent(
          city
        )}&units=metric&lang=ar`
      );
      if (!response.ok) throw new Error("City not found");
      return await response.json();
    } catch (error) {
      console.error("Weather fetch error:", error);
      return null;
    }
  },

  getIcon(condition) {
    const icons = {
      Clear: "☀️",
      Clouds: "☁️",
      Rain: "🌧️",
      Drizzle: "🌦️",
      Thunderstorm: "⛈️",
      Snow: "❄️",
      Mist: "🌫️",
      Smoke: "🌫️",
      Haze: "🌫️",
      Fog: "🌫️",
    };
    return icons[condition] || "☀️";
  },
};
