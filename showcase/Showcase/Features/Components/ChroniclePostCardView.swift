//
//  ChroniclePostCardView.swift
//
//  Created by Honmono Studio SAS on 19/04/2026.
//
//  This file is part of the GossipStack Showcase project, provided under
//  the MIT License.
//
//  THIS SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND.
//
//  See https://docs.gossipstack.com for full documentation.

import GossipStack
import SwiftUI

/// A Twitter/X-style Chronicle post card built on the SDK's Custom Card API.
///
/// Pass an instance to `GSKChronicleCustomCardProvidable` via `AnyView(...)`.
/// Drive all state exclusively from `post` — do not store counters or interaction
/// flags in `@State`, since the SDK passes a fresh `GSKPost` on every optimistic
/// update and rollback.
///
/// `.simultaneousGesture` is required on the outer container so that
/// `GSKExpandableRichTextView`'s internal `OpenURLAction` taps are not swallowed.
struct ChroniclePostCardView: View {

    let post: GSKPost
    let actions: GSKPostCardActions

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            if post.isPinned {
                PinnedBadge()
            }

            HStack(alignment: .top, spacing: 12) {

                // ── Avatar ──────────────────────────────────────────────────
                PostAvatarView(url: post.author.avatarURL, initial: post.author.initial)
                    .onTapGesture {
                        actions.onAvatarTapped?(post.author)
                    }

                // ── Content column ──────────────────────────────────────────
                VStack(alignment: .leading, spacing: 8) {

                    PostHeaderRow(post: post, actions: actions)

                    GSKExpandableRichTextView(
                        content: post.content,
                        onMentionTap: actions.onMentionTapped,
                        onHashtagTap: actions.onHashtagTapped,
                        onLinkTap: actions.onLinkTapped
                    )

                    if !post.content.mediaURLs.isEmpty {
                        PostMediaGrid(
                            urls: post.content.mediaURLs,
                            mediaType: post.content.mediaType
                        )
                    } else if let preview = post.content.linkPreview {
                        PostLinkPreviewCard(preview: preview)
                    }

                    if post.isPoll, let poll = post.poll {
                        GSKPollView(poll: poll, userRelationship: post.userRelationship, actions: actions)
                    }

                    if post.isRepost, let reposted = post.repostedPost {
                        PostRepostEmbedCard(repostedPost: reposted) {
                            actions.tapEmbeddedCard(reposted.id)
                        }
                    }

                    PostActionBar(post: post, actions: actions)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        // Required: prevents the outer tap from swallowing GSKExpandableRichTextView taps.
        .simultaneousGesture(TapGesture().onEnded {
            actions.tapCard()
        })
    }
}

// MARK: - Pinned badge

private struct PinnedBadge: View {
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "pin.fill")
                .font(.caption2)
            Text("Pinned post")
                .font(.caption)
        }
        .foregroundStyle(.secondary)
        .padding(.leading, 70) // aligns with content column
        .padding(.bottom, 4)
    }
}

// MARK: - Avatar

private struct PostAvatarView: View {
    let url: URL?
    let initial: String

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.secondary.opacity(0.15))

            if let url {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    default:
                        Text(initial)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }
                }
            } else {
                Text(initial)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 42, height: 42)
        .clipShape(Circle())
    }
}

// MARK: - Header row

private struct PostHeaderRow: View {
    let post: GSKPost
    let actions: GSKPostCardActions

