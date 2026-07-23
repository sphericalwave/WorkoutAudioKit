# WorkoutAudioKit

Workout audio cues: tones synthesized via `AVAudioEngine` so a `.playback` session bypasses
the silent switch, plus `AVSpeechSynthesizer` narration for reading technique descriptions
aloud during a set.

## Requirements

- iOS 17+ / macOS 14+
- Swift 5.9+

## Installation

```swift
.package(url: "https://github.com/sphericalwave/WorkoutAudioKit.git", branch: "main")
```

## Overview

- `AudioCue` — the set of synthesized tone cues (segment boundary, slot end, etc.)
- `NarrationSettings` — user-configurable narration options
- `AudioCueService` — `ObservableObject` that plays tones and speaks narration

## Dependencies

None.
