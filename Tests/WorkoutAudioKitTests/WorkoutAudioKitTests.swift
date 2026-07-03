import XCTest
@testable import WorkoutAudioKit

final class WorkoutAudioKitTests: XCTestCase {

    func testToneTableMatchesProgYogLineage() {
        XCTAssertEqual(AudioCue.countdownBeep.tone.0, 880)
        XCTAssertEqual(AudioCue.terminal.tone.0, 1047)
        XCTAssertEqual(AudioCue.halfwayBell.tone.0, 659)
        XCTAssertEqual(AudioCue.roundStart.tone.0, 880)
        XCTAssertEqual(AudioCue.roundEnd.tone.0, 523)
    }

    func testTonesHaveAudibleDurationAndSafeAmplitude() {
        for cue: AudioCue in [.countdownBeep, .terminal, .halfwayBell, .roundStart, .roundEnd] {
            let (_, duration, amplitude) = cue.tone
            XCTAssertGreaterThan(duration, 0)
            XCTAssertLessThanOrEqual(duration, 1)
            XCTAssertGreaterThan(amplitude, 0)
            XCTAssertLessThanOrEqual(amplitude, 1)
        }
    }

    func testNarrationDefaultsOff() {
        UserDefaults.standard.removeObject(forKey: NarrationSettings.enabledKey)
        XCTAssertFalse(NarrationSettings.isEnabled)
        UserDefaults.standard.set(true, forKey: NarrationSettings.enabledKey)
        XCTAssertTrue(NarrationSettings.isEnabled)
        UserDefaults.standard.removeObject(forKey: NarrationSettings.enabledKey)
    }

    @MainActor
    func testServiceInstantiates() {
        let service = AudioCueService()
        XCTAssertFalse(service.isSpeaking)
    }
}
