# Compress image-heavy PDFs using Ghostscript.
#
#   make setup                                  install ghostscript
#   make compress file=<file> [level=...]       compress a PDF
#
# Levels (Ghostscript PDFSETTINGS presets):
#   screen   72 dpi   smallest files, lowest quality   (default)
#   ebook   150 dpi   good size/quality balance
#   printer 300 dpi   larger files, print quality
#
# Output is written next to the input as <name>_<level>.pdf.

level ?= screen
VALID_LEVELS := screen ebook printer

.PHONY: setup compress help

help:
	@echo "make setup                                - install ghostscript"
	@echo "make compress file=<file> [level=screen|ebook|printer]  - compress a PDF (default level: screen)"

setup:
	@if command -v gs >/dev/null 2>&1; then \
		echo "Ghostscript already installed: $$(gs --version)"; \
	elif command -v apt-get >/dev/null 2>&1; then \
		sudo apt-get update && sudo apt-get install -y ghostscript; \
	elif command -v dnf >/dev/null 2>&1; then \
		sudo dnf install -y ghostscript; \
	elif command -v pacman >/dev/null 2>&1; then \
		sudo pacman -S --noconfirm ghostscript; \
	elif command -v brew >/dev/null 2>&1; then \
		brew install ghostscript; \
	else \
		echo "No supported package manager found. Install ghostscript manually." >&2; \
		exit 1; \
	fi

compress:
	@command -v gs >/dev/null 2>&1 || { echo "Ghostscript not found. Run 'make setup' first." >&2; exit 1; }
	@test -n "$(file)" || { echo "Usage: make compress file=<file> [level=screen|ebook|printer]" >&2; exit 1; }
	@test -f "$(file)" || { echo "File not found: $(file)" >&2; exit 1; }
	@echo "$(VALID_LEVELS)" | grep -qw "$(level)" || { echo "Invalid level: '$(level)' (use screen|ebook|printer)" >&2; exit 1; }
	@out="$(basename $(file))_$(level).pdf"; \
	echo "Compressing '$(file)' -> '$$out' (level=$(level))..."; \
	gs -sDEVICE=pdfwrite -dCompatibilityLevel=1.4 \
	   -dPDFSETTINGS=/$(level) \
	   -dNOPAUSE -dQUIET -dBATCH \
	   -sOutputFile="$$out" "$(file)"; \
	before=$$(wc -c < "$(file)"); \
	after=$$(wc -c < "$$out"); \
	echo "Done: $$before -> $$after bytes ($$(awk "BEGIN{printf \"%.1f\", (1-$$after/$$before)*100}")% smaller)"
