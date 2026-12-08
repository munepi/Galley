// SPDX-License-Identifier: BSD-3-Clause
//
// Copyright (c) 2026, Munehiro Yamamoto <munepixyz@gmail.com>
// All rights reserved.
//
// Redistribution and use in source and binary forms, with or without
// modification, are permitted provided that the following conditions are met:
//
// 1. Redistributions of source code must retain the above copyright notice, this
//    list of conditions and the following disclaimer.
//
// 2. Redistributions in binary form must reproduce the above copyright notice,
//    this list of conditions and the following disclaimer in the documentation
//    and/or other materials provided with the distribution.
//
// 3. Neither the name of the copyright holder nor the names of its
//    contributors may be used to endorse or promote products derived from
//    this software without specific prior written permission.
//
// THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
// AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
// IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
// DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE
// FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
// DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
// SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
// CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
// OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
// OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.

import AppKit
import PDFKit

// Zooms with a modifier held while scrolling (GitHub issue #22).
//
// Skim zooms on Option + scroll wheel; Preview and PDFKit have nothing of the
// kind (PDFKit zooms on pinch, smart magnify and its zoom actions only), so the
// view does it itself. The zoom is anchored at the cursor: the page point under
// the pointer stays under the pointer, the way a pinch behaves.
//
// The modifiers default to Option and can be changed without a settings window:
//
//     defaults write com.github.munepi.galley wheelZoomModifiers -string "cmd+opt"
//     defaults write com.github.munepi.galley wheelZoomModifiers -string "none"
//
// Only Command, Option, Control and Shift are accepted. The value is read on
// every event, so a change takes effect without relaunching.
//
// Overriding `scrollWheel(with:)` on the PDFView does not work: the event is
// hit-tested to PDFKit's PDFPageView, travels up to the internal PDFScrollView
// and is consumed there, so it never reaches the PDFView. `GalleyWindow` looks
// at the event before dispatching it and hands it to the GalleyPDFView under the
// pointer, which is the one on display (the hidden reload buffer sits below it).
//
// A local event monitor for scroll events would see them too, but it is
// process-wide and sits in front of every scroll in the app; the window
// override is limited to the main window and leaves every event it does not
// take on the ordinary path.

/// Galley's main window. Takes scroll events that carry the wheel-zoom
/// modifiers before the usual dispatch; everything else passes untouched.
final class GalleyWindow: NSWindow {
    override func sendEvent(_ event: NSEvent) {
        if event.type == .scrollWheel,
           let pdfView = GalleyPDFView.wheelZoomTarget(in: self, for: event),
           pdfView.handleWheelZoom(event) {
            return
        }
        super.sendEvent(event)
    }
}

extension GalleyPDFView {
    /// The GalleyPDFView under the pointer, if any.
    static func wheelZoomTarget(in window: NSWindow, for event: NSEvent) -> GalleyPDFView? {
        guard let contentView = window.contentView else { return nil }
        let point = contentView.superview?.convert(event.locationInWindow, from: nil) ?? event.locationInWindow
        var view = contentView.hitTest(point)
        while let current = view {
            if let pdfView = current as? GalleyPDFView { return pdfView }
            view = current.superview
        }
        return nil
    }

    static let wheelZoomModifiersKey = "wheelZoomModifiers"
    static let defaultWheelZoomModifiers: NSEvent.ModifierFlags = [.option]
    private static let wheelZoomCandidateModifiers: NSEvent.ModifierFlags = [.command, .option, .control, .shift]

    /// Zoom per line of a classic scroll wheel (one notch is usually one line).
    private static let wheelZoomPerLine: CGFloat = 1.1
    /// Zoom per point of a trackpad or Magic Mouse, which report precise deltas.
    private static let wheelZoomPerPoint: CGFloat = 1.005
    /// Largest zoom step a single event may take, either way.
    private static let wheelZoomMaxStep: CGFloat = 1.1

