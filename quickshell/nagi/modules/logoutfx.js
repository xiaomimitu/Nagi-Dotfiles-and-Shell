.pragma library
// Canvas drawing for the logout screen. t = seconds since an action was picked (0 = idle).
const TAU = Math.PI * 2;
const clamp = v => Math.max(0, Math.min(1, v));
const ease = v => { v = clamp(v); return v * v * (3 - 2 * v); };
const out3 = v => 1 - Math.pow(1 - clamp(v), 3);
function rnd(i, k) { const x = Math.sin(i * 127.1 + k * 311.7) * 43758.5453; return x - Math.floor(x); }

function dot(g, x, y, r, col, a) {
    g.globalAlpha = a; g.fillStyle = col;
    g.beginPath(); g.arc(x, y, r, 0, TAU); g.fill();
}
function ring(g, x, y, r, col, a, w, from, len) {
    g.globalAlpha = clamp(a); g.strokeStyle = col; g.lineWidth = w;
    g.beginPath(); g.arc(x, y, Math.max(1, r), from || 0, (from || 0) + (len || TAU)); g.stroke();
}
function glow(g, x, y, r, col, a) {
    for (let i = 6; i >= 1; i--) dot(g, x, y, r * i / 6, col, clamp(a) * 0.13);
}

// rippling dot grid and the rings around the clock
function back(g, w, h, now, t, c) {
    g.reset();
    const cx = w / 2, cy = h / 2, far = Math.hypot(cx, cy), pull = ease((t - 0.3) / 1.6);
    const gone = clamp((t - 2.0) / 0.3);
    // god rays: faint while idle, blazing behind the logo
    const lit = 0.05 + 0.2 * ease((t - 2.6) / 0.8) - 0.25 * ease((t - 5.3) / 0.4);
    for (let i = 0; i < 24 && lit > 0; i++) {
        const a = i / 24 * TAU + now * (i % 2 ? 0.09 : -0.06) + t * 0.3, half = 0.035 + rnd(i, 30) * 0.05;
        g.globalAlpha = lit * (0.4 + 0.6 * Math.abs(Math.sin(now * 1.7 + i))); g.fillStyle = c[i % 2];
        g.beginPath(); g.moveTo(cx, cy);
        g.lineTo(cx + Math.cos(a - half) * far, cy + Math.sin(a - half) * far);
        g.lineTo(cx + Math.cos(a + half) * far, cy + Math.sin(a + half) * far);
        g.lineTo(cx, cy); g.fill();
    }
    if (gone >= 1) return;
    g.fillStyle = c[0];
    const step = 24;
    for (let y = step / 2; y < h; y += step) {
        for (let x = step / 2; x < w; x += step) {
            const dx = x - cx, dy = y - cy, d = Math.hypot(dx, dy);
            const wave = Math.pow(Math.max(0, Math.sin(d * 0.028 - now * 2.6 - t * t * 4)), 4);
            const k = 1 - pull * (1 - d / far * 0.5);
            const twist = pull * pull * 2.2 * (1 - d / far);
            const px = cx + (dx * Math.cos(twist) - dy * Math.sin(twist)) * k;
            const py = cy + (dx * Math.sin(twist) + dy * Math.cos(twist)) * k;
            const s = 1.2 + wave * 3.2;
            g.globalAlpha = (0.12 + wave * 0.6) * (1 - gone);
            g.fillRect(px - s / 2, py - s / 2, s, s);
        }
    }
    const spin = now * 0.5 + t * t * 2.4, base = Math.min(w, h) * 0.2 * (1 - pull * 0.75);
    for (let i = 0; i < 3; i++) {
        const r = base * (1 + i * 0.22), dir = i % 2 ? -1 : 1;
        ring(g, cx, cy, r, c[i % 2], (0.85 - i * 0.22) * (1 - gone), 4 - i, spin * dir + i * 2, TAU * 0.62);
        ring(g, cx, cy, r, c[i % 2], (0.85 - i * 0.22) * (1 - gone), 4 - i, spin * dir + i * 2 + TAU * 0.72, TAU * 0.16);
        dot(g, cx + Math.cos(spin * dir + i * 2) * r, cy + Math.sin(spin * dir + i * 2) * r, 6 - i, c[2], 1 - gone);
    }
}

