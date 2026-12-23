"""Builds the Wing 1 mesh kit as art/export/kit.obj plus kit.json. All models are original.

Run: python art/build_kit.py. Blender then imports the OBJ, smooths it and exports kit.glb.

Everything is written in Roblox axes and studs: x right, y up, front of a prop toward -z.
Each mesh stands in for one greybox part and is stretched to that part's Size, so the parts keep
their names, sizes and colours, and anomalies work the same. One mesh = one colour.
"""
import json
import math
import os

PIECES = {}


def piece(fn):
    PIECES[fn.__name__] = fn
    return fn


def rot(x=0, y=0, z=0):
    """A turn about z, then x, then y, in degrees."""
    cx, sx, cy, sy, cz, sz = (f(math.radians(a)) for a in (x, y, z) for f in (math.cos, math.sin))

    def turn(p):
        a, b, c = p
        a, b = a * cz - b * sz, a * sz + b * cz
        b, c = b * cx - c * sx, b * sx + c * cx
        return (a * cy + c * sy, b, -a * sy + c * cy)
    return turn


def unit(v):
    n = math.sqrt(sum(c * c for c in v)) or 1
    return tuple(c / n for c in v)


def cross(a, b):
    return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


class Shape:
    def __init__(self):
        self.verts, self.faces = [], []

    def _add(self, verts, faces, at=(0, 0, 0), r=None):
        base = len(self.verts)
        for v in verts:
            v = r(v) if r else v
            self.verts.append(tuple(v[i] + at[i] for i in range(3)))
        self.faces += [[base + i for i in f] for f in faces]
        return self

    def box(self, size, at=(0, 0, 0), bevel=0.08, r=None, taper=1.0, segments=2):
        half = [c / 2 for c in size]
        b = min(bevel, min(size) * 0.45)
        lines = []
        for h in half:
            if b <= 0:
                lines.append([-h, h])
            else:
                soft = [b / 2] if segments > 2 else []
                lines.append([-h] + [-h + c for c in soft] + [-h + b, h - b] + [h - c for c in soft] + [h])
        index, verts, faces = {}, [], []

        def vertex(p):
            key = tuple(round(c, 6) for c in p)
            if key not in index:
                q = [max(-h + b, min(h - b, c)) for c, h in zip(p, half)]
                d = unit([a - c for a, c in zip(p, q)])
                out = [c + b * e for c, e in zip(q, d)] if b > 0 else list(p)
                k = 1 + (taper - 1) * (out[1] / size[1] + 0.5)
                index[key] = len(verts)
                verts.append((out[0] * k, out[1], out[2] * k))
            return index[key]
        for axis in range(3):
            u, v = (axis + 1) % 3, (axis + 2) % 3
            for sign in (-1, 1):
                for i in range(len(lines[u]) - 1):
                    for j in range(len(lines[v]) - 1):
                        quad = []
                        for du, dv in ((0, 0), (1, 0), (1, 1), (0, 1)):
                            p = [0, 0, 0]
                            p[axis], p[u], p[v] = sign * half[axis], lines[u][i + du], lines[v][j + dv]
                            quad.append(vertex(p))
                        faces.append(quad if sign > 0 else quad[::-1])
        return self._add(verts, faces, at, r)

    def ball(self, size, at=(0, 0, 0), r=None, u=16, v=10):
        verts, faces = [(0, size[1] / 2, 0)], []
        for j in range(1, v):
            t = math.pi * j / v
            for i in range(u):
                a = 2 * math.pi * i / u
                verts.append((size[0] / 2 * math.sin(t) * math.cos(a), size[1] / 2 * math.cos(t), size[2] / 2 * math.sin(t) * math.sin(a)))
        verts.append((0, -size[1] / 2, 0))
        for i in range(u):
            n = (i + 1) % u
            faces.append([0, 1 + n, 1 + i])
            for j in range(v - 2):
                a, b = 1 + j * u, 1 + (j + 1) * u
                faces.append([a + i, a + n, b + n, b + i])
            faces.append([len(verts) - 1, 1 + (v - 2) * u + i, 1 + (v - 2) * u + n])
        return self._add(verts, faces, at, r)

    def loft(self, rings, close=True, loop=False, at=(0, 0, 0), r=None):
        n, m, faces = len(rings[0]), len(rings), []
        for j in range(m if loop else m - 1):
            a, b = j * n, (j + 1) % m * n
            faces += [[a + i, a + (i + 1) % n, b + (i + 1) % n, b + i] for i in range(n)]
        if close and not loop:
            faces += [list(range(n))[::-1], [(m - 1) * n + i for i in range(n)]]
        return self._add([p for ring in rings for p in ring], faces, at, r)

    def lathe(self, profile, at=(0, 0, 0), r=None, seg=20, squash=1.0):
        """profile: (radius, height) from bottom to top."""
        rings = [[(max(rad, 0.004) * math.cos(a), y, max(rad, 0.004) * math.sin(a) * squash)
                  for a in (2 * math.pi * i / seg for i in range(seg))] for rad, y in profile]
        return self.loft(rings, at=at, r=r)

    def tube(self, pts, radii, sides=8, loop=False, at=(0, 0, 0), r=None):
        if not isinstance(radii, (list, tuple)):
            radii = [radii] * len(pts)
        rings, normal = [], None
        for i, p in enumerate(pts):
            nxt = pts[(i + 1) % len(pts)] if loop or i < len(pts) - 1 else p
            prv = pts[i - 1] if loop or i > 0 else p
            t = unit([a - b for a, b in zip(nxt, prv)])
            if normal is None:
                normal = unit(cross(t, (0, 0, 1) if abs(t[2]) < 0.9 else (1, 0, 0)))
            d = sum(a * b for a, b in zip(normal, t))
            normal = unit([a - b * d for a, b in zip(normal, t)])
            other = cross(t, normal)
            rings.append([tuple(p[k] + (normal[k] * math.cos(a) + other[k] * math.sin(a)) * radii[i] for k in range(3))
                          for a in (2 * math.pi * q / sides for q in range(sides))])
        return self.loft(rings, loop=loop, at=at, r=r)

    def plate(self, outline, depth, at=(0, 0, 0), r=None, bevel=0.0):
        """A flat shape in x/y, `depth` thick in z, with its front edge chamfered."""
        n = len(outline)
        area = sum(outline[i][0] * outline[(i + 1) % n][1] - outline[(i + 1) % n][0] * outline[i][1] for i in range(n))
        if area < 0:
            outline = outline[::-1]
        inset = []
        for i in range(n):
            a, p, c = outline[i - 1], outline[i], outline[(i + 1) % n]
            e, f = unit((p[0] - a[0], p[1] - a[1], 0)), unit((c[0] - p[0], c[1] - p[1], 0))
            m = unit((-e[1] - f[1], e[0] + f[0], 0))
            grow = bevel / max(0.5, m[0] * -e[1] + m[1] * e[0])
            inset.append((p[0] + m[0] * grow, p[1] + m[1] * grow))
        layers = [[(x, y, depth / 2) for x, y in outline], [(x, y, -depth / 2 + bevel) for x, y in outline]]
        if bevel:
            layers.append([(x, y, -depth / 2) for x, y in inset])
        return self.loft(layers, at=at, r=r)


