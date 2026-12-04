//
//  SessionManager.swift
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
import Observation
import GossipStack

/// Manages the authenticated session for the host application.
///
/// `SessionManager` is the bridge between the host app's authentication system
/// and the GossipStack SDK. It is the single source of truth for auth state and
/// is responsible for:
///
/// - Calling `MockAuthService.authenticate()` to simulate a backend sign-in flow.
/// - Forwarding the resulting SSO credentials to `GossipStackSDK.shared.login(ssoUser:ssoHash:)`
///   so the SDK can attribute posts, comments, and authenticated actions to the signed-in user.
/// - Calling `GossipStackSDK.shared.logout()` on sign-out so the SDK clears its session
///   and all active SDK views revert to guest mode automatically.
///
/// Inject one instance into the SwiftUI environment at the app root via `.environmentObject(_:)`
/// and read it in any view that needs to gate behaviour behind authentication.
@MainActor
@Observable
final class SessionManager {

    // MARK: - Auth state

    enum AuthState {
        case guest
        case loading
        case authenticated(user: MockUser)
    }

    private(set) var authState: AuthState = .guest

    // MARK: - Convenience

    /// The signed-in user, or `nil` for guest sessions.
    var currentUser: MockUser? {
        guard case .authenticated(let user) = authState else { return nil }
        return user
    }

    var isAuthenticated: Bool { currentUser != nil }

    var isLoading: Bool {
        guard case .loading = authState else { return false }
        return true
    }

    // MARK: - Actions

    /// Initiates the sign-in flow by calling the backend authentication service.
    ///
    /// On success:
    /// 1. Calls `GossipStackSDK.shared.login(ssoUser:ssoHash:)` with the HMAC-signed
    ///    SSO credentials returned by the backend.
    /// 2. All active `GSKEchoView` and `GSKChronicleView` instances refresh automatically.
    /// 3. Updates `authState` to `.authenticated(user:)` so the app UI reflects the
    ///    signed-in user.
    ///
    /// On failure, `authState` reverts to `.guest`.
    func signIn() async {
        authState = .loading
        do {
            let result = try await MockAuthService.authenticate()
            
            // Forward the HMAC-signed SSO credentials to the GossipStack SDK.
            // The SDK attaches these to every subsequent API request.
            GossipStackSDK.shared.login(ssoUser: result.ssoUser, ssoHash: result.ssoHash)
            
            authState = .authenticated(user: result.user)
        } catch {
            authState = .guest
        }
    }

    /// Signs the current user out.
    ///
    /// Clears the GossipStack SDK session so all active SDK views revert to guest mode,
    /// then resets local auth state.
    func signOut() {
        GossipStackSDK.shared.logout()
        authState = .guest
    }
}
