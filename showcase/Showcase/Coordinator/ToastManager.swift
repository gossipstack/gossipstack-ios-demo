//
//  ToastManager.swift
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

/// Receives SDK toast events and surfaces them as a SwiftUI-observable state.
///
/// Assign an instance to `GossipStackSDK.shared.toastEventDelegate` to suppress
/// the SDK's built-in toasts and render them using `ToastView` instead.
@Observable
@MainActor
final class ToastManager: GSKUIToastDelegate {

    /// The toast currently on screen, or `nil` when nothing is shown.
    var currentToast: ToastItem? = nil

    func gossipStack(_ sdk: GossipStackSDK, didReceiveToastEvent event: GSKToastEvent) {
        // Suppress background fetch successes — these are SDK implementation details,
        // not actions the user triggered, so notifying the user adds no value.

        print("📣 [didReceiveToastEvent] \(event)")

        let item = ToastItem(
            message: event.type.englishMessage,
            severity: event.severity,
            type: event.type
        )
        Task { @MainActor in
            self.show(item)
        }
    }

    /// Replaces any existing toast with the new one.
    private func show(_ item: ToastItem) {
        withAnimation(.spring(duration: 0.4)) {
            currentToast = item
        }
    }

    /// Dismisses the current toast. Called when the user taps on it.
    func dismiss() {
        withAnimation(.spring(duration: 0.3)) {
            currentToast = nil
        }
    }
}

struct ToastItem {
    let message: String
    let severity: GSKToastEventSeverity
    let type: GSKToastEventType
}

fileprivate extension GSKToastEventType {
    var englishMessage: String {
        switch self {
        case .genericUnexpectedError:       "Something went wrong. Please try again."

        // Comment successes
        case .commentReportSuccess:         "Comment reported."
        case .commentCreateSuccess:         "Comment posted."
        case .commentReplyCreateSuccess:    "Reply posted."
        case .commentUpdateSuccess:         "Comment updated."
        case .commentDeleteSuccess:         "Comment deleted."
        case .commentPermalinkSuccess:      "Link copied to clipboard."
        case .commentModerationSuccess:     "Moderation applied."
        case .commentRepliesFetchSuccess:   ""

        // Comment errors
        case .commentReportError:           "Failed to report comment."
        case .commentCreateError:           "Failed to publish comment."
        case .commentReplyCreateError:      "Failed to publish reply."
        case .commentUpdateError:           "Failed to update comment."
        case .commentDeleteError:           "Failed to delete comment."
        case .commentPermalinkError:        "Failed to copy link."
        case .commentRepliesFetchError:     "Failed to load replies."
        case .commentsFetchError:           "Failed to load comments."
        case .commentUserActionError:       "Action failed. Please try again."

        // Post successes
        case .postReportSuccess:            "Post reported."
        case .postCreateSuccess:            "Post published."
        case .postReplyCreateSuccess:       "Reply posted."
        case .postUpdateSuccess:            "Post updated."
        case .postDeleteSuccess:            "Post deleted."
        case .postPermalinkSuccess:         "Link copied to clipboard."
        case .postRepliesFetchSuccess:      ""

        // Post errors
        case .postReportError:              "Failed to report post."
        case .postCreateError:              "Failed to publish post."
        case .postUpdateError:              "Failed to update post."
        case .postDeleteError:              "Failed to delete post."
        case .postPermalinkError:           "Failed to copy link."
        case .postRepliesFetchError:        "Failed to load replies."
        case .postsFetchError:              "Failed to load posts."
        case .postFetchError:               "Failed to load post."
        case .postUserActionError:          "Action failed. Please try again."

        @unknown default:                   "Something went wrong."
        }
    }
}
