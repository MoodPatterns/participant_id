#!/usr/bin/env python3
"""Prepare fastlane frameit input folders from raw integration-test screenshots.

Input (written by test_driver/integration_test.dart):
    screenshots/<device>_<locale>_<NN>_<name>.png        device: iphone | ipad

Output (consumed by `fastlane frameit`):
    screenshots/<device>/<fastlane-locale>/<NN>_<name>.png
    screenshots/<device>/<fastlane-locale>/title.strings
    screenshots/<device>/<fastlane-locale>/keyword.strings
    screenshots/<device>/Framefile.json, font.ttf, background.jpg

Marketing headlines live in HEADLINES below - edit them there.
"""
import json
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SHOTS = ROOT / 'screenshots'
ASSETS = Path(__file__).resolve().parent / 'assets'

DEVICES = ['iphone', 'ipad']

# Maps each raw capture locale (matching TARGET_LOCALE) to framed store-variant
# folders.
LOCALE_TARGETS = {
    'en': ['en-US'],
    'de': ['de-DE'],
    'es': ['es-ES'],
}

# Display order == file numbering prefix.
SCREENS = [
    '01_start',
    '02_show_id',
    '03_first_word',
    '04_birthday',
    '05_long_finger',
    '06_theme',
]

HEADLINES = {
    'en-US': {
        '01_start': 'Anonymous & stable Participant Ids.',
        '02_show_id': 'Hash, BIP39 mnemonic & QR code.',
        '03_first_word': 'Six simple, lasting questions.',
        '04_birthday': '100% offline. Zero data stored.',
        '05_long_finger': 'Reproducible anytime, anywhere.',
        '06_theme': 'Light, dark & custom color themes.',
    },
    'de-DE': {
        '01_start': 'Anonyme & stabile Teilnehmer-IDs.',
        '02_show_id': 'Hash, BIP39-Mnemonic & QR-Code.',
        '03_first_word': 'Sechs einfache, zeitlose Fragen.',
        '04_birthday': '100 % offline. Keine Datenspeicherung.',
        '05_long_finger': 'Jederzeit wieder reproduzierbar.',
        '06_theme': 'Hell, dunkel & eigene Farbthemen.',
    },
    'es-ES': {
        '01_start': 'Ids de participante an\u00f3nimas y estables.',
        '02_show_id': 'Hash, mnem\u00f3nico BIP39 y c\u00f3digo QR.',
        '03_first_word': 'Seis preguntas simples y duraderas.',
        '04_birthday': '100 % sin conexi\u00f3n. Cero datos guardados.',
        '05_long_finger': 'Reproducible en cualquier momento.',
        '06_theme': 'Modo claro, oscuro y temas de color.',
    },
}

FONT_CANDIDATES = [
    ASSETS / 'font.ttf',
    ROOT.parent / 'night_hark' / 'screenshots' / 'font.ttf',
    ROOT.parent / 'pari' / 'tool' / 'screenshots' / 'assets' / 'font.ttf',
    Path('/System/Library/Fonts/Supplemental/Arial Bold.ttf'),
]


def esc(text: str) -> str:
    return text.replace('\\', '\\\\').replace('"', '\\"')


def ensure_font() -> Path:
    for candidate in FONT_CANDIDATES:
        if candidate.exists():
            print(f'Using font: {candidate}')
            return candidate
    sys.exit('No usable font found. Put a font at tool/screenshots/assets/font.ttf')


def ensure_background() -> Path:
    background = ASSETS / 'background.jpg'
    if background.exists():
        return background
    ASSETS.mkdir(parents=True, exist_ok=True)
    # frameit scales the background to the output width and crops, so it must
    # be much taller than wide. Midnight blue -> black matches the Pari framing.
    for binary in ('magick', 'convert'):
        if shutil.which(binary):
            subprocess.run(
                [binary, '-size', '1290x3800', 'gradient:#16305e-#000000',
                 '-quality', '92', str(background)],
                check=True,
            )
            print(f'Generated background: {background}')
            return background
    sys.exit('ImageMagick not found. Put a tall image at '
             'tool/screenshots/assets/background.jpg')


def framefile() -> dict:
    return {
        'device_frame_version': 'latest',
        'default': {
            'keyword': {'color': '#FFFFFF', 'font': './font.ttf'},
            'title': {'color': '#FFFFFF', 'font': './font.ttf'},
            'background': './background.jpg',
            'padding': 50,
            'show_complete_frame': False,
            'stack_title': False,
            'title_below_image': False,
            'show_part_of_next_screenshot': False,
        },
        'data': [],
    }


def main() -> None:
    font = ensure_font()
    background = ensure_background()
    locales = sys.argv[1:] or list(LOCALE_TARGETS)

    for device in DEVICES:
        device_dir = SHOTS / device
        device_dir.mkdir(parents=True, exist_ok=True)
        shutil.copy(font, device_dir / 'font.ttf')
        shutil.copy(background, device_dir / 'background.jpg')
        (device_dir / 'Framefile.json').write_text(
            json.dumps(framefile(), indent=2), encoding='utf-8')

        for locale in locales:
            if locale not in LOCALE_TARGETS:
                sys.exit(f'Unknown locale: {locale}. '
                         f'Supported: {", ".join(LOCALE_TARGETS)}')
            for target_folder in LOCALE_TARGETS[locale]:
                folder = device_dir / target_folder
                folder.mkdir(parents=True, exist_ok=True)
                # Avoid stale framed output being skipped/synced.
                for old in folder.glob('*.png'):
                    old.unlink()

                titles = []
                found = 0
                for screen in SCREENS:
                    raw = SHOTS / f'{device}_{locale}_{screen}.png'
                    if not raw.exists():
                        print(f'  missing: {raw.name}')
                        continue
                    shutil.copy(raw, folder / f'{screen}.png')
                    titles.append(
                        f'"{screen}" = "{esc(HEADLINES[target_folder][screen])}";'
                    )
                    found += 1

                (folder / 'title.strings').write_text(
                    '\n'.join(titles) + '\n', encoding='utf-16')
                (folder / 'keyword.strings').write_text('', encoding='utf-16')
                print(f'{device}/{target_folder}: {found} screenshots prepared')


if __name__ == '__main__':
    main()
