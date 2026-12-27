import SwiftUI

// MARK: - Worldwide Language Model
// Dynamically supports English, Tamil, and any language provided by Apple's AVSpeechSynthesisVoice.
// Backward-compatible with legacy "en" / "ta" JSON strings stored in UserDefaults.

struct SVLanguage: Identifiable, Codable, Hashable {
    let code: String
    let nativeName: String
    let englishName: String

    var id: String { code }

    var isTamil: Bool { code == "ta" }
    var isEnglish: Bool { code == "en" }

    /// Built-in communication card phrases are translated in English and Tamil.
    /// Other worldwide languages use native system voices for Type & Speak and custom cards.
    var hasBuiltInCardTranslations: Bool {
        code == "en" || code == "ta"
    }

    var shortLabel: String {
        switch code {
        case "en": return "EN"
        case "ta": return "தமிழ்"
        default: return code.uppercased()
        }
    }

    var fullName: String {
        if nativeName.lowercased() == englishName.lowercased() {
            return englishName
        }
        return "\(nativeName) (\(englishName))"
    }

    var bcp47Prefix: String { code }

    var defaultLocaleCode: String {
        switch code {
        case "en": return "en-US"
        case "ta": return "ta-IN"
        case "hi": return "hi-IN"
        case "es": return "es-ES"
        case "fr": return "fr-FR"
        case "de": return "de-DE"
        case "it": return "it-IT"
        case "pt": return "pt-BR"
        case "ar": return "ar-SA"
        case "zh": return "zh-CN"
        case "ja": return "ja-JP"
        case "ko": return "ko-KR"
        case "ru": return "ru-RU"
        case "te": return "te-IN"
        case "ml": return "ml-IN"
        case "kn": return "kn-IN"
        case "bn": return "bn-IN"
        case "mr": return "mr-IN"
        case "gu": return "gu-IN"
        case "pa": return "pa-IN"
        case "ur": return "ur-PK"
        default: return code
        }
    }

    init(code: String, nativeName: String? = nil, englishName: String? = nil) {
        let normalized = SVLanguage.normalizeCode(code)
        self.code = normalized

        if let nativeName, let englishName {
            self.nativeName = nativeName
            self.englishName = englishName
        } else {
            let resolved = SVLanguage.resolveNames(for: normalized)
            self.nativeName = nativeName ?? resolved.native
            self.englishName = englishName ?? resolved.english
        }
    }

    // Encode as a simple BCP-47 base code string for compact, backward-compatible storage.
    init(from decoder: Decoder) throws {
        if let single = try? decoder.singleValueContainer(),
           let rawCode = try? single.decode(String.self) {
            self.init(code: rawCode)
            return
        }
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let rawCode = try container.decode(String.self, forKey: .code)
        let native = try container.decodeIfPresent(String.self, forKey: .nativeName)
        let english = try container.decodeIfPresent(String.self, forKey: .englishName)
        self.init(code: rawCode, nativeName: native, englishName: english)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(code)
    }

    private enum CodingKeys: String, CodingKey {
        case code
        case nativeName
        case englishName
    }

    static func == (lhs: SVLanguage, rhs: SVLanguage) -> Bool {
        lhs.code == rhs.code
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(code)
    }

    static let english = SVLanguage(code: "en", nativeName: "English", englishName: "English")
    static let tamil = SVLanguage(code: "ta", nativeName: "தமிழ்", englishName: "Tamil")

    static let allQuickCases: [SVLanguage] = [.english, .tamil]

    static func normalizeCode(_ raw: String) -> String {
        let cleaned = raw
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "_", with: "-")
            .lowercased()
        let base = cleaned.split(separator: "-").first.map(String.init) ?? cleaned
        return base.isEmpty ? "en" : base
    }

    static func from(code: String) -> SVLanguage {
        let base = normalizeCode(code)
        if base == "en" { return .english }
        if base == "ta" { return .tamil }
        return SVLanguage(code: base)
    }

    private static func resolveNames(for baseCode: String) -> (native: String, english: String) {
        let enLocale = Locale(identifier: "en")
        let nativeLocale = Locale(identifier: baseCode)
        let englishName = enLocale.localizedString(forLanguageCode: baseCode)?.capitalized
            ?? baseCode.uppercased()
        let nativeName = nativeLocale.localizedString(forLanguageCode: baseCode)?.capitalized
            ?? englishName
        return (nativeName, englishName)
    }
}

