//
//  UserProfileView.swift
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

/// Full-screen profile view shown when the user taps an avatar in the Home feed.
///
/// Displays the author's avatar and username as a header, followed by a
/// `GSKChronicleView` that fetches all posts by that author using
/// `GSKChronicleFetchMode.byAuthor(id:)`.
struct UserProfileView: View {

    let user: any GSKUserable

    @StateObject private var controller: GSKChronicleController
    @Environment(\.dismiss) private var dismiss

    init(user: any GSKUserable) {
        self.user = user
        _controller = StateObject(wrappedValue: GSKChronicleController(
            fetchMode: .byAuthor(id: user.id)
        ))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                profileHeader
                    .padding(.vertical, 24)

                Divider()

                GSKChronicleView(
                    appId: PageContext.demo.chronicleAppId,
                    canonicalURL: PageContext.demo.canonicalURL,
                    template: .timelineCompact,
                    controller: controller
                )
            }
            .navigationTitle("@\(user.username)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    // MARK: - Header

    private var profileHeader: some View {
        VStack(spacing: 12) {
            avatarView

            VStack(spacing: 4) {
                Text("@\(user.username)")
                    .font(.title3)
                    .fontWeight(.semibold)

                if let handle = user.handle, !handle.isEmpty {
                    Text(handle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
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
