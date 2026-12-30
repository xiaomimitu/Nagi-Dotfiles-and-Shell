.pragma library
// Fireworks. Everything is computed from the time t, so no state is kept.
const TAU = Math.PI * 2;
function rnd(i, k) { const x = Math.sin(i * 91.7 + k * 47.3) * 43758.5453; return x - Math.floor(x); }

function draw(g, w, h, t, cols) {
    g.reset();
    const gap = 0.32, rise = 0.75, life = 1.7;
    const last = Math.floor(t / gap);
    for (let n = Math.max(0, last - 9); n <= last; n++) {
        const age = t - n * gap;
        const x = w * (0.08 + rnd(n, 1) * 0.84), top = h * (0.1 + rnd(n, 2) * 0.45);
        const col = cols[n % cols.length];
        if (age < rise) {                              // rocket
            const u = 1 - Math.pow(1 - age / rise, 2);
            const y = h - (h - top) * u;
            g.globalAlpha = 0.9; g.strokeStyle = col; g.lineWidth = 2.5;
            g.beginPath(); g.moveTo(x, y); g.lineTo(x, y + 30 * (1 - u) + 6); g.stroke();
            continue;
        }
        const s = (age - rise) / life;
        if (s >= 1) continue;
        const power = Math.min(w, h) * (0.14 + rnd(n, 3) * 0.14);
        const spread = 1 - Math.pow(1 - s, 3), fall = s * s * h * 0.09;
        if (s < 0.14) {
            g.globalAlpha = (0.14 - s) * 3; g.fillStyle = col;
            g.beginPath(); g.arc(x, top, power * 0.5, 0, TAU); g.fill();
        }
        g.globalAlpha = 1 - s; g.strokeStyle = col; g.lineWidth = 2.5 * (1 - s) + 0.5;
        g.beginPath();
        for (let i = 0; i < 64; i++) {
            const a = i / 64 * TAU + rnd(n, i + 9) * 0.2;
            const r = power * spread * (i % 2 ? 1 : 0.62) * (0.85 + rnd(i, n) * 0.3);
            const px = x + Math.cos(a) * r, py = top + Math.sin(a) * r + fall;
            const tail = 16 * (1 - s) + 2;
            g.moveTo(px, py); g.lineTo(px - Math.cos(a) * tail, py - Math.sin(a) * tail);
        }
        g.stroke();
    }
}
