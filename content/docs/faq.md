+++
title = "FAQ"
weight = 52
+++

# Frequently Asked Questions

Many questions about Galley start from "Skim does X". Galley, Skim and Preview
all draw pages with Apple's PDFKit, but where Skim and Preview part ways,
Galley follows Preview and shows the PDF as its author made it.

## Can Galley open PostScript (.ps, .eps) or DVI files?

No. Galley opens PDF only.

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

You can run the same conversion yourself and open the result in Galley:

```bash
ps2pdf paper.ps                 # writes paper.pdf
ps2pdf -dEPSCrop figure.eps     # crops the PDF to the EPS bounding box
dvipdfmx paper.dvi              # writes paper.pdf
```

In a TeX workflow it is simpler to have the build produce the PDF in the first
place, for example with `latexmk -pdf`, `latexmk -pdfdvi` or `latexmk -pdfps`.
Galley then reloads the PDF whenever it is rebuilt, and SyncTeX works as usual.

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