def arc(cx, cy, rx, ry, a0, a1, n):
    return [(cx + rx * math.cos(math.radians(a0 + (a1 - a0) * i / n)), cy + ry * math.sin(math.radians(a0 + (a1 - a0) * i / n)))
            for i in range(n + 1)]


# Portrait Hall ------------------------------------------------------------------------------------
@piece
def Frame(s):
    steps = [(0.0, 0.0), (0.0, -0.3), (0.1, -0.4), (0.2, -0.27), (0.27, -0.33), (0.35, -0.12), (0.35, 0.0)]
    rings = []
    for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
        rings.append([(sx * (2.025 - d), sy * (2.525 - d), z) for d, z in steps])
    s.loft(rings, close=False, loop=True)
    for sx in (-1, 1):
        for sy in (-1, 1):
            s.ball((0.5, 0.5, 0.34), (sx * 1.84, sy * 2.34, -0.25), u=10, v=6)
    s.ball((0.8, 0.34, 0.3), (0, 2.36, -0.27), u=12, v=6)


@piece
def Sitter1(s):  # broad shoulders and a high collar
    s.plate(arc(0, -0.9, 0.9, 1.5, 0, 180, 14), 0.12, bevel=0.03)
    s.box((0.75, 0.55, 0.14), (0, 0.55, 0), 0.05)


@piece
def Sitter2(s):  # narrow, with puffed sleeves
    s.plate([(-0.6, -0.9), (0.6, -0.9), (0.38, 0.1), (0.5, 0.75), (-0.5, 0.75), (-0.38, 0.1)], 0.12, bevel=0.03)
    for x in (-1, 1):
        s.ball((0.62, 0.8, 0.13), (x * 0.6, 0.35, 0), u=12, v=6)


