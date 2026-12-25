.pragma library
var NX = 64, NY = 12
function make() { const z = () => new Array(NX*NY).fill(0); return { x: z(), y: z(), px: z(), py: z(), held: [] } }
function link(s, a, b, rx, ry, k) {
    const dx = rx + s.x[b] - s.x[a], dy = ry + s.y[b] - s.y[a]
    const d = Math.sqrt(dx*dx + dy*dy), r = Math.sqrt(rx*rx + ry*ry)
    if (d < 0.01) return
    const f = (d - r) / d * k * (d > r ? 1 : 0.1)        // iplik uzamaz, ama katlanabilir
    const wa = a < NX ? 0 : b < NX ? 1 : 0.5, wb = b < NX ? 0 : a < NX ? 1 : 0.5
    s.x[a] += dx*f*wa; s.y[a] += dy*f*wa; s.x[b] -= dx*f*wb; s.y[b] -= dy*f*wb
}
function grab(s, mx, my, sx, sy) {
    s.held = []
    for (let k = NX; k < NX*NY; k++) {
        const q = Math.hypot((k%NX)*sx + s.x[k] - mx, Math.floor(k/NX)*sy + s.y[k] - my) / 85
        if (q < 1) s.held.push({ k: k, w: 1 - q*q, x: s.x[k], y: s.y[k] })
    }
    return s.held.length > 0
}
function step(s, sx, sy, dx, dy, dt) {
    let m = 0
    const drag = Math.exp(-2.5*dt)                        // hava direnci
    for (let k = NX; k < NX*NY; k++) {
        const w = 9000 / (Math.floor(k/NX)*sy) * dt*dt    // sarkaç: g / L
        const x = s.x[k], y = s.y[k], vx = (x - s.px[k])*drag, vy = (y - s.py[k])*drag
        s.px[k] = x; s.py[k] = y
        s.x[k] = x + vx - w*x; s.y[k] = y + vy - (y > 0 ? 3 : 1)*w*y
        m = Math.max(m, Math.abs(x), Math.abs(y), Math.abs(vx)*20)
    }
    for (let it = 0; it < 4; it++) {
        for (const h of s.held) { s.x[h.k] += (h.x + dx - s.x[h.k])*h.w; s.y[h.k] += (h.y + dy - s.y[h.k])*h.w }
        for (let k = 0; k < NX*NY; k++) {
            const right = k % NX < NX-1, down = k < NX*(NY-1)
            if (right) link(s, k, k+1, sx, 0, 0.9)
            if (down) link(s, k, k+NX, 0, sy, 0.9)
            if (right && down) link(s, k, k+NX+1, sx, sy, 0.3)
        }
    }
    return m
}
function brush(s, mx, my, dx, dy, sx, sy) {
    for (let k = NX; k < NX*NY; k++) {
        const w = 1 - Math.hypot((k%NX)*sx - mx, Math.floor(k/NX)*sy - my) / 50
        if (w > 0) { s.px[k] -= dx*0.1*w; s.py[k] -= dy*0.1*w }
    }
}
function encode(c, s, sx, sy) {
    const enc = v => Math.max(0, Math.min(255, Math.round(128 + v/1.575))), held = {}
    for (const h of s.held) held[h.k] = h.w
    for (let k = 0; k < NX*NY; k++) {
        const i = k % NX, j = Math.floor(k/NX)
        const e = (s.x[i < NX-1 ? k+1 : k] - s.x[i > 0 ? k-1 : k]) / (2*sx) + (s.y[j < NY-1 ? k+NX : k] - s.y[j > 0 ? k-NX : k]) / (2*sy)
        const shade = Math.min(0.45, Math.abs(e)*0.7 + (held[k] || 0)*0.18)
        c.fillStyle = "rgb(" + enc(s.x[k]) + "," + enc(s.y[k]) + "," + Math.round(shade*255) + ")"
        c.fillRect(i, j, 1, 1)
    }
}
