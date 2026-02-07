# HapticPlayground

An iOS SwiftUI playground app for exploring haptic feedback styles using both UIKit feedback generators and Core Haptics patterns.

## What This App Implements

- A tab-based playground UI:
  - `UIKit` tab for built-in feedback generators
  - `Core` tab for custom Core Haptics patterns with editable parameters
- A service-oriented haptics architecture:
  - `UIKitHapticsService` for selection/impact/notification feedback
  - `CoreHapticsService` for custom CHHaptic pattern playback
  - `HapticsCoordinator` for routing and fallback behavior
- A large built-in Core Haptics catalog (18 demos) across pattern families.
- Advanced parameter editing (sliders + numeric fields) with value clamping.

## Haptics Behavior

### UIKit tab

- Triggers:
  - `UISelectionFeedbackGenerator`
  - `UIImpactFeedbackGenerator` (`light/medium/heavy/soft/rigid`)
  - `UINotificationFeedbackGenerator` (`success/warning/error`)

### Core tab

- 18 demos grouped by family:
  - Transients
  - Continuous
  - Envelopes
  - Rhythms
  - Textures
- Parameters include:
  - `intensity`, `sharpness`, `duration`
  - `attackTime`, `decayTime`, `releaseTime`
  - `spacing`, `offset2`, `offset3`
- Invalid input is clamped to each parameter’s configured range.

### Fallback behavior

- If Core Haptics is unsupported, Core demos return fallback status and play a UIKit medium impact fallback.

## Notes

- Physical haptic sensation must be validated on a real device.
- Simulator-based tactile output is limited.
- This version intentionally excludes persistence and compare mode.
