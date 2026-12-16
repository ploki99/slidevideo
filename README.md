# slidevideo

[![License: MIT](https://img.shields.io/badge/license-MIT-00756D)](LICENSE)
[![Package version: v0.5](https://img.shields.io/badge/version-v0.5-24628D)](src/slidevideo.sty)
[![Tests](https://github.com/ploki99/slidevideo/actions/workflows/tests.yml/badge.svg?branch=main)](https://github.com/ploki99/slidevideo/actions/workflows/tests.yml)

**[Installation guide (INSTALL.md)](INSTALL.md)** · [Quick start](#quick-start) · [Playback options](#playback-options) · [Demo](#build-the-demo)

Embed videos and vector animations in Beamer slides with **pdfLaTeX**. Share a single PDF with all media included.

[![A pulse moves across the plot over six seconds while the dashed curve marks its starting position.](docs/preview.gif)](#compare-the-slides)

- Use [`\slidevideo`](#embed-a-video) for footage or sound. The MP4 keeps its original frame rate.
- Use [`\slideframes`](#animate-a-sequence-of-images) for plots and simulations. PDF frames preserve vector artwork. Numbered PNG and JPEG files also work.

## Quick start

With TeX Live or MacTeX on Linux or macOS, run `make install` from the repository root. For [Overleaf](INSTALL.md#overleaf) or a single project, place [slidevideo.sty](src/slidevideo.sty) next to `main.tex`.

Save the example below as `main.tex`. Put `simulation.mp4` and `simulation.pdf` in the same folder, or substitute your own paths. The first slide uses the first page of the PDF as the video poster. The second slide plays all the PDF pages in sequence.

To try the example with the [demo files](#build-the-demo), run `make` and copy `build/assets/pulse-20.mp4` and `build/assets/pulse-20.pdf` into your project as `simulation.mp4` and `simulation.pdf`.

```tex
\documentclass[aspectratio=169]{beamer}
\usepackage{slidevideo}

\begin{document}
\begin{frame}{Experiment}
  \centering
  \slidevideo[width=\linewidth]{simulation.pdf}{simulation.mp4}
\end{frame}

\begin{frame}{Simulation}
  \centering
  \slideframes[width=\linewidth,autoplay,loop]{simulation.pdf}
\end{frame}
\end{document}
```

[Compile twice](#why-run-pdflatex-twice) with `pdflatex main.tex` and open `main.pdf` in a desktop viewer. Click the video to play it once. Advance to slide 2 to start the animation automatically. It loops at **20 fps** using the **`icon`** method.

For a plot alone, keep just the second slide. For an MP4 alone, keep the first slide and replace `simulation.pdf` with a [poster extracted from the video](#embed-a-video).

### Why run pdfLaTeX twice?

The [12-slide demo](#build-the-demo) prints the total slide count on every slide. Beamer only knows that total after processing the last slide. The first pass writes this information to auxiliary files such as `.aux` and `.nav`. The second pass reads those files and updates the counters and navigation links. Depending on the animation settings, `animate` may also need another pass to resolve internal PDF references.

On a clean build of this demo, the first pass can show `01 / 1` and add a temporary page at the end. The second pass shows `01 / 12` and removes that extra page. For your own slides, rerun pdfLaTeX after adding or removing frames or whenever the log requests another pass.

## Playback options

Set these three options in `\usepackage[...]{slidevideo}` to change the defaults for the whole document, or on either command to override them for one item.

| Option     | Default         | Effect                                                   |
| ---------- | --------------- | -------------------------------------------------------- |
| `width`    | `.85\linewidth` | Sets the displayed width and preserves the aspect ratio. |
| `autoplay` | `false`         | Starts playback when the slide opens.                    |
| `loop`     | `false`         | Starts another cycle after the last frame.               |

For example, with `\usepackage[autoplay,loop]{slidevideo}` in the preamble, the video below waits for a click and then loops. The animation starts automatically and plays once. Put each command in its own Beamer frame.

```tex
\slidevideo[autoplay=false]{simulation.pdf}{simulation.mp4}
\slideframes[loop=false]{simulation.pdf}
```

## Embed a video

```tex
\slidevideo[width=.9\linewidth,autoplay,loop]{poster.png}{movie.mp4}
```

The first file is the poster shown before playback. Use a PDF, PNG or JPEG with the same aspect ratio as the movie. For a multipage poster, the first page is used. The second file is the MP4.

For an H.264 MP4, you can extract a matching poster with FFmpeg.

```sh
ffmpeg -i movie.mp4 -frames:v 1 poster.png
```

MP4 playback requires a viewer that supports PDF RichMedia. Okular 25.12.3 honors the loop setting in the demo. Other viewers may ignore playback options or show only the poster.

## Animate a sequence of images

### Multipage PDF

Use one PDF page per frame. Keep the page size, plot limits and margins fixed to avoid jumps. A 120-page PDF lasts six seconds at the default speed of 20 fps. To change the method or speed, choose one of the following alternatives.

```tex
\slideframes{simulation.pdf}
\slideframes[method=widget,fps=10,autoplay]{simulation.pdf}
\slideframes[method=ocg,fps=15,loop]{simulation.pdf}
```

| Method           | How the viewer displays the frames      |
| ---------------- | --------------------------------------- |
| `icon` (default) | Changes the icon of one visible button. |
| `widget`         | Shows one form field at a time.         |
| `ocg`            | Shows one PDF layer at a time.          |

All three methods use [`animate`](https://ctan.org/pkg/animate) and require a viewer with PDF JavaScript support. In Okular or Adobe Acrobat Reader, start with `icon` and compare the other methods if playback is uneven.

### Numbered PDF, PNG or JPEG files

For 120 single-page PDFs named `frames/frame-001.pdf` through `frames/frame-120.pdf`, pass the common prefix. This plays the same six-second animation as a 120-page PDF at 20 fps.

```tex
\slideframes[first=001,last=120,type=pdf,autoplay,loop]{frames/frame-}
```

For 90 PNG files named `frames/pulse-001.png` through `frames/pulse-090.png`, use 15 fps for a six-second cycle.

```tex
\slideframes[first=001,last=090,type=png,fps=15,autoplay,loop]{frames/pulse-}
```

The range includes both endpoints. Keep the leading zeros and omit the number and extension from the prefix. For JPEG files, match the extension with `type=jpg` or `type=jpeg`. PNG and JPEG frames retain their original pixel resolution. Use the same dimensions for every image.

### Timing and poster

The duration of one cycle is the number of included frames divided by `fps`. Lowering `fps` alone slows the animation. To reduce the frame rate while keeping the duration, skip source frames with `every`.

For example, a 180-page PDF sampled at 30 fps represents six seconds. Taking every second page gives 90 frames. At 15 fps, the cycle still lasts six seconds.

```tex
\slideframes[fps=15,every=2,poster=45]{simulation-30.pdf}
```

`poster` selects the frame shown before playback. It defaults to the first frame and counts from zero **after** sampling. Here, `poster=45` selects the frame at three seconds (source page 91).

## Viewer tips

- Download the PDF from Overleaf and open it in a desktop viewer to test playback. An editor or browser preview may show only the poster.
- In Okular, enable **Show Forms** if clicks on an animated plot do not work in windowed mode. In presentation mode, click the plot to pause or resume it.
- For full-screen playback in Okular, choose **Fit Page**, turn off **Continuous**, hide the sidebar and press **Ctrl+Shift+F**. Set **Use custom background color** to black under **Settings → Configure Okular → General** for black margins around the slide.
- If you prefer Okular's **Presentation** mode (`Ctrl+Shift+P`), setting the window zoom to 25% first can improve playback. The slide still fills the screen.

## Test playback at 15, 20 and 30 fps

### Build the demo

Run `make` **once** from the repository root, then open `build/demo.pdf` in a desktop PDF viewer. The Makefile loads the local [slidevideo.sty](src/slidevideo.sty) and runs [both pdfLaTeX passes](#why-run-pdflatex-twice) automatically. You can build the demo before installing the package. Building the demo requires GNU Make, Bash, pdfLaTeX with Beamer, TikZ, `standalone` and Latin Modern, `pdftoppm` and FFmpeg with libx264.

Make prints one line per build step and saves the full output in `build/logs/`. If a step fails, it prints the last lines of the relevant log and its path. Both pdfLaTeX passes for the slide deck appear in `build/logs/demo.pdf.log`.

[tests/pulse.tex](tests/pulse.tex) draws a moving pulse with TikZ. Make compiles it once per frame rate, producing one PDF page per instant in `build/assets/`. It renders those same pages into an H.264 MP4. [tests/demo.tex](tests/demo.tex) embeds the video and the three vector animations for each rate.

Run `make preview` to regenerate the GIF at the top of this page from the 20 fps vector frames.

### Compare the slides

Every slide plays the same six seconds of motion with autoplay and loop enabled. Read across a row to compare frame rates, or down a column to compare methods. Slide 6 uses `\slideframes` without options to exercise the default `icon` method at 20 fps.

| Playback | 15 fps · 90 frames | 20 fps · 120 frames | 30 fps · 180 frames |
| --- | ---: | ---: | ---: |
| Embedded MP4 | 1 | 5 | 9 |
| Vector frames, `icon` | 2 | 6 | 10 |
| Vector frames, `widget` | 3 | 7 | 11 |
| Vector frames, `ocg` | 4 | 8 | 12 |

1. Keep the same [viewer settings](#viewer-tips) for each comparison. Compare the grid lines and labels while the pulse moves.
2. Watch the orange marker for two cycles. It should move steadily from left to right and return to the start as the timer resets. If it jumps at 30 fps, compare the same method at 20 fps.
3. Advance during playback, then go back. Check that the previous animation disappears when you leave its slide and starts again when you return.

### Check the build

Run `make test` to build the demo and check it with `mutool` and `ffprobe`. The checks cover the slide count, source frame counts, MP4 codec and frame rate, embedded video annotations, and the method, frame rate and frame count of each vector animation. These checks read the files. Use the visual comparison above to assess playback smoothness and looping in your viewer.

Run `make clean` to delete the entire `build/` directory, including generated media and logs. The next `make` rebuilds them from source.

[MIT license](LICENSE)