@piece
def Sitter3(s):  # cloak
    s.plate([(-0.95, -0.9), (0.95, -0.9), (0.7, 0.2), (0.3, 0.9), (-0.3, 0.9), (-0.7, 0.2)], 0.12, bevel=0.03)
    s.box((0.14, 1.5, 0.15), (0, -0.1, 0), 0.03)


@piece
def Hair1(s):  # curls
    for i in range(9):
        a = math.radians(-10 + 200 * i / 8)
        s.ball((0.5, 0.5, 0.14), (0.68 * math.cos(a), 0.62 * math.sin(a), 0), u=10, v=6)


@piece
def Hair2(s):  # top hat
    s.box((1.9, 0.18, 0.14), (0, -0.4, 0), 0.05)
    s.box((1.2, 0.95, 0.13), (0, 0.1, 0), 0.06)


@piece
def Hair3(s):  # bob
    outer, inner = arc(0, 0, 0.95, 0.85, -30, 210, 18), arc(0, -0.05, 0.62, 0.45, 210, -30, 18)
    s.plate(outer + inner, 0.13, bevel=0.03)


@piece
def Hair4(s):  # crown
    s.plate([(-0.7, -0.4), (0.7, -0.4), (0.85, 0.4), (0.4, 0), (0, 0.5), (-0.4, 0), (-0.85, 0.4)], 0.13, bevel=0.03)


@piece
def BenchSeat(s):
    s.box((8, 0.28, 2.4), (0, -0.16, 0), 0.08)
    for i in range(4):
        s.box((1.9, 0.42, 2.2), (-2.94 + i * 1.96, 0.1, 0), 0.16, segments=3)


@piece
def BenchLeg(s):
    s.box((0.6, 0.2, 2), (0, 0.6, 0), 0.06)
    for z in (-0.7, 0.7):
        s.lathe([(0.12, -0.7), (0.2, -0.6), (0.13, -0.45), (0.22, 0.1), (0.16, 0.35), (0.26, 0.55)], (0, 0, z), seg=10)


@piece
def ClockRim(s):
    s.tube([(1.5 * math.cos(a), 1.5 * math.sin(a), 0) for a in (2 * math.pi * i / 28 for i in range(28))], 0.17, 8, loop=True)
    for i in range(12):
        a = math.radians(i * 30)
        s.box((0.1, 0.34 if i % 3 == 0 else 0.18, 0.08), (1.15 * math.sin(a), 1.15 * math.cos(a), 0), 0.0, rot(z=-i * 30))


@piece
def RopePost(s):
    s.lathe([(0.42, -1.5), (0.42, -1.42), (0.3, -1.34), (0.12, -1.22), (0.1, 0.95), (0.17, 1.0), (0.17, 1.12), (0.1, 1.18),
             (0.2, 1.3), (0.2, 1.4), (0.12, 1.5)], seg=14)


@piece
def RopeSag(s):
    n = 12
    s.tube([(-1.35 + 2.7 * i / n, -0.55 * (1 - (2 * i / n - 1) ** 2), 0) for i in range(n + 1)], 0.13, 8)


# Sculpture Court ------------------------------------------------------------------------------------
@piece
def Pedestal(s):
    s.box((3, 0.4, 3), (0, -1.0, 0), 0.08)
    s.box((2.75, 0.22, 2.75), (0, -0.72, 0), 0.08)
    s.box((2.5, 1.5, 2.5), (0, 0.05, 0), 0.06)
    s.box((2.75, 0.18, 2.75), (0, 0.82, 0), 0.07)
    s.box((3, 0.3, 3), (0, 1.05, 0), 0.08)


@piece
def Plaque(s):
    s.box((1.6, 0.7, 0.1), (0, 0, 0), 0.04)
    for y in (0.14, -0.02, -0.18):
        s.box((1.1 if y > 0 else 0.8, 0.06, 0.05), (0, y, -0.05), 0.0)


@piece
def StatueBody1(s):  # toga
    s.lathe([(0.75, -1.3), (0.7, -1.1), (0.55, -0.2), (0.58, 0.4), (0.72, 0.85), (0.6, 1.1), (0.25, 1.22), (0.22, 1.3)], seg=20, squash=0.62)
    for i in range(5):
        x = -0.5 + i * 0.25
        s.tube([(x * 1.2, -1.28, -0.34), (x, -0.4, -0.33), (x * 0.9 + 0.1, 0.4, -0.36)], [0.09, 0.07, 0.03], 6)
    s.tube([(-0.62, 0.95, -0.12), (0, 0.45, -0.42), (0.6, -0.1, -0.2)], [0.1, 0.14, 0.1], 8)


