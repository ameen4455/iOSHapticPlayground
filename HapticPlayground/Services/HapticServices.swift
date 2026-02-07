//
//  HapticServices.swift
//  HapticPlayground
//
//  Created by Ameen Azeez on 07/02/26.
//

import CoreHaptics
import Foundation
import UIKit

@MainActor
protocol HapticsPlayable {
    func play(_ request: HapticPlaybackRequest) -> HapticPlaybackResult
    func supportsCoreHaptics() -> Bool
}

@MainActor
protocol UIKitHapticServicing {
    func play(preset: UIKitPresetKind) -> HapticPlaybackResult
}

@MainActor
protocol CoreHapticServicing {
    func supportsCoreHaptics() -> Bool
    func play(pattern: CorePatternKind, parameters: [HapticParameterKey: Double]) -> HapticPlaybackResult
}

@MainActor
final class UIKitHapticsService: UIKitHapticServicing {
    private let selectionGenerator = UISelectionFeedbackGenerator()
    private let impactLightGenerator = UIImpactFeedbackGenerator(style: .light)
    private let impactMediumGenerator = UIImpactFeedbackGenerator(style: .medium)
    private let impactHeavyGenerator = UIImpactFeedbackGenerator(style: .heavy)
    private let impactSoftGenerator = UIImpactFeedbackGenerator(style: .soft)
    private let impactRigidGenerator = UIImpactFeedbackGenerator(style: .rigid)
    private let notificationGenerator = UINotificationFeedbackGenerator()

    init() {
        prepareAll()
    }

    func play(preset: UIKitPresetKind) -> HapticPlaybackResult {
        switch preset {
        case .selection:
            selectionGenerator.selectionChanged()
        case .impactLight:
            impactLightGenerator.impactOccurred()
        case .impactMedium:
            impactMediumGenerator.impactOccurred()
        case .impactHeavy:
            impactHeavyGenerator.impactOccurred()
        case .impactSoft:
            impactSoftGenerator.impactOccurred()
        case .impactRigid:
            impactRigidGenerator.impactOccurred()
        case .notificationSuccess:
            notificationGenerator.notificationOccurred(.success)
        case .notificationWarning:
            notificationGenerator.notificationOccurred(.warning)
        case .notificationError:
            notificationGenerator.notificationOccurred(.error)
        }

        prepareAll()
        return HapticPlaybackResult(status: .played, resolvedParameters: [:], message: "Played UIKit haptic")
    }

    private func prepareAll() {
        selectionGenerator.prepare()
        impactLightGenerator.prepare()
        impactMediumGenerator.prepare()
        impactHeavyGenerator.prepare()
        impactSoftGenerator.prepare()
        impactRigidGenerator.prepare()
        notificationGenerator.prepare()
    }
}

@MainActor
final class CoreHapticsService: CoreHapticServicing {
    private var engine: CHHapticEngine?

    func supportsCoreHaptics() -> Bool {
        CHHapticEngine.capabilitiesForHardware().supportsHaptics
    }

    func play(pattern: CorePatternKind, parameters: [HapticParameterKey: Double]) -> HapticPlaybackResult {
        guard supportsCoreHaptics() else {
            return HapticPlaybackResult(status: .fallback, resolvedParameters: parameters, message: "Core Haptics unavailable")
        }

        do {
            let engine = try prepareEngineIfNeeded()
            try engine.start()
            let hapticPattern = try buildPattern(for: pattern, parameters: parameters)
            let player = try engine.makePlayer(with: hapticPattern)
            try player.start(atTime: 0)
            return HapticPlaybackResult(status: .played, resolvedParameters: parameters, message: "Played Core Haptics pattern")
        } catch {
            return HapticPlaybackResult(status: .failed, resolvedParameters: parameters, message: "Core Haptics failed: \(error.localizedDescription)")
        }
    }

