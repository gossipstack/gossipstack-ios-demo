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

/// Bundles all GossipStack configuration values for a given screen or feature.
///
/// Keeping these values together in one place makes it easy to onboard new
/// developers: they can see at a glance which `appId`, `pageId`, and
/// `canonicalURL` belong to each part of the app.
struct PageContext {
    let projectId: String
    let echoAppId: String
    let chronicleAppId: String
    let pageId: String
    let canonicalURL: String
    let template: GSKEchoUITemplate
    let displayAsPreviewCarousel: Bool
}

// MARK: - Echo page ID helpers

extension PageContext {

    /// Returns a page identifier scoped to a specific Chronicle post.
    ///
    /// `GSKEchoView` requires a **unique `pageId` per comment section**.
    /// When Echo is used as the comment layer for a Chronicle feed, every post
    /// must receive its own page identifier so their threads remain completely
    /// independent inside the Echo backend.
    ///
    /// The recommended pattern is to compose the screen-level base `pageId`
    /// with the numeric post ID.  This produces a stable, collision-free key
    /// that survives app restarts and backend reindexing.
    ///
    /// ## Integration example
    /// ```swift
    /// // ✅ Correct — each post gets its own Echo thread
    /// GSKEchoView(
    ///     appId: context.echoAppId,
    ///     pageId: context.echoPageId(for: postId),
    ///     postId: postId,
    ///     ...
    /// )
    ///
    /// // ❌ Wrong — all posts share one Echo thread; comments bleed across posts
    /// GSKEchoView(
    ///     appId: context.echoAppId,
    ///     pageId: context.pageId,   // static — do NOT use this for per-post comments
    ///     postId: postId,
    ///     ...
    /// )
    /// ```
    ///
    /// - Parameter postId: The Chronicle post ID whose comments are being shown.
    /// - Returns: A string of the form `"<pageId>-post-<postId>"`,
    ///   e.g. `"gs-chronicle-demo-1-post-42"`.
    func echoPageId(for postId: Int) -> String {
        "\(pageId)-post-\(postId)"
    }
}

// MARK: - Demo configuration

extension PageContext {
    static let demo = PageContext(
        projectId: "<YOUR_PROJECT_ID>",  // Read -> https://docs.gossipstack.com/dashboard-overview#projects
        echoAppId: "<YOUR_ECHO_APP_ID>",
        chronicleAppId: "<YOUR_CHRONICLE_APP_ID>",
        pageId: "<YOUR_DYNAMIC_ECHO_PAGE_ID_{post_id}>",  // A unique identifier for the content this comment section belongs to.
        canonicalURL: "https://gossipstack.com/products/chronicle", // Read -> https://docs.gossipstack.com/echo-chronicle-installation-ios#canonical-url
        template: .threaded,
        displayAsPreviewCarousel: true // GSKEchoPreview display as an auto-cycling horizontal carousel
    )
}
