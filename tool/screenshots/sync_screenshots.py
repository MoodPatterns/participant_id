#!/usr/bin/env python3
"""Copy store screenshots into Fastlane & Google Play upload directories.

iOS:
    ios/fastlane/screenshots/<loc>/<i>_<name>_iphone|ipad.png
Android phones / tablets:
    android/fastlane/metadata/android/<loc>/images/phoneScreenshots/<i>_<name>.png
    android/fastlane/metadata/android/<loc>/images/tenInchScreenshots/<i>_<name>.png
    (+ sevenInchScreenshots from iPad if that dir exists)
Android foldables (Google Play April 2027 adaptive requirement — 3..8 shots
covering 1:1 unfolded, 4:3 unfolded, and 10:16 folded outer portrait):
    screenshots/play_foldable/<loc>/<N>_<format>_<name>.png
    (+ android/fastlane/metadata/android/<loc>/images/foldableScreenshots/ if it exists)

Usage:
    python3 tool/screenshots/sync_screenshots.py [--foldable-only]
"""
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SHOTS = ROOT / 'screenshots'

# Each entry maps:
#   (raw_short_locale, framed_locale, ios_store_locales, android_store_locales)
LOCALE_SYNC_MAP = [
    ('en', 'en-US', ['en-US'], ['en-US']),
    ('de', 'de-DE', ['de-DE'], ['de-DE']),
    ('es', 'es-ES', ['es-ES'], ['es-ES']),
]

SCREENS = [
    '01_start',
    '02_show_id',
    '03_first_word',
    '04_birthday',
    '05_long_finger',
    '06_theme',
]

# Curated 8-screenshot Google Play Foldable selection (within Play Console's
# 3..8 screenshot limit, covering all 3 mandatory ratios: 1:1, 4:3, and 10:16).
FOLDABLE_CURATED = [
    ('foldable_1_1', '01_start', '1_foldable_1_1_start'),
    ('foldable_1_1', '02_show_id', '2_foldable_1_1_show_id'),
    ('foldable_1_1', '05_long_finger', '3_foldable_1_1_long_finger'),
    ('foldable_4_3', '02_show_id', '4_foldable_4_3_show_id'),
    ('foldable_4_3', '03_first_word', '5_foldable_4_3_first_word'),
    ('foldable_4_3', '04_birthday', '6_foldable_4_3_birthday'),
    ('foldable_4_3_folded', '01_start', '7_foldable_10_16_start'),
    ('foldable_4_3_folded', '02_show_id', '8_foldable_10_16_show_id'),
]


def clear_pngs(directory: Path) -> None:
    directory.mkdir(parents=True, exist_ok=True)
    for old in directory.glob('*.png'):
        old.unlink()


def framed(device: str, framed_locale: str, screen: str) -> Path | None:
    path = SHOTS / device / framed_locale / f'{screen}_framed.png'
    return path if path.exists() else None


def raw_foldable(device: str, short_locale: str, screen: str) -> Path | None:
    path = SHOTS / f'{device}_{short_locale}_{screen}.png'
    return path if path.exists() else None


def sync_ios(framed_locale: str, ios_locale: str) -> int:
    ios_dir = ROOT / 'ios' / 'fastlane' / 'screenshots' / ios_locale

    iphone_shots = [
        (idx, screen, framed('iphone', framed_locale, screen))
        for idx, screen in enumerate(SCREENS, start=1)
    ]
    ipad_shots = [
        (idx, screen, framed('ipad', framed_locale, screen))
        for idx, screen in enumerate(SCREENS, start=1)
    ]

    has_iphone = any(path is not None for _, _, path in iphone_shots)
    has_ipad = any(path is not None for _, _, path in ipad_shots)

    if not has_iphone and not has_ipad:
        return 0

    copied = 0
    ios_dir.mkdir(parents=True, exist_ok=True)
    if has_iphone:
        for old in ios_dir.glob('*_iphone.png'):
            old.unlink()
    if has_ipad:
        for old in ios_dir.glob('*_ipad.png'):
            old.unlink()

    for index, screen, path in iphone_shots:
        if path is None:
            continue
        name = screen.split('_', 1)[1]
        shutil.copy(path, ios_dir / f'{index}_{name}_iphone.png')
        copied += 1

    for index, screen, path in ipad_shots:
        if path is None:
            continue
        name = screen.split('_', 1)[1]
        shutil.copy(path, ios_dir / f'{index}_{name}_ipad.png')
        copied += 1

    return copied


