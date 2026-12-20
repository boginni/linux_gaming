"""Draws Linux Gaming's app icon: a gamepad with a play button, the launch the
app is for, on the purple of the user's other apps (vaibe_piano). Writes every
platform's files at the sizes they already have: icons/ (the template's
generated set), the tray icon in app_assets,
the Android and iOS runners' resources and the Linux
app_icon.png that feature_open_with reads. Needs Pillow.

    python3 tool/make_app_icon.py
"""

import io
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent

SUPERSAMPLING = 4

BACKGROUND_TOP = (88, 60, 158)
BACKGROUND_BOTTOM = (33, 0, 93)
PAD_TOP = (253, 247, 255)
PAD_BOTTOM = (214, 196, 255)
INK = (33, 0, 93)
PLAY = (124, 77, 255)
SHADOW = (12, 0, 40, 150)

CORNER_RADIUS = 0.225


def vertical_gradient(size, top, bottom):
    gradient = Image.new('RGBA', (1, size))

    for row in range(size):
        share = row / max(size - 1, 1)
        gradient.putpixel(
            (0, row),
            tuple(round(top[i] + (bottom[i] - top[i]) * share) for i in range(3))
            + (255,),
        )

    return gradient.resize((size, size))


def pad_mask(size, scale):
    """The gamepad's outline, [scale] of [size] wide, centred."""
    mask = Image.new('L', (size, size), 0)
    draw = ImageDraw.Draw(mask)
    offset = (1 - scale) / 2

    def box(left, top, right, bottom):
        return [
            (offset + left * scale) * size,
            (offset + top * scale) * size,
            (offset + right * scale) * size,
            (offset + bottom * scale) * size,
        ]

    draw.rounded_rectangle(box(0.06, 0.21, 0.94, 0.59), radius=0.17 * scale * size, fill=255)
    draw.rectangle(box(0.06, 0.38, 0.94, 0.56), fill=255)
    draw.ellipse(box(0.06, 0.31, 0.42, 0.81), fill=255)
    draw.ellipse(box(0.58, 0.31, 0.94, 0.81), fill=255)

    return mask


def pad_details(size, scale):
    """The d-pad and the four buttons, cut out of the pad, and the play button."""
    cutouts = Image.new('L', (size, size), 0)
    play = Image.new('L', (size, size), 0)
    cutout_draw = ImageDraw.Draw(cutouts)
    play_draw = ImageDraw.Draw(play)
    offset = (1 - scale) / 2

    def point(x, y):
        return ((offset + x * scale) * size, (offset + y * scale) * size)

    def length(value):
        return value * scale * size

    dpad_x, dpad_y = point(0.26, 0.40)
    arm = length(0.095)
    thickness = length(0.034)
    rounding = length(0.012)
    cutout_draw.rounded_rectangle(
        [dpad_x - arm, dpad_y - thickness, dpad_x + arm, dpad_y + thickness],
        radius=rounding,
        fill=255,
    )
    cutout_draw.rounded_rectangle(
        [dpad_x - thickness, dpad_y - arm, dpad_x + thickness, dpad_y + arm],
        radius=rounding,
        fill=255,
    )

    buttons_x, buttons_y = point(0.74, 0.40)
    spread = length(0.072)
    radius = length(0.036)

    for x, y in [(0, -1), (1, 0), (0, 1), (-1, 0)]:
        centre_x = buttons_x + x * spread
        centre_y = buttons_y + y * spread
        cutout_draw.ellipse(
            [centre_x - radius, centre_y - radius, centre_x + radius, centre_y + radius],
            fill=255,
        )

    play_x, play_y = point(0.505, 0.40)
    half_height = length(0.07)
    play_draw.polygon(
        [
            (play_x - half_height * 0.8, play_y - half_height),
            (play_x - half_height * 0.8, play_y + half_height),
            (play_x + half_height, play_y),
        ],
        fill=255,
    )

    return cutouts, play


def draw_pad(size, scale, with_shadow=True):
    layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    outline = pad_mask(size, scale)

    if with_shadow:
        shadow = Image.new('RGBA', (size, size), SHADOW)
        shadow_mask = outline.filter(ImageFilter.GaussianBlur(size * 0.025))
        shadow_mask = shadow_mask.transform(
            shadow_mask.size, Image.AFFINE, (1, 0, 0, 0, 1, -size * 0.025)
        )
        layer.paste(shadow, (0, 0), shadow_mask)

    layer.paste(vertical_gradient(size, PAD_TOP, PAD_BOTTOM), (0, 0), outline)

    cutouts, play = pad_details(size, scale)
    layer.paste(Image.new('RGBA', (size, size), INK + (255,)), (0, 0), cutouts)
    layer.paste(Image.new('RGBA', (size, size), PLAY + (255,)), (0, 0), play)

    return layer


