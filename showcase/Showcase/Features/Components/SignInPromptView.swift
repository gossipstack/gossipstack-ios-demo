//
//  SignInPromptView.swift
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

/// The sign-in prompt UI shared between `SignInPromptView` (sheet) and
/// `AccountView` (inline). Contains no sheet-specific modifiers or dismiss logic.
///
/// In a real integration, replace the button actions with your app's existing
/// authentication UI flow, then call `GossipStackSDK.shared.login(ssoUser:ssoHash:)`
/// once your backend returns the signed SSO credentials.
struct SignInPromptContentView: View {

    @Environment(SessionManager.self) private var session

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "person.crop.circle.badge.exclamationmark")
                .font(.system(size: 56))
                .foregroundStyle(.secondary)

            VStack(spacing: 8) {
                Text("Sign in to continue")
                    .font(.title2)
                    .fontWeight(.bold)

                Text("Create an account or sign in to post, comment, and interact with the community.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 8)
            }

            VStack(spacing: 12) {
                // Primary action — triggers the mock backend auth flow.
                // Replace with your real sign-up UI in a production app.
                Button {
                    Task { await session.signIn() }
                } label: {
                    Group {
                        if session.isLoading {
                            ProgressView().tint(.white)
                        } else {
                            Text("Create account").font(.headline)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .disabled(session.isLoading)

                // Secondary action — replace with your real sign-in UI.
                Button {
                    Task { await session.signIn() }
                } label: {
                    Text("Sign in")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color(.secondarySystemFill))
                        .foregroundStyle(.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .disabled(session.isLoading)
            }
            .padding(.horizontal)

            Spacer()
        }
        .padding()
    }
}

/// A modal sheet presented when a guest user attempts an authenticated action.
///
/// Wraps `SignInPromptContentView` and adds sheet-specific behaviour:
/// presentation detents, drag indicator, and automatic dismissal on sign-in.
struct SignInPromptView: View {

    @Environment(SessionManager.self) private var session
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        SignInPromptContentView()
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
            .onChange(of: session.isAuthenticated) { _, isAuthenticated in
                if isAuthenticated { dismiss() }
            }
    }
}
