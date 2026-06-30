//
//  SDKManager+GSKDelegate.swift
//
//  Created by Honmono Studio SAS on 19/04/2026.
//
//  This file is part of the GossipStack Showcase project, provided under
//  the MIT License.
//
//  THIS SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND.
//
//  See https://docs.gossipstack.com for full documentation.

import Foundation
import GossipStack

extension SDKManager: GSKDelegate {
    
    /// Forward the hashtag to your routing layer to navigate to a hashtag feed or search results page.
    func gossipStack(_ sdk: GossipStackSDK, didTapHashtag hashtag: GSKHashtag) {
        print("🔵 Did tap hashtag: #\(hashtag.name)")
    }
    
    /// Forward the user to your routing layer to push or present the appropriate profile view.
    func gossipStack(_ sdk: GossipStackSDK, didTapMention mention: GSKMention) {
        print("🔵 Did tap mention: @\(mention.name)")
    }
    
    /// Forward the user to your routing layer to push or present the appropriate profile view.
    func gossipStack(_ sdk: GossipStackSDK, didTapAvatarForUser user: any GossipStack.GSKUserable) {
        print("🔵 Did tap avatar: \(user.username)")
    }
    
    /// Inspect the URL to decide whether to handle it
    /// as an in-app deep link or open it in the system browser.
    func gossipStack(_ sdk: GossipStackSDK, didTapLink link: String) {
        print("🔵 Did tap link: \(link)")
    }
    
}
