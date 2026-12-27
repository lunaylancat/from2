# from2

Lightweight CLI file converter client for Linux backed by [`lancat.de/from2`](https://lancat.de/from2/) — with automatic `pacman`/`makepkg` packaging on Arch, `xbps-src` support on Void Linux, and a clean standalone fallback.

## Features

- **Zero-bloat CLI client** built on `bash` and `curl`
- **Short aliases** included out of the box: `from2`, `frm2`, `fm2`, `f2`
- **Smart installer** (`install-from2.sh`) with automatic distro detection and fallback
- **Web interface** (`index.php`) with drag-and-drop, source-extension group filtering, result list, and browser-side ZIP export
- **Modular PHP backend** (`api.php` + `conv/*.php`) using GD, Imagick, text helpers, and `ffmpeg`

## Quick Install (`curl`)

Run as a normal user (do **not** run as `root`; `sudo` is invoked internally where needed):

```bash
curl -fsSL https://raw.githubusercontent.com/lunaylancat/from2/main/install-from2.sh | bash
```

Or download first and inspect:

```bash
curl -fsSLO https://raw.githubusercontent.com/lunaylancat/from2/main/install-from2.sh
chmod +x install-from2.sh
./install-from2.sh
```

### Void Linux (`void-packages` Path)

If `pacman` is not present and Void's `xbps-src` is available, the installer defaults to `$HOME/void-packages`. Override the directory with `VOID_PACKAGES`:

```bash
VOID_PACKAGES=/path/to/void-packages ./install-from2.sh
```

With `curl`:

```bash
curl -fsSL https://raw.githubusercontent.com/lunaylancat/from2/main/install-from2.sh | VOID_PACKAGES=/opt/void-packages bash
```

If `xbps-src` is missing or fails to build, the installer automatically falls back to `/usr/local/bin` (plus `/usr/local/bin/uninstall-from2`).

## Usage

```bash
from2 <input> <output>
fm2 photo.png photo.jpg
frm2 track.wav track.mp3
f2 notes.md notes.html
```

## Supported Formats (Backend)

| Category | Formats | Notes |
| :--- | :--- | :--- |
| **Images** | `jpg`, `jpeg`, `png`, `webp`, `gif`, `bmp`, `tiff`, `tif` | GD / Imagick depending on server setup |
| **Audio** | `wav`, `mp3`, `ogg` | `ffmpeg` via `proc_open` |
| **Text** | `txt`, `md`, `csv`, `json`, `html` | UTF-8 normalization & optional CLI helpers |

## Uninstall

| Install Method | Command |
| :--- | :--- |
| **Arch Linux** | `sudo pacman -Rns from2` |
| **Void Linux (`xbps-src`)** | `sudo xbps-remove -R from2` |
| **Standalone fallback** | `uninstall-from2` |

## Repository Layout

```text
.
├── install-from2.sh     # Multi-distro installer (Arch / Void / fallback)
├── index.php            # Web UI (placed next to api.php)
├── api.php              # Backend controller
└── conv/                # Format-specific converters (*.php)
```

## Maintainer

Lunay Lancat — `lunaylancat@outlook.de`
