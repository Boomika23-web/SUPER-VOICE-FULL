import Foundation
import AVFoundation

// MARK: - Native Offline Worldwide Speech Engine (AVSpeechSynthesizer)
// Zero paid APIs, zero internet required.
// Dynamically discovers ALL installed Apple system languages & voices (gender, quality, locale).
// Transparently reports when a requested language or voice is unavailable on this device.

@MainActor
final class SpeechService: NSObject, ObservableObject {
    @Published private(set) var isSpeaking: Bool = false
    @Published private(set) var activeCardID: String?
    @Published private(set) var lastSpokenText: String = ""
    @Published private(set) var lastSpokenLanguage: SVLanguage = .english
    @Published private(set) var lastUsedVoiceName: String = ""
    @Published private(set) var allInstalledVoices: [AVSpeechSynthesisVoice] = []
    @Published private(set) var languageOptions: [SVLanguageOption] = []
    @Published private(set) var statusNotice: String?

    var preferredLanguage: SVLanguage = .english
    var speechRate: Double = 0.46
    var speechPitch: Double = 1.0
    var selectedVoiceIDsByLanguage: [String: String] = [:]

    private let synthesizer = AVSpeechSynthesizer()
    private var activeUtteranceID: ObjectIdentifier?

    /// Popular world languages shown in the picker even if not yet downloaded on this device,
    /// explicitly marked as unavailable until the user installs a system voice.
    private static let referenceWorldLanguageCodes: [String] = [
        "en", "ta", "hi", "te", "ml", "kn", "bn", "mr", "gu", "pa", "ur",
        "es", "fr", "de", "it", "pt", "nl", "ru", "uk", "pl", "tr", "el",
        "ar", "he", "fa", "zh", "ja", "ko", "vi", "th", "id", "ms", "fil",
        "sv", "no", "da", "fi", "cs", "hu", "ro", "sk", "hr", "bg", "ca"
    ]