@piece
def StatueBody2(s):  # coat
    s.box((1.3, 1.5, 0.75), (0, 0.45, 0), 0.22, segments=3)
    s.lathe([(0.75, -1.3), (0.72, -1.2), (0.58, -0.2)], seg=18, squash=0.6)
    s.lathe([(0.32, 1.05), (0.24, 1.3)], seg=12)
    s.box((0.12, 1.5, 0.1), (0, 0.35, -0.38), 0.03)
    for y in (0.85, 0.45, 0.05):
        s.ball((0.14, 0.14, 0.1), (0.2, y, -0.4), u=8, v=5)


@piece
def StatueBody3(s):  # armour
    s.lathe([(0.55, -0.3), (0.62, 0.0), (0.72, 0.6), (0.66, 0.95), (0.3, 1.12), (0.24, 1.3)], seg=20, squash=0.65)
    for i in range(3):
        s.lathe([(0.75 - i * 0.07, -1.3 + i * 0.36), (0.68 - i * 0.07, -0.86 + i * 0.36)], seg=18, squash=0.62)
    s.box((0.16, 1.1, 0.12), (0, 0.4, -0.45), 0.05)


@piece
def StatueHead(s):  # rounded, with ears, brow and hair, so a turned head reads from behind
    s.ball((1.0, 1.2, 1.05), (0, 0, 0), u=18, v=12)
    s.ball((1.12, 0.8, 0.95), (0, 0.24, 0.16), u=16, v=8)
    s.box((0.7, 0.1, 0.14), (0, 0.3, -0.45), 0.04)
    for x in (-0.53, 0.53):
        s.ball((0.14, 0.3, 0.2), (x, 0, 0.02), u=8, v=6)


@piece
def Nose(s):
    s.box((0.25, 0.25, 0.4), (0, 0, 0), 0.08, taper=0.6)


@piece
def StatueArm(s):  # hangs down; hand at the bottom
    s.tube([(0, 0.95, 0), (0, 0.6, 0.02), (0, 0.05, 0.05), (0, -0.5, -0.02), (0, -0.7, -0.04)], [0.16, 0.24, 0.17, 0.13, 0.1], 10)
    s.ball((0.28, 0.36, 0.3), (0, -0.78, -0.04), u=10, v=6)


@piece
def StatueArmOut(s):  # held forward, palm up
    s.tube([(0, 0.02, 0.8), (0, 0.05, 0.45), (0, -0.02, 0), (0, 0.02, -0.45), (0, 0.04, -0.6)], [0.2, 0.24, 0.17, 0.13, 0.1], 10)
    s.ball((0.32, 0.2, 0.42), (0, 0.06, -0.62), u=10, v=6)


@piece
def StatueHat(s):
    s.lathe([(0.75, -0.25), (0.75, -0.17), (0.46, -0.12), (0.42, 0.2), (0.3, 0.25)], seg=20)


@piece
def StatueCape(s):
    n = 12
    def ring(y, w, d):
        front = [(-w + 2 * w * i / n, y, d - 0.1 * math.cos(i / n * math.pi * 4)) for i in range(n + 1)]
        return front + [(x, yy, z + 0.12) for x, yy, z in reversed(front)]
    s.loft([ring(-1.4, 1.0, 0.1), ring(-0.2, 0.85, 0.02), ring(0.9, 0.7, -0.05), ring(1.4, 0.45, -0.12)])


@piece
def StatueShield(s):
    s.plate([(-0.7, 0.8), (0.7, 0.8), (0.68, 0.0), (0.4, -0.5), (0, -0.8), (-0.4, -0.5), (-0.68, 0.0)], 0.12, (0.02, 0, 0), rot(y=90), bevel=0.04)
    s.ball((0.14, 0.4, 0.4), (-0.05, 0.12, 0), u=12, v=8)


@piece
def Column(s):
    s.box((2, 0.5, 2), (0, -6.75, 0), 0.08)
    s.lathe([(0.95, -6.5), (0.95, -6.2), (0.75, -6.05), (0.72, -5.8), (0.62, 5.6), (0.7, 5.75), (0.7, 5.9), (0.9, 6.3), (0.95, 6.5)], seg=20)
    s.box((2, 0.5, 2), (0, 6.75, 0), 0.08)


