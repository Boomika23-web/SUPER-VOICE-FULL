import SwiftUI

// MARK: - Offline Bilingual Communication Content
// 8 main categories, 48 everyday AAC phrases (English + natural respectful Tamil Unicode),
// quick phrases, emergency phrases, and sentence-builder core vocabulary.
// Every built-in card speaks EXACTLY the phrase displayed on it.

enum SVDefaultData {
    // MARK: All 8 Main Categories
    static let categories: [CommunicationCategory] = [
        CommunicationCategory(
            id: .water,
            title: "Water",
            tamilTitle: "தண்ணீர்",
            subtitle: "Drinks & thirst",
            tamilSubtitle: "தாகம் மற்றும் குடிநீர்",
            illustration: .water,
            imageAssetName: "water_5",
            accentColor: Color(red: 0.04, green: 0.56, blue: 0.88),
            gradientStart: Color(red: 0.14, green: 0.72, blue: 0.98),
            gradientEnd: Color(red: 0.05, green: 0.48, blue: 0.86),
            softTintLight: Color(red: 0.89, green: 0.96, blue: 1.0),
            softTintDark: Color(red: 0.07, green: 0.21, blue: 0.34),
            accessibilityHintText: "Opens communication cards for water and drinks"
        ),
        CommunicationCategory(
            id: .food,
            title: "Food",
            tamilTitle: "உணவு",
            subtitle: "Meals & snacks",
            tamilSubtitle: "பசி மற்றும் உணவு",
            illustration: .food,
            imageAssetName: "food_2",
            accentColor: Color(red: 0.90, green: 0.42, blue: 0.10),
            gradientStart: Color(red: 1.0, green: 0.64, blue: 0.22),
            gradientEnd: Color(red: 0.90, green: 0.36, blue: 0.12),
            softTintLight: Color(red: 1.0, green: 0.95, blue: 0.89),
            softTintDark: Color(red: 0.30, green: 0.17, blue: 0.08),
            accessibilityHintText: "Opens communication cards for hunger, meals, and snacks"
        ),
        CommunicationCategory(
            id: .restroom,
            title: "Restroom",
            tamilTitle: "கழிப்பறை",
            subtitle: "Wash & hygiene",
            tamilSubtitle: "சுத்தம் மற்றும் குளியல்",
            illustration: .restroom,
            imageAssetName: "restroom_1",
            accentColor: Color(red: 0.04, green: 0.62, blue: 0.56),
            gradientStart: Color(red: 0.18, green: 0.80, blue: 0.72),
            gradientEnd: Color(red: 0.03, green: 0.56, blue: 0.54),
            softTintLight: Color(red: 0.88, green: 0.98, blue: 0.96),
            softTintDark: Color(red: 0.06, green: 0.23, blue: 0.22),
            accessibilityHintText: "Opens communication cards for restroom and washing needs"
        ),
        CommunicationCategory(
            id: .help,
            title: "Help",
            tamilTitle: "உதவி",
            subtitle: "Urgent & support",
            tamilSubtitle: "அவசர உதவி",
            illustration: .help,
            imageAssetName: "help_1",
            accentColor: Color(red: 0.86, green: 0.22, blue: 0.30),
            gradientStart: Color(red: 0.98, green: 0.42, blue: 0.38),
            gradientEnd: Color(red: 0.82, green: 0.16, blue: 0.28),
            softTintLight: Color(red: 1.0, green: 0.91, blue: 0.92),
            softTintDark: Color(red: 0.32, green: 0.10, blue: 0.14),
            accessibilityHintText: "Opens communication cards to request immediate help"
        ),
        CommunicationCategory(
            id: .pain,
            title: "Pain",
            tamilTitle: "வலி",
            subtitle: "Hurt & health",
            tamilSubtitle: "வலி மற்றும் உடல்நலம்",
            illustration: .pain,
            imageAssetName: "pain_1",
            accentColor: Color(red: 0.76, green: 0.18, blue: 0.48),
            gradientStart: Color(red: 0.94, green: 0.36, blue: 0.60),
            gradientEnd: Color(red: 0.70, green: 0.14, blue: 0.44),
            softTintLight: Color(red: 1.0, green: 0.91, blue: 0.95),
            softTintDark: Color(red: 0.28, green: 0.10, blue: 0.20),
            accessibilityHintText: "Opens communication cards to express pain or illness"
        ),
        CommunicationCategory(
            id: .emotions,
            title: "Emotions",
            tamilTitle: "உணர்வுகள்",
            subtitle: "How I feel",
            tamilSubtitle: "என் மனநிலை",
            illustration: .emotions,
            imageAssetName: "emotion_1",
            accentColor: Color(red: 0.56, green: 0.30, blue: 0.86),
            gradientStart: Color(red: 0.72, green: 0.48, blue: 0.98),
            gradientEnd: Color(red: 0.48, green: 0.24, blue: 0.82),
            softTintLight: Color(red: 0.95, green: 0.92, blue: 1.0),
            softTintDark: Color(red: 0.20, green: 0.13, blue: 0.32),
            accessibilityHintText: "Opens communication cards to share feelings and emotions"
        ),
        CommunicationCategory(
            id: .rest,
            title: "Rest",
            tamilTitle: "ஓய்வு",
            subtitle: "Sleep & quiet",
            tamilSubtitle: "தூக்கம் மற்றும் அமைதி",
            illustration: .rest,
            imageAssetName: "rest_2",
            accentColor: Color(red: 0.26, green: 0.32, blue: 0.78),
            gradientStart: Color(red: 0.42, green: 0.48, blue: 0.95),
            gradientEnd: Color(red: 0.22, green: 0.26, blue: 0.72),
            softTintLight: Color(red: 0.91, green: 0.93, blue: 1.0),
            softTintDark: Color(red: 0.12, green: 0.14, blue: 0.30),
            accessibilityHintText: "Opens communication cards about sleep and quiet time"
        ),
        CommunicationCategory(
            id: .dailyNeeds,
            title: "Daily Needs",
            tamilTitle: "தினசரி தேவை",
            subtitle: "Home & routine",
            tamilSubtitle: "வீடு மற்றும் வழக்கம்",
            illustration: .dailyNeeds,
            imageAssetName: "daily_3",
            accentColor: Color(red: 0.14, green: 0.58, blue: 0.36),
            gradientStart: Color(red: 0.30, green: 0.78, blue: 0.48),
            gradientEnd: Color(red: 0.11, green: 0.52, blue: 0.32),
            softTintLight: Color(red: 0.90, green: 0.98, blue: 0.93),
            softTintDark: Color(red: 0.08, green: 0.23, blue: 0.15),
            accessibilityHintText: "Opens communication cards for daily routines and comfort"
        )
    ]