    /// The modifiers that turn scrolling into zooming, or nil when wheel zoom is
    /// turned off. Missing, empty or unreadable values fall back to Option.
    ///
    /// Accepted words, case-insensitive and joined by `+` or spaces:
    /// `cmd`/`command`/`⌘`, `opt`/`option`/`alt`/`⌥`, `ctrl`/`control`/`⌃`,
    /// `shift`/`⇧`; symbols may also be written together (`⌘⌥`).
    /// `none` or `off` turns the feature off.
    static func wheelZoomModifiers(from value: String?) -> NSEvent.ModifierFlags? {
        guard let raw = value?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
              !raw.isEmpty else { return defaultWheelZoomModifiers }
        if raw == "none" || raw == "off" { return nil }

        let words: [String: NSEvent.ModifierFlags] = [
            "cmd": .command, "command": .command,
            "opt": .option, "option": .option, "alt": .option,
            "ctrl": .control, "control": .control,
            "shift": .shift,
        ]
        let symbols: [Character: NSEvent.ModifierFlags] = [
            "⌘": .command, "⌥": .option, "⌃": .control, "⇧": .shift,
        ]

        var flags: NSEvent.ModifierFlags = []
        let tokens = raw.split(whereSeparator: { $0 == "+" || $0.isWhitespace })
        for token in tokens {
            if let flag = words[String(token)] {
                flags.insert(flag)
            } else if token.allSatisfy({ symbols[$0] != nil }) {
                for symbol in token { flags.insert(symbols[symbol]!) }
            } else {
                return defaultWheelZoomModifiers
            }
        }
        return flags.isEmpty ? defaultWheelZoomModifiers : flags
    }

    /// Zooms if `event` carries the wheel-zoom modifiers. Returns true when the
    /// event is taken, false when it should scroll as usual.
    func handleWheelZoom(_ event: NSEvent) -> Bool {
        let setting = UserDefaults.standard.string(forKey: Self.wheelZoomModifiersKey)
        guard document != nil,
              let modifiers = Self.wheelZoomModifiers(from: setting),
              event.modifierFlags.intersection(Self.wheelZoomCandidateModifiers) == modifiers else {
            return false
        }

        // A trackpad keeps sending momentum events after the fingers lift.
        // Unlike Skim, swallow them while the modifiers are held so the zoom
        // stops with the fingers instead of coasting on, and the page does not
        // scroll either.
        guard event.momentumPhase.isEmpty else { return true }

        // The direction is Skim's: the sign follows the system's scroll
        // direction (natural scrolling included), so with natural scrolling
        // on, fingers up zoom out, and with it off, the wheel rolled away
        // zooms in.
        //
        // A mouse turns the vertical wheel into horizontal scrolling while
        // Shift is down, so a Shift combination may arrive on the X axis.
        var delta = event.scrollingDeltaY
        if delta == 0, modifiers.contains(.shift) {
            delta = event.scrollingDeltaX
        }
        guard delta != 0 else { return true }

        let base = event.hasPreciseScrollingDeltas ? Self.wheelZoomPerPoint : Self.wheelZoomPerLine
        // Cap each event (Skim allows about 10 %) so a fast flick or an
        // accelerated wheel cannot jump the scale.
        let factor = min(max(pow(base, delta), 1 / Self.wheelZoomMaxStep), Self.wheelZoomMaxStep)
        zoom(by: factor, keeping: convert(event.locationInWindow, from: nil))
        return true
    }

    /// Multiplies the scale by `factor`, keeping the page point under
    /// `viewPoint` where it is. Same idea as `restore(_:)` in
    /// GalleyPDFView+Anchor.swift, anchored at the cursor instead of the
    /// top-left of the visible area.
    private func zoom(by factor: CGFloat, keeping viewPoint: CGPoint) {
        let newScale = min(max(scaleFactor * factor, minScaleFactor), maxScaleFactor)
        guard newScale != scaleFactor else { return }

        cancelLinkPreview()
        let page = page(for: viewPoint, nearest: true)
        let pagePoint = page.map { convert(viewPoint, to: $0) }

        autoScales = false
        scaleFactor = newScale

        guard let page, let pagePoint,
              let scrollView = documentView?.enclosingScrollView else { return }
        layoutDocumentView()
        let clipView = scrollView.contentView
        let target = clipView.convert(convert(pagePoint, from: page), from: self)
        let cursor = clipView.convert(viewPoint, from: self)

        var bounds = clipView.bounds
        bounds.origin.x += target.x - cursor.x
        bounds.origin.y += target.y - cursor.y
        let origin = clipView.constrainBoundsRect(bounds).origin
        if origin != clipView.bounds.origin {
            clipView.scroll(to: origin)
            scrollView.reflectScrolledClipView(clipView)
        }
    }
}
