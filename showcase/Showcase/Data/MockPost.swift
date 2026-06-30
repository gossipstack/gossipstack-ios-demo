//
//  MockPost.swift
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
import SwiftUI

struct MockPost {
    let subreddit   = "r/Outdoors"
    let author      = "u/trail_seeker"
    let avatarColor = Color(red: 0.22, green: 0.60, blue: 0.35)
    let timeAgo     = "1h"
    let title       = "I hiked 500km of the GR20 solo. Here's what nobody tells you before you go."
    let body        = """
    Everyone talks about the views. Nobody talks about the silence. \
    Three weeks alone on the most brutal long-distance trail in Europe \
    will rewire how you think about discomfort, pace, and what you actually need.

    I started in Calenzana with a 14kg pack and too much confidence. \
    I finished in Conca with sore knees, zero regrets, and a completely \
    different relationship with my own company.
    """
    let upvotes     = "18.4k"
    let comments    = "942"
    let awards      = ["🏆", "🥾", "🏔️"]
}
