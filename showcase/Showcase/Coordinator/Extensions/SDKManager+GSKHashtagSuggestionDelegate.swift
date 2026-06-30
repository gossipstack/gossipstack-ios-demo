//
//  SDKManager+GSKHashtagSuggestionDelegate.swift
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

extension SDKManager: GSKHashtagSuggestionDelegate {
    
    /// Called when the user types `#` followed by a search query in the rich text editor.
    ///
    /// Perform your own search logic and return matching hashtag suggestions.
    /// The SDK will display the results in a suggestion dropdown within the editor.
    ///
    /// - Note: Users can type hashtags freely in a comment without receiving hashtag suggestions.
    ///
    /// - Parameters:
    ///   - sdk: The GossipStack instance requesting suggestions.
    ///   - query: The current text the user has typed after `#`.
    /// - Returns: An array of ``SDKHashtag`` representing matching hashtags.
    func gossipStack(_ sdk: GossipStackSDK, searchHashtagsFor query: String) async -> [GSKHashtag] {
        let suggestions: [GSKHashtag] = [
            GSKHashtag(name: "awesome"),
            GSKHashtag(name: "trending"),
            GSKHashtag(name: "news")
        ]
        
        // Simulates the network latency of a real server-side search request.
        try? await Task.sleep(for: .milliseconds(300))

        // In a real integration, replace this block with an async network call to
        // your own backend, passing `query` as the search parameter. Example:
        //
        //   return try await yourAPIClient.searchPopularHashtags(query: query)
        
        return suggestions
    }
    
}
