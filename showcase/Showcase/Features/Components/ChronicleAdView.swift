//
//  ChronicleAdView.swift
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

// MARK: - View model

/// Holds the mutable UI state for a single ad slot.
///
/// Stored in `SDKManager` and passed into `ChronicleAdView` as a stable
/// reference — this prevents `@State` from resetting when the SDK recreates
/// the `AnyView` wrapper on each data source call.
@Observable
final class ChronicleAdViewModel {
    var isWhySheetPresented = false
    var isHidden = false
}

// MARK: - View

/// A placeholder ad view injected into the Chronicle feed via
/// `GSKChronicleAdDataSource` at every 6th post.
///
/// Replace the content of this view with your real ad network's SDK view —
/// Google AdMob, AppLovin MAX, ironSource, etc. The `position` and `page`
/// values can be forwarded to the ad network for targeting.
struct ChronicleAdView: View {

    @Bindable var viewModel: ChronicleAdViewModel
    let position: Int
    let page: Int

    var body: some View {
        if !viewModel.isHidden {
            adContent
        }
    }

    private var adContent: some View {
        HStack(alignment: .top, spacing: 14) {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.accentColor.opacity(0.12))
                .frame(width: 56, height: 56)
                .overlay {
                    Image(systemName: "megaphone.fill")
                        .font(.title2)
                        .foregroundStyle(Color.accentColor)
                }

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .center) {
                    Text("Sponsored")
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.accentColor)
                        .clipShape(Capsule())

                    Spacer()

                    // Industry-standard ad options menu (⋯).
                    // Implement the button actions to handle user choices:
                    // forward "why" to your ad network's explanation flow,
                    // and hide the ad by removing it from your data source.
                    Menu {
                        Button {
                            presentWhySheet()
                        } label: {
                            Label("Why am I seeing this ad?", systemImage: "info.circle")
                        }

                        Button(role: .destructive) {
                            viewModel.isHidden = true
                        } label: {
                            Label("Hide ad", systemImage: "eye.slash")
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .frame(width: 28, height: 28)
                            .contentShape(Rectangle())
                    }
                }

                Text("Your Ad Placeholder")
                    .font(.subheadline)
                    .fontWeight(.semibold)

                Text("Use GSKChronicleAdDataSource to inject your ad network view here every N posts.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
        .sheet(isPresented: $viewModel.isWhySheetPresented) {
            WhyThisAdSheetView()
        }
    }

    // MARK: - Helpers

    /// Defers sheet presentation so the Menu dismiss animation completes first —
    /// presenting synchronously while the Menu is still closing causes the sheet
    /// to close immediately on first open.
    private func presentWhySheet() {
        Task {
            try? await Task.sleep(for: .milliseconds(50))
            viewModel.isWhySheetPresented = true
        }
    }
}

// MARK: - Why this ad sheet

private struct WhyThisAdSheetView: View {

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: "info.circle.fill")
                .font(.system(size: 44))
                .foregroundStyle(Color.accentColor)

            VStack(spacing: 8) {
                Text("Why am I seeing this?")
                    .font(.title3)
                    .fontWeight(.bold)

                Text("You can handle this event in the `GSKChronicleAdDataSource` button action to forward the user to your ad network's own explanation flow — for example, opening a web page or a native screen provided by your ad SDK.")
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
}
