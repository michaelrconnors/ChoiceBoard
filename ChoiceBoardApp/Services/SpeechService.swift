import AVFoundation

/// Wraps AVSpeechSynthesizer for text-to-speech output.
/// Voice and rate are user-configurable and persisted in UserDefaults.
final class SpeechService: ObservableObject {
    static let shared = SpeechService()

    private let synthesizer = AVSpeechSynthesizer()

    private static let voiceIDKey = "choiceboard.speech.voiceID"
    private static let rateKey = "choiceboard.speech.rate"

    /// All voices available on this device, sorted for a stable picker list.
    let availableVoices: [AVSpeechSynthesisVoice] =
        AVSpeechSynthesisVoice.speechVoices().sorted {
            ($0.language, $0.name) < ($1.language, $1.name)
        }

    /// nil = system default voice.
    @Published var selectedVoiceID: String? {
        didSet { UserDefaults.standard.set(selectedVoiceID, forKey: Self.voiceIDKey) }
    }

    /// Speech rate 0.0–1.0; default is slower than the system default,
    /// which tends to work better for AAC comprehension.
    @Published var rate: Float {
        didSet {
            // Clamp so the slider can't produce an invalid utterance.
            let clamped = min(max(rate, 0.1), 1.0)
            if clamped != rate { rate = clamped; return }
            UserDefaults.standard.set(rate, forKey: Self.rateKey)
        }
    }

    private init() {
        rate = UserDefaults.standard.object(forKey: Self.rateKey) as? Float ?? 0.45
        selectedVoiceID = UserDefaults.standard.string(forKey: Self.voiceIDKey)
    }

    var selectedVoice: AVSpeechSynthesisVoice? {
        guard let id = selectedVoiceID else { return nil }
        return AVSpeechSynthesisVoice(identifier: id)
    }

    func speak(_ text: String) {
        guard !text.isEmpty else { return }
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = rate
        if let voice = selectedVoice {
            utterance.voice = voice
        }
        synthesizer.speak(utterance)
    }
}
