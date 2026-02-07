//
//  HapticPlaygroundTests.swift
//  HapticPlaygroundTests
//
//  Created by Ameen Azeez on 07/02/26.
//

import Testing
@testable import HapticPlayground

@MainActor
struct HapticPlaygroundTests {

    @Test
    func parameterResolverClampsValues() {
        let demo = HapticDemo(
            id: "test",
            name: "Test",
            backend: .coreHaptics,
            parameterSpecs: [
                .init(key: .intensity, range: 0...1, step: 0.1, defaultValue: 0.5),
                .init(key: .duration, range: 0.1...2.0, step: 0.1, defaultValue: 1.0)
            ],
            defaultValues: [.intensity: 0.5, .duration: 1.0],
            corePattern: .singleMediumTap
        )

        let resolved = HapticParameterResolver.resolve(
            for: demo,
            userValues: [.intensity: 4.2, .duration: 0.01]
        )

        #expect(resolved[.intensity] == 1.0)
        #expect(resolved[.duration] == 0.1)
    }

    @Test
    func catalogHasUniqueIDs() {
        let ids = HapticCatalog.allDemos.map(\.id)
        #expect(Set(ids).count == ids.count)
        #expect(HapticCatalog.coreDemos.count == 18)
    }

    @Test
    func coordinatorUsesFallbackWhenCoreHapticsUnavailable() {
        let uikit = MockUIKitService()
        let core = MockCoreService(supports: false)
        let coordinator = HapticsCoordinator(uikitService: uikit, coreService: core)

        let result = coordinator.play(
            HapticPlaybackRequest(
                demoId: "core-single-medium",
                parameterValues: [.intensity: 0.9],
                triggerSource: .button
            )
        )

        #expect(result.status == .fallback)
        #expect(uikit.playedPresets.contains(.impactMedium))
    }

    @Test
    func coordinatorRoutesUIKitPresets() {
        let uikit = MockUIKitService()
        let core = MockCoreService(supports: true)
        let coordinator = HapticsCoordinator(uikitService: uikit, coreService: core)

        let result = coordinator.play(
            HapticPlaybackRequest(demoId: "uikit-notification-success", parameterValues: [:], triggerSource: .button)
        )

        #expect(result.status == .played)
        #expect(uikit.playedPresets.contains(.notificationSuccess))
        #expect(core.playedPatterns.isEmpty)
    }
}

@MainActor
final class MockUIKitService: UIKitHapticServicing {
    private(set) var playedPresets: [UIKitPresetKind] = []

    func play(preset: UIKitPresetKind) -> HapticPlaybackResult {
        playedPresets.append(preset)
        return HapticPlaybackResult(status: .played, resolvedParameters: [:], message: "mock")
    }
}

@MainActor
final class MockCoreService: CoreHapticServicing {
    private let supports: Bool
    private(set) var playedPatterns: [CorePatternKind] = []

    init(supports: Bool) {
        self.supports = supports
    }

    func supportsCoreHaptics() -> Bool {
        supports
    }

    func play(pattern: CorePatternKind, parameters: [HapticParameterKey: Double]) -> HapticPlaybackResult {
        playedPatterns.append(pattern)
        if supports {
            return HapticPlaybackResult(status: .played, resolvedParameters: parameters, message: "mock")
        }
        return HapticPlaybackResult(status: .fallback, resolvedParameters: parameters, message: "mock fallback")
    }
}