    var hasLastSpoken: Bool {
        !lastSpokenText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var installedLanguageCount: Int {
        languageOptions.filter(\.isInstalled).count
    }

    var installedVoiceCount: Int {
        allInstalledVoices.count
    }

    var hasTamilVoice: Bool {
        hasVoice(for: .tamil)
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
        selectedVoiceIDsByLanguage = settings.selectedVoiceIDsByLanguage
    }

    func refreshAvailableVoices() {
        let voices = AVSpeechSynthesisVoice.speechVoices()
        allInstalledVoices = voices.sorted { lhs, rhs in
            if lhs.language != rhs.language {
                return lhs.language < rhs.language
            }
            if lhs.quality.rawValue != rhs.quality.rawValue {
                return lhs.quality.rawValue > rhs.quality.rawValue
            }
            return lhs.name < rhs.name
        }

        // Group installed voices by normalized base language code (e.g. "en", "ta", "es", "ja")
        var grouped: [String: [AVSpeechSynthesisVoice]] = [:]
        for voice in allInstalledVoices {
            let base = SVLanguage.normalizeCode(voice.language)
            grouped[base, default: []].append(voice)
        }

        var allCodes = Set(grouped.keys)
        allCodes.formUnion(Self.referenceWorldLanguageCodes)

        let builtOptions: [SVLanguageOption] = allCodes.map { code in
            let matches = grouped[code] ?? []
            let enhanced = matches.filter { $0.quality != .default }.count
            let hasMale = matches.contains { $0.gender == .male }
            let hasFemale = matches.contains { $0.gender == .female }
            return SVLanguageOption(
                language: SVLanguage.from(code: code),
                voiceCount: matches.count,
                enhancedCount: enhanced,
                hasMaleVoice: hasMale,
                hasFemaleVoice: hasFemale
            )
        }

        // Sort: installed first (English & Tamil pinned at top), then unavailable alphabetically
        languageOptions = builtOptions.sorted { lhs, rhs in
            if lhs.isInstalled != rhs.isInstalled {
                return lhs.isInstalled && !rhs.isInstalled
            }
            let priority = ["en": 0, "ta": 1]
            let lp = priority[lhs.language.code] ?? 999
            let rp = priority[rhs.language.code] ?? 999
            if lp != rp {
                return lp < rp
            }
            return lhs.language.englishName < rhs.language.englishName
        }
    }

    // MARK: - Voice Discovery Helpers
    func voices(for languageCode: String, genderFilter: SVVoiceGenderFilter = .all) -> [AVSpeechSynthesisVoice] {
        let base = SVLanguage.normalizeCode(languageCode)
        let matching = allInstalledVoices.filter { voice in
            SVLanguage.normalizeCode(voice.language) == base
        }

        let filtered: [AVSpeechSynthesisVoice]
        switch genderFilter {
        case .all:
            filtered = matching
        case .female:
            filtered = matching.filter { $0.gender == .female }
        case .male:
            filtered = matching.filter { $0.gender == .male }
        }

        return filtered.sorted { lhs, rhs in
            if lhs.quality.rawValue != rhs.quality.rawValue {
                return lhs.quality.rawValue > rhs.quality.rawValue
            }
            return lhs.name < rhs.name
        }
    }

    func hasVoice(for language: SVLanguage) -> Bool {
        !voices(for: language.code).isEmpty
    }

    func hasGenderChoice(for languageCode: String) -> Bool {
        let list = voices(for: languageCode)
        let hasMale = list.contains { $0.gender == .male }
        let hasFemale = list.contains { $0.gender == .female }
        return hasMale || hasFemale
    }

    func selectedVoice(for language: SVLanguage) -> AVSpeechSynthesisVoice? {
        let selectedID = selectedVoiceIDsByLanguage[language.code] ?? ""
        if !selectedID.isEmpty,
           let chosen = allInstalledVoices.first(where: { $0.identifier == selectedID }),
           SVLanguage.normalizeCode(chosen.language) == language.code {
            return chosen
        }
        return bestDefaultVoice(for: language)
    }

    private func bestDefaultVoice(for language: SVLanguage) -> AVSpeechSynthesisVoice? {
        let native = voices(for: language.code)
        if language.isEnglish {
            // Prefer higher quality voice; if tied, prefer en-IN then first available
            if let premium = native.first(where: { $0.quality == .premium }) { return premium }
            if let enhanced = native.first(where: { $0.quality == .enhanced }) { return enhanced }
            if let enIN = native.first(where: { $0.language.lowercased() == "en-in" }) { return enIN }
            return native.first
        }
        return native.first
    }

    func qualityLabel(for voice: AVSpeechSynthesisVoice) -> String {
        switch voice.quality {
        case .premium: return "Premium"
        case .enhanced: return "Enhanced"
        default: return "Standard"
        }
    }

    func genderLabel(for voice: AVSpeechSynthesisVoice) -> String {
        switch voice.gender {
        case .female: return "Female"
        case .male: return "Male"
        default: return "Standard"
        }
    }

    func displayName(for voice: AVSpeechSynthesisVoice) -> String {
        var tags: [String] = []
        if voice.gender == .female { tags.append("Female") }
        if voice.gender == .male { tags.append("Male") }
        if voice.quality == .premium {
            tags.append("Premium")
        } else if voice.quality == .enhanced {
            tags.append("Enhanced")
        }
        let suffix = tags.isEmpty ? "" : " · \(tags.joined(separator: ", "))"
        return "\(voice.name) (\(voice.language))\(suffix)"
    }

    // MARK: - Playback
    func speakCard(_ card: CommunicationCard, language: SVLanguage) {
        // Built-in cards only have English & Tamil translations.
        // For other worldwide languages, speak the card's English phrase using the user's chosen voice
        // unless custom text matches the selected language.
        let text = card.displaySentence(for: language)
        let speakLang: SVLanguage = language.hasBuiltInCardTranslations ? language : .english
        let notice: String? = language.hasBuiltInCardTranslations
            ? nil
            : "Built-in card text is in English. Use Type & Speak or custom cards for \(language.englishName)."
        speak(text: text, language: speakLang, cardID: card.id, overrideNotice: notice)
    }

    func speak(
        text: String,
        language: SVLanguage? = nil,
        cardID: String? = nil,
        overrideNotice: String? = nil
    ) {
        let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return }

        let targetLanguage = language ?? preferredLanguage
        configureAudioSession()

        if synthesizer.isSpeaking || synthesizer.isPaused {
            synthesizer.stopSpeaking(at: .immediate)
        }

        let resolved = resolveVoice(for: targetLanguage)
        lastSpokenText = cleaned
        lastSpokenLanguage = targetLanguage
        activeCardID = cardID

        guard let voice = resolved.voice else {
            // Do NOT silently fake a wrong language voice!
            statusNotice = resolved.notice
            lastUsedVoiceName = "Unavailable"
            isSpeaking = false
            activeUtteranceID = nil
            return
        }

        let utterance = AVSpeechUtterance(string: cleaned)
        let clampedRate = Float(
            min(max(speechRate, Double(AVSpeechUtteranceMinimumSpeechRate)), Double(AVSpeechUtteranceMaximumSpeechRate))
        )
        utterance.rate = clampedRate
        utterance.pitchMultiplier = Float(min(max(speechPitch, 0.60), 1.50))
        utterance.volume = 1.0
        utterance.postUtteranceDelay = 0.08
        utterance.voice = voice

        lastUsedVoiceName = voice.name
        statusNotice = overrideNotice ?? resolved.notice
        activeUtteranceID = ObjectIdentifier(utterance)
        isSpeaking = true

        synthesizer.speak(utterance)
    }

