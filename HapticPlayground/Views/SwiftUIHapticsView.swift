//
//  SwiftUIHapticsView.swift
//  HapticPlayground
//
//  Created by Ameen Azeez on 07/02/26.
//

import SwiftUI

struct SwiftUIHapticsView: View {
    @State private var selection = 0
    @State private var impactTrigger = 0
    @State private var successTrigger = 0
    @State private var warningTrigger = 0
    @State private var errorTrigger = 0
    @State private var stepValue = 0
    @State private var increaseTrigger = 0
    @State private var decreaseTrigger = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    selectionSection
                    impactSection
                    notificationSection
                    levelSection
                }
                .padding()
            }
            .navigationTitle("SwiftUI Haptics")
        }
        .sensoryFeedback(.selection, trigger: selection)
        .sensoryFeedback(.impact, trigger: impactTrigger)
        .sensoryFeedback(.success, trigger: successTrigger)
        .sensoryFeedback(.warning, trigger: warningTrigger)
        .sensoryFeedback(.error, trigger: errorTrigger)
        .sensoryFeedback(.increase, trigger: increaseTrigger)
        .sensoryFeedback(.decrease, trigger: decreaseTrigger)
    }

    private var selectionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Selection Feedback")
                .font(.headline)

            Picker("Selection", selection: $selection) {
                Text("A").tag(0)
                Text("B").tag(1)
                Text("C").tag(2)
            }
            .pickerStyle(.segmented)

            Text("Changing this segmented control triggers `.selection`.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
    }

    private var impactSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Impact Feedback")
                .font(.headline)

            Button("Trigger Impact") {
                impactTrigger += 1
            }
            .buttonStyle(.borderedProminent)

            Text("Tap the button to trigger SwiftUI `.impact` feedback.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
    }

    private var notificationSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Notification Feedback")
                .font(.headline)

            HStack {
                Button("Success") { successTrigger += 1 }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)

                Button("Warning") { warningTrigger += 1 }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)

                Button("Error") { errorTrigger += 1 }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
            }
        }
        .padding(12)
        .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
    }

    private var levelSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Increase / Decrease")
                .font(.headline)

            HStack {
                Button("-") {
                    stepValue -= 1
                    decreaseTrigger += 1
                }
                .buttonStyle(.bordered)

                Text("\(stepValue)")
                    .font(.title3.monospacedDigit())
                    .frame(minWidth: 36)

                Button("+") {
                    stepValue += 1
                    increaseTrigger += 1
                }
                .buttonStyle(.bordered)
            }

            Text("Use + / - to test `.increase` and `.decrease` feedback.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    SwiftUIHapticsView()
}
