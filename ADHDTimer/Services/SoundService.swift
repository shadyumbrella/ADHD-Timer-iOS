import AVFoundation

final class SoundService {
    static let shared = SoundService()

    private enum Keys {
        static let soundsEnabled = "sounds_enabled"
        static let hapticsEnabled = "haptics_enabled"
        static let respectSilentMode = "respect_silent_mode"
    }

    var isEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: Keys.soundsEnabled) }
        set { UserDefaults.standard.set(newValue, forKey: Keys.soundsEnabled) }
    }

    var respectsSilentMode: Bool {
        get { UserDefaults.standard.object(forKey: Keys.respectSilentMode) as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: Keys.respectSilentMode) }
    }

    private init() {
        // Initialize defaults if not set
        if UserDefaults.standard.object(forKey: Keys.soundsEnabled) == nil {
            UserDefaults.standard.set(true, forKey: Keys.soundsEnabled)
        }
        if UserDefaults.standard.object(forKey: Keys.hapticsEnabled) == nil {
            UserDefaults.standard.set(true, forKey: Keys.hapticsEnabled)
        }
        if UserDefaults.standard.object(forKey: Keys.respectSilentMode) == nil {
            UserDefaults.standard.set(true, forKey: Keys.respectSilentMode)
        }
    }

    func playTimerStart() {
        playSystemSound(id: 1113) // Tink
    }

    func playTimerComplete() {
        playSystemSound(id: 1025) // Gentle chime
    }

    func playBreakStart() {
        playSystemSound(id: 1114) // Gentle pop
    }

    func playAchievement() {
        playSystemSound(id: 1026) // Fanfare-ish
    }

    func playTick() {
        playSystemSound(id: 1104) // Subtle tick
    }

    func playButtonTap() {
        playSystemSound(id: 1105) // Tap
    }

    private func playSystemSound(id: SystemSoundID) {
        guard isEnabled else { return }
        if respectsSilentMode && AVAudioSession.sharedInstance().secondaryAudioShouldBeSilencedHint {
            return
        }
        AudioServicesPlaySystemSound(id)
    }
}
