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

@main
struct ShowcaseApp: App {

    /// Initialises the GossipStack SDK in guest mode at app launch.
    private let sdkManager = SDKManager()

    /// Owns the app's authentication state and bridges sign-in/out events
    /// to `GossipStackSDK.shared.login(ssoUser:ssoHash:)` and `.logout()`.
    @State private var sessionManager = SessionManager()

    /// Receives SDK toast events and drives the custom `ToastView` overlay.
    private let toastManager = ToastManager()

    /// Bootstraps the app.
    ///
    /// SDK setup runs before the first scene renders. `SessionManager` starts
    /// in guest mode and upgrades the SDK session after a successful sign-in.
    init() {
        self.sdkManager.setup(toastDelegate: toastManager)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(sessionManager)
                .environment(toastManager)
                .task {
                    await sessionManager.signIn()
                }
        }
    }
}
