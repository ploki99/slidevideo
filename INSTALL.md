# Installing slidevideo

Use **pdfLaTeX** and add `\usepackage{slidevideo}` before `\begin{document}`. Choose one of the methods below. Only [slidevideo.sty](src/slidevideo.sty) is required from this repository.

## TeX Live or MacTeX on Linux and macOS

Open a terminal in the folder containing the `Makefile` and run the following command.

```sh
make install
```

This copies the package into your personal TeX directory (`TEXMFHOME`) and checks that TeX finds it. It works across your projects without `sudo`. You can move the repository afterwards. Installation skips the demo, so you do not need FFmpeg or the [demo tools](README.md#build-the-demo).

| Command | When to use it |
| --- | --- |
| `make install` | Install a copy. Run it again after updating the repository. |
| `make install-link` | Develop the package. A symbolic link points to the checkout so edits take effect on the next compilation. Keep the checkout in place. |
| `make uninstall` | Remove the personal copy or link. Run this before switching between the two methods. |

To verify the installation, run `kpsewhich slidevideo.sty` from your presentation folder. The path should end in `tex/latex/slidevideo/slidevideo.sty`. A copy next to `main.tex` can take priority.

## Overleaf

1. Open a project and click **Upload**. Select [src/slidevideo.sty](src/slidevideo.sty) and place it next to `main.tex` at the top level.
2. In **Settings → Compiler**, choose **pdfLaTeX** and a recent TeX Live version.
3. Add `\usepackage{slidevideo}` to the preamble and click **Recompile**. Try the [small test](#verify-the-installation) below in a blank project.
4. Upload your media files and use their project-relative paths. Download the compiled PDF to test playback in Okular or Adobe Acrobat Reader.

To [reuse a file across Overleaf projects](https://docs.overleaf.com/managing-projects-and-files/adding-files-to-a-project/sharing-files-across-projects), choose **Upload → From Another Project** and select the original `slidevideo.sty`. After updating the original, select the linked file and click **Refresh** in each destination project.

## Other local setups

- **One project on any platform** — Copy [slidevideo.sty](src/slidevideo.sty) next to `main.tex`. Include it when sharing the project sources.
- **TeX Live on Windows** — Run `kpsewhich -var-value=TEXMFHOME`. Under the directory it prints, create `tex\latex\slidevideo` and copy `slidevideo.sty` there.
- **MiKTeX** — Put the file under `texmf\tex\latex\slidevideo` in your home folder. In [MiKTeX Console](https://miktex.org/howto/miktex-console), register the top-level `texmf` folder under **Settings → Directories**, then select **Tasks → Refresh file name database**.
- **Shared TeX Live installation** — An administrator can copy the file to `tex/latex/slidevideo/` under the directory printed by `kpsewhich -var-value=TEXMFLOCAL` and run `mktexlsr`. The Make targets above manage only the personal installation.

## Verify the installation

Save this as `main.tex` and compile it with pdfLaTeX. For a personal or shared installation, test outside the repository in a folder without a local `slidevideo.sty`.

```tex
\documentclass{beamer}
\usepackage{slidevideo}
\begin{document}
\begin{frame}
  slidevideo loaded successfully.
\end{frame}
\end{document}
```

You should see one slide with the confirmation message and no LaTeX errors. No media files are needed. See the [usage examples](README.md#quick-start) to add your first animation.

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| `make` or `kpsewhich` is missing | Install GNU Make, Bash and a recent TeX distribution. On Ubuntu or Debian, `sudo apt install make texlive-latex-extra` provides Make and the required LaTeX packages. |
| `slidevideo.sty` is missing or outdated | Run `kpsewhich -all slidevideo.sty` from the presentation folder to find duplicates. On Overleaf, check the exact filename and its location next to `main.tex`. |
| `animate.sty` is missing | Install `animate` with your TeX package manager. Both playback modes load `animate`, `iftex` and `graphicx`. |
| The PDF builds but the animation stays still | Test the downloaded PDF in a desktop viewer. Click the plot if autoplay is off. Frame sequences require PDF JavaScript and MP4 playback requires RichMedia support. |
