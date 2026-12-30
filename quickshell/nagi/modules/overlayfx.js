.pragma library
// Live layer drawn over the wallpaper; each theme picks one. cols = [accent, accent2, foreground]
const TAU = Math.PI * 2;
function rnd(i, k) { const x = Math.sin(i * 127.1 + k * 311.7) * 43758.5453; return x - Math.floor(x); }

function draw(kind, g, w, h, now, level, c) {
    g.reset();
    if (kind === "rays") {
        for (let i = 0; i < 9; i++) {
            const x = w * (i / 8) + Math.sin(now * 0.3 + i) * w * 0.05, half = w * (0.012 + rnd(i, 1) * 0.025);
            g.globalAlpha = 0.05 + 0.07 * Math.abs(Math.sin(now * 0.7 + i * 2)) + level * 0.08; g.fillStyle = c[i % 2];
            g.beginPath(); g.moveTo(w * 0.5, -h * 0.25); g.lineTo(x - half, h); g.lineTo(x + half, h); g.lineTo(w * 0.5, -h * 0.25); g.fill();
        }
    } else if (kind === "bokeh") {
        for (let i = 0; i < 28; i++) {
            const p = (rnd(i, 2) + now * (0.008 + rnd(i, 3) * 0.02)) % 1;
            const x = rnd(i, 4) * w + Math.sin(now * 0.4 + i) * 20, y = h * (1.1 - p * 1.2);
            const r = (6 + rnd(i, 5) * 26) * (1 + level * 0.35);
            g.fillStyle = c[i % 3];
            for (let k = 3; k >= 1; k--) {
                g.globalAlpha = 0.07 * Math.sin(p * Math.PI);
                g.beginPath(); g.arc(x, y, r * k / 3, 0, TAU); g.fill();
            }
        }
    } else if (kind === "meteors") {
        for (let i = 0; i < 9; i++) {
            const u = (now * (0.12 + rnd(i, 6) * 0.12) + rnd(i, 7)) % 1;
            const x = rnd(i, 8) * w * 1.3 - u * w * 0.45, y = rnd(i, 9) * h * 0.4 + u * h * 0.6;
            g.strokeStyle = c[i % 3]; g.lineWidth = 2;
            for (let k = 0; k < 3; k++) {
                g.globalAlpha = Math.sin(u * Math.PI) * (0.7 - k * 0.22);
                g.beginPath(); g.moveTo(x + k * 18, y - k * 24); g.lineTo(x + (k + 1) * 18, y - (k + 1) * 24); g.stroke();
            }
        }
    } else if (kind === "grid") {
        const top = h * 0.72;
        g.strokeStyle = c[0]; g.lineWidth = 1.5;
        for (let i = 0; i < 10; i++) {
            const u = ((i + now * 0.8) % 10) / 10, y = top + (h - top) * u * u;
            g.globalAlpha = u * (0.5 + level * 0.5); g.beginPath(); g.moveTo(0, y); g.lineTo(w, y); g.stroke();
        }
        g.strokeStyle = c[1]; g.globalAlpha = 0.3 + level * 0.4; g.beginPath();
        for (let i = -12; i <= 12; i++) { g.moveTo(w / 2 + i * w * 0.02, top); g.lineTo(w / 2 + i * w * 0.14, h); }
        g.stroke();
    }
    // twinkles on every theme
    g.fillStyle = c[2];
    for (let i = 0; i < 40; i++) {
        const tw = Math.pow(Math.max(0, Math.sin(now * (0.8 + rnd(i, 10)) + i * 5)), 8);
        if (tw < 0.05) continue;
        const x = rnd(i, 11) * w, y = rnd(i, 12) * h, r = 2 + tw * 6;
        g.globalAlpha = tw * 0.8;
        g.fillRect(x - r, y - 0.5, r * 2, 1); g.fillRect(x - 0.5, y - r, 1, r * 2);
    }
    // the screen edges thump with the music
    if (level > 0.03) {
        for (let k = 1; k <= 5; k++) {
            g.globalAlpha = level * 0.14; g.strokeStyle = c[k % 2]; g.lineWidth = k * 7;
            g.beginPath(); g.moveTo(0, 0); g.lineTo(w, 0); g.lineTo(w, h); g.lineTo(0, h); g.lineTo(0, 0); g.stroke();
        }
    }
}