    private func prepareEngineIfNeeded() throws -> CHHapticEngine {
        if let engine {
            if !engine.isAutoShutdownEnabled {
                engine.isAutoShutdownEnabled = true
            }
            return engine
        }

        let newEngine = try CHHapticEngine()
        newEngine.isAutoShutdownEnabled = true
        newEngine.resetHandler = { [weak self] in
            Task { @MainActor in
                self?.engine = nil
            }
        }
        newEngine.stoppedHandler = { reason in
            if reason != .audioSessionInterrupt {
                return
            }
        }

        try newEngine.start()
        engine = newEngine
        return newEngine
    }

    private func buildPattern(for pattern: CorePatternKind, parameters: [HapticParameterKey: Double]) throws -> CHHapticPattern {
        let intensity = parameters[.intensity] ?? 0.7
        let sharpness = parameters[.sharpness] ?? 0.5
        let duration = parameters[.duration] ?? 0.5
        let attack = parameters[.attackTime] ?? 0.2
        let decay = parameters[.decayTime] ?? 0.2
        let release = parameters[.releaseTime] ?? 0.3
        let spacing = parameters[.spacing] ?? 0.2
        let offset2 = parameters[.offset2] ?? spacing
        let offset3 = parameters[.offset3] ?? (spacing * 2)

        let transientParams: [CHHapticEventParameter] = [
            .init(parameterID: .hapticIntensity, value: Float(intensity)),
            .init(parameterID: .hapticSharpness, value: Float(sharpness))
        ]

        let continuousParams: [CHHapticEventParameter] = [
            .init(parameterID: .hapticIntensity, value: Float(intensity)),
            .init(parameterID: .hapticSharpness, value: Float(sharpness))
        ]

        switch pattern {
        case .singleLightTap, .singleMediumTap, .singleStrongTap, .singleSharpTap:
            let event = CHHapticEvent(eventType: .hapticTransient, parameters: transientParams, relativeTime: 0)
            return try CHHapticPattern(events: [event], parameters: [])

        case .shortTone, .mediumTone, .longTone:
            let event = CHHapticEvent(eventType: .hapticContinuous, parameters: continuousParams, relativeTime: 0, duration: duration)
            return try CHHapticPattern(events: [event], parameters: [])

        case .crescendo:
            let event = CHHapticEvent(eventType: .hapticContinuous, parameters: continuousParams, relativeTime: 0, duration: duration)
            let dynamic: [CHHapticParameterCurve.ControlPoint] = [
                .init(relativeTime: 0, value: 0.05),
                .init(relativeTime: duration, value: Float(intensity))
            ]
            let curve = CHHapticParameterCurve(parameterID: .hapticIntensityControl, controlPoints: dynamic, relativeTime: 0)
            return try CHHapticPattern(events: [event], parameterCurves: [curve])

        case .decrescendo:
            let event = CHHapticEvent(eventType: .hapticContinuous, parameters: continuousParams, relativeTime: 0, duration: duration)
            let dynamic: [CHHapticParameterCurve.ControlPoint] = [
                .init(relativeTime: 0, value: Float(intensity)),
                .init(relativeTime: duration, value: 0.05)
            ]
            let curve = CHHapticParameterCurve(parameterID: .hapticIntensityControl, controlPoints: dynamic, relativeTime: 0)
            return try CHHapticPattern(events: [event], parameterCurves: [curve])

        case .attackDecayRelease:
            let sustain = max(0.01, duration - attack - decay - release)
            let event = CHHapticEvent(eventType: .hapticContinuous, parameters: continuousParams, relativeTime: 0, duration: duration)
            let dynamic: [CHHapticParameterCurve.ControlPoint] = [
                .init(relativeTime: 0, value: 0),
                .init(relativeTime: attack, value: Float(intensity)),
                .init(relativeTime: attack + decay, value: Float(intensity * 0.7)),
                .init(relativeTime: attack + decay + sustain, value: Float(intensity * 0.7)),
                .init(relativeTime: duration, value: 0)
            ]
            let curve = CHHapticParameterCurve(parameterID: .hapticIntensityControl, controlPoints: dynamic, relativeTime: 0)
            return try CHHapticPattern(events: [event], parameterCurves: [curve])

        case .heartbeat:
            let first = CHHapticEvent(eventType: .hapticTransient, parameters: transientParams, relativeTime: 0)
            let second = CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    .init(parameterID: .hapticIntensity, value: Float(max(0, intensity - 0.2))),
                    .init(parameterID: .hapticSharpness, value: Float(max(0, sharpness - 0.2)))
                ],
                relativeTime: offset2
            )
            return try CHHapticPattern(events: [first, second], parameters: [])

