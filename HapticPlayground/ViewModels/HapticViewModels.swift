//
//  HapticViewModels.swift
//  HapticPlayground
//
//  Created by Ameen Azeez on 07/02/26.
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class AppContainer: ObservableObject {
    let coordinator: HapticsCoordinator
    let uikitViewModel: UIKitPresetsViewModel
    let coreViewModel: CoreHapticsLabViewModel

    init() {
        let uikitService = UIKitHapticsService()
        let coreService = CoreHapticsService()
        let coordinator = HapticsCoordinator(uikitService: uikitService, coreService: coreService)

        self.coordinator = coordinator
        self.uikitViewModel = UIKitPresetsViewModel(coordinator: coordinator)
        self.coreViewModel = CoreHapticsLabViewModel(coordinator: coordinator)
    }
}

@MainActor
final class UIKitPresetsViewModel: ObservableObject {
    @Published private(set) var demos: [HapticDemo] = HapticCatalog.uikitDemos
    @Published private(set) var latestMessage = "Tap a preset to feel it."

    private let coordinator: HapticsCoordinator

    init(coordinator: HapticsCoordinator) {
        self.coordinator = coordinator
    }

    func play(demo: HapticDemo) {
        let request = HapticPlaybackRequest(demoId: demo.id, parameterValues: [:], triggerSource: .button)
        let result = coordinator.play(request)
        latestMessage = result.message
    }
}

@MainActor
final class CoreHapticsLabViewModel: ObservableObject {
    @Published private(set) var demos: [HapticDemo] = HapticCatalog.coreDemos
    @Published var selectedDemoId: String
    @Published var parameterValues: [HapticParameterKey: Double]
    @Published private(set) var latestMessage: String = "Choose a pattern and press Play."

    private let coordinator: HapticsCoordinator

    init(coordinator: HapticsCoordinator) {
        self.coordinator = coordinator
        let initial = HapticCatalog.coreDemos.first!
        self.selectedDemoId = initial.id
        self.parameterValues = initial.defaultValues
    }

    var supportsCoreHaptics: Bool {
        coordinator.supportsCoreHaptics()
    }

    var selectedDemo: HapticDemo {
        HapticCatalog.byId[selectedDemoId] ?? demos[0]
    }

    var groupedDemos: [(family: HapticDemoFamily, demos: [HapticDemo])] {
        HapticDemoFamily.allCases.compactMap { family in
            let members = demos.filter { $0.family == family }
            guard !members.isEmpty else { return nil }
            return (family, members)
        }
    }

    func select(demo: HapticDemo) {
        selectedDemoId = demo.id
        parameterValues = demo.defaultValues
    }

    func binding(for key: HapticParameterKey, in spec: HapticParameterSpec) -> Binding<Double> {
        Binding(
            get: {
                self.parameterValues[key] ?? spec.defaultValue
            },
            set: { newValue in
                let clamped = min(max(newValue, spec.range.lowerBound), spec.range.upperBound)
                self.parameterValues[key] = clamped
            }
        )
    }

    func playSelected() {
        let request = HapticPlaybackRequest(demoId: selectedDemoId, parameterValues: parameterValues, triggerSource: .button)
        let result = coordinator.play(request)
        parameterValues = result.resolvedParameters
        latestMessage = result.message
    }
}