    var body: some View {
        HStack(spacing: 4) {
            Text(post.author.username)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)

            if let handle = post.author.handle {
                Text("@\(handle)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Text("·")
                .foregroundStyle(.tertiary)

            Text(post.createdAt.xStyleRelativeString)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)

            if post.editedAt != nil {
                Text("·")
                    .foregroundStyle(.tertiary)
                Text("Edited")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)

            Button {
                actions.openOptions()
            } label: {
                Image(systemName: "ellipsis")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(6)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Media grid

private struct PostMediaGrid: View {
    let urls: [URL]
    let mediaType: GSKPostMediaType

    private var displayURLs: [URL] { Array(urls.prefix(4)) }

    var body: some View {
        let count = displayURLs.count

        Group {
            if count == 1 {
                MediaTile(url: displayURLs[0], isVideo: mediaType == .video)
                    .frame(maxWidth: .infinity)
                    .aspectRatio(16 / 9, contentMode: .fit)
            } else if count == 2 {
                HStack(spacing: 2) {
                    ForEach(displayURLs, id: \.absoluteString) { url in
                        MediaTile(url: url, isVideo: false)
                            .aspectRatio(1, contentMode: .fit)
                    }
                }
            } else if count == 3 {
                HStack(spacing: 2) {
                    MediaTile(url: displayURLs[0], isVideo: false)
                        .frame(maxWidth: .infinity)
                        .aspectRatio(2 / 3, contentMode: .fit)
                    VStack(spacing: 2) {
                        ForEach(Array(displayURLs[1...2]), id: \.absoluteString) { url in
                            MediaTile(url: url, isVideo: false)
                                .aspectRatio(1, contentMode: .fit)
                        }
                    }
                }
                .frame(maxHeight: 200)
            } else {
                VStack(spacing: 2) {
                    HStack(spacing: 2) {
                        ForEach(Array(displayURLs[0...1]), id: \.absoluteString) { url in
                            MediaTile(url: url, isVideo: false)
                                .aspectRatio(1, contentMode: .fit)
                        }
                    }
                    HStack(spacing: 2) {
                        ForEach(Array(displayURLs[2...3]), id: \.absoluteString) { url in
                            MediaTile(url: url, isVideo: false)
                                .aspectRatio(1, contentMode: .fit)
                        }
                    }
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

private struct MediaTile: View {
    let url: URL
    let isVideo: Bool

    var body: some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .success(let image):
                image.resizable().scaledToFill()
            default:
                Rectangle().fill(Color.secondary.opacity(0.15))
            }
        }
        .overlay {
            if isVideo {
                Image(systemName: "play.circle.fill")
                    .font(.largeTitle)
                    .foregroundStyle(.white.shadow(.drop(radius: 4)))
            }
        }
        .clipped()
    }
}

// MARK: - Link preview

private struct PostLinkPreviewCard: View {
    let preview: GSKLinkPreview

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let imageURL = preview.imageURL {
                AsyncImage(url: imageURL) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    default:
                        Rectangle().fill(Color.secondary.opacity(0.1))
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 150)
                .clipped()
            }

            VStack(alignment: .leading, spacing: 2) {
                if let title = preview.title {
                    Text(title)
                        .font(.footnote.weight(.medium))
                        .lineLimit(2)
                }
                Text(preview.url)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .background(Color.secondary.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
        }
    }
}

// MARK: - Repost embed card

private struct PostRepostEmbedCard: View {
    let repostedPost: any GSKPostable
    let onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                AsyncImage(url: repostedPost.author.avatarURL) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    default:
                        Circle().fill(Color.secondary.opacity(0.2))
                    }
                }
                .frame(width: 20, height: 20)
                .clipShape(Circle())

                Text(repostedPost.author.username)
                    .font(.footnote.weight(.semibold))
                    .lineLimit(1)

                if let handle = repostedPost.author.handle {
                    Text("@\(handle)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Text(repostedPost.content.attributedString)
                .font(.footnote)
                .lineLimit(4)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.secondary.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
        }
        .onTapGesture {
            onTap()
        }
    }
}

// MARK: - Action bar

private struct PostActionBar: View {
    let post: GSKPost
    let actions: GSKPostCardActions

    private var isLiked: Bool { post.userRelationship?.isLiked == true }
    private var isDisliked: Bool { post.userRelationship?.isDisliked == true }
    private var hasReposted: Bool { post.userRelationship?.hasReposted == true }

    var body: some View {
        HStack(spacing: 0) {
            // Comments
            ActionBarButton(
                icon: "bubble.left",
                count: post.nbComments,
                activeColor: .blue,
                isActive: false
            ) {
                actions.openComments()
            }

            Spacer()

            // Repost
            ActionBarButton(
                icon: hasReposted ? "arrow.2.squarepath" : "arrow.2.squarepath",
                count: post.nbReposts,
                activeColor: .green,
                isActive: hasReposted
            ) {
                if hasReposted {
                    actions.undoRepost()
                } else {
                    actions.repost()
                }
            }

            Spacer()

            // Like
            ActionBarButton(
                icon: isLiked ? "heart.fill" : "heart",
                count: post.likes,
                activeColor: .red,
                isActive: isLiked
            ) {
                actions.like()
            }

            Spacer()

            // Views
            HStack(spacing: 4) {
                Image(systemName: "chart.bar")
                    .font(.subheadline)
                Text(formattedCount(post.views))
                    .font(.subheadline)
            }
            .foregroundStyle(.secondary)
        }
        .padding(.top, 4)
    }
}

private struct ActionBarButton: View {
    let icon: String
    let count: Int
    let activeColor: Color
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.subheadline)
                if count > 0 {
                    Text(formattedCount(count))
                        .font(.subheadline)
                }
            }
            .foregroundStyle(isActive ? activeColor : .secondary)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Helpers

private func formattedCount(_ count: Int) -> String {
    switch count {
    case 0..<1_000:         return "\(count)"
    case 1_000..<10_000:    return String(format: "%.1fK", Double(count) / 1_000)
    case 10_000..<1_000_000: return "\(count / 1_000)K"
    default:                return String(format: "%.1fM", Double(count) / 1_000_000)
    }
}

private extension Date {
    var xStyleRelativeString: String {
        let now = Date.now
        let diff = now.timeIntervalSince(self)

        if diff < 60 {
            return "now"
        } else if diff < 3_600 {
            return "\(Int(diff / 60))m"
        } else if diff < 86_400 {
            return "\(Int(diff / 3_600))h"
        } else if diff < 7 * 86_400 {
            return "\(Int(diff / 86_400))d"
        } else {
            let formatter = DateFormatter()
            let sameYear = Calendar.current.component(.year, from: self) == Calendar.current.component(.year, from: now)
            formatter.dateFormat = sameYear ? "MMM d" : "MMM d, yyyy"
            return formatter.string(from: self)
        }
    }
}