def sync_android_phone(framed_locale: str, android_locale: str) -> int:
    android_base = (ROOT / 'android' / 'fastlane' / 'metadata' / 'android'
                    / android_locale / 'images')
    phone_dir = android_base / 'phoneScreenshots'
    ten_inch_dir = android_base / 'tenInchScreenshots'
    seven_inch_dir = android_base / 'sevenInchScreenshots'

    iphone_shots = [
        (idx, screen, framed('iphone', framed_locale, screen))
        for idx, screen in enumerate(SCREENS, start=1)
    ]
    ipad_shots = [
        (idx, screen, framed('ipad', framed_locale, screen))
        for idx, screen in enumerate(SCREENS, start=1)
    ]

    has_iphone = any(path is not None for _, _, path in iphone_shots)
    has_ipad = any(path is not None for _, _, path in ipad_shots)

    if not has_iphone and not has_ipad:
        return 0

    copied = 0
    if has_iphone:
        clear_pngs(phone_dir)
    if has_ipad:
        clear_pngs(ten_inch_dir)
        if seven_inch_dir.exists():
            clear_pngs(seven_inch_dir)

    for index, screen, path in iphone_shots:
        if path is None:
            continue
        name = screen.split('_', 1)[1]
        shutil.copy(path, phone_dir / f'{index}_{name}.png')
        copied += 1

    for index, screen, path in ipad_shots:
        if path is None:
            continue
        name = screen.split('_', 1)[1]
        shutil.copy(path, ten_inch_dir / f'{index}_{name}.png')
        copied += 1
        if seven_inch_dir.exists():
            shutil.copy(path, seven_inch_dir / f'{index}_{name}.png')
            copied += 1

    return copied


def sync_foldables(short_locale: str, android_locale: str) -> int:
    matched = [
        (device, out_name, raw_foldable(device, short_locale, screen))
        for device, screen, out_name in FOLDABLE_CURATED
    ]
    available = [(device, out_name, path)
                 for device, out_name, path in matched if path is not None]
    if not available:
        return 0

    play_foldable_dir = SHOTS / 'play_foldable' / android_locale
    clear_pngs(play_foldable_dir)

    fastlane_foldable_dir = (
        ROOT / 'android' / 'fastlane' / 'metadata' / 'android'
        / android_locale / 'images' / 'foldableScreenshots'
    )
    sync_fastlane_dir = fastlane_foldable_dir.exists()
    if sync_fastlane_dir:
        clear_pngs(fastlane_foldable_dir)

    copied = 0
    present_devices = set()
    for device, out_name, path in available:
        present_devices.add(device)
        shutil.copy(path, play_foldable_dir / f'{out_name}.png')
        copied += 1
        if sync_fastlane_dir:
            shutil.copy(path, fastlane_foldable_dir / f'{out_name}.png')
            copied += 1

    required_devices = {'foldable_1_1', 'foldable_4_3', 'foldable_4_3_folded'}
    missing = sorted(required_devices - present_devices)
    if missing:
        print(f'  [{android_locale}] note: missing foldable format(s): '
              f'{", ".join(missing)}')
    else:
        print(f'  [{android_locale}] foldable Play Console set ready '
              f'({len(available)} shots in screenshots/play_foldable/{android_locale}/)')

    return copied


def main() -> None:
    foldable_only = '--foldable-only' in sys.argv[1:]
    copied = 0
    for short_locale, framed_locale, ios_locales, android_locales in LOCALE_SYNC_MAP:
        locale_copied = 0
        if not foldable_only:
            for ios_locale in ios_locales:
                locale_copied += sync_ios(framed_locale, ios_locale)
            for android_locale in android_locales:
                locale_copied += sync_android_phone(framed_locale, android_locale)
        for android_locale in android_locales:
            locale_copied += sync_foldables(short_locale, android_locale)
        copied += locale_copied
        targets = ', '.join(sorted(set(ios_locales + android_locales)))
        print(f'{framed_locale} -> [{targets}]: synced ({locale_copied} files)')

    print(f'{copied} files copied')
    if copied == 0:
        if foldable_only:
            sys.exit('Nothing copied - no raw foldable_<format>_<loc>_*.png '
                     'files found in screenshots/.')
        sys.exit('Nothing copied - did frameit produce *_framed.png files?')


if __name__ == '__main__':
    main()
