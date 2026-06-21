# compresspdf

Shrink image-heavy PDFs locally with a single `make` command.

No uploads, no accounts, no watermarks, no waiting in a queue. Free online
PDF compressors make you hand your documents — contracts, scans, IDs, medical
records — to a third-party server. This does the same job on your own machine
using [Ghostscript](https://www.ghostscript.com/), so your files never leave it.

## Requirements

- `make`
- [Ghostscript](https://www.ghostscript.com/) (installed for you by `make setup`)

## Setup

```sh
make setup
```

Installs Ghostscript using whichever package manager it finds
(`apt`, `dnf`, `pacman`, or `brew`). If Ghostscript is already present, it does
nothing. On unsupported systems, install Ghostscript manually and skip this step.

## Usage

```sh
make compress file=<file> [level=screen|ebook|printer]
```

The compressed file is written next to the original as `<name>_<level>.pdf`.
For example, `documents/report.pdf` at the default level produces
`documents/report_screen.pdf` — your original is never modified.

### Examples

```sh
# Maximum compression (default)
make compress file=report.pdf

# Balanced size and quality
make compress file=report.pdf level=ebook

# Print-quality output
make compress file=scan.pdf level=printer
```

After each run you'll see the before/after size and how much was saved:

```
Compressing 'report.pdf' -> 'report_screen.pdf' (level=screen)...
Done: 8421330 -> 612844 bytes (92.7% smaller)
```

## Compression levels

These map directly to Ghostscript's `PDFSETTINGS` presets, which control the
resolution images are downsampled to:

| Level     | Image resolution | Best for                                  |
|-----------|------------------|-------------------------------------------|
| `screen`  | 72 dpi           | Smallest files, on-screen viewing (default) |
| `ebook`   | 150 dpi          | Good balance of size and readability      |
| `printer` | 300 dpi          | Larger files, print-quality output        |

If text looks too soft or images too blocky at `screen`, step up to `ebook` or
`printer`.

## How it works

A PDF stores images as embedded objects with their own compression. Ghostscript
re-renders the document, downsampling images to the target resolution and
re-encoding them, then writes a fresh PDF. The biggest savings come from lowering
image resolution, so the gains are largest on scans and photo-heavy documents and
minimal on text-only files.

## Notes

- Compression is lossy for images. Keep your originals — the tool never touches them.
- A nearly text-only PDF may not shrink much (and can occasionally grow slightly),
  since there are few images to downsample.

## License

MIT