    static func category(for kind: SVCategoryKind) -> CommunicationCategory {
        categories.first(where: { $0.id == kind }) ?? categories[0]
    }

    // MARK: 48 Default Bilingual Communication Cards (6 per category)
    // Spoken sentence ALWAYS matches the exact visible card title.
    static let defaultCards: [CommunicationCard] = [
        // WATER
        CommunicationCard(
            id: "water_1",
            category: .water,
            title: "I need water",
            tamilTitle: "எனக்குத் தண்ணீர் வேண்டும்",
            illustration: .water,
            imageAssetName: "water_5"
        ),
        CommunicationCard(
            id: "water_2",
            category: .water,
            title: "I am thirsty",
            tamilTitle: "எனக்குத் தாகமாக உள்ளது",
            illustration: .water,
            imageAssetName: "water_2"
        ),
        CommunicationCard(
            id: "water_3",
            category: .water,
            title: "I want cold water",
            tamilTitle: "எனக்குக் குளிர்ந்த தண்ணீர் வேண்டும்",
            illustration: .water,
            imageAssetName: "water_3"
        ),
        CommunicationCard(
            id: "water_4",
            category: .water,
            title: "I want warm water",
            tamilTitle: "எனக்கு வெதுவெதுப்பான தண்ணீர் வேண்டும்",
            illustration: .warmth,
            imageAssetName: "water_4"
        ),
        CommunicationCard(
            id: "water_5",
            category: .water,
            title: "I need more water",
            tamilTitle: "எனக்கு இன்னும் தண்ணீர் வேண்டும்",
            illustration: .water,
            imageAssetName: "water_5"
        ),
        CommunicationCard(
            id: "water_6",
            category: .water,
            title: "I want juice or tea",
            tamilTitle: "எனக்குப் பழச்சாறு அல்லது தேநீர் வேண்டும்",
            illustration: .sparkle,
            imageAssetName: "water_6"
        ),

        // FOOD
        CommunicationCard(
            id: "food_1",
            category: .food,
            title: "I am hungry",
            tamilTitle: "எனக்குப் பசிக்கிறது",
            illustration: .food,
            imageAssetName: "food_1"
        ),
        CommunicationCard(
            id: "food_2",
            category: .food,
            title: "I want something to eat",
            tamilTitle: "எனக்குச் சாப்பிட ஏதாவது வேண்டும்",
            illustration: .food,
            imageAssetName: "food_2"
        ),
        CommunicationCard(
            id: "food_3",
            category: .food,
            title: "I would like a snack",
            tamilTitle: "எனக்குச் சிற்றுண்டி வேண்டும்",
            illustration: .sparkle,
            imageAssetName: "food_3"
        ),
        CommunicationCard(
            id: "food_4",
            category: .food,
            title: "Please feed me",
            tamilTitle: "தயவுசெய்து எனக்கு உணவு ஊட்டி விடுங்கள்",
            illustration: .family,
            imageAssetName: "food_4"
        ),
        CommunicationCard(
            id: "food_5",
            category: .food,
            title: "The food is too hot",
            tamilTitle: "உணவு மிகவும் சூடாக உள்ளது",
            illustration: .warmth,
            imageAssetName: "food_5"
        ),
        CommunicationCard(
            id: "food_6",
            category: .food,
            title: "I am full, thank you",
            tamilTitle: "வயிறு நிரம்பிவிட்டது, நன்றி",
            illustration: .heart,
            imageAssetName: "food_6"
        ),

        // RESTROOM
        CommunicationCard(
            id: "restroom_1",
            category: .restroom,
            title: "I need the restroom",
            tamilTitle: "எனக்குக் கழிப்பறை செல்ல வேண்டும்",
            illustration: .restroom,
            imageAssetName: "restroom_1"
        ),
        CommunicationCard(
            id: "restroom_2",
            category: .restroom,
            title: "Please help me to the restroom",
            tamilTitle: "கழிப்பறை செல்ல தயவுசெய்து உதவுங்கள்",
            illustration: .help,
            imageAssetName: "restroom_2"
        ),
        CommunicationCard(
            id: "restroom_3",
            category: .restroom,
            title: "I want to wash my hands",
            tamilTitle: "நான் என் கைகளைக் கழுவ வேண்டும்",
            illustration: .water,
            imageAssetName: "restroom_3"
        ),
        CommunicationCard(
            id: "restroom_4",
            category: .restroom,
            title: "Please give me tissue",
            tamilTitle: "தயவுசெய்து டிஷ்யூ காகிதம் கொடுங்கள்",
            illustration: .restroom,
            imageAssetName: "restroom_4"
        ),
        CommunicationCard(
            id: "restroom_5",
            category: .restroom,
            title: "I want to brush my teeth",
            tamilTitle: "நான் பல் துலக்க வேண்டும்",
            illustration: .sparkle,
            imageAssetName: "restroom_5"
        ),
        CommunicationCard(
            id: "restroom_6",
            category: .restroom,
            title: "Please give me a towel",
            tamilTitle: "தயவுசெய்து ஒரு துண்டு கொடுங்கள்",
            illustration: .dailyNeeds,
            imageAssetName: "restroom_6"
        ),

        // HELP
        CommunicationCard(
            id: "help_1",
            category: .help,
            title: "Please help me",
            tamilTitle: "தயவுசெய்து எனக்கு உதவுங்கள்",
            illustration: .help,
            imageAssetName: "help_1"
        ),
        CommunicationCard(
            id: "help_2",
            category: .help,
            title: "Please come here quickly",
            tamilTitle: "தயவுசெய்து விரைவாக இங்கே வாருங்கள்",
            illustration: .help,
            imageAssetName: "help_2"
        ),
        CommunicationCard(
            id: "help_3",
            category: .help,
            title: "Please call my family",
            tamilTitle: "தயவுசெய்து என் குடும்பத்தினரை அழையுங்கள்",
            illustration: .family,
            imageAssetName: "help_3"
        ),
        CommunicationCard(
            id: "help_4",
            category: .help,
            title: "Please call a doctor",
            tamilTitle: "தயவுசெய்து மருத்துவரை அழையுங்கள்",
            illustration: .medicine,
            imageAssetName: "help_4"
        ),
        CommunicationCard(
            id: "help_5",
            category: .help,
            title: "Please repeat that slowly",
            tamilTitle: "தயவுசெய்து அதை மெதுவாக மீண்டும் சொல்லுங்கள்",
            illustration: .speech,
            imageAssetName: "help_5"
        ),
        CommunicationCard(
            id: "help_6",
            category: .help,
            title: "Please wait a moment",
            tamilTitle: "தயவுசெய்து சிறிது நேரம் காத்திருங்கள்",
            illustration: .dailyNeeds,
            imageAssetName: "help_6"
        ),

        // PAIN
        CommunicationCard(
            id: "pain_1",
            category: .pain,
            title: "I am in pain",
            tamilTitle: "எனக்கு வலிக்கிறது",
            illustration: .pain,
            imageAssetName: "pain_1"
        ),
        CommunicationCard(
            id: "pain_2",
            category: .pain,
            title: "I do not feel well",
            tamilTitle: "எனக்கு உடல்நிலை சரியில்லை",
            illustration: .pain,
            imageAssetName: "pain_2"
        ),
        CommunicationCard(
            id: "pain_3",
            category: .pain,
            title: "My head hurts",
            tamilTitle: "எனக்குத் தலை வலிக்கிறது",
            illustration: .pain,
            imageAssetName: "pain_3"
        ),
        CommunicationCard(
            id: "pain_4",
            category: .pain,
            title: "My stomach hurts",
            tamilTitle: "எனக்கு வயிறு வலிக்கிறது",
            illustration: .pain,
            imageAssetName: "pain_4"
        ),
        CommunicationCard(
            id: "pain_5",
            category: .pain,
            title: "I need my medicine",
            tamilTitle: "எனக்கு என் மருந்து வேண்டும்",
            illustration: .medicine,
            imageAssetName: "pain_5"
        ),
        CommunicationCard(
            id: "pain_6",
            category: .pain,
            title: "I feel dizzy",
            tamilTitle: "எனக்குத் தலை சுற்றுகிறது",
            illustration: .help,
            imageAssetName: "pain_6"
        ),

        // EMOTIONS
        CommunicationCard(
            id: "emotion_1",
            category: .emotions,
            title: "I am happy",
            tamilTitle: "நான் மகிழ்ச்சியாக உள்ளேன்",
            illustration: .emotions,
            imageAssetName: "emotion_1"
        ),
        CommunicationCard(
            id: "emotion_2",
            category: .emotions,
            title: "Thank you very much",
            tamilTitle: "மிக்க நன்றி",
            illustration: .heart,
            imageAssetName: "emotion_2"
        ),
        CommunicationCard(
            id: "emotion_3",
            category: .emotions,
            title: "I feel sad",
            tamilTitle: "எனக்கு வருத்தமாக உள்ளது",
            illustration: .emotions,
            imageAssetName: "emotion_3"
        ),
        CommunicationCard(
            id: "emotion_4",
            category: .emotions,
            title: "I feel scared",
            tamilTitle: "எனக்கு பயமாக உள்ளது",
            illustration: .family,
            imageAssetName: "emotion_4"
        ),
        CommunicationCard(
            id: "emotion_5",
            category: .emotions,
            title: "I feel calm now",
            tamilTitle: "நான் இப்போது நிம்மதியாக உள்ளேன்",
            illustration: .sparkle,
            imageAssetName: "emotion_5"
        ),
        CommunicationCard(
            id: "emotion_6",
            category: .emotions,
            title: "I love you",
            tamilTitle: "நான் உங்களை நேசிக்கிறேன்",
            illustration: .heart,
            imageAssetName: "emotion_6"
        ),

        // REST
        CommunicationCard(
            id: "rest_1",
            category: .rest,
            title: "I am tired",
            tamilTitle: "எனக்குச் சோர்வாக உள்ளது",
            illustration: .rest,
            imageAssetName: "rest_1"
        ),
        CommunicationCard(
            id: "rest_2",
            category: .rest,
            title: "I want to sleep",
            tamilTitle: "நான் தூங்க விரும்புகிறேன்",
            illustration: .rest,
            imageAssetName: "rest_2"
        ),
        CommunicationCard(
            id: "rest_3",
            category: .rest,
            title: "Please turn off the light",
            tamilTitle: "தயவுசெய்து விளக்கை அணையுங்கள்",
            illustration: .rest,
            imageAssetName: "rest_3"
        ),
        CommunicationCard(
            id: "rest_4",
            category: .rest,
            title: "I need quiet, please",
            tamilTitle: "தயவுசெய்து அமைதியாக இருங்கள்",
            illustration: .sparkle,
            imageAssetName: "rest_4"
        ),
        CommunicationCard(
            id: "rest_5",
            category: .rest,
            title: "Please adjust my pillow",
            tamilTitle: "தயவுசெய்து என் தலையணையைச் சரிசெய்யுங்கள்",
            illustration: .rest,
            imageAssetName: "rest_5"
        ),
        CommunicationCard(
            id: "rest_6",
            category: .rest,
            title: "Please give me a blanket",
            tamilTitle: "தயவுசெய்து எனக்கு ஒரு போர்வை கொடுங்கள்",
            illustration: .warmth,
            imageAssetName: "rest_6"
        ),

        // DAILY NEEDS
        CommunicationCard(
            id: "daily_1",
            category: .dailyNeeds,
            title: "I feel too cold",
            tamilTitle: "எனக்கு மிகவும் குளிர்கிறது",
            illustration: .warmth,
            imageAssetName: "daily_1"
        ),
        CommunicationCard(
            id: "daily_2",
            category: .dailyNeeds,
            title: "I feel too hot",
            tamilTitle: "எனக்கு மிகவும் வெப்பமாக உள்ளது",
            illustration: .warmth,
            imageAssetName: "daily_2"
        ),
        CommunicationCard(
            id: "daily_3",
            category: .dailyNeeds,
            title: "Please help me sit up",
            tamilTitle: "தயவுசெய்து என்னை உட்கார உதவுங்கள்",
            illustration: .dailyNeeds,
            imageAssetName: "daily_3"
        ),
        CommunicationCard(
            id: "daily_4",
            category: .dailyNeeds,
            title: "I want to go outside",
            tamilTitle: "நான் வெளியே செல்ல விரும்புகிறேன்",
            illustration: .sparkle,
            imageAssetName: "daily_4"
        ),
        CommunicationCard(
            id: "daily_5",
            category: .dailyNeeds,
            title: "Please play soft music",
            tamilTitle: "தயவுசெய்து மென்மையான இசை போடுங்கள்",
            illustration: .speech,
            imageAssetName: "daily_5"
        ),
        CommunicationCard(
            id: "daily_6",
            category: .dailyNeeds,
            title: "Please pass my glasses",
            tamilTitle: "தயவுசெய்து என் கண்ணாடியைக் கொடுங்கள்",
            illustration: .dailyNeeds,
            imageAssetName: "daily_6"
        )
    ]

