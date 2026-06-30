//
//  PageContext.swift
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

struct PageContext {
    let projectId: String
    let appId: String
    let pageId: String
    let canonicalURL: String
    let template: GSKEchoUITemplate
    let displayAsPreviewCarousel: Bool
}

extension PageContext {
    static let demo = PageContext(
        projectId: "__YOUR_PROJECT_ID__",
        appId: "__YOUR_APP_ID__",
        pageId: "__YOUR_PAGE_ID__",
        canonicalURL: "https://yourdomain.com/posts/your-web-link-to-post-id-123",
        template: .threaded,
        displayAsPreviewCarousel: false
    )
}
