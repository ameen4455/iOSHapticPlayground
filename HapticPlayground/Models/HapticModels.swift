//
//  HapticModels.swift
//  HapticPlayground
//
//  Created by Ameen Azeez on 07/02/26.
//

import Foundation

enum HapticBackend: String, Sendable {
    case uikit
    case coreHaptics
}

enum HapticPlaybackStatus: String, Sendable {
    case played
    case fallback
    case failed
}

enum HapticTriggerSource: String, Sendable {
    case button
    case slider
}

enum HapticDemoFamily: String, CaseIterable, Identifiable, Sendable {
    case transients = "Transients"
    case continuous = "Continuous"
    case envelopes = "Envelopes"
    case rhythms = "Rhythms"
    case textures = "Textures"

    var id: String { rawValue }
}

enum HapticParameterKey: String, CaseIterable, Hashable, Sendable {
    case intensity
    case sharpness
    case duration
    case attackTime
    case decayTime
    case releaseTime
    case spacing
    case offset2
    case offset3

    var label: String {
        switch self {
        case .intensity: return "Intensity"
        case .sharpness: return "Sharpness"
        case .duration: return "Duration"
        case .attackTime: return "Attack"
        case .decayTime: return "Decay"
        case .releaseTime: return "Release"
        case .spacing: return "Spacing"
        case .offset2: return "Offset 2"
        case .offset3: return "Offset 3"
        }
    }
}

struct HapticParameterSpec: Identifiable, Hashable, Sendable {
    let key: HapticParameterKey
    let range: ClosedRange<Double>
    let step: Double
    let defaultValue: Double

    var id: HapticParameterKey { key }
}

enum UIKitPresetKind: String, CaseIterable, Sendable {
    case selection
    case impactLight
    case impactMedium
    case impactHeavy
    case impactSoft
    case impactRigid
    case notificationSuccess
    case notificationWarning
    case notificationError

    var title: String {
        switch self {
        case .selection: return "Selection"
        case .impactLight: return "Impact Light"
        case .impactMedium: return "Impact Medium"
        case .impactHeavy: return "Impact Heavy"
        case .impactSoft: return "Impact Soft"
        case .impactRigid: return "Impact Rigid"
        case .notificationSuccess: return "Notification Success"
        case .notificationWarning: return "Notification Warning"
        case .notificationError: return "Notification Error"
        }
    }
}

enum CorePatternKind: String, CaseIterable, Sendable {
    case singleLightTap
    case singleMediumTap
    case singleStrongTap
    case singleSharpTap
    case shortTone
    case mediumTone
    case longTone
    case crescendo
    case decrescendo
    case attackDecayRelease
    case heartbeat
    case doublePulse
    case tripleRhythm
    case gallop
    case rumbleSoft
    case rumbleSharp
    case textureSand
    case textureMetal
}

struct HapticDemo: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let family: HapticDemoFamily?
    let backend: HapticBackend
    let parameterSpecs: [HapticParameterSpec]
    let defaultValues: [HapticParameterKey: Double]
    let uikitPreset: UIKitPresetKind?
    let corePattern: CorePatternKind?

    init(
        id: String,
        name: String,
        family: HapticDemoFamily? = nil,
        backend: HapticBackend,
        parameterSpecs: [HapticParameterSpec] = [],
        defaultValues: [HapticParameterKey: Double] = [:],
        uikitPreset: UIKitPresetKind? = nil,
        corePattern: CorePatternKind? = nil
    ) {
        self.id = id
        self.name = name
        self.family = family
        self.backend = backend
        self.parameterSpecs = parameterSpecs
        self.defaultValues = defaultValues
        self.uikitPreset = uikitPreset
        self.corePattern = corePattern
    }
}

struct HapticPlaybackRequest: Sendable {
    let demoId: String
    let parameterValues: [HapticParameterKey: Double]
    let triggerSource: HapticTriggerSource
}

struct HapticPlaybackResult: Sendable {
    let status: HapticPlaybackStatus
    let resolvedParameters: [HapticParameterKey: Double]
    let message: String
}

