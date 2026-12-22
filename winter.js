// Seasonal look: snow, a hat and drifts from 1 December to 8 January. The ❄ button turns it off for this browser.
// "?winter" in the address shows it on any date.
(() => {
  const now = new Date(), m = now.getMonth(), d = now.getDate();
  if (!(m === 11 || (m === 0 && d <= 8) || new URLSearchParams(location.search).has("winter"))) return;
  const root = document.documentElement, still = matchMedia("(prefers-reduced-motion: reduce)");
  const canvas = document.createElement("canvas"), ctx = canvas.getContext("2d");
  canvas.id = "snow"; canvas.setAttribute("aria-hidden", "true");
  let flakes = [], w = 0, h = 0, raf = 0, last = 0;

  const make = () => {
    const big = Math.random() < .3;
    return { x: Math.random() * w, y: Math.random() * h, r: big ? 5 + Math.random() * 5 : 1.2 + Math.random() * 1.8, big,
      v: 14 + Math.random() * 20, sway: Math.random() * 6.3, a: Math.random() * 6.3, spin: (Math.random() - .5) * .5 };
  };
  const resize = () => {
    const k = Math.min(devicePixelRatio || 1, 2); w = innerWidth; h = innerHeight;
    canvas.width = w * k; canvas.height = h * k; ctx.setTransform(k, 0, 0, k, 0, 0);
    const n = Math.min(90, Math.round(w * h / 13000)); while (flakes.length < n) flakes.push(make()); flakes.length = n; draw();
  };
  const draw = () => {
    ctx.clearRect(0, 0, w, h); ctx.strokeStyle = ctx.fillStyle = getComputedStyle(root).getPropertyValue("--flake"); ctx.lineCap = "round";
    for (const f of flakes) {
      if (!f.big) { ctx.beginPath(); ctx.arc(f.x, f.y, f.r, 0, 6.3); ctx.fill(); continue; }
      ctx.save(); ctx.translate(f.x, f.y); ctx.rotate(f.a); ctx.lineWidth = Math.max(1, f.r / 7); ctx.beginPath();
      for (let i = 0; i < 6; i++) {
        ctx.rotate(Math.PI / 3); ctx.moveTo(0, 0); ctx.lineTo(0, f.r);
        ctx.moveTo(-f.r * .28, f.r * .85); ctx.lineTo(0, f.r * .55); ctx.lineTo(f.r * .28, f.r * .85);
      }
      ctx.stroke(); ctx.restore();
    }
  };
  const step = (t) => {
    const dt = Math.min(.1, (t - last) / 1000); last = t;
    for (const f of flakes) {
      f.y += f.v * dt; f.sway += dt * .7; f.x += Math.sin(f.sway) * 9 * dt; f.a += f.spin * dt;
      if (f.y > h + 12) { f.y = -12; f.x = Math.random() * w; }
    }
    draw(); raf = requestAnimationFrame(step);
  };
  const run = () => { cancelAnimationFrame(raf); if (root.classList.contains("winter") && !still.matches) { last = performance.now(); raf = requestAnimationFrame(step); } else draw(); };

  const button = document.createElement("button");
  button.type = "button"; button.className = "winter-toggle"; button.textContent = "❄\uFE0E"; button.setAttribute("aria-label", "Зимнее оформление"); button.title = "Зимнее оформление";
  const set = (on) => { root.classList.toggle("winter", on); canvas.hidden = !on; button.setAttribute("aria-pressed", String(on)); run(); };
  button.onclick = () => { const on = !root.classList.contains("winter"); try { on ? localStorage.removeItem("winter") : localStorage.setItem("winter", "off"); } catch {} set(on); };
  document.body.prepend(canvas); document.body.append(button); document.querySelector("main h1, main h2")?.classList.add("winter-title");
  let off = false; try { off = localStorage.getItem("winter") === "off"; } catch {}
  addEventListener("resize", resize); still.addEventListener("change", run); set(!off); resize();
})();
