"""Contrast check for the relit map: can a player see each anomaly on the real screen?

Capture the view FairnessCheck.view() gives, before and after the anomaly, then:
    python art/check_contrast.py id left top right bottom before.jpg after.jpg [id ...]
For anomalies that only move on clients, give the same image twice: the exhibit is then
judged by the contrast inside it.
Colour difference is CIE Lab (about 2 is just visible side by side). Needs Pillow and numpy.
"""
import sys

import numpy as np
from PIL import Image

MIN_DIFFERENCE = 12  # mean over the changed pixels
MIN_AREA = 0.0004  # changed share of the screen (about 500 pixels at 1568 x 849)
MIN_INSIDE = 20  # spread of lightness inside an exhibit that moves


def lab(path):
    rgb = np.asarray(Image.open(path).convert("RGB")).astype(float) / 255
    lin = np.where(rgb <= 0.04045, rgb / 12.92, ((rgb + 0.055) / 1.055) ** 2.4)
    xyz = lin @ np.array([[0.4124, 0.2126, 0.0193], [0.3576, 0.7152, 0.1192], [0.1805, 0.0722, 0.9505]])
    xyz /= np.array([0.9505, 1.0, 1.089])
    f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16 / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])], -1)


def main(args):
    failed = 0
    for i in range(0, len(args), 7):
        name, rect, before, after = args[i], [float(v) for v in args[i + 1 : i + 5]], args[i + 5], args[i + 6]
        a = lab(before)
        h, w = a.shape[:2]
        l, t, r, b = int(rect[0] * w), int(rect[1] * h), int(rect[2] * w), int(rect[3] * h)
        if before == after:
            light = a[t:b, l:r, 0]
            spread = np.percentile(light, 95) - np.percentile(light, 5)
            ok = spread >= MIN_INSIDE
            print(f"{'pass' if ok else 'FAIL'}  {name:24} contrast inside the exhibit {spread:5.1f}")
        else:
            d = np.linalg.norm(lab(after)[t:b, l:r] - a[t:b, l:r], axis=-1)
            changed = d > 5
            area = changed.sum() / (w * h)
            mean = d[changed].mean() if changed.any() else 0
            ok = mean >= MIN_DIFFERENCE and area >= MIN_AREA
            print(f"{'pass' if ok else 'FAIL'}  {name:24} difference {mean:5.1f}  screen changed {area:.2%}")
        failed += not ok
    print(f"{failed} failed")
    return failed


if __name__ == "__main__":
    sys.exit(1 if main(sys.argv[1:]) else 0)
