//
//  AccountView.swift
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

/// The Account tab view, showcasing a Twitter-like user profile backed by `GSKChronicleView`.
///
/// `AccountView` is composed of three sections:
///
/// 1. A **profile header** driven by `SessionManager.currentUser`. When authenticated,
///    it displays the signed-in user's name, handle, bio, and stats. When in guest mode,
///    it shows a sign-in prompt instead.
/// 2. A **segmented control** that switches the Chronicle feed's data source and sort order:
///    - *Posts* — `GSKChronicleFetchMode.myPosts` (the author's own posts, latest first)
///    - *Saved* — shows `SavedPostsComingSoonView` until a real fetch mode is wired up
/// 3. A **`GSKChronicleView`** that fills the remaining screen space and updates
///    automatically whenever the segment selection changes via `GSKChronicleController`.
///
/// Tapping a post card pushes `ThreadDetailView` onto this tab's navigation stack.
struct AccountView: View {

    @Environment(SessionManager.self) private var session
    @Environment(\.openURL) private var openURL

    @StateObject private var controller = GSKChronicleController(
        fetchMode: .myPosts,
        sortingOption: .latest
    )

    @State private var navigationPath = NavigationPath()
    @State private var selectedSegment = 0
    @State private var selectedUser: IdentifiableUser?

    // MARK: - Body

    var body: some View {
        NavigationStack(path: $navigationPath) {
            Group {
                if let user = session.currentUser {
                    authenticatedContent(user: user)
                } else {
                    SignInPromptContentView()
                }
            }
            .navigationBarHidden(true)
            .sheet(item: $selectedUser) { identifiableUser in
                UserProfileModalView(user: identifiableUser.wrapped)
            }
            .navigationDestination(for: Int.self) { postId in
                ThreadDetailView(postId: postId, navigationPath: $navigationPath)
            }
        }
    }

    private func authenticatedContent(user: MockUser) -> some View {
        VStack(spacing: 0) {
            self.authenticatedHeader(user: user)

            self.segmentedControl

            Divider()

            if selectedSegment == 1 {
                SavedPostsComingSoonView()
            } else {
                GSKChronicleView(
                    appId: PageContext.demo.chronicleAppId,
                    canonicalURL: PageContext.demo.canonicalURL,
                    controller: controller
                )
                .onThreadSelected { postId in
                    self.navigationPath.append(postId)
                }
                .onAvatarTapped { user in
                    self.handleAvatarTap(user)
                }
                .onMentionTapped { mention in
                    print("🔵 Did tap mention: @\(mention.name)")
                }
                .onHashtagTapped { hashtag in
                    print("🔵 Did tap hashtag: #\(hashtag.name)")
                }
                .onLinkTapped { urlString in
                    self.openLink(urlString)
                }
                .onActionPerformed { action, status in
                    if status == .guest {
                        print("🔵 Guest attempted action: \(action) — present sign-in flow here")
                    }
                }
            }
        }
    }

    // MARK: - Profile header

    private func authenticatedHeader(user: MockUser) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                Circle()
                    .fill(user.avatarColor)
                    .frame(width: 64, height: 64)
                    .overlay {
                        Text(user.avatarInitials)
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(.white)
                    }

                Spacer()

                Button {
                    session.signOut()
                } label: {
                    Text("Sign out")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .overlay {
                            Capsule()
                                .stroke(Color(.separator), lineWidth: 1)
                        }
                }
                .foregroundStyle(.primary)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(user.name)
                    .font(.title3)
                    .fontWeight(.bold)
                Text("@\(user.handle)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Text(user.bio)
                .font(.subheadline)

            HStack(spacing: 20) {
                statItem(value: user.postCount, label: "Posts")
                statItem(value: user.followerCount, label: "Followers")
                statItem(value: user.followingCount, label: "Following")
            }
            .font(.subheadline)
        }
        .padding()
        .background(Color(.systemBackground))
    }

    private func openLink(_ urlString: String) {
        openURL.openExternalLink(urlString)
    }

    private func handleAvatarTap(_ user: any GSKUserable) {
        selectedUser = IdentifiableUser(user)
    }

    private func statItem(value: String, label: String) -> some View {
        HStack(spacing: 4) {
            Text(value).fontWeight(.semibold)
            Text(label).foregroundStyle(.secondary)
        }
    }

    // MARK: - Segmented control

    private var segmentedControl: some View {
        Picker("", selection: $selectedSegment) {
            Text("Posts").tag(0)
            Text("Saved").tag(1)
        }
        .pickerStyle(.segmented)
        .padding(.horizontal)
        .padding(.vertical, 10)
        .background(Color(.systemBackground))
    }
}