# Natural History ------------------------------------------------------------------------------------
@piece
def Spine(s):
    s.tube([(-3.5, -0.05, 0), (0, 0.08, 0), (3.5, -0.02, 0)], 0.13, 8)
    for i in range(12):
        x = -3.25 + i * 0.59
        s.ball((0.42, 0.42, 0.44), (x, 0, 0), u=8, v=6)
        s.box((0.14, 0.42, 0.1), (x, 0.24, 0), 0.03, rot(z=15), taper=0.6)


@piece
def Rib(s):
    for z in (-1, 1):
        s.tube([(0, 0.95, 0.08 * z), (0, 0.85, 0.6 * z), (0, 0.3, 0.95 * z), (0, -0.4, 0.85 * z), (0.03, -0.9, 0.35 * z)], [0.13, 0.13, 0.12, 0.1, 0.06], 7)


@piece
def Neck(s):
    s.tube([(-1.3, 0, 0), (0, 0.05, 0), (1.3, 0, 0)], [0.16, 0.14, 0.12], 8)
    for i in range(5):
        s.ball((0.42, 0.5 - i * 0.03, 0.5 - i * 0.03), (-1.05 + i * 0.52, 0, 0), u=8, v=6)


@piece
def Tail(s):  # thick toward +x, where it meets the body
    s.tube([(-2, 0, 0), (0, 0.02, 0), (2, 0, 0)], [0.05, 0.1, 0.15], 8)
    for i in range(9):
        k = 0.2 + 0.03 * i
        s.ball((0.3, k, k), (-1.8 + i * 0.45, 0, 0), u=8, v=6)


@piece
def SkullBack(s):
    s.ball((1.4, 1.25, 1.2), (0, 0.05, 0), u=16, v=10)
    s.box((0.9, 0.4, 1.0), (0.24, 0.32, 0), 0.18, segments=3)
    s.box((0.5, 0.7, 1.0), (-0.1, -0.33, 0), 0.15)


@piece
def Snout(s):
    s.box((1.5, 0.45, 0.95), (0, 0.07, 0), 0.16, segments=3)
    for i in range(6):
        for z in (-0.36, 0.36):
            s.lathe([(0.02, -0.3), (0.08, -0.08)], (-0.5 + i * 0.22, 0, z), seg=6)


@piece
def Jaw(s):
    s.box((1.4, 0.16, 0.9), (0, -0.045, 0), 0.06)
    for i in range(6):
        for z in (-0.36, 0.36):
            s.lathe([(0.07, 0.0), (0.02, 0.125)], (-0.45 + i * 0.22, 0, z), seg=6)


@piece
def DinoLeg(s):
    s.tube([(0.05, 2.1, 0), (-0.18, 0.4, 0), (-0.05, 0.1, 0)], [0.24, 0.15, 0.24], 8)
    s.tube([(-0.05, 0.1, 0), (0.1, -1.6, 0), (0.05, -1.9, 0)], [0.22, 0.12, 0.18], 8)
    for z in (-0.18, 0, 0.18):
        s.tube([(0.02, -1.95, 0), (0.32, -2.02, z)], [0.12, 0.06], 6)


@piece
def Ammonite(s):
    n = 60
    pts, rad = [], []
    for i in range(n + 1):
        a, k = i / n * math.pi * 5, i / n
        rr = 0.06 + 0.64 * k ** 1.2
        pts.append((rr * math.cos(a), rr * math.sin(a), 0))
        rad.append((0.03 + 0.17 * k) * (1 + 0.12 * math.cos(i * math.pi)))
    s.tube(pts, rad, 8)


@piece
def FossilBone(s):
    s.tube([(-1.1, 0, 0), (-0.6, 0, 0), (0.6, 0, 0), (1.1, 0, 0)], [0.24, 0.15, 0.15, 0.24], 10)
    for x in (-1.1, 1.1):
        for y in (-0.2, 0.2):
            s.ball((0.56, 0.5, 0.5), (x, y, 0), u=12, v=8)


@piece
def FossilSlab(s):
    s.plate([(-1.2, -0.7), (-0.4, -0.8), (0.9, -0.72), (1.2, -0.2), (1.1, 0.6), (0.3, 0.8), (-0.9, 0.72), (-1.15, 0.1)], 0.3, bevel=0.07)


@piece
def ClawPrint(s):
    for a in (-28, 0, 28):
        s.box((0.24, 0.9, 0.1), (math.sin(math.radians(a)) * 0.45, math.cos(math.radians(a)) * 0.45, 0), 0.04, rot(z=-a), taper=0.5)
    s.ball((0.5, 0.4, 0.1), (0, 0, 0), u=10, v=6)


