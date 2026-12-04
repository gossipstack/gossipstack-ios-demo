//
//  SDKManager+GSKChronicleAdDataSource.swift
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

// MARK: - GSKChronicleAdDataSource

extension SDKManager: GSKChronicleAdDataSource {

    /// Returns the ad slot to render at each ad position in the Chronicle feed.
    ///
    /// Called once per slot as posts are loaded. The `position` and `page`
    /// values can be forwarded to your ad network to target the placement.
    /// `postsOnPage` is the post count for this page's response only (resets
    /// every page, not cumulative) — unused here since ad slots are spaced by
    /// `chronicleAdsFrequency` rather than a fixed position.
    ///
    /// The slot's `id` is echoed back unchanged in `GSKChronicleAdDelegate`,
    /// so it can be used to correlate impressions with this specific ad.
    func gossipStack(
        _ sdk: GossipStackSDK,
        chronicleAdView appId: String,
        position: Int,
        page: Int,
        postsOnPage: Int
    ) -> GSKChronicleAdSlot {
        let viewModel = adViewModel(for: position, page: page)
        return GSKChronicleAdSlot(
            id: "ad-\(page)-\(position)",
            view: ChronicleAdView(viewModel: viewModel, position: position, page: page)
        )
    }
}

// MARK: - GSKChronicleAdDelegate

extension SDKManager: GSKChronicleAdDelegate {

    /// Called when an ad slot scrolls into view — use this for impression tracking.
    ///
    /// Fires every time the slot becomes visible, including repeat appearances
    /// after the user scrolls away and back. Use `adSlotId` to tell "the same
    /// ad shown again" apart from "a different ad at the same position".
    func gossipStack(
        _ sdk: GossipStackSDK,
        didRenderAdViewForAppId appId: String,
        adSlotId: String,
        position: Int,
        page: Int
    ) {
        print("🔵 [Ad] Rendered \(adSlotId) at position \(position), page \(page)")
    }
}
