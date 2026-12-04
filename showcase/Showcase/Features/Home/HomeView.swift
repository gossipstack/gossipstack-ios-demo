//
//  HomeView.swift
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

/// The Home tab view, showcasing `GSKChronicleView` as a full-screen social feed.
///
/// `HomeView` owns the navigation stack for the Home tab. It places
/// `GSKChronicleSearchBarView` and a sort segment control above `GSKChronicleView`,
/// and handles navigation to `ThreadDetailView` when the user taps a post card.
///
/// A `GSKChronicleController` stored in `@StateObject` drives programmatic
/// feed interactions (new post composer, fetch mode, sort order).
///
/// ## Chronicle + Echo integration pattern
/// Chronicle surfaces posts; Echo provides per-post comment sections.
/// When the user taps the comment icon on a Chronicle card,
/// `onCommentSectionSelected` fires with the tapped post's ID.  The view then
/// presents `GSKEchoView` as an overlay, passing a **post-scoped `pageId`**
/// derived via `PageContext.echoPageId(for:)`.  This is the critical step —
/// a static `pageId` would cause every post to share the same comment thread.
struct HomeView: View {

    @Environment(SessionManager.self) private var session
    @Environment(\.openURL) private var openURL

    @StateObject private var controller = GSKChronicleController()

    /// The navigation stack path shared with `ThreadDetailView` so embedded-post
    /// taps inside a detail view can push further entries onto this same stack.
    @State private var navigationPath = NavigationPath()

    @State private var isSearchOverlayPresented = false
    @State private var selectedSort = 0
    @State private var isSignInPromptPresented = false
    @State private var selectedUser: IdentifiableUser?

    // MARK: Echo overlay state
    //
    // Both echoPostId and echoPageId are set together in openEchoView(for:)
    // so GSKEchoView always receives a consistent (postId, pageId) pair.
    // echoPageId is derived from the post ID, ensuring each post's comment
    // section is fully independent inside the Echo backend.
    @State private var isEchoViewPresented = false
    @State private var echoPostId: Int? = nil
    @State private var echoPageId: String = PageContext.demo.pageId

