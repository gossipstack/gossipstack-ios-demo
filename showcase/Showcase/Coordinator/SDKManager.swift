//
//  SDKManager.swift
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
import GossipStack

/// Coordinates the initialisation and configuration of the GossipStack SDK.
///
/// `SDKManager` is responsible for the one-time SDK setup at app launch:
/// - Building a guest `GSKConfiguration` from `PageContext` app identifiers.
/// - Registering delegates for mention suggestions, hashtag suggestions,
///   and authenticated action callbacks.
///
/// SSO authentication is handled separately by `SessionManager`, which calls
/// `GossipStackSDK.shared.login(ssoUser:ssoHash:)` after a successful sign-in
/// and `GossipStackSDK.shared.logout()` on sign-out.
final class SDKManager: NSObject {

    // Stable view models keyed by "page-position" so ad slot state (hidden,
    // sheet presented) survives the SDK recreating the AnyView on each call.
    private var adViewModels: [String: ChronicleAdViewModel] = [:]

    /// Returns the existing view model for an ad slot, or creates and caches one.
    func adViewModel(for position: Int, page: Int) -> ChronicleAdViewModel {
        let key = "\(page)-\(position)"
        if let existing = adViewModels[key] { return existing }
        let vm = ChronicleAdViewModel()
        adViewModels[key] = vm
        return vm
    }

    override init() {
        super.init()
    }

    /// Initialises the GossipStack SDK in guest mode.
    ///
    /// The SDK starts unauthenticated. `SessionManager` upgrades the session to
    /// authenticated by calling `GossipStackSDK.shared.login(ssoUser:ssoHash:)`
    /// once the host app's sign-in flow succeeds.
    ///
    /// - Parameter toastDelegate: Receives SDK toast events so the app can
    ///   render its own notifications instead of the SDK's built-in ones.
    func setup(toastDelegate: GSKUIToastDelegate) {
        // Guest configuration — SSO credentials are nil until SessionManager calls login().
        let configuration = GSKConfiguration(
            projectId: PageContext.demo.projectId,
            ssoUser: nil,
            ssoHash: nil
        )
        
        configuration.logLevel = .info
        configuration.gifProvider = .giphy(apiKey: "<YOUR_GIPHY_API_KEY>") // Create your API key -> https://developers.giphy.com/dashboard/?create=true

        // Injects a custom ad view after every 6 posts in the Chronicle feed.
        let adManager = GSKChronicleAdManager(
            chronicleAdsFrequency: 6,
            chronicleAdDataSource: self,
            chronicleAdDelegate: self
        )

        // Injects ChronicleWidgetView at position 3 (between the 3rd and 4th post).
        let widgetManager = GSKChronicleWidgetManager(
            chronicleWidgetDataSource: self,
            chronicleWidgetDelegate: self
        )
        
        // Custom UI. Set colors to Gossipstack views.
        let customChronicleColor = Color("customChronicleBgColor")
        let contentViewTheme = GSKContentViewTheme(
            chronicleCardBackgroundColor: customChronicleColor)
        let chronicleViewTheme = GSKChronicleViewTheme(
            backgroundColor: customChronicleColor,
            searchResultsBackgroundColor: customChronicleColor,
            searchSuggestionBackgroundColor: customChronicleColor)

        let myCustomUITheme = GSKTheme(chronicle: chronicleViewTheme, content: contentViewTheme)


        // Single initialization call wiring configuration, ads, and widget injection.
        GossipStackSDK.initialize(
            configuration: configuration,
            theme: myCustomUITheme,
            chronicleAdManager: adManager,
            chronicleWidgetManager: widgetManager
        )

        // Register autocomplete suggestion delegates for @mentions and #hashtags.
        GossipStackSDK.shared.mentionSuggestionDelegate = self
        GossipStackSDK.shared.hashtagSuggestionDelegate = self

        // Suppress SDK built-in toasts; the app renders its own via ToastView.
        GossipStackSDK.shared.toastEventDelegate = toastDelegate

        // Supply the custom Twitter/X-style post card for Chronicle feeds and detail views.
        GossipStackSDK.shared.chronicleCustomCardProvider = self
    }
}
