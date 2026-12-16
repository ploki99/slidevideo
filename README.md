# slidevideo

Embed an MP4 or play a sequence of images in a Beamer presentation. Use video for footage or audio. For plots, export one PDF page per frame to keep text and curves sharp when zooming. Both modes embed the media, so you only need to share the compiled PDF.

## Quick start

With TeX Live or MacTeX on Linux or macOS, run `make install` from the repository root. For Overleaf or a single project, put [slidevideo.sty](src/slidevideo.sty) next to `main.tex`. See [INSTALL.md](INSTALL.md) for details.

Select **pdfLaTeX** and [compile twice](#why-run-pdflatex-twice) for a clean build.

```tex
\documentclass[aspectratio=169]{beamer}
\usepackage{slidevideo}

\begin{document}
\begin{frame}{Experiment}
  \centering
  \slidevideo[width=\linewidth]{poster.png}{experiment.mp4}
\end{frame}

\begin{frame}{Simulation}
  \centering
  \slideframes[width=\linewidth,autoplay,loop]{simulation.pdf}
\end{frame}
\end{document}
```

The video starts on click and plays once. The simulation starts when the slide opens and repeats at **20 fps** using the **`icon`** method.

### Why run pdfLaTeX twice?

Beamer needs the total number of slides to print the counter on the first slide, but it only knows that total after processing the last slide. The first pass writes this information to auxiliary files such as `.aux` and `.nav`. The second pass reads those files and updates the counters and navigation links. Depending on the animation settings, `animate` may also need another pass to resolve internal PDF references.

On a clean build of this demo, the first pass can show `01 / 1` and add a temporary page at the end. The second pass shows `01 / 12` and removes that extra page. For your own slides, rerun pdfLaTeX after adding or removing frames or whenever the log requests another pass.

## Playback options

Both commands accept the same three options.

| Option     | Default         | Effect                                                   |
| ---------- | --------------- | -------------------------------------------------------- |
| `width`    | `.85\linewidth` | Sets the displayed width and preserves the aspect ratio. |
| `autoplay` | `false`         | Starts playback when the slide opens.                    |
| `loop`     | `false`         | Starts another cycle after the last frame.               |

Use `\usepackage[autoplay,loop]{slidevideo}` to enable both throughout the document. Override either option on individual slides.

```tex
\slidevideo[autoplay=false]{poster.png}{experiment.mp4}
\slideframes[loop=false]{simulation.pdf}
```

## Embed a video

```tex
\slidevideo[width=.9\linewidth,autoplay,loop]{poster.pdf}{movie.mp4}
```

The first file is the poster shown before playback. Use a PDF, PNG or JPEG with the same aspect ratio as the movie. For a multipage poster, the first page is used. The second file is the MP4. The video keeps its original frame rate.

For an H.264 MP4, you can extract a matching poster with FFmpeg.

```sh
ffmpeg -i movie.mp4 -frames:v 1 poster.png
```

MP4 playback requires a viewer that supports PDF RichMedia. Okular 25.12.3 honors the loop setting in the demo. Other viewers may ignore playback options or show only the poster.

## Animate a sequence of images

### Multipage PDF

Give `\slideframes` a PDF with one page per frame. Keep the page size, plot limits and margins fixed to avoid jumps. A 120-page PDF lasts six seconds at the default speed of 20 fps.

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

All three methods preserve vector artwork. Choose the smoothest one for your viewer and display.

### Numbered PDF, PNG or JPEG files

For 120 single-page PDFs named `frames/frame-001.pdf` through `frames/frame-120.pdf`, pass the common prefix. This plays the same six-second animation as a 120-page PDF at 20 fps.

```tex
\slideframes[first=001,last=120,type=pdf,autoplay,loop]{frames/frame-}
```

For files named `frames/pulse-001.png` through `frames/pulse-090.png`, pass the common prefix without the number or extension.

```tex
\slideframes[first=001,last=090,type=png,autoplay,loop]{frames/pulse-}
```

The range includes both endpoints. Keep any leading zeros. Use `type=pdf`, `type=jpg` or `type=jpeg` for other extensions. PNG and JPEG frames retain their original pixel resolution. Use the same dimensions for every image.

### Timing and poster

`fps` sets the playback rate. `every` selects every nth source frame, and `poster` selects the initial frame by its zero-based index in the resulting sequence. For a 30 fps source, this example preserves the duration at 15 fps and shows the frame at three seconds before playback.

```tex
\slideframes[fps=15,every=2,poster=45]{simulation.pdf}
```

## Test playback at 15, 20 and 30 fps

### Build the demo

Run `make` **once** from the repository root, then open `build/demo.pdf` in a desktop PDF viewer. The Makefile runs [both pdfLaTeX passes](#why-run-pdflatex-twice) automatically when it builds the deck. Building the demo requires GNU Make, Bash, pdfLaTeX with Beamer, TikZ, `standalone` and Latin Modern, `pdftoppm` and FFmpeg with libx264.

Make prints one line per build step and saves the full output in `build/logs/`. If a step fails, it prints the last lines of the relevant log and its path. Both pdfLaTeX passes for the slide deck appear in `build/logs/demo.pdf.log`.

[tests/pulse.tex](tests/pulse.tex) draws a moving pulse with TikZ. Make compiles it once per frame rate, producing one PDF page per instant in `build/assets/`. It renders those same pages into an H.264 MP4. [tests/demo.tex](tests/demo.tex) embeds the video and the three vector animations for each rate. You only need [slidevideo.sty](src/slidevideo.sty) from this repository to use the package with your own media.

### Compare the slides

Every slide plays the same six seconds of motion with autoplay and loop enabled. Read across a row to compare frame rates, or down a column to compare methods. Slide 6 uses `\slideframes` without options to exercise the default `icon` method at 20 fps.

| Playback | 15 fps · 90 frames | 20 fps · 120 frames | 30 fps · 180 frames |
| --- | ---: | ---: | ---: |
| Embedded MP4 | 1 | 5 | 9 |
| Vector frames, `icon` | 2 | 6 | 10 |
| Vector frames, `widget` | 3 | 7 | 11 |
| Vector frames, `ocg` | 4 | 8 | 12 |

1. Keep the same zoom and display settings for each comparison. In Okular, choose **Fit Page**, turn off **Continuous**, hide the sidebar and enter full screen with **Ctrl+Shift+F**.
2. Watch the orange marker for two cycles. It should move steadily from left to right and return to the start as the timer resets. If it jumps at 30 fps, compare the same method at 20 fps.
3. Advance during playback, then go back. Check that the previous animation disappears when you leave its slide and starts again when you return.

### Check the build

Run `make test` to build the demo and check it with `mutool` and `ffprobe`. The checks cover the slide count, source frame counts, MP4 codec and frame rate, embedded video annotations, and the method, frame rate and frame count of each vector animation. These checks read the files. Use the visual comparison above to assess playback smoothness and looping in your viewer.

Run `make clean` to remove the generated deck and media. The next `make` rebuilds them from source.

[MIT license](LICENSE)