    func previewVoice(_ voice: AVSpeechSynthesisVoice, rate: Double? = nil, pitch: Double? = nil) {
        configureAudioSession()

        if synthesizer.isSpeaking || synthesizer.isPaused {
            synthesizer.stopSpeaking(at: .immediate)
        }

        let baseCode = SVLanguage.normalizeCode(voice.language)
        let sampleText = Self.samplePhrase(for: baseCode, voiceName: voice.name)
        let targetLang = SVLanguage.from(code: baseCode)

        let utterance = AVSpeechUtterance(string: sampleText)
        let activeRate = rate ?? speechRate
        let activePitch = pitch ?? speechPitch
        utterance.rate = Float(
            min(max(activeRate, Double(AVSpeechUtteranceMinimumSpeechRate)), Double(AVSpeechUtteranceMaximumSpeechRate))
        )
        utterance.pitchMultiplier = Float(min(max(activePitch, 0.60), 1.50))
        utterance.volume = 1.0
        utterance.voice = voice

        lastSpokenText = sampleText
        lastSpokenLanguage = targetLang
        lastUsedVoiceName = voice.name
        statusNotice = nil
        activeCardID = "preview_\(voice.identifier)"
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

    func clearNotice() {
        statusNotice = nil
    }

    func unavailableVoiceMessage(for language: SVLanguage) -> String {
        "No \(language.englishName) voice is installed on this device yet. Open Settings → Accessibility → Spoken Content → Voices → \(language.englishName) to download a free Apple voice, then return and tap Refresh Voices."
    }

    private func resolveVoice(for language: SVLanguage) -> (voice: AVSpeechSynthesisVoice?, notice: String?) {
        let selectedID = selectedVoiceIDsByLanguage[language.code] ?? ""
        if !selectedID.isEmpty,
           let chosen = allInstalledVoices.first(where: { $0.identifier == selectedID }),
           SVLanguage.normalizeCode(chosen.language) == language.code {
            return (chosen, nil)
        }

        if let bestNative = bestDefaultVoice(for: language) {
            return (bestNative, nil)
        }

        // Honest unavailability notice: do not silently pretend the language is supported
        return (nil, unavailableVoiceMessage(for: language))
    }

    private static func samplePhrase(for baseCode: String, voiceName: String) -> String {
        switch baseCode {
        case "ta": return "வணக்கம்! இது என் குரல். நான் சூப்பர் வாய்ஸ்."
        case "hi": return "नमस्ते! यह मेरी आवाज़ है। मैं आपकी सहायता के लिए तैयार हूँ।"
        case "te": return "నమస్కారం! ఇది నా గొంతు."
        case "ml": return "നമസ്കാരം! ഇത് എന്റെ ശബ്ദമാണ്."
        case "kn": return "ನಮಸ್ಕಾರ! ಇದು ನನ್ನ ಧ್ವನಿ."
        case "bn": return "নমস্কার! এটি আমার কণ্ঠস্বর।"
        case "es": return "Hola, esta es mi voz en Super Voice."
        case "fr": return "Bonjour, voici ma voix sur Super Voice."
        case "de": return "Hallo, das ist meine Stimme in Super Voice."
        case "it": return "Ciao, questa è la mia voce su Super Voice."
        case "pt": return "Olá, esta é a minha voz no Super Voice."
        case "ar": return "مرحبًا، هذا صوتي في سوبر فويس."
        case "zh": return "你好，这是我的声音。"
        case "ja": return "こんにちは。これは私の声です。"
        case "ko": return "안녕하세요. 이것은 제 목소리입니다."
        case "ru": return "Привет, это мой голос в Super Voice."
        case "tr": return "Merhaba, bu benim sesim."
        case "nl": return "Hallo, dit is mijn stem."
        default: return "Hello, I am \(voiceName). I am ready to speak for you clearly."
        }
    }

    private func configureAudioSession() {
        #if os(iOS)
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
            try session.setActive(true)
        } catch {
            // Synthesizer falls back to default audio routing.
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
