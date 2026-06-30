//
//  ShowcaseApp.swift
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

@main
struct ShowcaseApp: App {

    /// The coordinator responsible for initialising and managing the GossipStack SDK.
    private let manager = SDKManager()

    /// Bootstraps the app.
    ///
    /// Called once by the SwiftUI runtime before the first scene is rendered.
    /// The SDK is set up here rather than lazily to guarantee it is ready
    /// before any view appears.
    init() {
        self.manager.setup()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
