//
//  SDKManager+GSKMentionSuggestionDelegate.swift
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

extension SDKManager: GSKMentionSuggestionDelegate {
    
    /// Called when the user types `@` followed by a search query in the rich text editor.
    ///
    /// Perform your own search logic and return matching mention suggestions.
    /// The SDK will display the results in a suggestion dropdown within the editor.
    ///
    /// - Parameters:
    ///   - sdk: The GossipStack instance requesting suggestions.
    ///   - query: The current text the user has typed after `@`.
    /// - Returns: An array of ``GSKMention`` representing matching mentions.
    func gossipStack(_ sdk: GossipStackSDK, searchMentionsFor query: String) async -> [GSKMention] {
        let suggestions: [GSKMention] = [
            GSKMention(id: 123,
                       name: "Lucas Bennett",
                       handle: "lucas_wanderer",
                       avatarURL: "https://i.pravatar.cc/150?img=12"),
            GSKMention(id: 456,
                       name: "Jane Smith",
                       handle: "jane_smith",
                       avatarURL: "https://i.pravatar.cc/150?img=30"),
            GSKMention(id: 678,
                       name: "Mike Wilson",
                       handle: "mike_wilson",
                       avatarURL: "https://i.pravatar.cc/150?img=14"),
        ]
        
        // Simulates the network latency of a real server-side search request.
        try? await Task.sleep(for: .milliseconds(300))

        // In a real integration, replace this block with an async network call to
        // your own backend, passing `query` as the search parameter. Example:
        //
        //   return try await yourAPIClient.searchUsers(query: query)
        
        return suggestions
    }
    
}
