//
//  SDKManager+GSKChronicleWidgetDataSource.swift
//
//  Created by Honmono Studio SAS on 19/04/2026.
//
//  This file is part of the GossipStack Showcase project, provided under
//  the MIT License.
//
//  THIS SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND.
//
//  See https://docs.gossipstack.com for full documentation.

import SwiftUI
import GossipStack

// MARK: - GSKChronicleWidgetDataSource

extension SDKManager: GSKChronicleWidgetDataSource {

    /// Returns the list of widgets to inject into the Chronicle feed.
    ///
    /// Called once per page of posts loaded. The same widget set is returned
    /// on every page so the horizontal card scroller appears around position 3
    /// (between the 3rd and 4th post) throughout the feed. Note widgets are not
    /// rendered while viewing `.myPosts`, regardless of what this returns.
    ///
    /// `postsOnPage` is the post count for this page's response alone — it
    /// resets with every page fetch, it is not a running total. A widget whose
    /// position exceeds `postsOnPage` has no post to attach to and is silently
    /// dropped, so the desired position is clamped to land at the end of a
    /// thin page instead of disappearing.
    func gossipStack(
        _ sdk: GossipStackSDK,
        widgetsForAppId appId: String,
        page: Int,
        postsOnPage: Int
    ) -> [GSKChronicleWidget] {
        let desiredPosition = 1
        let position = min(desiredPosition, postsOnPage)

        return [
            GSKChronicleWidget(id: "promo-widget", position: position, view: ChronicleWidgetView())
        ]
    }
}

// MARK: - GSKChronicleWidgetDelegate

extension SDKManager: GSKChronicleWidgetDelegate {

    /// Called when a widget scrolls into view — use this for impression tracking.
    ///
    /// Fires every time the widget becomes visible, including repeat appearances
    /// after the user scrolls away and back. Use `widgetId` to tell "the same
    /// widget shown again" apart from "a different widget at the same position".
    func gossipStack(
        _ sdk: GossipStackSDK,
        didRenderWidgetViewForAppId appId: String,
        widgetId: String,
        position: Int,
        page: Int
    ) {
        print("🔵 [Widget] Rendered \(widgetId) at position \(position), page \(page)")
    }
}
