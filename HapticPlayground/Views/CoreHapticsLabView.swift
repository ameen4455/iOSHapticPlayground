//
//  CoreHapticsLabView.swift
//  HapticPlayground
//
//  Created by Ameen Azeez on 07/02/26.
//

import SwiftUI

struct CoreHapticsLabView: View {
    @ObservedObject var viewModel: CoreHapticsLabViewModel

    private let numberFormat = FloatingPointFormatStyle<Double>.number.precision(.fractionLength(0...2))

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if !viewModel.supportsCoreHaptics {
                        Label("Core Haptics unavailable on this device. UIKit fallback will be used.", systemImage: "exclamationmark.triangle.fill")
                            .font(.footnote)
                            .foregroundStyle(.yellow)
                    }

                    catalogSection
                    parameterSection
                    playSection
                }
                .padding()
            }
            .navigationTitle("Core Haptics Lab")
        }
    }

    private var catalogSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Catalog")
                .font(.headline)

            ForEach(viewModel.groupedDemos, id: \.family) { group in
                VStack(alignment: .leading, spacing: 8) {
                    Text(group.family.rawValue)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(group.demos) { demo in
                                Button {
                                    viewModel.select(demo: demo)
                                } label: {
                                    Text(demo.name)
                                        .font(.caption)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 8)
                                        .background(
                                            demo.id == viewModel.selectedDemoId
                                            ? Color.accentColor.opacity(0.2)
                                            : Color(uiColor: .secondarySystemBackground),
                                            in: Capsule()
                                        )
                                }
                                .buttonStyle(PulseButtonStyle())
                                .accessibilityIdentifier("\(demo.id)-chip")
                            }
                        }
                    }
                }
                .padding(12)
                .background(Color(uiColor: .tertiarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private var parameterSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Parameters: \(viewModel.selectedDemo.name)")
                .font(.headline)

            if viewModel.selectedDemo.parameterSpecs.isEmpty {
                Text("This demo uses fixed parameters.")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(viewModel.selectedDemo.parameterSpecs) { spec in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(spec.key.label)
                            Spacer()
                            Text((viewModel.parameterValues[spec.key] ?? spec.defaultValue).formatted(numberFormat))
                                .foregroundStyle(.secondary)
                        }

                        Slider(value: viewModel.binding(for: spec.key, in: spec), in: spec.range, step: spec.step)
                            .accessibilityIdentifier("param-\(spec.key.rawValue)-slider")

                        TextField(
                            spec.key.label,
                            value: viewModel.binding(for: spec.key, in: spec),
                            format: numberFormat
                        )
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.decimalPad)
                        .accessibilityIdentifier("param-\(spec.key.rawValue)-textfield")
                    }
                    .padding(10)
                    .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }

    private var playSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button {
                viewModel.playSelected()
            } label: {
                HStack {
                    Spacer()
                    Label("Play Pattern", systemImage: "play.fill")
                    Spacer()
                }
                .padding(12)
                .background(Color.accentColor.opacity(0.2), in: RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(PulseButtonStyle())
            .accessibilityIdentifier("core-play-button")

            Text(viewModel.latestMessage)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
}
