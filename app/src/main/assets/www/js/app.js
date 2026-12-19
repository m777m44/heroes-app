document.addEventListener("DOMContentLoaded", () => {
  UI.init();

  const btnUnlock = document.getElementById("btn-unlock");
  if (btnUnlock) {
    btnUnlock.addEventListener("click", () => {
      const lockScreen = document.getElementById("lock-screen");
      const homeScreen = document.getElementById("home-screen");
      if (lockScreen) lockScreen.classList.remove("active");
      if (homeScreen) homeScreen.classList.add("active");
    });
  }

  const btnSettings = document.getElementById("btn-settings");
  const settingsPanel = document.getElementById("settings-panel");
  const btnSettingsClose = document.getElementById("btn-settings-close");

  if (btnSettings && settingsPanel) {
    btnSettings.addEventListener("click", () => {
      settingsPanel.classList.remove("hidden");
    });
  }

  if (btnSettingsClose && settingsPanel) {
    btnSettingsClose.addEventListener("click", () => {
      settingsPanel.classList.add("hidden");
    });
  }
});