enum HapticCatalog {
    static let uikitDemos: [HapticDemo] = [
        .init(id: "uikit-selection", name: "Selection", backend: .uikit, uikitPreset: .selection),
        .init(id: "uikit-impact-light", name: "Impact Light", backend: .uikit, uikitPreset: .impactLight),
        .init(id: "uikit-impact-medium", name: "Impact Medium", backend: .uikit, uikitPreset: .impactMedium),
        .init(id: "uikit-impact-heavy", name: "Impact Heavy", backend: .uikit, uikitPreset: .impactHeavy),
        .init(id: "uikit-impact-soft", name: "Impact Soft", backend: .uikit, uikitPreset: .impactSoft),
        .init(id: "uikit-impact-rigid", name: "Impact Rigid", backend: .uikit, uikitPreset: .impactRigid),
        .init(id: "uikit-notification-success", name: "Notification Success", backend: .uikit, uikitPreset: .notificationSuccess),
        .init(id: "uikit-notification-warning", name: "Notification Warning", backend: .uikit, uikitPreset: .notificationWarning),
        .init(id: "uikit-notification-error", name: "Notification Error", backend: .uikit, uikitPreset: .notificationError),
    ]

    private static let transientSpecs: [HapticParameterSpec] = [
        .init(key: .intensity, range: 0...1, step: 0.05, defaultValue: 0.7),
        .init(key: .sharpness, range: 0...1, step: 0.05, defaultValue: 0.6),
    ]

    private static let continuousSpecs: [HapticParameterSpec] = [
        .init(key: .intensity, range: 0...1, step: 0.05, defaultValue: 0.6),
        .init(key: .sharpness, range: 0...1, step: 0.05, defaultValue: 0.4),
        .init(key: .duration, range: 0.05...2.0, step: 0.05, defaultValue: 0.4),
    ]

    private static let envelopeSpecs: [HapticParameterSpec] = [
        .init(key: .intensity, range: 0...1, step: 0.05, defaultValue: 0.8),
        .init(key: .sharpness, range: 0...1, step: 0.05, defaultValue: 0.4),
        .init(key: .duration, range: 0.1...2.5, step: 0.05, defaultValue: 1.0),
        .init(key: .attackTime, range: 0...1.0, step: 0.05, defaultValue: 0.2),
        .init(key: .decayTime, range: 0...1.0, step: 0.05, defaultValue: 0.2),
        .init(key: .releaseTime, range: 0...1.0, step: 0.05, defaultValue: 0.3),
    ]

    private static let rhythmSpecs: [HapticParameterSpec] = [
        .init(key: .intensity, range: 0...1, step: 0.05, defaultValue: 0.75),
        .init(key: .sharpness, range: 0...1, step: 0.05, defaultValue: 0.6),
        .init(key: .spacing, range: 0.05...0.8, step: 0.01, defaultValue: 0.2),
        .init(key: .offset2, range: 0.05...1.5, step: 0.01, defaultValue: 0.2),
        .init(key: .offset3, range: 0.05...2.0, step: 0.01, defaultValue: 0.4),
    ]

    private static let textureSpecs: [HapticParameterSpec] = [
        .init(key: .intensity, range: 0...1, step: 0.05, defaultValue: 0.55),
        .init(key: .sharpness, range: 0...1, step: 0.05, defaultValue: 0.7),
        .init(key: .duration, range: 0.2...2.0, step: 0.05, defaultValue: 0.7),
        .init(key: .spacing, range: 0.02...0.25, step: 0.01, defaultValue: 0.08),
    ]

