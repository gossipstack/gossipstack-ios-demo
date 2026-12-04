//
//  OpenURLAction+ExternalLink.swift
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

extension OpenURLAction {

    /// Opens the given URL string in the default browser.
    ///
    /// Invalid or malformed strings are silently ignored. Use this as the
    /// single handler for every `onLinkTapped` closure across the app so
    /// the redirection logic lives in one place.
    func openExternalLink(_ urlString: String) {
        guard let url = URL(string: urlString) else { return }
        self(url)
    }
}