@piece
def CaseTable(s):
    s.box((4, 0.25, 2.6), (0, 1.17, 0), 0.07)
    s.box((3.7, 0.7, 2.3), (0, 0.72, 0), 0.06)
    s.box((1.1, 0.14, 0.1), (0, 0.72, -1.17), 0.04)
    for x in (-1.6, 1.6):
        for z in (-0.95, 0.95):
            s.lathe([(0.12, -1.3), (0.18, -1.2), (0.12, -1.0), (0.2, 0.1), (0.24, 0.4)], (x, 0, z), seg=10)


@piece
def Wing(s):  # inner edge at -x
    s.plate([(-0.3, 0.05), (-0.1, 0.3), (0.15, 0.45), (0.3, 0.35), (0.24, 0.1), (0.05, 0.0), (0.18, -0.15), (0.16, -0.36), (-0.02, -0.45), (-0.2, -0.28), (-0.3, -0.05)], 0.1, bevel=0.02)


@piece
def Bird(s):  # faces -x
    s.ball((0.78, 0.6, 0.6), (0.06, -0.08, 0), rot(z=-15), u=14, v=10)
    s.ball((0.42, 0.42, 0.42), (-0.24, 0.19, 0), u=12, v=8)
    s.lathe([(0.09, 0), (0.01, 0.2)], (-0.4, 0.17, 0), rot(z=90), seg=8)
    s.box((0.45, 0.08, 0.26), (0.38, -0.16, 0), 0.03, rot(z=-20))
    for z in (-1, 1):
        s.ball((0.5, 0.34, 0.12), (0.12, -0.05, 0.29 * z), rot(z=-20), u=10, v=6)


@piece
def Trunk(s):
    s.tube([(0.1, -2.5, 0), (-0.05, -1.4, 0.03), (0.05, 0, -0.04), (-0.04, 1.4, 0.03), (0.03, 2.5, 0)], [0.3, 0.22, 0.2, 0.16, 0.12], 9)
    s.lathe([(0.3, -2.5), (0.18, -1.9)], seg=8)


@piece
def Branch(s):
    s.tube([(-1.5, 0.02, 0), (-0.5, -0.05, 0), (0.5, 0.04, 0), (1.5, 0, 0)], [0.1, 0.12, 0.13, 0.15], 8)


@piece
def GlobeStand(s):
    s.lathe([(1.0, -1.0), (1.0, -0.85), (0.75, -0.72), (0.3, -0.55), (0.22, 0.0), (0.32, 0.35), (0.6, 0.6), (0.62, 0.75), (0.45, 1.0)], seg=20)


@piece
def Continents(s):  # patches hugging a sphere of radius 2
    for lat, lon, w, h in ((35, 0, 55, 35), (-20, 25, 32, 45), (45, 100, 80, 40), (5, 115, 30, 30), (-28, 170, 42, 26), (30, 235, 45, 42), (-25, 265, 34, 48), (-82, 0, 180, 14)):
        n, rings = 14, []
        for k in (1.0, 0.75, 0.35):
            ring = []
            for i in range(n):
                a = 2 * math.pi * i / n
                wob = 1 + 0.22 * math.sin(3 * a + lon) + 0.12 * math.sin(5 * a + lat)
                la = math.radians(max(-89, min(89, lat + h / 2 * k * wob * math.sin(a))))
                lo = math.radians(lon + w / 2 * k * wob * math.cos(a))
                rad = 1.97 if k == 1.0 else 2.05
                ring.append((rad * math.cos(la) * math.cos(lo), rad * math.sin(la), rad * math.cos(la) * math.sin(lo)))
            rings.append(ring)
        s.loft(rings)


# Gift Shop --------------------------------------------------------------------------------------------
def plush_body(s, arm):
    s.ball((0.95, 1.05, 0.85), (0, 0, 0), u=14, v=10)
    for x in (-1, 1):
        s.ball((0.32, 0.5, 0.34), (x * 0.42, 0.12, -0.12), rot(z=x * arm), u=10, v=6)
        s.ball((0.4, 0.36, 0.55), (x * 0.3, -0.37, -0.28), u=10, v=6)


@piece
def PlushBody(s):
    plush_body(s, 35)


@piece
def PlushHead(s):
    s.ball((0.9, 0.82, 0.8), (0, 0, 0.03), u=16, v=10)
    s.ball((0.42, 0.32, 0.3), (0, -0.12, -0.35), u=10, v=6)