// jagged arcs from the screen edges into the core
function lightning(g, cx, cy, far, now, k, c) {
    const frame = Math.floor(now * 18);
    for (let b = 0; b < 7; b++) {
        const a = rnd(b, frame) * TAU;
        g.globalAlpha = k * (0.35 + rnd(b, frame + 3) * 0.65); g.strokeStyle = b % 2 ? c[1] : "#ffffff"; g.lineWidth = 1 + k * 2;
        g.beginPath(); g.moveTo(cx + Math.cos(a) * far, cy + Math.sin(a) * far);
        for (let s = 1; s <= 9; s++) {
            const r = far * (1 - s / 9), off = s < 9 ? (rnd(b * 11 + s, frame) - 0.5) * 70 : 0;
            g.lineTo(cx + Math.cos(a) * r - Math.sin(a) * off, cy + Math.sin(a) * r + Math.cos(a) * off);
        }
        g.stroke();
    }
}
function fireworks(g, w, h, t, c) {
    for (let n = 0; n < 11; n++) {
        const u = (t - 3.0 - n * 0.2) / 1.1;
        if (u <= 0 || u >= 1) continue;
        const x = w * (n % 2 ? 0.08 + rnd(n, 40) * 0.24 : 0.68 + rnd(n, 40) * 0.24), y = h * (0.12 + rnd(n, 41) * 0.55);
        const r = h * (0.14 + rnd(n, 42) * 0.14) * out3(u), drop = u * u * h * 0.09;
        for (let col = 0; col < 2; col++) {
            g.globalAlpha = 1 - u; g.strokeStyle = c[(n + col) % 3]; g.lineWidth = 2.5; g.beginPath();
            for (let i = col; i < 56; i += 2) {
                const a = i / 56 * TAU, k = col ? 0.62 : 1;
                g.moveTo(x + Math.cos(a) * r * k * 0.72, y + Math.sin(a) * r * k * 0.72 + drop * 0.6);
                g.lineTo(x + Math.cos(a) * r * k, y + Math.sin(a) * r * k + drop);
            }
            g.stroke();
        }
    }
}
function confetti(g, w, h, t, c) {
    const age = t - 2.9;
    if (age <= 0) return;
    for (let col = 0; col < 3; col++) {
        g.fillStyle = c[col]; g.globalAlpha = 0.9;
        for (let i = col; i < 210; i += 3) {
            const y = -30 - rnd(i, 50) * h * 0.9 + age * h * (0.35 + rnd(i, 51) * 0.35);
            if (y < -10 || y > h) continue;
            const flip = Math.abs(Math.cos(t * (4 + rnd(i, 52) * 6) + i));
            g.fillRect(rnd(i, 53) * w + Math.sin(t * 2 + i) * 20, y, 3 + 7 * flip, 4 + rnd(i, 54) * 6);
        }
    }
}

// the distro logo assembled from particles of its own colours
function swarm(g, w, h, t, pts) {
    const cx = w / 2, cy = h / 2, far = Math.hypot(cx, cy);
    const gather = ease((t - 2.55) / 0.95), collapse = ease((t - 5.35) / 0.4);
    const size = Math.min(w, h) * 0.5 * beat(t) * (1 - collapse);
    const turn = lean(t), cs = Math.cos(turn), sn = Math.sin(turn);
    const solid = ease((t - 3.45) / 0.5);          // the real logo takes over
    let last = "";
    g.globalAlpha = gather * (1 - solid * 0.8);
    for (let i = 0; i < pts.length; i++) {
        const p = pts[i];
        const z = (rnd(i, 3) - 0.5) * 0.14;
        const x = p.x * cs + z * sn, depth = z * cs - p.x * sn, persp = 1 + depth * 0.35;
        const a = rnd(i, 11) * TAU, r = far * (0.15 + rnd(i, 12)) * 0.8;
        const sx = cx + Math.cos(a) * r, sy = cy + Math.sin(a) * r;
        const stray = solid * (rnd(i, 14) < 0.12 ? 0.25 + rnd(i, 15) * 0.5 : 0);   // some keep orbiting as a halo
        const tx = cx + x * size * persp * (1 + stray), ty = cy + p.y * size * persp * (1 + stray);
        const d = (2 + rnd(i, 13) * 2.4) * persp * (1 - collapse * 0.6);
        if (p.c !== last) { g.fillStyle = p.c; last = p.c; }
        g.fillRect(sx + (tx - sx) * gather - d / 2, sy + (ty - sy) * gather - d / 2, d, d);
    }
}
function beat(t) { return 1 + 0.08 * Math.pow(Math.max(0, Math.sin(t * 9)), 6); }
function lean(t) { return Math.sin((t - 2.5) * 2.0) * 0.6; }

