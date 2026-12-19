const UI = {
  updateClock() {
    const now = new Date();
    const clocks = document.querySelectorAll("#main-clock, #lock-clock");
    clocks.forEach((el) => {
      el.textContent = Utils.formatTime(now);
    });
    const dates = document.querySelectorAll("#main-date, #lock-date");
    dates.forEach((el) => {
      el.textContent = Utils.formatDate(now);
    });
  },

  init() {
    setInterval(() => this.updateClock(), 1000);
    this.updateClock();
  },
};
