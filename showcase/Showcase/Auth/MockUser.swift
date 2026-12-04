//
//  MockUser.swift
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

/// The host application's own user model.
///
/// `MockUser` represents a signed-in user as the **host app** knows them —
/// independent of GossipStack. In a real integration, this would be your app's
/// existing user model, populated from your own user database after sign-in.
///
/// GossipStack does not manage user accounts. The SDK receives only the HMAC-signed
/// SSO payload from your backend (`ssoUser` + `ssoHash`) and uses it to attribute
/// posts and comments. What your app displays in its own UI — name, avatar, stats —
/// comes entirely from your own data layer, represented here by `MockUser`.
struct MockUser {
    let id: Int
    let name: String
    let handle: String          // without the @ prefix
    let bio: String
    let avatarInitials: String
    let avatarColor: Color
    let postCount: String
    let followerCount: String
    let followingCount: String
}

extension MockUser {

    /// The demo user returned by `MockAuthService` to simulate a successful sign-in.
    ///
    /// Replace this with your real user model once `MockAuthService.authenticate()`
    /// is wired to your actual backend endpoint.
    static let demoUser = MockUser(
        id: 1,
        name: "Alex Rivera",
        handle: "alex_rivera",
        bio: "Builder of things worth using. Tech optimist.",
        avatarInitials: "AR",
        avatarColor: Color(red: 0.18, green: 0.46, blue: 0.78),
        postCount: "142",
        followerCount: "8.3k",
        followingCount: "294"
    )
}
