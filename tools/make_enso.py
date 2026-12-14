#!/usr/bin/env python3
"""Generate the ensō (円相) brush-circle path on a 16-unit grid.

A filled outline. The brush lands at about 8 o'clock with a rounded, pressed
entry, swells as it climbs over the top, then thins along the right side into
a dry tail that stops short of the start, leaving the opening. The circle is
slightly eccentric and tilted so it reads as hand-drawn, not as a spinner.
Output: an SVG path string for Icons.qml (key "enso").
"""
import math

def enso(cx=8.0, cy=8.15, r=5.55, start=212.0, sweep=322.0, wmax=2.75, wtail=0.3, n=96):
    pts_o, pts_i = [], []
    for i in range(n + 1):
        t = i / n
        a = math.radians(start - sweep * t)                    # clockwise on screen
        # eccentric, tilted ellipse + slow breathing; tail drifts inward a little
        ex = 1.04 + 0.02 * math.sin(t * math.pi * 1.7)
        ey = 0.97
        rr = r * (1 - 0.05 * t ** 2.2)
        # width: fast press (0→12 %), held belly, long taper, dry tail
        press = 1 - (1 - min(t / 0.12, 1)) ** 2
        u = max(t - 0.30, 0) / 0.70
        taper = max(0.0, 1 - u ** 1.7)
        breath = 1 + 0.06 * math.sin(t * math.pi * 3.1)
        w = wtail + (wmax - wtail) * (0.6 + 0.4 * press) * taper * breath
        ux, uy = math.cos(a), -math.sin(a)
        tilt = math.radians(-8)
        x0, y0 = rr * ex * ux, rr * ey * uy
        x = cx + x0 * math.cos(tilt) - y0 * math.sin(tilt)
        y = cy + x0 * math.sin(tilt) + y0 * math.cos(tilt)
        # normal ≈ radial direction of the tilted ellipse
        nx, ny = x - cx, y - cy
        L = math.hypot(nx, ny); nx, ny = nx / L, ny / L
        pts_o.append((x + nx * w / 2, y + ny * w / 2))
        pts_i.append((x - nx * w / 2, y - ny * w / 2))
    # rounded entry cap: half-circle joining inner→outer at the start
    sx, sy = (pts_o[0][0] + pts_i[0][0]) / 2, (pts_o[0][1] + pts_i[0][1]) / 2
    rad = math.hypot(pts_o[0][0] - sx, pts_o[0][1] - sy)
    base = math.atan2(pts_i[0][1] - sy, pts_i[0][0] - sx)
    # sweep the cap on the side facing away from the direction of travel
    tx, ty = pts_o[1][0] - pts_o[0][0], pts_o[1][1] - pts_o[0][1]
    sign = 1 if (math.cos(base + math.pi / 2) * tx + math.sin(base + math.pi / 2) * ty) < 0 else -1
    cap = [(sx + rad * math.cos(base + sign * math.pi * k / 10), sy + rad * math.sin(base + sign * math.pi * k / 10)) for k in range(1, 10)]
    pts = pts_o + pts_i[::-1] + cap
    return "M%.2f %.2f " % pts[0] + " ".join("L%.2f %.2f" % p for p in pts[1:]) + " Z"

if __name__ == "__main__":
    print(enso())