// MARK: - Language Availability Entry (Honest System Voice Status)
struct SVLanguageOption: Identifiable, Hashable {
    let language: SVLanguage
    let voiceCount: Int
    let enhancedCount: Int
    let hasMaleVoice: Bool
    let hasFemaleVoice: Bool

    var id: String { language.code }
    var isInstalled: Bool { voiceCount > 0 }
}

// MARK: - Voice Gender Filter
enum SVVoiceGenderFilter: String, CaseIterable, Identifiable, Codable {
    case all
    case female
    case male

    var id: String { rawValue }

    func title(for language: SVLanguage) -> String {
        switch self {
        case .all: return language.isTamil ? "அனைத்தும்" : "All"
        case .female: return language.isTamil ? "பெண்" : "Female"
        case .male: return language.isTamil ? "ஆண்" : "Male"
        }
    }
}

// MARK: - Accessible Text Scale (4 Distinct Sizes Applied App-Wide)
enum SVTextScale: String, CaseIterable, Identifiable, Codable {
    case small
    case medium
    case large
    case extraLarge

    var id: String { rawValue }

    /// Strong, unmistakable multiplier applied to card text, labels, headings, and buttons.
    var factor: CGFloat {
        switch self {
        case .small: return 0.86
        case .medium: return 1.00
        case .large: return 1.20
        case .extraLarge: return 1.38
        }
    }

    /// Gentler multiplier for compact navigation dock / tight pill badges to avoid clipping.
    var shortFactor: CGFloat {
        switch self {
        case .small: return 0.90
        case .medium: return 1.00
        case .large: return 1.12
        case .extraLarge: return 1.22
        }
    }

    func scaled(_ baseSize: CGFloat) -> CGFloat {
        (baseSize * factor).rounded()
    }

    func chromeScaled(_ baseSize: CGFloat) -> CGFloat {
        (baseSize * shortFactor).rounded()
    }

    func title(for language: SVLanguage) -> String {
        switch self {
        case .small: return language.isTamil ? "சிறியது" : "Small"
        case .medium: return language.isTamil ? "நடுத்தரம்" : "Medium"
        case .large: return language.isTamil ? "பெரியது" : "Large"
        case .extraLarge: return language.isTamil ? "மிகப் பெரியது" : "Extra Large"
        }
    }

    func shortTitle(for language: SVLanguage) -> String {
        switch self {
        case .small: return language.isTamil ? "சிறு" : "S"
        case .medium: return language.isTamil ? "நடு" : "M"
        case .large: return language.isTamil ? "பெரி" : "L"
        case .extraLarge: return language.isTamil ? "மிகப்" : "XL"
        }
    }

    // Backward-compatible migration: map legacy "standard" to .medium
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = (try? container.decode(String.self)) ?? "medium"
        switch raw {
        case "small": self = .small
        case "medium", "standard": self = .medium
        case "large": self = .large
        case "extraLarge": self = .extraLarge
        default: self = .medium
        }
    }
}

// MARK: - Communication Category Kind (8 Main Categories)
enum SVCategoryKind: String, CaseIterable, Identifiable, Codable, Hashable {
    case water
    case food
    case restroom
    case help
    case pain
    case emotions
    case rest
    case dailyNeeds

    var id: String { rawValue }
}

// MARK: - Vector Artwork Style (Fallback & Custom Card Icons)
enum SVIllustrationKind: String, CaseIterable, Identifiable, Codable, Hashable {
    case water
    case food
    case restroom
    case help
    case pain
    case emotions
    case rest
    case dailyNeeds
    case medicine
    case warmth
    case family
    case speech
    case sparkle
    case heart

    var id: String { rawValue }

