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

// Keeps the reading position across a reload (GitHub issue #20) and across
// reopening a document (#15).
//
// PDFKit's own round trip, `currentDestination` then `go(to:)`, is not
// symmetric once the internal scroll view carries a content inset: the point
// `currentDestination` reports and the place `go(to:)` puts it differ by the
// inset, measured in page space. Under Galley's `.fullSizeContentView` window
// that inset is the title-bar height (32 pt), so every reload scrolled the
// text up by roughly a line and the error added up.
//
// `captureAnchor()` and `restore(_:)` do the conversion themselves, with the
// same definition of "the top-left of the visible area" in both directions, so
// whatever the inset is, it cancels out.
struct PDFViewAnchor {
    /// Index of the page the anchor point is measured against.
    let pageIndex: Int
    /// Top-left of the visible area, in that page's coordinate space.
    let pagePoint: CGPoint
}

extension GalleyPDFView {
    /// The page and page-space point at the top-left of the visible area.
    func captureAnchor() -> PDFViewAnchor? {
        guard let document,
              let clipView = documentView?.enclosingScrollView?.contentView else { return nil }
        let viewPoint = convert(visibleTopLeft(of: clipView), from: clipView)
        guard let page = page(for: viewPoint, nearest: true) else { return nil }
        return PDFViewAnchor(pageIndex: document.index(for: page),
                             pagePoint: convert(viewPoint, to: page))
    }

    /// Scrolls so that the anchor's point sits at the top-left of the visible
    /// area again. Returns false, leaving the view alone, when the page no
    /// longer exists. Call it after the document and the scale are set.
    @discardableResult
    func restore(_ anchor: PDFViewAnchor) -> Bool {
        guard let document,
              anchor.pageIndex < document.pageCount,
              let page = document.page(at: anchor.pageIndex) else { return false }

        // The non-continuous modes only lay out the current page (or spread).
        if currentPage != page {
            go(to: page)
        }
        layoutDocumentView()

        guard let scrollView = documentView?.enclosingScrollView else { return false }
        let clipView = scrollView.contentView
        let current = visibleTopLeft(of: clipView)
        let target = clipView.convert(convert(anchor.pagePoint, from: page), from: self)

        var bounds = clipView.bounds
        bounds.origin.x += target.x - current.x
        bounds.origin.y += target.y - current.y
        let origin = clipView.constrainBoundsRect(bounds).origin
        if origin != clipView.bounds.origin {
            clipView.scroll(to: origin)
            scrollView.reflectScrolledClipView(clipView)
        }
        return true
    }

    /// The top-left of the part of the clip view not covered by the scroll
    /// view's content insets (the title bar), in the clip view's coordinates.
    /// Capture and restore must share this definition; that is the whole fix.
    private func visibleTopLeft(of clipView: NSClipView) -> CGPoint {
        let bounds = clipView.bounds
        let insets = clipView.enclosingScrollView?.contentInsets ?? NSEdgeInsetsZero
        let y = clipView.isFlipped ? bounds.minY + insets.top : bounds.maxY - insets.top
        return CGPoint(x: bounds.minX + insets.left, y: y)
    }
}
