//
//  ChronicleWidgetView.swift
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

/// A horizontal card scroller injected into the Chronicle feed via
/// `GSKChronicleWidgetDataSource` at position 3 (between the 3rd and 4th post).
///
/// Replace the placeholder items and card design with your own content —
/// featured topics, sponsored content, people to follow, etc.
struct ChronicleWidgetView: View {

    private let items: [WidgetItem] = [
        WidgetItem(icon: "flame.fill",          label: "Trending",  color: .orange),
        WidgetItem(icon: "star.fill",           label: "Featured",  color: .yellow),
        WidgetItem(icon: "bolt.fill",           label: "Breaking",  color: .red),
        WidgetItem(icon: "leaf.fill",           label: "Green",     color: .green),
        WidgetItem(icon: "waveform",            label: "Audio",     color: .blue),
        WidgetItem(icon: "camera.fill",         label: "Photos",    color: .purple),
        WidgetItem(icon: "gamecontroller.fill", label: "Gaming",    color: .indigo),
        WidgetItem(icon: "music.note",          label: "Music",     color: .pink),
        WidgetItem(icon: "globe",               label: "World",     color: .teal),
        WidgetItem(icon: "heart.fill",          label: "Popular",   color: .red)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Your Custom Widget")
                .font(.headline)
                .padding(.horizontal, 16)

            Text("Use GSKChronicleWidgetDataSource to inject any SwiftUI view at the position of your choice within the post feed.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 16)
                .padding(.bottom, 6)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(items) { item in
                        WidgetCardView(item: item)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
        .padding(.vertical, 14)
        .background(Color("customChronicleBgColor"))
    }
}

// MARK: - Model

private struct WidgetItem: Identifiable {
    let id = UUID()
    let icon: String
    let label: String
    let color: Color
}

// MARK: - Card

private struct WidgetCardView: View {

    let item: WidgetItem

    var body: some View {
        VStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 14)
                .fill(item.color.opacity(0.12))
                .frame(width: 52, height: 52)
                .overlay {
                    Image(systemName: item.icon)
                        .font(.title2)
                        .foregroundStyle(item.color)
                }

            Text(item.label)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundStyle(.primary)
                .lineLimit(1)
        }
        .frame(width: 80)
        .padding(.vertical, 14)
        .padding(.horizontal, 6)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
