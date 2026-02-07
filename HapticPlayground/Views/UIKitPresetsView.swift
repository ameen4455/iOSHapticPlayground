//
//  UIKitPresetsView.swift
//  HapticPlayground
//
//  Created by Ameen Azeez on 07/02/26.
//

import SwiftUI

struct UIKitPresetsView: View {
    @ObservedObject var viewModel: UIKitPresetsViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    section(title: "Selection", demos: demos(matching: [.selection]))
                    section(title: "Impact", demos: demos(matching: [.impactLight, .impactMedium, .impactHeavy, .impactSoft, .impactRigid]))
                    section(title: "Notification", demos: demos(matching: [.notificationSuccess, .notificationWarning, .notificationError]))

                    Text(viewModel.latestMessage)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.top, 8)
                }
                .padding()
            }
            .navigationTitle("UIKit Presets")
        }
    }

    private func demos(matching kinds: [UIKitPresetKind]) -> [HapticDemo] {
        viewModel.demos.filter { demo in
            guard let preset = demo.uikitPreset else { return false }
            return kinds.contains(preset)
        }
    }

    @ViewBuilder
    private func section(title: String, demos: [HapticDemo]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)

            ForEach(demos) { demo in
                Button {
                    viewModel.play(demo: demo)
                } label: {
                    HStack {
                        Text(demo.name)
                        Spacer()
                        Image(systemName: "dot.radiowaves.left.and.right")
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity)
                    .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(PulseButtonStyle())
                .accessibilityIdentifier("\(demo.id)-button")
            }
        }
    }
}
