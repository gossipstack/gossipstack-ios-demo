//
//  ActionButton.swift
//
//  Created by Honmono Studio SAS on 19/04/2026.
//
//  This file is part of the GossipStack Showcase project, provided under
//  the MIT License.
//
//  THIS SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND.
//
//  See https://docs.gossipstack.com for full documentation.

import Foundation
import SwiftUI

struct ActionButton: View {
    
    let icon: String
    let label: String?
    let tint: Color

    var body: some View {
        Button { } label: {
            HStack(spacing: 4) {
                Image(systemName: self.icon)
                if let label {
                    Text(label)
                        .font(.caption)
                        .fontWeight(.medium)
                }
            }
            .foregroundStyle(self.tint)
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
        }
    }
}


