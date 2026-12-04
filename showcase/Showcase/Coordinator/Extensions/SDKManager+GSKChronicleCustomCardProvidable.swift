//
//  SDKManager+GSKChronicleCustomCardProvidable.swift
//
//  Created by Honmono Studio SAS on 19/04/2026.
//
//  This file is part of the GossipStack Showcase project, provided under
//  the MIT License.
//
//  THIS SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND.
//
//  See https://docs.gossipstack.com for full documentation.

import GossipStack
import SwiftUI

/// Provides a custom Twitter/X-style card view for each Chronicle post.
///
/// Return `nil` to fall back to the SDK's default `.timelineCompact` layout.
/// Both `.chronicle` (feed) and `.chronicleDetail` (single-post view) contexts
/// receive the same card design.
extension SDKManager: GSKChronicleCustomCardProvidable {

    func gossipStack(_ sdk: GossipStackSDK,
                     postCardViewFor post: GSKPost,
                     context: GSKPostCardContext,
                     actions: GSKPostCardActions) -> AnyView? {
        AnyView(ChroniclePostCardView(post: post, actions: actions))
    }
}