def background(size, rounded):
    layer = vertical_gradient(size, BACKGROUND_TOP, BACKGROUND_BOTTOM)

    if rounded:
        mask = Image.new('L', (size, size), 0)
        ImageDraw.Draw(mask).rounded_rectangle(
            [0, 0, size - 1, size - 1], radius=CORNER_RADIUS * size, fill=255
        )
        transparent = Image.new('RGBA', (size, size), (0, 0, 0, 0))
        transparent.paste(layer, (0, 0), mask)

        return transparent

    return layer


def render(variant, size):
    """[variant] at [size] pixels, drawn larger and scaled down."""
    big = size * SUPERSAMPLING

    if variant == 'rounded':
        image = background(big, rounded=True)
        image.alpha_composite(draw_pad(big, 0.80))
    elif variant == 'full':
        image = background(big, rounded=False)
        image.alpha_composite(draw_pad(big, 0.80))
    elif variant == 'maskable':
        image = background(big, rounded=False)
        image.alpha_composite(draw_pad(big, 0.66))
    elif variant == 'foreground':
        image = draw_pad(big, 0.60)
    elif variant == 'background':
        image = background(big, rounded=False)
    elif variant == 'monochrome':
        image = Image.new('RGBA', (big, big), (0, 0, 0, 0))
        outline = pad_mask(big, 0.60)
        cutouts, play = pad_details(big, 0.60)
        holes = Image.new('L', (big, big), 0)
        holes.paste(255, (0, 0), cutouts)
        holes.paste(255, (0, 0), play)
        outline.paste(0, (0, 0), holes)
        image.paste((255, 255, 255, 255), (0, 0), outline)
    else:
        raise ValueError(variant)

    return image.resize((size, size), Image.LANCZOS)


def write(path, variant, opaque=False):
    path = ROOT / path
    size = Image.open(path).size[0] if path.exists() else 512
    image = render(variant, size)

    if opaque:
        image = image.convert('RGB')

    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path)


def main():
    write('linux/runner/resources/app_icon.png', 'rounded')
    tray_icon = ROOT / 'packages/app_assets/assets/images/tray_icon.png'
    tray_icon.parent.mkdir(parents=True, exist_ok=True)
    render('rounded', 64).save(tray_icon)

    for path in (ROOT / 'icons/web').glob('Icon-[0-9]*.png'):
        write(path.relative_to(ROOT), 'rounded')

    for path in (ROOT / 'icons/web').glob('Icon-maskable-*.png'):
        write(path.relative_to(ROOT), 'maskable')

    write('icons/web/apple-touch-icon.png', 'full', opaque=True)
    render('rounded', 48).save(
        ROOT / 'icons/web/favicon.ico', sizes=[(16, 16), (32, 32), (48, 48)]
    )

    for path in (ROOT / 'icons/ios').glob('*.png'):
        write(path.relative_to(ROOT), 'full', opaque=True)

    for path in (ROOT / 'ios/Runner/Assets.xcassets/AppIcon.appiconset').glob('*.png'):
        write(path.relative_to(ROOT), 'full', opaque=True)

    write('icons/android/play_store_512.png', 'full', opaque=True)

    layers = {
        'ic_launcher.png': 'rounded',
        'ic_launcher_foreground.png': 'foreground',
        'ic_launcher_background.png': 'background',
        'ic_launcher_monochrome.png': 'monochrome',
    }

    for density in (ROOT / 'icons/android/res').glob('mipmap-*dpi'):
        for name, variant in layers.items():
            generated = density / name
            write(generated.relative_to(ROOT), variant)
            runner_copy = ROOT / 'android/app/src/main/res' / density.name / name
            runner_copy.parent.mkdir(parents=True, exist_ok=True)
            runner_copy.write_bytes(generated.read_bytes())

    adaptive = ROOT / 'android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml'
    adaptive.parent.mkdir(parents=True, exist_ok=True)
    adaptive.write_bytes(
        (ROOT / 'icons/android/res/mipmap-anydpi-v26/ic_launcher.xml').read_bytes()
    )


if __name__ == '__main__':
    main()