@piece
def EarRound(s):
    s.ball((0.35, 0.35, 0.18), u=10, v=8)


@piece
def EarLong(s):
    s.ball((0.24, 0.9, 0.16), u=10, v=8)


@piece
def EarPointed(s):
    s.lathe([(0.2, -0.2), (0.17, -0.1), (0.02, 0.22)], seg=8, squash=0.55)


@piece
def Mug(s):  # upright; handle toward +x
    s.lathe([(0.36, -0.5), (0.42, -0.44), (0.42, 0.46), (0.4, 0.5), (0.35, 0.5), (0.34, 0.4), (0.33, -0.36), (0.0, -0.38)], (-0.08, 0, 0), seg=18)
    s.tube([(0.3, 0.28, 0), (0.5, 0.24, 0), (0.56, 0, 0), (0.5, -0.24, 0), (0.3, -0.28, 0)], 0.06, 7)


@piece
def Till(s):
    s.box((1.8, 0.55, 1.5), (0, -0.375, 0), 0.08)
    s.plate([(-0.6, -0.12), (0.55, -0.12), (0.55, 0.45), (0.15, 0.45)], 1.5, (0.1, 0, 0.05), rot(y=90), bevel=0.04)
    s.box((0.9, 0.28, 0.2), (0, 0.51, 0.25), 0.05)
    for i in range(4):
        for k in range(3):
            s.box((0.2, 0.1, 0.14), (-0.45 + i * 0.3, 0.06 + k * 0.17, -0.42 + k * 0.17), 0.0)


@piece
def GlobeBase(s):
    s.lathe([(0.6, -0.2), (0.6, -0.1), (0.52, -0.04), (0.5, 0.08), (0.56, 0.13), (0.55, 0.2)], seg=20)


@piece
def Pine(s):
    s.lathe([(0.05, -0.4), (0.05, -0.28)], seg=8)
    for i in range(3):
        s.lathe([(0.2 - i * 0.045, -0.28 + i * 0.2), (0.02, 0.02 + i * 0.19)], seg=10)


@piece
def MusicBox(s):
    s.box((1.4, 0.62, 1), (0, 0.05, 0), 0.07)
    for x in (-0.55, 0.55):
        for z in (-0.36, 0.36):
            s.ball((0.2, 0.2, 0.2), (x, -0.3, z), u=8, v=6)
    s.tube([(0.68, 0.05, 0), (0.7, 0.05, 0)], 0.1, 8)


@piece
def MannequinTorso(s):
    s.lathe([(0.35, -1.2), (0.62, -1.1), (0.8, -0.75), (0.58, -0.1), (0.62, 0.2), (0.86, 0.75), (0.8, 1.0), (0.3, 1.12), (0.22, 1.2)], seg=20, squash=0.56)


@piece
def MannequinHead(s):
    s.ball((0.95, 1.2, 1.05), (0, 0.0, 0), u=18, v=12)
    s.box((0.12, 0.3, 0.16), (0, -0.02, -0.51), 0.05, taper=0.6)
    s.lathe([(0.22, -0.6), (0.2, -0.4)], seg=12)


# Anomaly extras ----------------------------------------------------------------------------------------
@piece
def DuckBody(s):
    s.ball((3.0, 2.4, 3.3), (0, -0.4, -0.05), u=18, v=12)
    s.lathe([(0.75, 0), (0.1, 1.1)], (0, 0.0, 1.0), rot(x=35), seg=12)
    for x in (-1, 1):
        s.ball((0.6, 1.2, 1.9), (x * 1.4, -0.2, 0.15), rot(x=-12), u=12, v=8)


@piece
def DuckBeak(s):
    s.ball((0.9, 0.22, 0.8), (0, 0.05, 0), rot(x=8), u=12, v=6)
    s.ball((0.7, 0.16, 0.6), (0, -0.09, 0.05), rot(x=-8), u=12, v=6)


@piece
def ConeBase(s):
    s.box((1.8, 0.2, 1.8), (0, 0, 0), 0.07)


@piece
def ConeBody(s):
    s.lathe([(0.68, -1.2), (0.62, -1.1), (0.2, 1.1), (0.14, 1.2)], seg=18)


@piece
def ConeStripe(s):
    s.lathe([(0.55, -0.3), (0.43, 0.3)], seg=18)


