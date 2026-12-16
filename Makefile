SHELL := /bin/bash
.SHELLFLAGS := -o pipefail -c
PDFLATEX = pdflatex -interaction=nonstopmode -halt-on-error -file-line-error
RATES := 15 20 30
ASSETS := $(foreach fps,$(RATES),build/assets/pulse-$(fps).pdf build/assets/pulse-$(fps).mp4)

.PHONY: all install install-link uninstall preview test clean
.DELETE_ON_ERROR:
all: build/demo.pdf
	@echo "Demo ready at $<"

# Ask the active TeX installation for its personal tree, even on macOS.
install install-link: src/slidevideo.sty
install install-link uninstall:
	@set -e; \
	root=$$(kpsewhich -var-value=TEXMFHOME); \
	if [[ "$$root" != /* || "$$root" == / || "$$root" == *:* ]]; then \
		echo "Expected one absolute directory for TEXMFHOME. Got '$$root'." >&2; exit 1; \
	fi; \
	dir="$$root/tex/latex/slidevideo"; file="$$dir/slidevideo.sty"; \
	if [[ -e "$$file" && ! -L "$$file" ]] && ! grep -Fq '\ProvidesPackage{slidevideo}' "$$file"; then \
		echo "Unrecognized file at $$file. Please inspect it first." >&2; exit 1; \
	fi; \
	if [[ "$@" == uninstall ]]; then \
		if [[ ! -e "$$file" && ! -L "$$file" ]]; then echo "Nothing to uninstall."; exit 0; fi; \
		rm -f "$$file"; \
		rmdir "$$dir" 2>/dev/null || true; \
		echo "Removed $$file"; exit 0; \
	fi; \
	mkdir -p "$$dir"; \
	if [[ "$@" == install && ! -L "$$file" ]]; then \
		install -m 644 "$<" "$$file"; \
	elif [[ "$@" == install-link && ! -e "$$file" && ! -L "$$file" ]]; then \
		ln -s "$$PWD/$<" "$$file"; \
	elif [[ "$@" != install-link || ! -L "$$file" || ! "$$file" -ef "$<" ]]; then \
		echo "Check $$file before switching modes. Use make uninstall to remove it." >&2; exit 1; \
	fi; \
	found=$$(kpsewhich slidevideo.sty || true); \
	if [[ ! "$$found" -ef "$$file" ]]; then \
		echo "Installed at $$file but TeX found '$$found'. Check kpsewhich -all slidevideo.sty." >&2; exit 1; \
	fi; \
	echo "Installed $$file"

# Separate logs keep parallel jobs independent and preserve both LaTeX passes.
define run
	@echo "$(1)"
	@mkdir -p build/logs
	@{ $(2); } >"build/logs/$(@F).log" 2>&1 || { \
		tail -n 16 "build/logs/$(@F).log" >&2; \
		echo "Failed to build $@. See build/logs/$(@F).log" >&2; \
		exit 1; \
	}
endef

build/assets/pulse-%.pdf: tests/pulse.tex
	@mkdir -p build/assets
	$(call run,Drawing frames at $* fps,$(PDFLATEX) -output-directory=build/assets \
		-jobname=pulse-$* '\def\pulsefps{$*}\input{$<}')

build/assets/pulse-%.mp4: build/assets/pulse-%.pdf
	$(call run,Encoding video at $* fps,pdftoppm -scale-to-x 1280 -scale-to-y 512 $< | \
		ffmpeg -nostats -y -f image2pipe -framerate $* -vcodec ppm -i - \
		-c:v libx264 -pix_fmt yuv420p -crf 16 -vf setsar=1 $@)

preview: build/assets/pulse-20.pdf
	$(call run,Rendering the README preview,pdftoppm -scale-to-x 960 -scale-to-y 384 $< | \
		ffmpeg -nostats -y -f image2pipe -framerate 20 -vcodec ppm -i - \
		-filter_complex 'split[frames][colors];[colors]palettegen[palette];[frames][palette]paletteuse=dither=none:diff_mode=rectangle' \
		-loop 0 build/preview.gif)
	@mkdir -p docs
	@mv build/preview.gif docs/preview.gif

build/demo.pdf: export TEXINPUTS := ./src:$(TEXINPUTS):
build/demo.pdf: tests/demo.tex src/slidevideo.sty $(ASSETS)
	$(call run,Compiling the demo,$(PDFLATEX) -output-directory=build $< && \
		$(PDFLATEX) -output-directory=build $<)

test: build/demo.pdf
	@test "$$(mutool show $< trailer/Root/Pages/Count)" = 12 || { echo "Expected 12 slides." >&2; exit 1; }
	@set -e; page=1; \
	trap 'echo "Check failed on slide $$page ($$fps fps)." >&2' ERR; \
	for fps in $(RATES); do \
		frames=$$((6 * fps)); \
		test "$$(mutool show build/assets/pulse-$$fps.pdf trailer/Root/Pages/Count)" = "$$frames"; \
		test "$$(ffprobe -v error -select_streams v:0 -show_entries stream=codec_name,avg_frame_rate,nb_frames \
			-of csv=p=0 build/assets/pulse-$$fps.mp4)" = "h264,$$fps/1,$$frames"; \
		mutool show $< "pages/$$page/Annots/*/Subtype" | grep -Fx /RichMedia >/dev/null; \
		for method in buttonSetIcon display.visible getOCGs; do \
			page=$$((page + 1)); \
			js=$$(mutool show -b $< "pages/$$page/Annots/*/AA/PO/JS"); \
			grep -Fq "$$method" <<<"$$js"; \
			grep -Fq "_fps=$$fps;" <<<"$$js"; \
			grep -Fq "get numFrames(){return $$frames;}" <<<"$$js"; \
		done; \
		page=$$((page + 1)); \
	done
	@echo "All 12 slides checked."

clean:
	@rm -rf build
