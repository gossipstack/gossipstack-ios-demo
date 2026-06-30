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
/// `SDKManager` is the single point of contact between the host app and
/// the GossipStack SDK. It is responsible for:
/// - Building the SDK configuration from the app's `PageContext`
/// - Constructing and applying a custom visual theme
/// - Registering itself as the SDK's delegate for events, mentions,
///   hashtags, and authenticated actions
final class SDKManager: NSObject {
    
    override init() {
        super.init()
    }
    
    /// Initialises the GossipStack SDK.
    ///
    /// Builds a `GSKConfiguration` from the demo `PageContext`, applies a
    /// custom theme, and registers this coordinator as the delegate for all
    /// SDK callback surfaces. Must be called once at app launch, before any
    /// GossipStack view is rendered.
    func setup() {
        // Leave empty for guest (unauthenticated) users
        let sso_user = ""
        let sso_hash = ""
        
        let customTheme = self.createCustomTheme()
        let configuration = GSKConfiguration(projectId: PageContext.demo.projectId,
                                             ssoUser: sso_user,
                                             ssoHash: sso_hash)
        
        configuration.logLevel = .info
        GossipStackSDK.initialize(configuration: configuration, theme: customTheme)
        
        GossipStackSDK.shared.delegate = self
        GossipStackSDK.shared.mentionSuggestionDelegate = self
        GossipStackSDK.shared.hashtagSuggestionDelegate = self
        GossipStackSDK.shared.authenticatedActionDelegate = self
    }
    
    /// Constructs the custom `GSKTheme` applied to all GossipStack SDK views.
    ///
    /// Colours are resolved from the app's asset catalogue so that light and
    /// dark mode variants are handled automatically by the system.
    ///
    /// - Returns: A fully configured `GSKTheme` instance.
    func createCustomTheme() -> GSKTheme{
        let seeRepliesButtonBackgroundColor = Color("SeeMoreRepliesButtonBgColor", bundle: .main)
        let seeRepliesButtonTextColor = Color("SeeMoreRepliesButtonTextColor", bundle: .main)
        
        let contentViewTheme = GSKContentViewTheme(
            mentionColor: Color("MentionAndHashtag", bundle: .main),
            hashtagColor: Color("MentionAndHashtag", bundle: .main),
            seeRepliesButtonBackgroundColor: seeRepliesButtonBackgroundColor,
            seeRepliesButtonTextColor: seeRepliesButtonTextColor
        )
        
        let actionButtonsTheme = GSKActionButtonTheme(activeButtonColor: Color("LikedColor", bundle: .main))
                
        return GSKTheme(actionButtons: actionButtonsTheme,
                        content: contentViewTheme)
        
    }
}


