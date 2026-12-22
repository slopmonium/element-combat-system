"""Repaints scanned surfaces (CC0, from polyhaven.com) for the world's shaders.

The scans keep their relief but lose their colour and their small noise, so that they fit
the painted look. Each becomes one tileable texture:
R, G: how the surface leans along u and v, B: hollows (dark) and ridges (bright), A: tone.
What Tarry is built of comes as one picture with a square for each, which Godot cuts into the
layers of a texture array.

Scans are downloaded once, into tools/textures/scans."""
import json
import urllib.request
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
SCANS = HERE / 'scans'
OUT_DIR = HERE.parents[1] / 'assets/textures/surfaces'
SIZE = 512

# Name: scan, brush radius in pixels of the 1K scan, strength of its relief
SURFACES = {
    'rock': ('rock_face_03', 7, 1.2),
    'bark': ('sakura_bark', 5, 2.4),
    'turf': ('forrest_ground_01', 5, 2.0),
}
# The layers of tarry.png, from the top. built.gdshader counts them the same way.
TARRY = [
    ('rock_face_03', 7, 1.2),
    ('painted_plaster_wall', 8, 2.2),
    ('rough_wood', 4, 1.5),
    ('roof_slates_02', 3, 1.6),
    ('rocks_ground_02', 6, 1.6),
    ('sakura_bark', 5, 2.4),
]
SHADES = 64  # for each channel, which halves the file


def fetch(url):
    request = urllib.request.Request(url, headers={'User-Agent': 'texture-fetch'})
    return urllib.request.urlopen(request, timeout=60).read()


def scan(name, layer):
    path = SCANS / f'{name}_{layer}.jpg'
    if not path.exists():
        SCANS.mkdir(exist_ok=True)
        files = json.loads(fetch(f'https://api.polyhaven.com/files/{name}'))
        path.write_bytes(fetch(files[layer]['1k']['jpg']['url']))
    return np.asarray(Image.open(path).convert('RGB'), np.float32) / 255


def blur(image, spread):
    """Gaussian blur that wraps around the edges."""
    rows, columns = (np.fft.fftfreq(n) for n in image.shape[:2])
    kernel = np.exp(-2 * (np.pi * spread) ** 2 * (rows[:, None] ** 2 + columns[None] ** 2))
    return np.fft.ifft2(np.fft.fft2(image, axes=(0, 1)) * kernel[..., None], axes=(0, 1)).real


def window(image, radius):
    """Mean over the square whose first corner is the pixel, wrapping around the edges."""
    for axis in (0, 1):
        total = np.cumsum(np.concatenate([image, image.take(range(radius + 1), axis)], axis, dtype=np.float64), axis)
        total = np.concatenate([np.zeros_like(total.take([0], axis)), total], axis)
        count = image.shape[axis]
        image = (total.take(range(radius + 1, radius + 1 + count), axis) - total.take(range(count), axis)) / (radius + 1)
    return image


def brushed(layers, guide, radius):
    """Kuwahara filter: each pixel takes the calmest of its four neighbouring squares, which
    leaves flat strokes with crisp edges, like paint."""
    means = window(layers, radius)
    unrest = window(guide ** 2, radius) - window(guide, radius) ** 2
    shifts = [(a, b) for a in (0, radius) for b in (0, radius)]
    unrests = np.stack([np.roll(unrest, shift, (0, 1))[..., 0] for shift in shifts])
    calmest = unrests.argmin(0)
    return sum(np.roll(means, shift, (0, 1)) * (calmest == i)[..., None] for i, shift in enumerate(shifts))


def evened(image, spread, contrast):
    """Local differences only, centred on a half: a large stain would show how the texture repeats."""
    image = image - blur(image, spread)
    return np.clip(0.5 + image / image.std() * contrast, 0, 1)


def repaint(name, radius, strength):
    lean = (scan(name, 'nor_gl')[..., :2] * 2 - 1) * (1, -1)  # green points up, v points down
    height = scan(name, 'Displacement')[..., :1]
    colour = scan(name, 'Diffuse') @ np.array([[0.3], [0.59], [0.11]])
    layers = np.dstack([lean - lean.mean((0, 1)), evened(height, 40, 0.2), evened(colour, 70, 0.17)])
    layers = brushed(brushed(layers, layers[..., 3:], radius), layers[..., 2:3], radius // 2)
    layers[..., :2] = np.clip(layers[..., :2] * strength, -1, 1) * 0.5 + 0.5
    pixels = (np.clip(layers, 0, 1) * 255).round().astype(np.uint8)
    halves = [Image.fromarray(pixels[..., i]).resize((SIZE, SIZE), Image.BOX) for i in range(4)]
    return Image.merge('RGBA', halves)


if __name__ == '__main__':
    OUT_DIR.mkdir(exist_ok=True)
    for surface, recipe in SURFACES.items():
        repaint(*recipe).save(OUT_DIR / f'{surface}.png', optimize=True)
        print(surface)
    strip = Image.new('RGBA', (SIZE, SIZE * len(TARRY)))
    for layer, recipe in enumerate(TARRY):
        strip.paste(repaint(*recipe).point(lambda value: round(value / 255 * (SHADES - 1)) * 255 // (SHADES - 1)), (0, SIZE * layer))
    strip.save(OUT_DIR / 'tarry.png', optimize=True)
    print('tarry')