@piece
def Jacket(s):
    s.lathe([(0.92, -1.25), (0.8, -0.4), (0.84, 0.3), (1.0, 0.85), (0.92, 1.1), (0.4, 1.25)], seg=20, squash=0.6)
    for y in (0.6, 0.1, -0.4):
        s.ball((0.16, 0.16, 0.12), (0, y, -0.55), u=8, v=6)
    for x in (-1, 1):
        s.box((0.5, 0.12, 0.6), (x * 0.68, 1.06, 0), 0.05, rot(z=-x * 12))


@piece
def CapTop(s):
    s.lathe([(0.55, -0.25), (0.56, -0.05), (0.75, 0.12), (0.7, 0.22), (0.3, 0.25)], seg=20)


@piece
def CapPeak(s):
    s.plate(arc(0, -0.3, 0.65, 0.6, 0, 180, 12), 0.12, (0, 0, 0), rot(x=-90), bevel=0.02)


# Rooms -------------------------------------------------------------------------------------------------
@piece
def Locker(s):
    s.box((2, 7, 2), (0, 0, 0), 0.08)
    s.box((1.7, 6.5, 0.12), (0, 0, -1.0), 0.05)
    for y in (2.6, 2.3, 2.0):
        s.box((1.0, 0.1, 0.08), (0, y, -1.07), 0.0)
    s.box((0.14, 0.7, 0.16), (0.6, 0, -1.1), 0.05)


@piece
def SofaBase(s):
    s.box((8, 0.9, 3.4), (0, -0.85, 0), 0.15, segments=3)
    s.box((8, 1.9, 0.9), (0, 0.4, 1.25), 0.25, segments=3)
    for x in (-3.55, 3.55):
        s.box((0.9, 1.4, 3.4), (x, -0.1, 0), 0.28, segments=3)


@piece
def SofaCushion(s):
    s.box((2.95, 0.6, 2.4), (0, 0, 0), 0.2, segments=3)


@piece
def Vending(s):
    s.box((4, 8, 2.6), (0, 0, 0.1), 0.14)
    s.box((3.6, 1.0, 0.2), (0, 3.2, -1.25), 0.06)
    s.box((2.4, 0.8, 0.2), (-0.45, -2.9, -1.25), 0.06)
    s.box((0.6, 1.4, 0.2), (1.4, 0.4, -1.25), 0.06)


@piece
def Monitor(s):
    s.box((2.6, 1.9, 0.5), (0, 0, 0.1), 0.14)
    s.box((2.3, 1.6, 0.12), (0, 0, -0.2), 0.05)
    s.box((1.6, 1.2, 0.5), (0, 0, 0.45), 0.2)


@piece
def Sconce(s):
    s.box((0.7, 1.1, 0.15), (0, -0.1, 0.42), 0.06)
    s.tube([(0, -0.3, 0.4), (0, -0.45, 0.1), (0, -0.2, -0.05)], 0.07, 7)
    s.lathe([(0.15, -0.2), (0.24, -0.12), (0.18, -0.05)], (0, 0, -0.05), seg=12)


@piece
def Shade(s):
    s.lathe([(0.45, -0.4), (0.44, -0.38), (0.28, 0.4)], seg=16)


# Build --------------------------------------------------------------------------------------------------
def build():
    folder = os.path.join(os.path.dirname(os.path.abspath(__file__)), "export")
    os.makedirs(folder, exist_ok=True)
    report, count = {}, 0
    with open(os.path.join(folder, "kit.obj"), "w") as out:
        for name, fn in PIECES.items():
            shape = Shape()
            fn(shape)
            # Centre each piece, so its bounding box is the part it stands in for.
            lo = [min(v[i] for v in shape.verts) for i in range(3)]
            hi = [max(v[i] for v in shape.verts) for i in range(3)]
            mid = [(a + b) / 2 for a, b in zip(lo, hi)]
            out.write(f"o Kit_{name}\n")
            for v in shape.verts:
                out.write("v %.5f %.5f %.5f\n" % tuple(v[i] - mid[i] for i in range(3)))
            for f in shape.faces:
                out.write("f " + " ".join(str(count + i + 1) for i in f) + "\n")
            count += len(shape.verts)
            report[name] = {"tris": sum(len(f) - 2 for f in shape.faces),
                            "size": [round(b - a, 3) for a, b in zip(lo, hi)], "centre": [round(c, 3) for c in mid]}
    with open(os.path.join(folder, "kit.json"), "w") as out:
        json.dump(report, out, indent=1)
    return report


if __name__ == "__main__":
    result = build()
    for piece_name, info in result.items():
        print(piece_name, info["tris"], info["size"], info["centre"])
    print(len(result), "pieces,", sum(i["tris"] for i in result.values()), "triangles")
