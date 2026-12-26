import Foundation
import AVFoundation

// MARK: - Native Offline Speech Engine (AVSpeechSynthesizer)
// Zero paid APIs, zero internet required.
// Handles English & Tamil system voices with graceful fallback and Swift 6 concurrency safety.

@MainActor
final class SpeechService: NSObject, ObservableObject {
    @Published private(set) var isSpeaking: Bool = false
    @Published private(set) var activeCardID: String?
    @Published private(set) var lastSpokenText: String = ""
    @Published private(set) var lastSpokenLanguage: SVLanguage = .english
    @Published private(set) var availableEnglishVoices: [AVSpeechSynthesisVoice] = []
    @Published private(set) var availableTamilVoices: [AVSpeechSynthesisVoice] = []
    @Published private(set) var statusNotice: String?

    var preferredLanguage: SVLanguage = .english
    var speechRate: Double = 0.46
    var speechPitch: Double = 1.0
    var selectedEnglishVoiceID: String = ""
    var selectedTamilVoiceID: String = ""

    private let synthesizer = AVSpeechSynthesizer()
    private var activeUtteranceID: ObjectIdentifier?

    var hasLastSpoken: Bool {
        !lastSpokenText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var hasTamilVoice: Bool {
        !availableTamilVoices.isEmpty
    }

    var hasEnglishVoice: Bool {
        !availableEnglishVoices.isEmpty
    }

    override init() {
        super.init()
        synthesizer.delegate = self
        refreshAvailableVoices()
        configureAudioSession()
    }

    func syncFromSettings(_ settings: SVAppSettings) {
        preferredLanguage = settings.language
        speechRate = settings.speechRate
        speechPitch = settings.speechPitch
        selectedEnglishVoiceID = settings.selectedEnglishVoiceID
        selectedTamilVoiceID = settings.selectedTamilVoiceID
    }

    func refreshAvailableVoices() {
        let allVoices = AVSpeechSynthesisVoice.speechVoices()

        availableEnglishVoices = allVoices
            .filter { $0.language.lowercased().hasPrefix("en") }
            .sorted { lhs, rhs in
                if lhs.quality.rawValue != rhs.quality.rawValue {
                    return lhs.quality.rawValue > rhs.quality.rawValue
                }
                return lhs.name < rhs.name
            }

        availableTamilVoices = allVoices
            .filter { $0.language.lowercased().hasPrefix("ta") }
            .sorted { lhs, rhs in
                if lhs.quality.rawValue != rhs.quality.rawValue {
                    return lhs.quality.rawValue > rhs.quality.rawValue
                }
                return lhs.name < rhs.name
            }
    }

    func speakCard(_ card: CommunicationCard, language: SVLanguage) {
        let text = card.displaySentence(for: language)
        speak(text: text, language: language, cardID: card.id)
    }

    func speak(text: String, language: SVLanguage? = nil, cardID: String? = nil) {
        let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return }

        let targetLanguage = language ?? preferredLanguage
        configureAudioSession()

        if synthesizer.isSpeaking || synthesizer.isPaused {
            synthesizer.stopSpeaking(at: .immediate)
        }

        let utterance = AVSpeechUtterance(string: cleaned)
        let clampedRate = Float(min(max(speechRate, Double(AVSpeechUtteranceMinimumSpeechRate)), Double(AVSpeechUtteranceMaximumSpeechRate)))
        utterance.rate = clampedRate
        utterance.pitchMultiplier = Float(min(max(speechPitch, 0.75), 1.35))
        utterance.volume = 1.0
        utterance.postUtteranceDelay = 0.08

        let resolved = resolveVoice(for: targetLanguage)
        utterance.voice = resolved.voice
        statusNotice = resolved.notice

        lastSpokenText = cleaned
        lastSpokenLanguage = targetLanguage
        activeCardID = cardID
        activeUtteranceID = ObjectIdentifier(utterance)
        isSpeaking = true

        synthesizer.speak(utterance)
    }

    func replay() {
        guard hasLastSpoken else { return }
        speak(text: lastSpokenText, language: lastSpokenLanguage, cardID: activeCardID)
    }

    func stop() {
        activeUtteranceID = nil
        if synthesizer.isSpeaking || synthesizer.isPaused {
            synthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
        activeCardID = nil
    }

    func clearBanner() {
        stop()
        lastSpokenText = ""
        statusNotice = nil
    }

    func displayName(for voice: AVSpeechSynthesisVoice) -> String {
        let qualityTag: String
        switch voice.quality {
        case .premium:
            qualityTag = " (Premium)"
        case .enhanced:
            qualityTag = " (Enhanced)"
        default:
            qualityTag = ""
        }
        return "\(voice.name) · \(voice.language)\(qualityTag)"
    }

    private func resolveVoice(for language: SVLanguage) -> (voice: AVSpeechSynthesisVoice?, notice: String?) {
        switch language {
        case .english:
            if !selectedEnglishVoiceID.isEmpty,
               let chosen = availableEnglishVoices.first(where: { $0.identifier == selectedEnglishVoiceID }) {
                return (chosen, nil)
            }
            if let preferred = AVSpeechSynthesisVoice(language: "en-IN") {
                return (preferred, nil)
            }
            if let fallback = availableEnglishVoices.first ?? AVSpeechSynthesisVoice(language: "en-US") {
                return (fallback, nil)
            }
            return (nil, "Using default system voice.")

        case .tamil:
            if !selectedTamilVoiceID.isEmpty,
               let chosen = availableTamilVoices.first(where: { $0.identifier == selectedTamilVoiceID }) {
                return (chosen, nil)
            }
            if let bestTamil = availableTamilVoices.first ?? AVSpeechSynthesisVoice(language: "ta-IN") {
                return (bestTamil, nil)
            }
            // Transparent fallback when Tamil system voice is not downloaded on device
            let notice = "No Tamil voice is installed on this device. Install it in Settings → Accessibility → Spoken Content → Voices → Tamil."
            return (AVSpeechSynthesisVoice(language: "en-US"), notice)
        }
    }

    private func configureAudioSession() {
        #if os(iOS)
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
            try session.setActive(true)
        } catch {
            // Speech synthesizer will still attempt playback with default audio routing.
        }
        #endif
    }
}

// MARK: - AVSpeechSynthesizerDelegate (Swift 6 Safe Nonisolated Callbacks)
extension SpeechService: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor [weak self] in
            guard let self else { return }
            if self.activeUtteranceID == id {
                self.isSpeaking = true
            }
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor [weak self] in
            guard let self else { return }
            if self.activeUtteranceID == id {
                self.isSpeaking = false
                self.activeCardID = nil
                self.activeUtteranceID = nil
            }
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor [weak self] in
            guard let self else { return }
            if self.activeUtteranceID == id {
                self.isSpeaking = false
                self.activeCardID = nil
                self.activeUtteranceID = nil
            }
        }
    }
}
