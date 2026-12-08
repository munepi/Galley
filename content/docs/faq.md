+++
title = "FAQ"
weight = 52
+++

# Frequently Asked Questions

## Can Galley open PostScript (.ps, .eps) or DVI files?

No. Galley opens PDF only, and it does not convert other formats to PDF behind
your back.

Turning PostScript into PDF is not a neutral step. The converter interprets the
PostScript and writes a new PDF, and its settings decide what that PDF
contains: the PDF version and whether it conforms to PDF/X, whether images are
recompressed (perhaps lossily) or downsampled, how fonts are embedded, whether
colors are converted, how overprint is carried over, even whether pages are
rotated. Acrobat Distiller with one set of job options and Ghostscript with
another will make different PDFs from the same PostScript.

Galley is built for checking the file you are about to hand on. The
[Color Picker]({{< relref "features/color-picker" >}}), its separations and TAC
readouts, and the [PDF Info Sidebar]({{< relref "features/pdf-info-sidebar" >}})
all describe the PDF that is open. If Galley converted PostScript silently,
they would describe a temporary PDF made with settings nobody chose, not the
file you deliver. So the conversion is yours to make, with settings you choose:

- For production, convert with settings that match the delivery spec, for
  example Acrobat Distiller with the PDF/X-1a or PDF/X-4 job options your
  printer asks for, or Ghostscript's `pdfwrite` with the equivalent parameters
  set explicitly. Then open the resulting PDF in Galley and check it.
- In a TeX workflow, have the build produce the PDF in the first place, for
  example with `latexmk -pdf`, `latexmk -pdfdvi` or `latexmk -pdfps`. Galley
  then reloads the PDF whenever it is rebuilt, and SyncTeX works as usual.

### How Skim opens them

Skim appears to open these files, but it does not draw PostScript or DVI
itself. When you open one, Skim converts it to PDF behind the scenes and shows
that PDF:

- PostScript and EPS: on macOS 14 and later, Skim runs Ghostscript's `ps2pdf`,
  which it looks for in `/usr/local/bin`, `/opt/homebrew/bin`,
  `/opt/local/bin` and `/opt/sw/bin`. MacTeX installs Ghostscript in
  `/usr/local/bin`, and Homebrew installs it in `/opt/homebrew/bin`. If
  Ghostscript is not found, Skim stops listing PostScript as a type it can
  open. On macOS 13 and earlier, Skim used the PostScript converter built into
  macOS instead. Apple removed that converter in macOS 14 Sonoma, along with
  `/usr/bin/pstopdf` and Preview's ability to open PostScript.
- DVI and XDV: Skim runs `dvipdfmx` or `xdvipdfmx` from TeX Live.

Skim passes `ps2pdf` no settings beyond `-dALLOWPSTRANSPARENCY` (and
`-dEPSCrop` for EPS), so what it shows is Ghostscript's default conversion:
not PDF/X, with no output intent, and with color images that Ghostscript may
re-encode as JPEG. That is fine for reading a paper, but it is not the PDF you
would send to press.

## Why doesn't Dark change link colors, the way Skim's dark mode does?

Galley does not choose the color of a link: it is part of the PDF. `hyperref`,
for example, writes its blue as an ordinary fill color in the page content
(`0 0 1 rg`), exactly as `\textcolor{blue}{...}` does. That color is the
author's choice, and an author can just as well use colors that are already
tuned for dark reading.

Skim's dark mode applies one color filter to the rendered pixels of the whole
view. The filter cannot tell an author's deliberate color from any other, so it
also changes documents whose colors were designed for a dark background, and it
inverts embedded images too.

Galley takes the other route on purpose. On macOS 26 and later,
[Dark]({{< relref "features/page-color#dark-and-charcoal" >}}) uses the same
PDFKit rendering as Preview's *View ▸ Use Dark Appearance for PDF*: text and
vector graphics are adapted, embedded images are left alone, and colors keep
their hue. Because Galley leaves this to PDFKit rather than transforming colors
itself, any improvement Apple makes to Preview's dark rendering reaches Galley
automatically.

If links are hard to read in Dark, two options work today:

- Choose link colors that read well on both light and dark paper in the
  document itself, for example with `\hypersetup{linkcolor=..., urlcolor=...}`.
- Use one of the [Page Color]({{< relref "features/page-color" >}}) tints that
  never invert anything (Sepia, Orange or Gray). They keep every color exactly
  as the PDF specifies.

See also [issue #21](https://github.com/munepi/Galley/issues/21).