    // Quick phrase card IDs shown right on the Home screen
    static let quickPhraseIDs: [String] = [
        "water_1", "food_1", "help_1", "pain_1", "rest_1", "emotion_2"
    ]

    // Urgent one-tap cards inside the Emergency Help sheet
    static let emergencyCardIDs: [String] = [
        "help_1", "help_2", "pain_1", "help_4", "help_3"
    ]

    // MARK: Core Words for Visual Sentence Builder
    // Every word speaks the exact label shown on it.
    static let coreBuilderTokens: [SentenceToken] = [
        SentenceToken(id: "core_i", label: "I", tamilLabel: "நான்", illustration: .family, category: .dailyNeeds),
        SentenceToken(id: "core_you", label: "You", tamilLabel: "நீங்கள்", illustration: .family, category: .dailyNeeds),
        SentenceToken(id: "core_want", label: "Want", tamilLabel: "வேண்டும்", illustration: .heart, category: .emotions),
        SentenceToken(id: "core_need", label: "Need", tamilLabel: "தேவை", illustration: .help, category: .help),
        SentenceToken(id: "core_please", label: "Please", tamilLabel: "தயவுசெய்து", illustration: .sparkle, category: .emotions),
        SentenceToken(id: "core_more", label: "More", tamilLabel: "இன்னும்", illustration: .dailyNeeds, category: .dailyNeeds),
        SentenceToken(id: "core_now", label: "Now", tamilLabel: "இப்போது", illustration: .sparkle, category: .help),
        SentenceToken(id: "core_later", label: "Later", tamilLabel: "பிறகு", illustration: .rest, category: .rest),
        SentenceToken(id: "core_yes", label: "Yes", tamilLabel: "ஆம்", illustration: .emotions, category: .emotions),
        SentenceToken(id: "core_no", label: "No", tamilLabel: "இல்லை", illustration: .pain, category: .emotions),
        SentenceToken(id: "core_stop", label: "Stop", tamilLabel: "நிறுத்து", illustration: .help, category: .help),
        SentenceToken(id: "core_go", label: "Go to", tamilLabel: "செல்ல", illustration: .dailyNeeds, category: .dailyNeeds),
        SentenceToken(id: "core_water", label: "Water", tamilLabel: "தண்ணீர்", illustration: .water, category: .water, imageAssetName: "water_5"),
        SentenceToken(id: "core_food", label: "Food", tamilLabel: "உணவு", illustration: .food, category: .food, imageAssetName: "food_2"),
        SentenceToken(id: "core_restroom", label: "Restroom", tamilLabel: "கழிப்பறை", illustration: .restroom, category: .restroom, imageAssetName: "restroom_1"),
        SentenceToken(id: "core_help", label: "Help", tamilLabel: "உதவி", illustration: .help, category: .help, imageAssetName: "help_1"),
        SentenceToken(id: "core_medicine", label: "Medicine", tamilLabel: "மருந்து", illustration: .medicine, category: .pain, imageAssetName: "pain_5"),
        SentenceToken(id: "core_sleep", label: "Sleep", tamilLabel: "தூக்கம்", illustration: .rest, category: .rest, imageAssetName: "rest_2"),
        SentenceToken(id: "core_cold", label: "Cold", tamilLabel: "குளிர்", illustration: .warmth, category: .dailyNeeds, imageAssetName: "daily_1"),
        SentenceToken(id: "core_hot", label: "Hot", tamilLabel: "சூடு", illustration: .warmth, category: .dailyNeeds, imageAssetName: "daily_2"),
        SentenceToken(id: "core_thankyou", label: "Thank you", tamilLabel: "நன்றி", illustration: .heart, category: .emotions, imageAssetName: "emotion_2"),
        SentenceToken(id: "core_sorry", label: "Sorry", tamilLabel: "மன்னிக்கவும்", illustration: .emotions, category: .emotions),
        SentenceToken(id: "core_feel", label: "I feel", tamilLabel: "எனக்கு", illustration: .emotions, category: .emotions, imageAssetName: "emotion_1"),
        SentenceToken(id: "core_call", label: "Call family", tamilLabel: "குடும்பத்தை அழை", illustration: .family, category: .help, imageAssetName: "help_3")
    ]

    // Quick starter sentence templates for one-tap building
    static let sentenceTemplates: [(title: String, tamilTitle: String, tokenIDs: [String])] = [
        ("I want water", "நான் வேண்டும் தண்ணீர்", ["core_i", "core_want", "core_water"]),
        ("I need help now", "நான் தேவை உதவி இப்போது", ["core_i", "core_need", "core_help", "core_now"]),
        ("I want food please", "நான் வேண்டும் உணவு தயவுசெய்து", ["core_i", "core_want", "core_food", "core_please"]),
        ("I need medicine", "நான் தேவை மருந்து", ["core_i", "core_need", "core_medicine"])
    ]
}