    static let coreDemos: [HapticDemo] = [
        .init(id: "core-single-light", name: "Single Light Tap", family: .transients, backend: .coreHaptics, parameterSpecs: transientSpecs, defaultValues: [.intensity: 0.3, .sharpness: 0.2], corePattern: .singleLightTap),
        .init(id: "core-single-medium", name: "Single Medium Tap", family: .transients, backend: .coreHaptics, parameterSpecs: transientSpecs, defaultValues: [.intensity: 0.6, .sharpness: 0.4], corePattern: .singleMediumTap),
        .init(id: "core-single-strong", name: "Single Strong Tap", family: .transients, backend: .coreHaptics, parameterSpecs: transientSpecs, defaultValues: [.intensity: 1.0, .sharpness: 0.6], corePattern: .singleStrongTap),
        .init(id: "core-single-sharp", name: "Single Sharp Tap", family: .transients, backend: .coreHaptics, parameterSpecs: transientSpecs, defaultValues: [.intensity: 0.8, .sharpness: 1.0], corePattern: .singleSharpTap),

        .init(id: "core-short-tone", name: "Short Tone", family: .continuous, backend: .coreHaptics, parameterSpecs: continuousSpecs, defaultValues: [.intensity: 0.5, .sharpness: 0.3, .duration: 0.2], corePattern: .shortTone),
        .init(id: "core-medium-tone", name: "Medium Tone", family: .continuous, backend: .coreHaptics, parameterSpecs: continuousSpecs, defaultValues: [.intensity: 0.6, .sharpness: 0.35, .duration: 0.6], corePattern: .mediumTone),
        .init(id: "core-long-tone", name: "Long Tone", family: .continuous, backend: .coreHaptics, parameterSpecs: continuousSpecs, defaultValues: [.intensity: 0.7, .sharpness: 0.35, .duration: 1.2], corePattern: .longTone),

        .init(id: "core-crescendo", name: "Crescendo", family: .envelopes, backend: .coreHaptics, parameterSpecs: envelopeSpecs, defaultValues: [.intensity: 0.9, .sharpness: 0.4, .duration: 1.2, .attackTime: 0.4, .decayTime: 0.1, .releaseTime: 0.2], corePattern: .crescendo),
        .init(id: "core-decrescendo", name: "Decrescendo", family: .envelopes, backend: .coreHaptics, parameterSpecs: envelopeSpecs, defaultValues: [.intensity: 0.9, .sharpness: 0.4, .duration: 1.2, .attackTime: 0.1, .decayTime: 0.2, .releaseTime: 0.4], corePattern: .decrescendo),
        .init(id: "core-attack-decay-release", name: "Attack Decay Release", family: .envelopes, backend: .coreHaptics, parameterSpecs: envelopeSpecs, defaultValues: [.intensity: 0.8, .sharpness: 0.5, .duration: 1.0, .attackTime: 0.2, .decayTime: 0.2, .releaseTime: 0.3], corePattern: .attackDecayRelease),

        .init(id: "core-heartbeat", name: "Heartbeat", family: .rhythms, backend: .coreHaptics, parameterSpecs: rhythmSpecs, defaultValues: [.intensity: 0.8, .sharpness: 0.4, .spacing: 0.1, .offset2: 0.1, .offset3: 0.6], corePattern: .heartbeat),
        .init(id: "core-double-pulse", name: "Double Pulse", family: .rhythms, backend: .coreHaptics, parameterSpecs: rhythmSpecs, defaultValues: [.intensity: 0.75, .sharpness: 0.6, .spacing: 0.18, .offset2: 0.18, .offset3: 0.6], corePattern: .doublePulse),
        .init(id: "core-triple-rhythm", name: "Triple Rhythm", family: .rhythms, backend: .coreHaptics, parameterSpecs: rhythmSpecs, defaultValues: [.intensity: 0.7, .sharpness: 0.6, .spacing: 0.16, .offset2: 0.16, .offset3: 0.32], corePattern: .tripleRhythm),
        .init(id: "core-gallop", name: "Gallop", family: .rhythms, backend: .coreHaptics, parameterSpecs: rhythmSpecs, defaultValues: [.intensity: 0.75, .sharpness: 0.8, .spacing: 0.12, .offset2: 0.12, .offset3: 0.26], corePattern: .gallop),

        .init(id: "core-rumble-soft", name: "Rumble Soft", family: .textures, backend: .coreHaptics, parameterSpecs: textureSpecs, defaultValues: [.intensity: 0.5, .sharpness: 0.2, .duration: 0.9, .spacing: 0.08], corePattern: .rumbleSoft),
        .init(id: "core-rumble-sharp", name: "Rumble Sharp", family: .textures, backend: .coreHaptics, parameterSpecs: textureSpecs, defaultValues: [.intensity: 0.65, .sharpness: 0.8, .duration: 0.9, .spacing: 0.08], corePattern: .rumbleSharp),
        .init(id: "core-texture-sand", name: "Texture Sand", family: .textures, backend: .coreHaptics, parameterSpecs: textureSpecs, defaultValues: [.intensity: 0.45, .sharpness: 0.55, .duration: 1.0, .spacing: 0.06], corePattern: .textureSand),
        .init(id: "core-texture-metal", name: "Texture Metal", family: .textures, backend: .coreHaptics, parameterSpecs: textureSpecs, defaultValues: [.intensity: 0.6, .sharpness: 0.95, .duration: 0.75, .spacing: 0.05], corePattern: .textureMetal),
    ]

    static let allDemos: [HapticDemo] = uikitDemos + coreDemos

    static let byId: [String: HapticDemo] = Dictionary(uniqueKeysWithValues: allDemos.map { ($0.id, $0) })
}

enum HapticParameterResolver {
    static func resolve(for demo: HapticDemo, userValues: [HapticParameterKey: Double]) -> [HapticParameterKey: Double] {
        var resolved = demo.defaultValues
        for spec in demo.parameterSpecs {
            let incoming = userValues[spec.key] ?? demo.defaultValues[spec.key] ?? spec.defaultValue
            resolved[spec.key] = min(max(incoming, spec.range.lowerBound), spec.range.upperBound)
        }
        return resolved
    }
}