    func displayName(for language: SVLanguage) -> String {
        switch self {
        case .water: return language.isTamil ? "தண்ணீர்" : "Water"
        case .food: return language.isTamil ? "உணவு" : "Food"
        case .restroom: return language.isTamil ? "கழிப்பறை" : "Restroom"
        case .help: return language.isTamil ? "உதவி" : "Help"
        case .pain: return language.isTamil ? "வலி" : "Pain"
        case .emotions: return language.isTamil ? "உணர்வு" : "Smile"
        case .rest: return language.isTamil ? "ஓய்வு" : "Moon"
        case .dailyNeeds: return language.isTamil ? "வீடு" : "Home"
        case .medicine: return language.isTamil ? "மருந்து" : "Medicine"
        case .warmth: return language.isTamil ? "சூடு / குளிர்" : "Temperature"
        case .family: return language.isTamil ? "குடும்பம்" : "People"
        case .speech: return language.isTamil ? "குரல்" : "Speak"
        case .sparkle: return language.isTamil ? "விண்மீன்" : "Star"
        case .heart: return language.isTamil ? "அன்பு" : "Heart"
        }
    }
}

// MARK: - Communication Category Model
struct CommunicationCategory: Identifiable, Hashable {
    let id: SVCategoryKind
    let title: String
    let tamilTitle: String
    let subtitle: String
    let tamilSubtitle: String
    let illustration: SVIllustrationKind
    let imageAssetName: String
    let accentColor: Color
    let gradientStart: Color
    let gradientEnd: Color
    let softTintLight: Color
    let softTintDark: Color
    let accessibilityHintText: String

    func displayTitle(for language: SVLanguage) -> String {
        language.isTamil ? tamilTitle : title
    }

    func displaySubtitle(for language: SVLanguage) -> String {
        language.isTamil ? tamilSubtitle : subtitle
    }

    func softTint(for scheme: ColorScheme) -> Color {
        scheme == .dark ? softTintDark : softTintLight
    }
}

// MARK: - Communication Card Model (Default + Custom Offline Cards)
struct CommunicationCard: Identifiable, Codable, Hashable {
    let id: String
    var category: SVCategoryKind
    var title: String
    var tamilTitle: String
    var spokenSentence: String
    var tamilSentence: String
    var illustration: SVIllustrationKind
    var imageAssetName: String?
    var localPhotoFilename: String?
    var isCustom: Bool

    init(
        id: String = UUID().uuidString,
        category: SVCategoryKind,
        title: String,
        tamilTitle: String,
        spokenSentence: String? = nil,
        tamilSentence: String? = nil,
        illustration: SVIllustrationKind,
        imageAssetName: String? = nil,
        localPhotoFilename: String? = nil,
        isCustom: Bool = false
    ) {
        self.id = id
        self.category = category
        self.title = title
        self.tamilTitle = tamilTitle
        // Guarantee displayed phrase and spoken phrase match exactly unless explicitly customized.
        self.spokenSentence = spokenSentence ?? title
        self.tamilSentence = tamilSentence ?? tamilTitle
        self.illustration = illustration
        self.imageAssetName = imageAssetName
        self.localPhotoFilename = localPhotoFilename
        self.isCustom = isCustom
    }

    func displayTitle(for language: SVLanguage) -> String {
        if language.isTamil && !tamilTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return tamilTitle
        }
        return title
    }

    func displaySentence(for language: SVLanguage) -> String {
        if language.isTamil && !tamilSentence.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return tamilSentence
        }
        return spokenSentence
    }

    func secondarySubtitle(for language: SVLanguage) -> String? {
        if language.isTamil {
            return title.isEmpty ? nil : title
        } else {
            return tamilTitle.isEmpty ? nil : tamilTitle
        }
    }
}

// MARK: - Sentence Builder Token
struct SentenceToken: Identifiable, Codable, Hashable {
    let id: String
    let label: String
    let tamilLabel: String
    let spokenWord: String
    let tamilWord: String
    let illustration: SVIllustrationKind
    let category: SVCategoryKind
    let imageAssetName: String?
    let localPhotoFilename: String?

    init(
        id: String = UUID().uuidString,
        label: String,
        tamilLabel: String,
        spokenWord: String? = nil,
        tamilWord: String? = nil,
        illustration: SVIllustrationKind,
        category: SVCategoryKind,
        imageAssetName: String? = nil,
        localPhotoFilename: String? = nil
    ) {
        self.id = id
        self.label = label
        self.tamilLabel = tamilLabel
        self.spokenWord = spokenWord ?? label
        self.tamilWord = tamilWord ?? tamilLabel
        self.illustration = illustration
        self.category = category
        self.imageAssetName = imageAssetName
        self.localPhotoFilename = localPhotoFilename
    }

