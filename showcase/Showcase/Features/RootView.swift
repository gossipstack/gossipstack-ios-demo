//
//  RootView.swift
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

/// The root view of the Showcase app.
///
/// `RootView` hosts a bottom tab bar with two tabs:
/// - **Home** — a Chronicle social feed via `HomeView`
/// - **Account** — a Twitter-like profile view via `AccountView`
struct RootView: View {

    @Environment(ToastManager.self) private var toastManager

    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }

            AccountView()
                .tabItem {
                    Label("Account", systemImage: "person.fill")
                }
        }
        .toastOverlay(toastManager)
    }
}
