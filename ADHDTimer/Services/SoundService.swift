import AVFoundation

final class SoundService {
    static let shared = SoundService()

    private var audioPlayer: AVAudioPlayer?

    var isEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: "sounds_enabled") }
        set { UserDefaults.standard.set(newValue, forKey: "sounds_enabled") }
    }

    private init() {
        // Initialize defaults if not set
        if UserDefaults.standard.object(forKey: "sounds_enabled") == nil {
            UserDefaults.standard.set(true, forKey: "sounds_enabled")
        }
        if UserDefaults.standard.object(forKey: "haptics_enabled") == nil {
            UserDefaults.standard.set(true, forKey: "haptics_enabled")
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
        AudioServicesPlaySystemSound(id)
    }
}
