//
//  ThreadDetailView.swift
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

/// The thread detail view, pushed from `HomeView` when the user taps a post card.
///
/// `ThreadDetailView` composes two SDK components:
///
/// - `GSKChronicleDetailView` renders the full post at the top — content,
///   media, poll, engagement controls, and embedded reposts.
/// - `GSKEchoPreview` renders a compact comment preview below the post,
///   acting as an inline entry point into the full comment section.
///
/// Tapping any comment in `GSKEchoPreview`, or the "Add comment" button,
/// presents `GSKEchoView` as a sheet scoped to this Chronicle post via `postId`.
///
/// ## pageId requirement
/// Both `GSKEchoPreview` and `GSKEchoView` receive a **post-scoped `pageId`**
/// computed from `postId` via `PageContext.echoPageId(for:)`.  This ensures
/// each post's comment section is fully independent inside the Echo backend.
/// A static `pageId` would cause all thread detail views to share the same
/// comment thread — always use the post-scoped variant when combining
/// Chronicle with Echo.
///
/// ## Navigation
/// The `navigationPath` binding is passed down from `HomeView` so that
/// embedded-post taps inside `GSKChronicleDetailView` can push further
/// entries onto the same navigation stack.
struct ThreadDetailView: View {

    @Environment(\.openURL) private var openURL

    let postId: Int

    /// Shared with `HomeView` to allow `onEmbeddedPostSelected` to push
    /// another `ThreadDetailView` onto the same navigation stack.
    @Binding var navigationPath: NavigationPath

    @State private var isEchoViewPresented = false
    @State private var selectedComment: GSKCommentIdentifiers? = nil
    @State private var openEchoWithComposer = false
    @State private var selectedUser: IdentifiableUser?

    /// Post-scoped Echo page identifier, derived once from `postId`.
    ///
    /// Because `postId` is a constant for the lifetime of this view, the page
    /// ID can be computed as a simple stored property rather than `@State`.
    /// Both `GSKEchoPreview` and `GSKEchoView` must receive the same value so
    /// they address the same comment section.  See `PageContext.echoPageId(for:)`
    /// for the derivation rule and a full explanation of why the base
    /// `pageId` alone is incorrect.
    private var echoPageId: String {
        PageContext.demo.echoPageId(for: postId)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                self.postDetail
                Divider()
                self.commentsSection
            }
        }
        .navigationTitle("Thread")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .sheet(item: $selectedUser) { identifiableUser in
            UserProfileModalView(user: identifiableUser.wrapped)
        }
        .overlay {
            // GSKEchoView — placed at the VStack level so it sheets over everything.
            // echoPageId is post-scoped so this view's comment section is
            // independent from every other post in the feed.
            GSKEchoView(
                appId: PageContext.demo.echoAppId,
                pageId: echoPageId,
                postId: self.postId,
                canonicalURL: PageContext.demo.canonicalURL,
                isPresented: $isEchoViewPresented,
                openTextEditor: self.openEchoWithComposer,
                selectedComment: self.selectedComment,
                onSheetDismissed: self.resetEchoState
            )
            .onAvatarTapped { user in
                self.handleAvatarTap(user)
            }
            .onMentionTapped { mention in
                print("🔵 [GSKEchoView] Did tap mention: @\(mention.name)")
            }
            .onHashtagTapped { hashtag in
                print("🔵 [GSKEchoView] Did tap hashtag: #\(hashtag.name)")
            }
            .onLinkTapped { urlString in
                self.openLink(urlString)
            }
            .onActionPerformed { action, status in
                if status == .guest {
                    print("🔵 [GSKEchoView] Guest attempted action: \(action) — present sign-in flow here")
                }
            }
        }
    }

    // MARK: - Post detail

    private var postDetail: some View {
        GSKChronicleDetailView(
            appId: PageContext.demo.chronicleAppId,
            postId: self.postId,
            template: .timelineCompact
        )
        .onEmbeddedPostSelected { embeddedId in
            self.navigationPath.append(embeddedId)
        }
        .onAvatarTapped { user in
            self.handleAvatarTap(user)
        }
        .onMentionTapped { mention in
            print("🔵 [GSKChronicleDetailView] Did tap mention: @\(mention.name)")
        }
        .onHashtagTapped { hashtag in
            print("🔵 [GSKChronicleDetailView] Did tap hashtag: #\(hashtag.name)")
        }
        .onLinkTapped { urlString in
            self.openLink(urlString)
        }
        .onActionPerformed { action, status in
            if status == .guest {
                print("🔵 [GSKChronicleDetailView] Guest attempted action: \(action) — present sign-in flow here")
            }
        }
    }

    // MARK: - Comments section

    private var commentsSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Image(systemName: "bubble.left.and.bubble.right.fill")
                    .foregroundStyle(.blue)
                Text("Comments")
                    .font(.headline)
                Spacer()
                Button {
                    self.openEchoWithComposer = true
                    self.isEchoViewPresented = true
                } label: {
                    Label("Add comment", systemImage: "plus")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
            .background(Color(.systemBackground))

            Divider()

            // GSKEchoPreview — inline comment preview within the host scroll container.
            // Uses the same echoPageId as GSKEchoView above so both components
            // address the same comment section for this specific post.
            GSKEchoPreview(
                appId: PageContext.demo.echoAppId,
                pageId: echoPageId,
                template: PageContext.demo.template,
                displayAsPreviewCarousel: PageContext.demo.displayAsPreviewCarousel,
                numberOfPreviewComments: 5,
                openEchoView: { commentId, parentId in
                    self.selectedComment = GSKCommentIdentifiers(
                        commentId: commentId,
                        parentId: parentId
                    )
                    self.isEchoViewPresented = true
                },
                onEchoComposeComment: {
                    self.openEchoWithComposer = true
                    self.isEchoViewPresented = true
                }
            )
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
                    print("🔵 [GSKEchoPreview] Guest attempted action: \(action) — present sign-in flow here")
                }
            }
            .padding(.top, 20)
        }
    }

    // MARK: - Helpers

    private func openLink(_ urlString: String) {
        openURL.openExternalLink(urlString)
    }

    private func handleAvatarTap(_ user: any GSKUserable) {
        selectedUser = IdentifiableUser(user)
    }

    private func resetEchoState() {
        self.isEchoViewPresented = false
        self.selectedComment = nil
        self.openEchoWithComposer = false
    }
}
