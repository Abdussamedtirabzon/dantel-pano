.pragma library
function path(c, p) { c.beginPath(); p.forEach((q, i) => i ? c.lineTo(q[0], q[1]) : c.moveTo(q[0], q[1])) }
function line(c, a, b) { path(c, [a, b]); c.stroke() }
function dot(c, x, y, r, fill) { c.beginPath(); c.arc(x, y, r, 0, 2 * Math.PI); if (fill) c.fill(); else c.stroke() }
function resample(p, step) {
    const seg = []; let len = 0
    for (let i = 1; i < p.length; i++) { seg.push(Math.hypot(p[i][0]-p[i-1][0], p[i][1]-p[i-1][1])); len += seg[i-1] }
    const n = Math.max(1, Math.round(len / step)), out = [p[0]]
    let i = 0, done = 0
    for (let k = 1; k <= n; k++) {
        const d = len * k / n
        while (i < seg.length - 1 && done + seg[i] < d) done += seg[i++]
        const t = seg[i] ? (d - done) / seg[i] : 0
        out.push([p[i][0] + (p[i+1][0]-p[i][0]) * t, p[i][1] + (p[i+1][1]-p[i][1]) * t])
    }
    return out
}
// Fisto kenar: yaylar, delikler ve küçük boncuklar
function border(c, pts, s, lw) {
    c.lineWidth = lw * 2; path(c, pts); c.stroke()
    c.lineWidth = lw
    const p = resample(pts, s * 1.4)
    for (let i = 1; i < p.length; i++) {
        const a = p[i-1], b = p[i], ex = b[0]-a[0], ey = b[1]-a[1]
        const mx = (a[0]+b[0]) / 2, my = (a[1]+b[1]) / 2
        for (const k of [1.1, 0.7]) { c.beginPath(); c.moveTo(a[0], a[1]); c.quadraticCurveTo(mx+ey*k, my-ex*k, b[0], b[1]); c.stroke() }
        dot(c, mx+ey*0.18, my-ex*0.18, Math.hypot(ex, ey) * 0.1)
        for (let t = 0.2; t < 0.9; t += 0.2) {
            const u = 1-t, qx = mx+ey*1.25, qy = my-ex*1.25
            dot(c, u*u*a[0]+2*u*t*qx+t*t*b[0], u*u*a[1]+2*u*t*qy+t*t*b[1], lw*1.2, true)
        }
    }
}
function mesh(c, w, h, type, g) {
    if (type === 0) for (let x = -h; x < w+h; x += g) { line(c, [x,0], [x+h,h]); line(c, [x,0], [x-h,h]) }
    else if (type === 1) {
        for (let x = 0; x < w; x += g) line(c, [x,0], [x,h])
        for (let y = 0; y < h; y += g) line(c, [0,y], [w,y])
    } else {
        const r = g * 0.7, dx = r * Math.sqrt(3)
        for (let row = 0, y = 0; y < h+r; y += r*1.5, row++)
            for (let x = (row%2) * dx/2; x < w+dx; x += dx) {
                const p = []
                for (let i = 0; i <= 6; i++) p.push([x + r*Math.sin(i*Math.PI/3), y + r*Math.cos(i*Math.PI/3)])
                path(c, p); c.stroke()
            }
    }
}
function motif(c, type, x, y, r) {
    const at = (a, k) => [x + Math.cos(a)*r*k, y + Math.sin(a)*r*k]
    if (type === 0) {            // çiçek
        for (let i = 0; i < 6; i++) {
            const a = i*Math.PI/3, l = at(a-0.55, 1.1), m = at(a, 1.1), n = at(a+0.55, 1.1)
            c.beginPath(); c.moveTo(x, y); c.quadraticCurveTo(l[0], l[1], m[0], m[1]); c.quadraticCurveTo(n[0], n[1], x, y); c.stroke()
        }
    } else if (type === 1) {     // yıldız
        const p = []
        for (let i = 0; i <= 16; i++) p.push(at(i*Math.PI/8, i%2 ? 0.45 : 1.1))
        path(c, p); c.stroke(); dot(c, x, y, r*0.7)
    } else if (type === 2) {     // örümcek çarkı
        for (let i = 0; i < 12; i++) line(c, [x, y], at(i*Math.PI/6, 1))
        dot(c, x, y, r); dot(c, x, y, r*0.6)
        for (let i = 0; i < 12; i++) { const q = at(i*Math.PI/6, 1.2); dot(c, q[0], q[1], r*0.18) }
    } else {                     // kalp
        c.beginPath(); c.moveTo(x, y+r)
        c.bezierCurveTo(x-r*1.6, y-r*0.2, x-r*0.6, y-r*1.2, x, y-r*0.35)
        c.bezierCurveTo(x+r*0.6, y-r*1.2, x+r*1.6, y-r*0.2, x, y+r); c.stroke()
    }
    dot(c, x, y, r*0.22, true)
}
function shape(model, w, h, e) {
    const curve = f => { const a = []; for (let i = 0; i <= 120; i++) a.push(f(i/120)); return a }
    const top = [[0,0], [w,0]]
    if (model === 0) {           // üst köşelerden üçgen
        const L = w/2*e, H = h*0.85
        return { mirror: true, top: [[0,0]], edge: curve(t => { const u = 1-t; return [u*u*L + 0.6*u*t*L, 0.6*u*t*H + t*t*H] }) }
    }
    if (model === 1) return { top: top, edge: [[w, h*(0.15+0.4*e)], [0, h*(0.15+0.4*e)]] }
    if (model === 2) return { top: top, edge: curve(t => [w*(1-t), h*0.2 + h*0.5*e*Math.abs(Math.sin(t*Math.PI*3))]) }
    if (model === 3) return { top: [], edge: [[w/2*(1+e), 0], [w/2, h*0.85], [w/2*(1-e), 0]] }
    const z = []
    for (let i = 0; i <= 16; i++) z.push([w*(1-i/16), i%2 ? h*(0.2+0.55*e) : h*0.18])
    return { top: top, edge: z }
}
function draw(c, w, h, o, color) {
    c.strokeStyle = color; c.fillStyle = color
    const s = o.cell, lw = o.thread / 10, sh = shape(o.model, w, h, o.extent)
    const piece = () => {
        c.save(); path(c, sh.top.concat(sh.edge)); c.closePath(); c.fillStyle = "rgba(255,255,255,0.05)"; c.fill(); c.fillStyle = color; c.clip()
        c.lineWidth = lw*0.55; mesh(c, w, h, o.mesh, s/2)
        c.lineWidth = lw*1.4
        if (o.motif < 4)
            for (let row = 0, y = s*1.4; y < h; y += s*2.8, row++)
                for (let x = s*1.5 + (row%2)*s*1.7; x < w; x += s*3.4) motif(c, o.motif, x, y, s)
        c.restore()
        border(c, sh.edge, s, lw)
    }
    piece()
    if (sh.mirror) { c.save(); c.translate(w, 0); c.scale(-1, 1); piece(); c.restore() }
    if (o.frame) {
        const x0 = (w-o.pw)/2, y0 = o.py, x1 = x0+o.pw, y1 = y0+o.ph
        c.lineWidth = lw; line(c, [w/2,0], [x0,y0]); line(c, [w/2,0], [x1,y0])
        border(c, [[x0,y0], [x1,y0], [x1,y1], [x0,y1], [x0,y0]], s*0.6, lw)
    }
}
