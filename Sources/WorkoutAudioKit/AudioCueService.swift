//
//  AudioCueService.swift
//  WorkoutAudioKit
//
//  Workout audio cues: tones synthesized via AVAudioEngine so a `.playback`
//  session bypasses the silent switch, plus AVSpeechSynthesizer narration
//  ("read the technique description while you perform the exercise").
//  Extracted from the progYog lineage.
//

import Foundation
import AVFoundation
import AudioClipKit

public enum AudioCue: Sendable {
    case countdownBeep      // 3-2-1 ticks
    case terminal           // end of set
    case halfwayBell        // halfway mark for symmetrical moves
    case roundStart
    case roundEnd

    // (frequency Hz, duration s, amplitude 0–1)
    var tone: (Float, Float, Float) {
        switch self {
        case .countdownBeep: return (880,  0.08, 0.4)
        case .terminal:      return (1047, 0.35, 0.5)
        case .halfwayBell:   return (659,  0.18, 0.4)
        case .roundStart:    return (880,  0.12, 0.5)
        case .roundEnd:      return (523,  0.40, 0.5)
        }
    }
}

/// Settings-backed default for auto-narrating an exercise's technique
/// description as the set starts. Off by default — hosts opt in and expose
/// the toggle in their Settings screen.
public enum NarrationSettings {
    public static let enabledKey = "workoutAudio.autoNarrationEnabled"
    public static var isEnabled: Bool {
        UserDefaults.standard.bool(forKey: enabledKey)
    }
}

@MainActor
public final class AudioCueService: NSObject, ObservableObject {
    @Published public private(set) var isSpeaking: Bool = false

    private let synth = AVSpeechSynthesizer()
    private let engine = AVAudioEngine()
    private let playerNode = AVAudioPlayerNode()
    private let sampleRate: Double = 44100

    private var engineReady = false

    public override init() {
        super.init()
        synth.delegate = self
        // Speak through the app's audio session so speech obeys the
        // .playback + .mixWithOthers config below instead of taking over
        // its own session and interrupting music.
        #if os(iOS)
        synth.usesApplicationAudioSession = true
        #endif
    }

    private func setupEngineIfNeeded() {
        guard !engineReady else { return }
        engineReady = true
        AudioSessionConfigurator.configureForPlayback()
        engine.attach(playerNode)
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        engine.connect(playerNode, to: engine.mainMixerNode, format: format)
        try? engine.start()
    }

    /// Starts the audio engine/session even with no cue or narration queued yet.
    /// Call once at the start of a guided session so the app has an active
    /// `.playback` session (with `UIBackgroundModes: audio` declared) before it
    /// backgrounds — otherwise, if cues and narration are both disabled in
    /// settings, the engine never starts and the timer gets suspended.
    public func prepareForBackground() {
        setupEngineIfNeeded()
    }

    public func play(_ cue: AudioCue) {
        setupEngineIfNeeded()
        AudioSessionConfigurator.verifyAndCorrect()
        if !engine.isRunning { try? engine.start() }
        let (freq, duration, amplitude) = cue.tone
        let frameCount = AVAudioFrameCount(sampleRate * Double(duration))
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return }
        buffer.frameLength = frameCount

        let samples = buffer.floatChannelData![0]
        let fadeFrames = min(Int(sampleRate * 0.005), Int(frameCount) / 4)
        for i in 0..<Int(frameCount) {
            var env: Float = 1.0
            if i < fadeFrames { env = Float(i) / Float(fadeFrames) }
            else if i > Int(frameCount) - fadeFrames { env = Float(Int(frameCount) - i) / Float(fadeFrames) }
            samples[i] = amplitude * env * sin(2 * Float.pi * freq * Float(i) / Float(sampleRate))
        }

        if !playerNode.isPlaying { playerNode.play() }
        playerNode.scheduleBuffer(buffer, completionHandler: nil)
    }

    public func speak(_ text: String) {
        // Ensure .playback + .mixWithOthers is active before speaking, even
        // when no tone has played yet this set (otherwise speech runs on the
        // default soloAmbient session and interrupts music).
        setupEngineIfNeeded()
        AudioSessionConfigurator.verifyAndCorrect()
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.95
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        synth.speak(utterance)
        isSpeaking = true
    }

    public func stopSpeaking() {
        synth.stopSpeaking(at: .immediate)
        isSpeaking = false
    }
}

extension AudioCueService: AVSpeechSynthesizerDelegate {
    nonisolated public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        Task { @MainActor in self.isSpeaking = true }
    }

    nonisolated public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in self.isSpeaking = false }
    }

    nonisolated public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in self.isSpeaking = false }
    }
}