// sparks, singularity, burst, 3D distro logo, fireworks, implosion
function front(g, w, h, now, t, c, pts) {
    g.reset();
    const cx = w / 2, cy = h / 2, far = Math.hypot(cx, cy);
    if (t <= 0) {                                   // idle: slow rising sparks
        for (let i = 0; i < 90; i++) {
            const p = (rnd(i, 5) + now * (0.015 + rnd(i, 6) * 0.04)) % 1;
            const x = rnd(i, 4) * w + Math.sin(now + i) * 14;
            dot(g, x, h * (1 - p), 0.8 + rnd(i, 7) * 2.2, c[i % 3], Math.sin(p * Math.PI) * 0.75);
        }
        return;
    }
    if (t < 2.0) {                                  // matter falls into a glowing core
        const k = ease(t / 2.0);
        for (let col = 0; col < 3; col++) {
            g.globalAlpha = 0.85; g.strokeStyle = c[col]; g.lineWidth = 2; g.beginPath();
            for (let i = col; i < 240; i += 3) {
                const phase = (rnd(i, 8) + t * t * 0.55) % 1;
                const r = far * (1 - phase) * (0.35 + rnd(i, 9) * 0.65);
                const a = rnd(i, 10) * TAU + phase * phase * 5;
                g.moveTo(cx + Math.cos(a) * r, cy + Math.sin(a) * r);
                g.lineTo(cx + Math.cos(a - 0.09 * k) * (r + 34 * k * phase), cy + Math.sin(a - 0.09 * k) * (r + 34 * k * phase));
            }
            g.stroke();
        }
        if (t > 0.6) lightning(g, cx, cy, far, now, ease((t - 0.6) / 1.2), c);
        glow(g, cx, cy, 30 + k * k * 120 + Math.sin(now * 34) * 8 * k, c[0], k);
        dot(g, cx, cy, 4 + k * k * 22, c[2], k);
        return;
    }
    if (t < 3.1) {                                  // supernova
        const k = out3((t - 2.0) / 1.1), fade = 1 - clamp((t - 2.7) / 0.4) * 0.6;
        for (let col = 0; col < 3; col++) {
            g.globalAlpha = fade; g.strokeStyle = c[col]; g.lineWidth = 2.5; g.beginPath();
            for (let i = col; i < 420; i += 3) {
                const a = rnd(i, 11) * TAU, r = far * (0.15 + rnd(i, 12)) * k;
                const len = 90 * (1 - k) + 6;
                g.moveTo(cx + Math.cos(a) * r, cy + Math.sin(a) * r);
                g.lineTo(cx + Math.cos(a) * (r + len), cy + Math.sin(a) * (r + len));
            }
            g.stroke();
        }
        for (let i = 0; i < 4; i++) {
            const u = clamp((t - 2.0 - i * 0.12) / 0.8);
            if (u > 0) ring(g, cx, cy, out3(u) * far * 0.9, c[i % 3], 1 - u, 12 * (1 - u) + 1);
        }
        glow(g, cx, cy, 120 + k * 220, c[0], 1 - k);
    }
    if (t > 2.55) {
        const gather = ease((t - 2.55) / 0.95), collapse = ease((t - 5.35) / 0.4);
        if (gather > 0.6) glow(g, cx, cy, Math.min(w, h) * 0.46 * beat(t), c[0], (gather - 0.6) * (1 - collapse));
        for (let i = 0; i < 3 && t > 3.4; i++) {           // rings on every heartbeat
            const u = (t * 1.43 + i / 3) % 1;
            ring(g, cx, cy, Math.min(w, h) * (0.28 + u * 0.45), c[i], (1 - u) * 0.7 * (1 - collapse), 5 * (1 - u) + 1);
        }
        swarm(g, w, h, t, pts || []);
        fireworks(g, w, h, t, c);
        confetti(g, w, h, t, c);
        if (collapse > 0 && t < 5.95) dot(g, cx, cy, 18 * Math.sin(clamp((t - 5.35) / 0.6) * Math.PI), c[2], 1);
    }
    const flash = 1 - Math.abs(t - 2.02) / 0.22;    // white flash at the bang
    if (flash > 0) { g.globalAlpha = flash * 0.55; g.fillStyle = "#ffffff"; g.fillRect(0, 0, w, h); }
}