        case .doublePulse:
            let first = CHHapticEvent(eventType: .hapticTransient, parameters: transientParams, relativeTime: 0)
            let second = CHHapticEvent(eventType: .hapticTransient, parameters: transientParams, relativeTime: offset2)
            return try CHHapticPattern(events: [first, second], parameters: [])

        case .tripleRhythm:
            let events = [
                CHHapticEvent(eventType: .hapticTransient, parameters: transientParams, relativeTime: 0),
                CHHapticEvent(eventType: .hapticTransient, parameters: transientParams, relativeTime: offset2),
                CHHapticEvent(eventType: .hapticTransient, parameters: transientParams, relativeTime: offset3)
            ]
            return try CHHapticPattern(events: events, parameters: [])

        case .gallop:
            let events = [
                CHHapticEvent(eventType: .hapticTransient, parameters: transientParams, relativeTime: 0),
                CHHapticEvent(eventType: .hapticTransient, parameters: transientParams, relativeTime: spacing),
                CHHapticEvent(eventType: .hapticTransient, parameters: transientParams, relativeTime: spacing * 3)
            ]
            return try CHHapticPattern(events: events, parameters: [])

        case .rumbleSoft, .rumbleSharp, .textureSand, .textureMetal:
            let clampedDuration = max(0.2, duration)
            let count = max(2, Int(clampedDuration / spacing))
            let events = (0..<count).map { index in
                let jitter = Float(index % 2 == 0 ? 0 : -0.1)
                let eventSharpness = max(0, min(1, Float(sharpness) + jitter))
                return CHHapticEvent(
                    eventType: .hapticTransient,
                    parameters: [
                        .init(parameterID: .hapticIntensity, value: Float(intensity)),
                        .init(parameterID: .hapticSharpness, value: eventSharpness)
                    ],
                    relativeTime: Double(index) * spacing
                )
            }
            return try CHHapticPattern(events: events, parameters: [])
        }
    }
}

@MainActor
final class HapticsCoordinator: HapticsPlayable {
    private let uikitService: UIKitHapticServicing
    private let coreService: CoreHapticServicing

    init(
        uikitService: UIKitHapticServicing,
        coreService: CoreHapticServicing
    ) {
        self.uikitService = uikitService
        self.coreService = coreService
    }

    func supportsCoreHaptics() -> Bool {
        coreService.supportsCoreHaptics()
    }

    func play(_ request: HapticPlaybackRequest) -> HapticPlaybackResult {
        guard let demo = HapticCatalog.byId[request.demoId] else {
            return HapticPlaybackResult(status: .failed, resolvedParameters: [:], message: "Unknown demo")
        }

        let resolved = HapticParameterResolver.resolve(for: demo, userValues: request.parameterValues)

        let result: HapticPlaybackResult
        switch demo.backend {
        case .uikit:
            guard let preset = demo.uikitPreset else {
                return HapticPlaybackResult(status: .failed, resolvedParameters: resolved, message: "Missing UIKit preset")
            }
            result = uikitService.play(preset: preset)
        case .coreHaptics:
            guard let pattern = demo.corePattern else {
                return HapticPlaybackResult(status: .failed, resolvedParameters: resolved, message: "Missing Core Haptics pattern")
            }

            let played = coreService.play(pattern: pattern, parameters: resolved)
            if played.status == .fallback {
                let fallback = uikitService.play(preset: .impactMedium)
                result = HapticPlaybackResult(status: .fallback, resolvedParameters: resolved, message: "Core Haptics unavailable. Played UIKit fallback.")
                _ = fallback
            } else {
                result = played
            }
        }

        return result
    }
}
