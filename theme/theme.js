(() => {
  const BADGE_ID = "sp-theme-badge";

  const init = () => {
    const player = window.Spicetify?.Player;
    if (!player || !window.Spicetify?.Platform) {
      setTimeout(init, 250);
      return;
    }

    const updateState = (badge) => {
      const playing = player.isPlaying();
      badge.classList.toggle("is-playing", playing);
      badge.title = playing ? "Playing" : "Paused";
    };

    const mount = () => {
      const nav = document.querySelector(".Root__nav-bar");
      if (!nav) return false;

      let badge = document.getElementById(BADGE_ID);
      if (!badge) {
        badge = document.createElement("div");
        badge.id = BADGE_ID;
        badge.textContent = "🦀 THEME ACTIVES";
        nav.appendChild(badge);
      }
      updateState(badge);
      return true;
    };

    player.addEventListener("onplaypause", () => {
      const badge = document.getElementById(BADGE_ID);
      if (badge) updateState(badge);
    });

    if (mount()) return;

    const observer = new MutationObserver(() => {
      if (mount()) observer.disconnect();
    });
    observer.observe(document.body, { childList: true, subtree: true });
  };

  init();
})();