    var body: some View {
        NavigationStack(path: $navigationPath) {
            VStack(spacing: 0) {
                GSKChronicleSearchBarView(
                    appId: PageContext.demo.chronicleAppId,
                    controller: controller,
                    isSearchOverlayPresented: $isSearchOverlayPresented
                )
                .padding(.horizontal, 15.0)

                // Visually suppressed while the search overlay is active.
                // Uses opacity rather than a conditional so the view stays in
                // the hierarchy — removing it would re-render the VStack and
                // reset the search bar's internal overlay state.
                self.sortSegmentControl
                    .opacity(isSearchOverlayPresented ? 0 : 1)
                    .allowsHitTesting(!isSearchOverlayPresented)

                GSKChronicleView(
                    appId: PageContext.demo.chronicleAppId,
                    canonicalURL: PageContext.demo.canonicalURL,
                    template: .timelineCompact,
                    controller: controller
                )
                .onThreadSelected { postId in
                    self.navigationPath.append(postId)
                }
                .onCommentSectionSelected { postId in
                    self.openEchoView(for: postId)
                }
                .onAvatarTapped { user in
                    self.handleAvatarTap(user)
                }
                .onMentionTapped { mention in
                    print("🔵 [GSKChronicleView] Did tap mention: @\(mention.name)")
                    self.controller.fetch(.query(mention.name))
                }
                .onHashtagTapped { hashtag in
                    print("🔵 [GSKChronicleView] Did tap hashtag: #\(hashtag.name)")
                    self.controller.fetch(.query(hashtag.name))
                }
                .onLinkTapped { urlString in
                    self.openLink(urlString)
                }
                .onActionPerformed { action, status in
                    if status == .guest {
                        print("🔵 [GSKChronicleView] Guest attempted action: \(action) — present sign-in flow here")
                        self.isSignInPromptPresented = true
                    } else {
                        print("🔵 [GSKChronicleView] Auth user performed action: \(action)")
                    }
                }
                .onRefreshCompleted { success in
                    print("[GSKChronicleView] 🔵 onRefreshCompleted — success: \(success)")
                }
                .onFeedQueryCompleted { fetchMode, sortingOption, numberOfResults, success in
                    print("[GSKChronicleView] 🔵 onFeedQueryCompleted — fetchMode: \(fetchMode), sortingOption: \(sortingOption), numberOfResults: \(numberOfResults), success: \(success)")
                }
                .gskChronicleSearchResultView(isPresented: $isSearchOverlayPresented)
            }
            .background(Color("customChronicleBgColor"))
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color("customChronicleBgColor"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        if GossipStackSDK.shared.authStatus == .guest {
                            self.isSignInPromptPresented = true
                        } else {
                            controller.presentNewPostComposer()
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .overlay {
                // GSKEchoView is used here as the per-post comment section for
                // the Chronicle feed.  The pageId MUST be post-scoped — see
                // PageContext.echoPageId(for:) for the derivation rule and a
                // full explanation of why a static pageId is incorrect.
                GSKEchoView(
                    appId: PageContext.demo.echoAppId,
                    pageId: echoPageId,
                    postId: echoPostId,
                    canonicalURL: PageContext.demo.canonicalURL,
                    isPresented: $isEchoViewPresented,
                    onSheetDismissed: { self.closeEchoView() }
                )
                .onAvatarTapped { user in self.handleAvatarTap(user) }
                .onLinkTapped { urlString in self.openLink(urlString) }
                .onActionPerformed { action, status in
                    if status == .guest { self.isSignInPromptPresented = true }
                }
            }
            .sheet(isPresented: $isSignInPromptPresented) {
                SignInPromptView()
            }
            .fullScreenCover(item: $selectedUser) { identifiableUser in
                UserProfileView(user: identifiableUser.wrapped)
            }
            .navigationDestination(for: Int.self) { postId in
                ThreadDetailView(postId: postId, navigationPath: $navigationPath)
            }
        }
    }

    // MARK: - Helpers

    private func openLink(_ urlString: String) {
        openURL.openExternalLink(urlString)
    }

    private func handleAvatarTap(_ user: any GSKUserable) {
        print(user.id)
        selectedUser = IdentifiableUser(user)
    }

    /// Opens the Echo comment overlay for the given Chronicle post.
    ///
    /// A post-scoped `pageId` is computed via `PageContext.echoPageId(for:)`
    /// and stored before `isEchoViewPresented` is set to `true`.  Setting the
    /// page ID first avoids a one-frame flash where `GSKEchoView` could render
    /// with the previous (or base) page ID before state updates propagate.
    private func openEchoView(for postId: Int) {
        echoPageId = PageContext.demo.echoPageId(for: postId)
        echoPostId = postId
        isEchoViewPresented = true
    }

    private func closeEchoView() {
        isEchoViewPresented = false
        echoPostId = nil
        // echoPageId is intentionally left as-is; it will be overwritten by
        // the next openEchoView(for:) call, so no stale ID is ever used.
    }

    // MARK: - Sort segment control

    private var sortSegmentControl: some View {
        Picker("", selection: $selectedSort) {
            Text("Trending").tag(0)
            Text("Latest").tag(1)
            Text("Top").tag(2)
        }
        .pickerStyle(.segmented)
        .padding(.horizontal)
        .padding(.vertical, 10)
        .background(Color("customChronicleBgColor"))
        .onChange(of: selectedSort) { _, newValue in
            switch newValue {
            case 0: controller.sortingOption(.trending)
            case 1: controller.sortingOption(.latest)
            case 2: controller.sortingOption(.top)
            default: break
            }
        }
    }
}
