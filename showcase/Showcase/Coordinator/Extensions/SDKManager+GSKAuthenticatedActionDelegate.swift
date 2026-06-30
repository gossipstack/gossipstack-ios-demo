//
//  SDKManager+GSKAuthenticatedActionDelegate.swift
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

extension SDKManager: GSKAuthenticatedActionDelegate {
    
    /// Called when the user performs or attempts an action within the SDK.
    ///
    /// - Parameters:
    ///   - sdk: The `GossipStackSDK` instance that triggered the event.
    ///   - action: The action the user performed or attempted.
    ///   - status: Whether the user was authenticated or not at the time of the action.
    func gossipStack(_ sdk: GossipStackSDK, didPerformAction action: GSKAction, status: GSKActionAuthStatus) {
        switch status {
        case .guest:
            // The user is not logged in. Present your authentication flow and
            // resume the action upon successful login. Example:

            print("🔵 Guest user wants to perform a '\(action)' action")

        case .authenticated:
            // The user is authenticated. The SDK handles the action automatically;
            // use this branch for any additional side effects your app requires.

            print("🔵 Authenticated user will perform a \(action) action")
        }
    }
    
}
