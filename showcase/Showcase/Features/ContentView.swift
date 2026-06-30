//
//  ContentView.swift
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

/// The main showcase view demonstrating the integration of the GossipStack
/// Echo SDK alongside a host application's existing content.
///
/// `ContentView` composes a mock thread post — representative of any
/// article, post, or content detail view — with `GSKEchoPreview` and
/// `GSKEchoView` to illustrate how the commenting system sits within
/// a real app layout.
struct ContentView: View {

    /// Controls the presentation of the full-screen `GSKEchoView` sheet.
    /// Set to `true` from any of the three Echo entry points:
    /// a specific comment tap, the compose button, or the "View all" footer.
    @State private var isEchoViewPresented = false

    /// Identifies the comment and its parent to scroll to when `GSKEchoView`
    /// is opened from a specific comment tap. `nil` when opening from the
    /// compose button or the "View more comment" footer.
    @State private var commentIdentifiers: GSKCommentIdentifiers? = nil

    /// When `true`, `GSKEchoView` opens with the text editor focused,
    /// placing the keyboard immediately ready for the user to type.
    /// Driven by the compose button in the Echo section header.
    @State private var openEchoViewWithTextEditor = false

    /// The mock post displayed above the Echo commenting section.
    /// In a real integration, replace this with your own content model
    /// fetched from your data layer.
    private let post = MockPost()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    self.threadPost
                    Divider().padding(.vertical, 8)
                    self.echoSection
                }
                .padding(.bottom, 32)
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarHidden(true)
            .navigationBarTitleDisplayMode(.inline)
        }
        // GSKEchoView — placed at NavigationStack level so it sheets over everything
        .overlay {
            GSKEchoView(
                appId: PageContext.demo.appId,
                pageId: PageContext.demo.pageId,
                canonicalURL: PageContext.demo.canonicalURL,
                isPresented: $isEchoViewPresented,
                presentFullScreen: false,
                openTextEditor: self.openEchoViewWithTextEditor,
                template: PageContext.demo.template,
                selectedComment: self.commentIdentifiers,
                onSheetCloseTap: self.resetEchoState
            )
        }
    }

    // MARK: - Thread post

    private var threadPost: some View {
        VStack(alignment: .leading, spacing: 12) {
            self.postHeader
            self.postTitle
            self.postBody
            self.postAwards
            Divider()
            self.postActionBar
        }
        .padding()
        .background(Color(.systemBackground))
    }

    private var postHeader: some View {
        HStack(spacing: 8) {
            // Avatar
            Circle()
                .fill(self.post.avatarColor)
                .frame(width: 36, height: 36)
                .overlay {
                    Text(self.post.author.prefix(2).uppercased().dropFirst())
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                }

            VStack(alignment: .leading, spacing: 1) {
                Text(self.post.subreddit)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
                HStack(spacing: 4) {
                    Text("Posted by \(self.post.author)")
                    Text("·")
                    Text(self.post.timeAgo)
                }
                .font(.caption2)
                .foregroundStyle(.secondary)
            }

            Spacer()

            Button { } label: {
                Image(systemName: "ellipsis")
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var postTitle: some View {
        Text(self.post.title)
            .font(.headline)
            .fontWeight(.semibold)
            .lineSpacing(2)
    }

    private var postBody: some View {
        Text(self.post.body)
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .lineSpacing(3)
    }

    private var postAwards: some View {
        HStack(spacing: 4) {
            ForEach(self.post.awards, id: \.self) { award in
                Text(award)
                    .font(.caption)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(Color(.secondarySystemFill))
                    .clipShape(Capsule())
            }
        }
    }

    private var postActionBar: some View {
        HStack(spacing: 0) {
            ActionButton(icon: "arrow.up",
                         label: self.post.upvotes,
                         tint: .orange)
            ActionButton(icon: "arrow.down",
                         label: nil,
                         tint: .secondary)
            Spacer()
            ActionButton(icon: "bubble.left.and.bubble.right",
                         label: post.comments,
                         tint: .secondary)
            Spacer()
            ActionButton(icon: "bookmark",
                         label: "Save",
                         tint: .secondary)
            Spacer()
            ActionButton(icon: "square.and.arrow.up",
                         label: "Share",
                         tint: .secondary)
        }
    }

    // MARK: - Echo section

    private var echoSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Section header
            HStack {
                Image(systemName: "bubble.left.and.bubble.right.fill")
                    .foregroundStyle(.blue)
                Text("Comments")
                    .font(.headline)
                Spacer()
                Button {
                    self.isEchoViewPresented = true
                    self.openEchoViewWithTextEditor = true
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

            // GSKEchoPreview
            GSKEchoPreview(
                appId: PageContext.demo.appId,
                pageId: PageContext.demo.pageId,
                template: PageContext.demo.template,
                displayAsPreviewCarousel: PageContext.demo.displayAsPreviewCarousel,
                numberOfPreviewComments: 10,
                openEchoView: { commentId, parentId in
                    self.commentIdentifiers = GSKCommentIdentifiers(
                        commentId: commentId,
                        parentId: parentId
                    )
                    self.isEchoViewPresented = true
                },
                onEchoComposeComment: {
                    self.openEchoViewWithTextEditor = true
                    self.isEchoViewPresented = true
                }
            )
            .padding(.top, 4)
        }
    }

    // MARK: - Helpers

    private func resetEchoState() {
        self.isEchoViewPresented = false
        self.openEchoViewWithTextEditor = false
        self.commentIdentifiers = nil
    }
}
