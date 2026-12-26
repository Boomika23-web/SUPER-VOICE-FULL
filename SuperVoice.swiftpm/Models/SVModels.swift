import SwiftUI

// MARK: - Language
enum SVLanguage: String, CaseIterable, Identifiable, Codable {
    case english = "en"
    case tamil = "ta"

    var id: String { rawValue }

    var shortLabel: String {
        switch self {
        case .english: return "EN"
        case .tamil: return "தமிழ்"
        }
    }

    var fullName: String {
        switch self {
        case .english: return "English"
        case .tamil: return "தமிழ் (Tamil)"
        }
    }

    var bcp47Prefix: String {
        switch self {
        case .english: return "en"
        case .tamil: return "ta"
        }
    }

    var defaultLocaleCode: String {
        switch self {
        case .english: return "en-US"
        case .tamil: return "ta-IN"
        }
    }
}

// MARK: - Accessible Text Scale
enum SVTextScale: String, CaseIterable, Identifiable, Codable {
    case standard
    case large
    case extraLarge

    var id: String { rawValue }

    var factor: CGFloat {
        switch self {
        case .standard: return 1.0
        case .large: return 1.14
        case .extraLarge: return 1.28
        }
    }

    // Slightly gentler scale for compact chrome bars (dock / chips)
    var shortFactor: CGFloat {
        switch self {
        case .standard: return 1.0
        case .large: return 1.07
        case .extraLarge: return 1.14
        }
    }

    func title(for language: SVLanguage) -> String {
        switch self {
        case .standard: return language == .tamil ? "சாதாரணம்" : "Standard"
        case .large: return language == .tamil ? "பெரியது" : "Large"
        case .extraLarge: return language == .tamil ? "மிகப் பெரியது" : "Extra Large"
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

// MARK: - Vector Artwork Style (for Categories & Custom Cards)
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
        case .water: return language == .tamil ? "தண்ணீர்" : "Water"
        case .food: return language == .tamil ? "உணவு" : "Food"
        case .restroom: return language == .tamil ? "கழிப்பறை" : "Restroom"
        case .help: return language == .tamil ? "உதவி" : "Help"
        case .pain: return language == .tamil ? "வலி" : "Pain"
        case .emotions: return language == .tamil ? "உணர்வு" : "Smile"
        case .rest: return language == .tamil ? "ஓய்வு" : "Moon"
        case .dailyNeeds: return language == .tamil ? "வீடு" : "Home"
        case .medicine: return language == .tamil ? "மருந்து" : "Medicine"
        case .warmth: return language == .tamil ? "சூடு / குளிர்" : "Temperature"
        case .family: return language == .tamil ? "குடும்பம்" : "People"
        case .speech: return language == .tamil ? "குரல்" : "Speak"
        case .sparkle: return language == .tamil ? "விண்மீன்" : "Star"
        case .heart: return language == .tamil ? "அன்பு" : "Heart"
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
    let accentColor: Color
    let gradientStart: Color
    let gradientEnd: Color
    let softTintLight: Color
    let softTintDark: Color
    let accessibilityHintText: String

    func displayTitle(for language: SVLanguage) -> String {
        language == .tamil ? tamilTitle : title
    }

    func displaySubtitle(for language: SVLanguage) -> String {
        language == .tamil ? tamilSubtitle : subtitle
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
    var localPhotoFilename: String?
    var isCustom: Bool

    init(
        id: String = UUID().uuidString,
        category: SVCategoryKind,
        title: String,
        tamilTitle: String,
        spokenSentence: String,
        tamilSentence: String,
        illustration: SVIllustrationKind,
        localPhotoFilename: String? = nil,
        isCustom: Bool = false
    ) {
        self.id = id
        self.category = category
        self.title = title
        self.tamilTitle = tamilTitle
        self.spokenSentence = spokenSentence
        self.tamilSentence = tamilSentence
        self.illustration = illustration
        self.localPhotoFilename = localPhotoFilename
        self.isCustom = isCustom
    }

    func displayTitle(for language: SVLanguage) -> String {
        if language == .tamil && !tamilTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return tamilTitle
        }
        return title
    }

    func displaySentence(for language: SVLanguage) -> String {
        if language == .tamil && !tamilSentence.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return tamilSentence
        }
        return spokenSentence
    }

    func secondarySubtitle(for language: SVLanguage) -> String? {
        if language == .tamil {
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
    let localPhotoFilename: String?

    init(
        id: String = UUID().uuidString,
        label: String,
        tamilLabel: String,
        spokenWord: String,
        tamilWord: String,
        illustration: SVIllustrationKind,
        category: SVCategoryKind,
        localPhotoFilename: String? = nil
    ) {
        self.id = id
        self.label = label
        self.tamilLabel = tamilLabel
        self.spokenWord = spokenWord
        self.tamilWord = tamilWord
        self.illustration = illustration
        self.category = category
        self.localPhotoFilename = localPhotoFilename
    }

    func displayLabel(for language: SVLanguage) -> String {
        if language == .tamil && !tamilLabel.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return tamilLabel
        }
        return label
    }

    func displaySpoken(for language: SVLanguage) -> String {
        if language == .tamil && !tamilWord.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return tamilWord
        }
        return spokenWord
    }
}

// MARK: - Persisted App Settings
struct SVAppSettings: Codable, Equatable {
    var language: SVLanguage = .english
    // AVSpeechUtterance rate: 0.30 (slow/clear) ... 0.65 (fast), default 0.46
    var speechRate: Double = 0.46
    var speechPitch: Double = 1.0
    var selectedEnglishVoiceID: String = ""
    var selectedTamilVoiceID: String = ""
    var textScale: SVTextScale = .standard
    var highContrastBorders: Bool = false
    var autoSpeakOnCardTap: Bool = true
}
