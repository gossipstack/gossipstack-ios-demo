//
//  UserProfileModalView.swift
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

/// A thin `Identifiable` wrapper around `any GSKUserable` so it can drive
/// SwiftUI's `.sheet(item:)` modifier without requiring `GSKUserable` itself
/// to conform to `Identifiable`.
struct IdentifiableUser: Identifiable {
    let id: String
    let wrapped: any GSKUserable

    init(_ user: any GSKUserable) {
        self.id = user.username
        self.wrapped = user
    }
}

/// A compact profile sheet presented when the user taps an avatar in any SDK view.
///
/// ## Integration note
///
/// This view is a **placeholder**. Use the `.onAvatarTapped { user }` modifier
/// on `GSKChronicleView`, `GSKChronicleDetailView`, `GSKEchoView`, or
/// `GSKEchoPreview` to capture the tap event, then present or navigate to your
/// own full user profile screen:
///
/// ```swift
/// GSKChronicleView(...)
///     .onAvatarTapped { user in
///         // present a profile sheet, push a profile view, deep-link, etc.
///         selectedUser = IdentifiableUser(user)
///     }
/// ```
struct UserProfileModalView: View {

    let user: any GSKUserable

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            avatarView

            Text("@\(user.username)")
                .font(.title3)
                .fontWeight(.semibold)

            VStack(spacing: 6) {
                Text("Placeholder profile view")
                    .font(.subheadline)
                    .fontWeight(.medium)

                Text(
                    "Use `.onAvatarTapped { user }` to capture end-user touch events on " +
                    "avatars and present or navigate to the user's profile in your app."
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            }

            Spacer()
        }
        .presentationDetents([.height(300)])
        .presentationDragIndicator(.visible)
    }

    // MARK: - Avatar

    private var avatarView: some View {
        Group {
            if let urlString = user.avatarURL,
               let url = URL(string: urlString) {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFill()
                    } else {
                        initialsPlaceholder
                    }
                }
            } else {
                initialsPlaceholder
            }
        }
        .frame(width: 80, height: 80)
        .clipShape(Circle())
    }

    private var initialsPlaceholder: some View {
        Color.accentColor.opacity(0.15)
            .overlay {
                Text(String(user.username.prefix(2)).uppercased())
                    .font(.title2.bold())
                    .foregroundStyle(Color.accentColor)
            }
    }
}