    func displayLabel(for language: SVLanguage) -> String {
        if language.isTamil && !tamilLabel.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return tamilLabel
        }
        return label
    }

    func displaySpoken(for language: SVLanguage) -> String {
        if language.isTamil && !tamilWord.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return tamilWord
        }
        return spokenWord
    }
}

// MARK: - Persisted App Settings
struct SVAppSettings: Codable, Equatable {
    var language: SVLanguage = .english
    // AVSpeechUtterance rate: 0.30 (slow/clear) ... 0.64 (fast), default 0.46
    var speechRate: Double = 0.46
    // AVSpeechUtterance pitchMultiplier: 0.60 ... 1.50, default 1.0
    var speechPitch: Double = 1.0
    // Stores selected AVSpeechSynthesisVoice.identifier keyed by base language code (e.g. "en", "ta", "es")
    var selectedVoiceIDsByLanguage: [String: String] = [:]
    var voiceGenderFilter: SVVoiceGenderFilter = .all
    var textScale: SVTextScale = .medium
    var highContrastBorders: Bool = false
    var autoSpeakOnCardTap: Bool = true

    func selectedVoiceID(for languageCode: String) -> String {
        selectedVoiceIDsByLanguage[SVLanguage.normalizeCode(languageCode)] ?? ""
    }

    mutating func setSelectedVoiceID(_ voiceID: String, for languageCode: String) {
        let key = SVLanguage.normalizeCode(languageCode)
        if voiceID.isEmpty {
            selectedVoiceIDsByLanguage.removeValue(forKey: key)
        } else {
            selectedVoiceIDsByLanguage[key] = voiceID
        }
    }

    init() {}

    private enum CodingKeys: String, CodingKey {
        case language
        case speechRate
        case speechPitch
        case selectedVoiceIDsByLanguage
        case selectedEnglishVoiceID
        case selectedTamilVoiceID
        case voiceGenderFilter
        case textScale
        case highContrastBorders
        case autoSpeakOnCardTap
    }

    // Backward-compatible decoding from v1 settings JSON
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        language = try container.decodeIfPresent(SVLanguage.self, forKey: .language) ?? .english
        speechRate = try container.decodeIfPresent(Double.self, forKey: .speechRate) ?? 0.46
        speechPitch = try container.decodeIfPresent(Double.self, forKey: .speechPitch) ?? 1.0
        var voiceMap = try container.decodeIfPresent([String: String].self, forKey: .selectedVoiceIDsByLanguage) ?? [:]
        if let legacyEN = try container.decodeIfPresent(String.self, forKey: .selectedEnglishVoiceID), !legacyEN.isEmpty, voiceMap["en"] == nil {
            voiceMap["en"] = legacyEN
        }
        if let legacyTA = try container.decodeIfPresent(String.self, forKey: .selectedTamilVoiceID), !legacyTA.isEmpty, voiceMap["ta"] == nil {
            voiceMap["ta"] = legacyTA
        }
        selectedVoiceIDsByLanguage = voiceMap
        voiceGenderFilter = try container.decodeIfPresent(SVVoiceGenderFilter.self, forKey: .voiceGenderFilter) ?? .all
        textScale = try container.decodeIfPresent(SVTextScale.self, forKey: .textScale) ?? .medium
        highContrastBorders = try container.decodeIfPresent(Bool.self, forKey: .highContrastBorders) ?? false
        autoSpeakOnCardTap = try container.decodeIfPresent(Bool.self, forKey: .autoSpeakOnCardTap) ?? true
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(language, forKey: .language)
        try container.encode(speechRate, forKey: .speechRate)
        try container.encode(speechPitch, forKey: .speechPitch)
        try container.encode(selectedVoiceIDsByLanguage, forKey: .selectedVoiceIDsByLanguage)
        try container.encode(voiceGenderFilter, forKey: .voiceGenderFilter)
        try container.encode(textScale, forKey: .textScale)
        try container.encode(highContrastBorders, forKey: .highContrastBorders)
        try container.encode(autoSpeakOnCardTap, forKey: .autoSpeakOnCardTap)
    }
}
