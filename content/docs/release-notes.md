+++
title = "Release Notes"
weight = 55
+++

# Release Notes

Every release is a Universal Binary, signed with a Developer ID and notarized
by Apple. Galley 0.8 and later require macOS 12 (Monterey) or later; earlier
releases require macOS 11 (Big Sur).

Galley checks for updates once a day and can be updated at any time from
**Galley ▸ Check for Updates…**. Installed through Homebrew? `brew upgrade
--cask galley` gets you to the same build.

---

## v0.13

*11 December 2026 —
[download](https://github.com/munepi/Galley/releases/tag/v0.13)*

### New

- Hold `Option` while scrolling, with a mouse wheel or two fingers on a
  trackpad, to zoom in and out around the pointer, as in Skim. The direction
  follows your scroll direction setting. The modifiers can be changed, or the
  feature turned off, with the hidden `wheelZoomModifiers` preference; see
  [Keyboard Shortcuts]({{< relref "/docs/reference/shortcuts" >}})
  ([#22](https://github.com/munepi/Galley/issues/22)).

### Changed

- A new app icon, made in Icon Composer: the paper and fountain pen on a
  wooden background that fills the rounded square. On macOS 26 and later the
  old tray-shaped icon was shrunk onto a gray platter, in the Dock and in
  Finder; the new one is shown full size. Earlier versions of macOS get the
  same design. The About window keeps the tray artwork.

---

## v0.12

*6 December 2026 —
[download](https://github.com/munepi/Galley/releases/tag/v0.12)*

### Fixed

- Each reload scrolled the page up by about a line, so a document you
  recompiled repeatedly crept upward even when nothing in it had changed.
  PDFKit's own way of saving and restoring the position disagreed by the
  height of the title bar; Galley now does the conversion itself, the same
  way in both directions. Restore Last Position, which saved the position
  the same way, now also reopens a PDF exactly where you left it
  ([#20](https://github.com/munepi/Galley/issues/20)).

---

## v0.11

*3 December 2026 —
[download](https://github.com/munepi/Galley/releases/tag/v0.11)*

### Fixed

- The link preview now follows
  [Page Color]({{< relref "/docs/features/page-color#link-preview" >}}).
  With Dark or Charcoal selected, hovering over a link showed the target
  page as a white snippet over the dark page. The snippet now has the same
  paper and ink as the page, the tints of Sepia, Orange and Gray included,
  and in Dark and Charcoal the popover itself is dark
  ([#19](https://github.com/munepi/Galley/issues/19)).

---

## v0.10

*31 October 2026 —
[download](https://github.com/munepi/Galley/releases/tag/v0.10)*

### Fixed

- Searching crashed Galley when the PDF contained a character outside the
  Basic Multilingual Plane, such as the math italic letters (𝐹 = U+1D439)
  that `newtxmath` and other Unicode-aware math fonts put in the text layer
  ([#18](https://github.com/munepi/Galley/issues/18)).
- A Forward Search or a `galleypdf://` URL that arrived while Galley was
  still launching crashed it again before the window was set up. This
  happened when the editor relaunched Galley after a crash, while macOS was
  asking whether to reopen its windows. Such requests now wait until launch
  has finished.

---

## v0.9

*25 October 2026 —
[download](https://github.com/munepi/Galley/releases/tag/v0.9)*

### New

- Galley reopens each PDF where you left it: the same page, position on the
  page and zoom, after you open another PDF or quit. The record follows a file
  that has been moved or renamed, and is ignored when the page count has
  changed, so a recompile that reflowed the document opens at page 1 as
  before. A Forward Search and `galleypdf open --page` always win.
  View ▸ Restore Last Position turns it off. See
  [UserDefaults Keys]({{< relref "/docs/reference/userdefaults" >}}) for
  where the records are kept ([#15](https://github.com/munepi/Galley/issues/15)).

### Fixed

- Forward Search landed about five lines too low, and an inch too far right,
  for PDFs produced directly by pdfTeX, XeTeX or LuaTeX. Galley added the
  TeX origin of one inch to coordinates that already contained it. It now
  reads SyncTeX's own visible coordinates, which are correct for direct PDF
  output and for the DVI route (`latex` or `platex` with `dvipdfmx`) alike
  ([#17](https://github.com/munepi/Galley/issues/17)).

---

## v0.8

*19 October 2026 —
[download](https://github.com/munepi/Galley/releases/tag/v0.8)*

### New

- The [Color Picker]({{< relref "/docs/features/color-picker" >}}) learns
  to read like a prepress tool:
  - A `Display` popup re-expresses the reading as sRGB, Display P3,
    Adobe RGB (1998), L\*a\*b\* or Simulation CMYK.
  - A `Simulate` popup picks the CMYK used for those conversions: the
    document's own output intent when it is a PDF/X, otherwise an installed
    CMYK profile of your choice (Japan Color 2001 Coated by default when
    installed, Generic CMYK otherwise).
  - A separations readout lists the process plates and every spot color on
    the page, with total area coverage. Values over 300 % are flagged; the
    limit is `colorPickerTACLimit`.
- The [Info sidebar]({{< relref "/docs/features/pdf-info-sidebar" >}})
  lists the document's output intents under Features.
- A Window menu, so macOS window tiling, full screen and `Cmd + M` work as in
  any other app ([#12](https://github.com/munepi/Galley/issues/12)).
- Hold `Cmd + Q` to quit, as in Chrome: a quick press only shows a reminder,
  so a stray keystroke while typing in your editor no longer closes the
  preview. Galley ▸ Warn Before Quitting turns it off ([#13](https://github.com/munepi/Galley/issues/13)).
- File ▸ Close, without a key. Galley has one window, so closing it quits;
  bind `Cmd + W` yourself if you want it. See
  [Custom Key Bindings]({{< relref "/docs/reference/key-bindings" >}}).

### Changed

- Galley now requires macOS 12 (Monterey) or later. Xcode 27's macOS SDK no
  longer builds for macOS 11, so this release will not be offered to Macs
  still on Big Sur.

### Fixed

- On macOS 27, `Space`, `Page Down`, `Page Up` and the arrow keys stopped
  turning the page in Single Page and Two Pages modes. This is a PDFKit
  regression that Skim shares; Galley now detects the stuck key and turns the
  page itself ([#14](https://github.com/munepi/Galley/issues/14)).

---

## v0.7

*16 October 2026 —
[download](https://github.com/munepi/Galley/releases/tag/v0.7)*

### New

- [Color Picker]({{< relref "/docs/features/color-picker" >}}) under the View
  menu (`Shift + Cmd + K`, or right-click ▸ Color Picker). A Digital Color
  Meter-style panel that reports the color under the cursor as the PDF's own
  values (`DeviceCMYK`, `DeviceGray`, `Separation`, `DeviceN`, `ICCBased`)
  read from the content stream rather than sampled from the screen. Text, fills
  and strokes are exact, with line width, constant alpha and blend mode; images,
  shadings and colored patterns fall back to a sample marked `(sampled)`. Click
  to lock a reading, click again to release.
- Edit ▸ Copy Color as Text (`Shift + Cmd + C`) and Copy Color as PDF
  (`Option + Cmd + C`), the same keys Digital Color Meter uses. The PDF is a
  64 pt vector swatch that carries its color space, so Illustrator receives a
  `Separation` as a spot swatch and `DeviceCMYK` as exact CMYK values.
- [Character Inspection]({{< relref "/docs/features/character-inspection" >}})
  now includes the character's fill color as written in the PDF.

---

## v0.6

*7 September 2026 —
[download](https://github.com/munepi/Galley/releases/tag/v0.6)*

### Changed

- Galley no longer switches macOS font smoothing off at launch. Text is drawn
  at the system default weight, so a page now looks exactly as it does in
  Preview; the two use the same PDFKit engine, and the smoothing setting was
  the only thing making Galley's body text look lighter.
- If you prefer the thinner rendering, it is two `defaults write` commands
  away. See [Text Weight]({{< relref "/docs/configuration/text-weight" >}}).

### Upgrading

Versions up to v0.5 wrote `AppleFontSmoothing` and
`CGFontRenderingFontSmoothingDisabled` into Galley's preferences on every
launch, and upgrading does not remove them. If text still looks thinner than in
Preview after updating, delete both keys once and relaunch:

```bash
defaults delete com.github.munepi.galley CGFontRenderingFontSmoothingDisabled
defaults delete com.github.munepi.galley AppleFontSmoothing
```

---

## v0.5

*6 September 2026 —
[download](https://github.com/munepi/Galley/releases/tag/v0.5)*

### New

- [Page Color]({{< relref "/docs/features/page-color" >}}) under the View menu.
  Dark and Charcoal invert the page while leaving photographs positive;
  Sepia, Orange and Gray tint the paper without touching the ink.
  Every preset keeps a WCAG AAA (7:1) contrast ratio, and the setting is
  display-only: copying, exporting and printing keep the original colors.
  With Normal selected nothing is installed in the rendering path, so the
  feature costs nothing when it is off.
- Standard macOS find keys: `Cmd + G` and `Shift + Cmd + G` step through
  matches whether the search bar is focused, and `Cmd + E` searches for
  the current selection and shares it through the system find pasteboard. See
  [Text Search]({{< relref "/docs/features/text-search" >}}).
- A Match Case option in the search bar, applying to plain and
  regular-expression searches alike.
- Navigation history: `Cmd + [` and `Cmd + ]` return to where you were before
  following a link, clicking a bookmark or annotation, jumping to a search
  match, or running a Forward Search, the same keys Preview uses.

### Changed

- The hidden `Opt + J` / `Opt + K` page aliases are gone. Every command is now
  a single, uniquely titled menu item, which is what lets you rebind any of
  them yourself, including Vim-style navigation. See
  [Custom Key Bindings]({{< relref "/docs/reference/key-bindings" >}}).
- Regular-expression search is no longer forced to be case-insensitive; the
  Match Case checkbox decides.

### Fixed

- The `.pkg` installer no longer relocates itself onto another copy of the
  bundle found elsewhere on disk, and no longer skips its payload when that
  copy is newer. It installs what it carries, into `/Applications`.

---

## v0.4

*7 August 2026 —
[download](https://github.com/munepi/Galley/releases/tag/v0.4)*

### New

- The [`galleypdf` command]({{< relref "/docs/reference/galleypdf" >}}),
  shipped inside the application bundle. Open a PDF, jump to a page, force a
  reload, or run a SyncTeX forward search from your shell, your editor, or a
  build script.
- A [Homebrew tap](https://github.com/munepi/homebrew-galley):
  `brew install --cask munepi/galley/galley` installs Galley and puts
  `galleypdf` on your `PATH`.
- New URL scheme endpoint
  [`galleypdf://open`]({{< relref "/docs/integration/url-scheme" >}}), with an
  optional `page` parameter.
- Every `galleypdf://` endpoint now accepts `background=1`, so a forward
  search never takes focus away from your editor, even when it is what
  launches Galley.
- **Vim/Neovim (VimTeX)** joins the SyncTeX menu, so `Cmd + Click` in the PDF
  jumps back into your editor. Forward search has worked since VimTeX v2.18,
  and this completes the round trip. See
  [VimTeX]({{< relref "/docs/integration/vimtex" >}}).

### Changed

- [Rectangular selection]({{< relref "/docs/features/rectangular-selection" >}})
  reports its dimensions to 0.01 mm, up from 0.1 mm.
- The disk image now contains `GalleyPDF.app` itself instead of a `.pkg`
  installer. Mount it and drag the app onto the `Applications` shortcut.
- Updates therefore replace the application in place, and **no longer ask for
  an administrator password**.
- The application bundle carries a stapled notarization ticket of its own, so
  a first launch works without a network connection.
- `displayline.bash` has been replaced by `galleypdf displayline`, which takes
  the same arguments without the AppleScript round trip.

### Fixed

- Quitting with the Fonts or XMP subtab open no longer leaves the
  [Info sidebar]({{< relref "/docs/features/pdf-info-sidebar" >}}) there on the
  next launch, where a font scan would start up behind a spinner. The sidebar
  returns to Info instead.

---

## v0.3

*28 April 2026 —
[download](https://github.com/munepi/Galley/releases/tag/v0.3)*

### New

- [PDF Info sidebar]({{< relref "/docs/features/pdf-info-sidebar" >}}) with
  five panels: Info (Document Info, PDF/X, PDF/A, PDF/UA, Security, Pages,
  Features), Fonts (a `CGPDFDocument` scan walking inherited page resources
  and Form XObjects), XMP (the raw packet parsed into sections), Bookmarks
  (click-to-navigate), and Annotations (click-to-navigate, `Cmd + C` copies
  the content).
- View menu shortcuts: PDF Info (`Cmd + I`), PDF Bookmarks (`Cmd + B`), PDF
  Annotations (`Cmd + N`).
- Export the sidebar as Markdown or JSON via File ▸ Export ▸ … (All / Info /
  Fonts / XMP / Bookmarks / Annotations), or from the in-panel Export
  dropdown.
- The main window remembers its position and size across launches.

---

## v0.2

*19 April 2026 —
[download](https://github.com/munepi/Galley/releases/tag/v0.2)*

### New

- Sparkle 2 auto-update support, with a **Check for Updates…** menu item and
  a daily check against the stable appcast.
- Debug logging through `os_log`, filterable by subsystem (`make log`). See
  [Debug Mode]({{< relref "/docs/configuration/debug-mode" >}}).

### Changed

- Marquee selection refinements in the PDF view.
- Refined page input HUD behaviour.

### Fixed

- A generation token now guards against race conditions during PDF reload.

---

## v0.1

*4 April 2026 —
[download](https://github.com/munepi/Galley/releases/tag/v0.1)*

The first release.

- A lightweight macOS PDF previewer built on PDFKit and AppKit, with SyncTeX
  support.
- [Auto-reload]({{< relref "/docs/features/auto-reload" >}}) when the PDF
  changes on disk.
- [SyncTeX]({{< relref "/docs/features/synctex" >}}) forward and inverse
  search.
- The [`galleypdf://` URL scheme]({{< relref "/docs/integration/url-scheme" >}})
  for editor integration.
- Emacs (AUCTeX / YaTeX) and Visual Studio Code (LaTeX Workshop) integration.
- PDF text search with regular expressions and cross-line matching.
- [Precision measurement]({{< relref "/docs/features/rectangular-selection" >}})
  tools.
