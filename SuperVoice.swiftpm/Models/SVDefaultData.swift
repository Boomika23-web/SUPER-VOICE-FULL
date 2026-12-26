import SwiftUI

// MARK: - Offline Bilingual Communication Content
// 8 main categories, 48 everyday AAC phrases (English + Tamil Unicode),
// quick phrases, emergency phrases, and sentence-builder core vocabulary.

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
    static let defaultCards: [CommunicationCard] = [
        // WATER
        CommunicationCard(
            id: "water_1",
            category: .water,
            title: "I need water",
            tamilTitle: "எனக்குத் தண்ணீர் வேண்டும்",
            spokenSentence: "I need water, please.",
            tamilSentence: "எனக்குத் தண்ணீர் வேண்டும், தயவுசெய்து.",
            illustration: .water
        ),
        CommunicationCard(
            id: "water_2",
            category: .water,
            title: "I am thirsty",
            tamilTitle: "எனக்குத் தாகமாக உள்ளது",
            spokenSentence: "I am thirsty.",
            tamilSentence: "எனக்குத் தாகமாக உள்ளது.",
            illustration: .water
        ),
        CommunicationCard(
            id: "water_3",
            category: .water,
            title: "Cold water, please",
            tamilTitle: "குளிர்ந்த தண்ணீர் வேண்டும்",
            spokenSentence: "Please give me cold water.",
            tamilSentence: "தயவுசெய்து குளிர்ந்த தண்ணீர் கொடுங்கள்.",
            illustration: .water
        ),
        CommunicationCard(
            id: "water_4",
            category: .water,
            title: "Warm water, please",
            tamilTitle: "வெதுவெதுப்பான தண்ணீர்",
            spokenSentence: "Please give me warm water.",
            tamilSentence: "தயவுசெய்து வெதுவெதுப்பான தண்ணீர் கொடுங்கள்.",
            illustration: .warmth
        ),
        CommunicationCard(
            id: "water_5",
            category: .water,
            title: "More water",
            tamilTitle: "இன்னும் தண்ணீர் வேண்டும்",
            spokenSentence: "I would like some more water.",
            tamilSentence: "எனக்கு இன்னும் சிறிது தண்ணீர் வேண்டும்.",
            illustration: .water
        ),
        CommunicationCard(
            id: "water_6",
            category: .water,
            title: "I want juice or tea",
            tamilTitle: "பழச்சாறு அல்லது தேநீர்",
            spokenSentence: "I would like some juice or tea.",
            tamilSentence: "எனக்குப் பழச்சாறு அல்லது தேநீர் வேண்டும்.",
            illustration: .sparkle
        ),

        // FOOD
        CommunicationCard(
            id: "food_1",
            category: .food,
            title: "I am hungry",
            tamilTitle: "எனக்குப் பசிக்கிறது",
            spokenSentence: "I am hungry.",
            tamilSentence: "எனக்குப் பசிக்கிறது.",
            illustration: .food
        ),
        CommunicationCard(
            id: "food_2",
            category: .food,
            title: "I want food",
            tamilTitle: "எனக்கு உணவு வேண்டும்",
            spokenSentence: "I want something to eat.",
            tamilSentence: "எனக்குச் சாப்பிட ஏதாவது வேண்டும்.",
            illustration: .food
        ),
        CommunicationCard(
            id: "food_3",
            category: .food,
            title: "I want a snack",
            tamilTitle: "சிற்றுண்டி வேண்டும்",
            spokenSentence: "I would like a small snack.",
            tamilSentence: "எனக்குச் சிறிய சிற்றுண்டி வேண்டும்.",
            illustration: .sparkle
        ),
        CommunicationCard(
            id: "food_4",
            category: .food,
            title: "Please feed me",
            tamilTitle: "உணவு ஊட்டி விடுங்கள்",
            spokenSentence: "Please help me eat.",
            tamilSentence: "தயவுசெய்து எனக்குச் சாப்பிட உதவுங்கள்.",
            illustration: .family
        ),
        CommunicationCard(
            id: "food_5",
            category: .food,
            title: "Food is too hot",
            tamilTitle: "உணவு மிகவும் சூடாக உள்ளது",
            spokenSentence: "The food is too hot right now.",
            tamilSentence: "உணவு இப்போது மிகவும் சூடாக உள்ளது.",
            illustration: .warmth
        ),
        CommunicationCard(
            id: "food_6",
            category: .food,
            title: "I am full, thank you",
            tamilTitle: "வயிறு நிரம்பிவிட்டது, நன்றி",
            spokenSentence: "I am full now. Thank you.",
            tamilSentence: "எனக்குப் போதுமானது. நன்றி.",
            illustration: .heart
        ),

        // RESTROOM
        CommunicationCard(
            id: "restroom_1",
            category: .restroom,
            title: "I need the restroom",
            tamilTitle: "கழிப்பறை செல்ல வேண்டும்",
            spokenSentence: "I need to use the restroom.",
            tamilSentence: "எனக்குக் கழிப்பறை செல்ல வேண்டும்.",
            illustration: .restroom
        ),
        CommunicationCard(
            id: "restroom_2",
            category: .restroom,
            title: "Help me walk there",
            tamilTitle: "அங்கே செல்ல உதவுங்கள்",
            spokenSentence: "Please help me get to the restroom.",
            tamilSentence: "கழிப்பறை செல்ல தயவுசெய்து எனக்கு உதவுங்கள்.",
            illustration: .help
        ),
        CommunicationCard(
            id: "restroom_3",
            category: .restroom,
            title: "Wash my hands",
            tamilTitle: "கைகளைக் கழுவ வேண்டும்",
            spokenSentence: "I want to wash my hands.",
            tamilSentence: "நான் என் கைகளைக் கழுவ வேண்டும்.",
            illustration: .water
        ),
        CommunicationCard(
            id: "restroom_4",
            category: .restroom,
            title: "I need tissue",
            tamilTitle: "டிஷ்யூ காகிதம் வேண்டும்",
            spokenSentence: "Please give me some tissue.",
            tamilSentence: "தயவுசெய்து டிஷ்யூ காகிதம் கொடுங்கள்.",
            illustration: .restroom
        ),
        CommunicationCard(
            id: "restroom_5",
            category: .restroom,
            title: "Brush my teeth",
            tamilTitle: "பல் துலக்க வேண்டும்",
            spokenSentence: "I want to brush my teeth.",
            tamilSentence: "நான் பல் துலக்க வேண்டும்.",
            illustration: .sparkle
        ),
        CommunicationCard(
            id: "restroom_6",
            category: .restroom,
            title: "Need a towel",
            tamilTitle: "துண்டு வேண்டும்",
            spokenSentence: "Please pass me a clean towel.",
            tamilSentence: "தயவுசெய்து ஒரு சுத்தமான துண்டு கொடுங்கள்.",
            illustration: .dailyNeeds
        ),

        // HELP
        CommunicationCard(
            id: "help_1",
            category: .help,
            title: "Please help me",
            tamilTitle: "தயவுசெய்து உதவுங்கள்",
            spokenSentence: "Please help me.",
            tamilSentence: "தயவுசெய்து எனக்கு உதவுங்கள்.",
            illustration: .help
        ),
        CommunicationCard(
            id: "help_2",
            category: .help,
            title: "Come here quickly",
            tamilTitle: "விரைவாக இங்கே வாருங்கள்",
            spokenSentence: "Please come here right away.",
            tamilSentence: "தயவுசெய்து உடனே இங்கே வாருங்கள்.",
            illustration: .help
        ),
        CommunicationCard(
            id: "help_3",
            category: .help,
            title: "Call my family",
            tamilTitle: "குடும்பத்தை அழையுங்கள்",
            spokenSentence: "Please call my family.",
            tamilSentence: "தயவுசெய்து என் குடும்பத்தினரை அழையுங்கள்.",
            illustration: .family
        ),
        CommunicationCard(
            id: "help_4",
            category: .help,
            title: "Call the doctor",
            tamilTitle: "மருத்துவரை அழையுங்கள்",
            spokenSentence: "Please call a doctor or nurse.",
            tamilSentence: "தயவுசெய்து மருத்துவரை அல்லது செவிலியரை அழையுங்கள்.",
            illustration: .medicine
        ),
        CommunicationCard(
            id: "help_5",
            category: .help,
            title: "Repeat that please",
            tamilTitle: "மீண்டும் சொல்லுங்கள்",
            spokenSentence: "Please say that again slowly.",
            tamilSentence: "தயவுசெய்து அதை மெதுவாக மீண்டும் சொல்லுங்கள்.",
            illustration: .speech
        ),
        CommunicationCard(
            id: "help_6",
            category: .help,
            title: "Wait a moment",
            tamilTitle: "சிறிது காத்திருங்கள்",
            spokenSentence: "Please wait a moment.",
            tamilSentence: "தயவுசெய்து ஒரு நிமிடம் காத்திருங்கள்.",
            illustration: .dailyNeeds
        ),

        // PAIN
        CommunicationCard(
            id: "pain_1",
            category: .pain,
            title: "I am in pain",
            tamilTitle: "எனக்கு வலிக்கிறது",
            spokenSentence: "I am in pain right now.",
            tamilSentence: "எனக்கு இப்போது வலிக்கிறது.",
            illustration: .pain
        ),
        CommunicationCard(
            id: "pain_2",
            category: .pain,
            title: "I don't feel well",
            tamilTitle: "உடல்நிலை சரியில்லை",
            spokenSentence: "I do not feel well.",
            tamilSentence: "எனக்கு உடல்நிலை சரியில்லை.",
            illustration: .pain
        ),
        CommunicationCard(
            id: "pain_3",
            category: .pain,
            title: "My head hurts",
            tamilTitle: "தலை வலிக்கிறது",
            spokenSentence: "I have a headache.",
            tamilSentence: "எனக்குத் தலை வலிக்கிறது.",
            illustration: .pain
        ),
        CommunicationCard(
            id: "pain_4",
            category: .pain,
            title: "My stomach hurts",
            tamilTitle: "வயிறு வலிக்கிறது",
            spokenSentence: "My stomach hurts.",
            tamilSentence: "எனக்கு வயிறு வலிக்கிறது.",
            illustration: .pain
        ),
        CommunicationCard(
            id: "pain_5",
            category: .pain,
            title: "I need medicine",
            tamilTitle: "மருந்து வேண்டும்",
            spokenSentence: "I need my medicine, please.",
            tamilSentence: "எனக்கு என் மருந்து வேண்டும்.",
            illustration: .medicine
        ),
        CommunicationCard(
            id: "pain_6",
            category: .pain,
            title: "I feel dizzy",
            tamilTitle: "தலை சுற்றுகிறது",
            spokenSentence: "I feel dizzy. Please stay with me.",
            tamilSentence: "எனக்குத் தலை சுற்றுகிறது. அருகில் இருங்கள்.",
            illustration: .help
        ),

        // EMOTIONS
        CommunicationCard(
            id: "emotion_1",
            category: .emotions,
            title: "I am happy",
            tamilTitle: "நான் மகிழ்ச்சியாக உள்ளேன்",
            spokenSentence: "I am feeling happy.",
            tamilSentence: "நான் மகிழ்ச்சியாக இருக்கிறேன்.",
            illustration: .emotions
        ),
        CommunicationCard(
            id: "emotion_2",
            category: .emotions,
            title: "Thank you very much",
            tamilTitle: "மிக்க நன்றி",
            spokenSentence: "Thank you very much.",
            tamilSentence: "மிக்க நன்றி.",
            illustration: .heart
        ),
        CommunicationCard(
            id: "emotion_3",
            category: .emotions,
            title: "I feel sad",
            tamilTitle: "எனக்கு வருத்தமாக உள்ளது",
            spokenSentence: "I am feeling sad right now.",
            tamilSentence: "எனக்கு இப்போது வருத்தமாக உள்ளது.",
            illustration: .emotions
        ),
        CommunicationCard(
            id: "emotion_4",
            category: .emotions,
            title: "I am scared",
            tamilTitle: "எனக்கு பயமாக உள்ளது",
            spokenSentence: "I feel scared. Please stay close.",
            tamilSentence: "எனக்கு பயமாக உள்ளது. தயவுசெய்து அருகில் இருங்கள்.",
            illustration: .family
        ),
        CommunicationCard(
            id: "emotion_5",
            category: .emotions,
            title: "I feel calm now",
            tamilTitle: "இப்போது நிம்மதியாக உள்ளது",
            spokenSentence: "I feel calm and comfortable now.",
            tamilSentence: "நான் இப்போது அமைதியாகவும் நிம்மதியாகவும் இருக்கிறேன்.",
            illustration: .sparkle
        ),
        CommunicationCard(
            id: "emotion_6",
            category: .emotions,
            title: "I love you",
            tamilTitle: "நான் உங்களை நேசிக்கிறேன்",
            spokenSentence: "I love you.",
            tamilSentence: "நான் உங்களை நேசிக்கிறேன்.",
            illustration: .heart
        ),

        // REST
        CommunicationCard(
            id: "rest_1",
            category: .rest,
            title: "I am tired",
            tamilTitle: "எனக்குச் சோர்வாக உள்ளது",
            spokenSentence: "I am feeling very tired.",
            tamilSentence: "எனக்கு மிகவும் சோர்வாக உள்ளது.",
            illustration: .rest
        ),
        CommunicationCard(
            id: "rest_2",
            category: .rest,
            title: "I want to sleep",
            tamilTitle: "தூங்க விரும்புகிறேன்",
            spokenSentence: "I want to go to sleep.",
            tamilSentence: "நான் தூங்க விரும்புகிறேன்.",
            illustration: .rest
        ),
        CommunicationCard(
            id: "rest_3",
            category: .rest,
            title: "Turn off the light",
            tamilTitle: "விளக்கை அணையுங்கள்",
            spokenSentence: "Please turn off the light.",
            tamilSentence: "தயவுசெய்து விளக்கை அணையுங்கள்.",
            illustration: .rest
        ),
        CommunicationCard(
            id: "rest_4",
            category: .rest,
            title: "I need quiet",
            tamilTitle: "அமைதி வேண்டும்",
            spokenSentence: "Please keep it quiet for a while.",
            tamilSentence: "சிறிது நேரம் அமைதியாக இருக்க முடியுமா?",
            illustration: .sparkle
        ),
        CommunicationCard(
            id: "rest_5",
            category: .rest,
            title: "Adjust my pillow",
            tamilTitle: "தலையணையைச் சரிசெய்யுங்கள்",
            spokenSentence: "Please adjust my pillow.",
            tamilSentence: "தயவுசெய்து என் தலையணையைச் சரிசெய்யுங்கள்.",
            illustration: .rest
        ),
        CommunicationCard(
            id: "rest_6",
            category: .rest,
            title: "I need a blanket",
            tamilTitle: "போர்வை வேண்டும்",
            spokenSentence: "Please give me a blanket.",
            tamilSentence: "தயவுசெய்து எனக்கு ஒரு போர்வை கொடுங்கள்.",
            illustration: .warmth
        ),

        // DAILY NEEDS
        CommunicationCard(
            id: "daily_1",
            category: .dailyNeeds,
            title: "I feel too cold",
            tamilTitle: "மிகவும் குளிர்கிறது",
            spokenSentence: "I am feeling too cold.",
            tamilSentence: "எனக்கு மிகவும் குளிர்கிறது.",
            illustration: .warmth
        ),
        CommunicationCard(
            id: "daily_2",
            category: .dailyNeeds,
            title: "I feel too hot",
            tamilTitle: "மிகவும் வெப்பமாக உள்ளது",
            spokenSentence: "I am feeling too hot.",
            tamilSentence: "எனக்கு மிகவும் வெப்பமாக உள்ளது.",
            illustration: .warmth
        ),
        CommunicationCard(
            id: "daily_3",
            category: .dailyNeeds,
            title: "Please sit me up",
            tamilTitle: "என்னை உட்கார வையுங்கள்",
            spokenSentence: "Please help me sit up.",
            tamilSentence: "தயவுசெய்து என்னை உட்கார உதவுங்கள்.",
            illustration: .dailyNeeds
        ),
        CommunicationCard(
            id: "daily_4",
            category: .dailyNeeds,
            title: "Go outside",
            tamilTitle: "வெளியே செல்ல வேண்டும்",
            spokenSentence: "I would like to go outside for fresh air.",
            tamilSentence: "தூய காற்றுக்காக வெளியே செல்ல விரும்புகிறேன்.",
            illustration: .sparkle
        ),
        CommunicationCard(
            id: "daily_5",
            category: .dailyNeeds,
            title: "Play soft music",
            tamilTitle: "மென்மையான இசை போடுங்கள்",
            spokenSentence: "Please play some calm music.",
            tamilSentence: "தயவுசெய்து மென்மையான இசை போடுங்கள்.",
            illustration: .speech
        ),
        CommunicationCard(
            id: "daily_6",
            category: .dailyNeeds,
            title: "Pass my glasses / phone",
            tamilTitle: "கண்ணாடி / தொலைபேசி",
            spokenSentence: "Please pass me my glasses or phone.",
            tamilSentence: "தயவுசெய்து என் கண்ணாடி அல்லது தொலைபேசியைக் கொடுங்கள்.",
            illustration: .dailyNeeds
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
    static let coreBuilderTokens: [SentenceToken] = [
        SentenceToken(id: "core_i", label: "I", tamilLabel: "நான்", spokenWord: "I", tamilWord: "நான்", illustration: .family, category: .dailyNeeds),
        SentenceToken(id: "core_you", label: "You", tamilLabel: "நீங்கள்", spokenWord: "you", tamilWord: "நீங்கள்", illustration: .family, category: .dailyNeeds),
        SentenceToken(id: "core_want", label: "Want", tamilLabel: "வேண்டும்", spokenWord: "want", tamilWord: "வேண்டும்", illustration: .heart, category: .emotions),
        SentenceToken(id: "core_need", label: "Need", tamilLabel: "தேவை", spokenWord: "need", tamilWord: "தேவை", illustration: .help, category: .help),
        SentenceToken(id: "core_please", label: "Please", tamilLabel: "தயவுசெய்து", spokenWord: "please", tamilWord: "தயவுசெய்து", illustration: .sparkle, category: .emotions),
        SentenceToken(id: "core_more", label: "More", tamilLabel: "இன்னும்", spokenWord: "more", tamilWord: "இன்னும்", illustration: .dailyNeeds, category: .dailyNeeds),
        SentenceToken(id: "core_now", label: "Now", tamilLabel: "இப்போது", spokenWord: "now", tamilWord: "இப்போது", illustration: .sparkle, category: .help),
        SentenceToken(id: "core_later", label: "Later", tamilLabel: "பிறகு", spokenWord: "later", tamilWord: "பிறகு", illustration: .rest, category: .rest),
        SentenceToken(id: "core_yes", label: "Yes", tamilLabel: "ஆம்", spokenWord: "yes", tamilWord: "ஆம்", illustration: .emotions, category: .emotions),
        SentenceToken(id: "core_no", label: "No", tamilLabel: "இல்லை", spokenWord: "no", tamilWord: "இல்லை", illustration: .pain, category: .emotions),
        SentenceToken(id: "core_stop", label: "Stop", tamilLabel: "நிறுத்து", spokenWord: "stop", tamilWord: "நிறுத்து", illustration: .help, category: .help),
        SentenceToken(id: "core_go", label: "Go to", tamilLabel: "செல்ல", spokenWord: "to go to", tamilWord: "செல்ல", illustration: .dailyNeeds, category: .dailyNeeds),
        SentenceToken(id: "core_water", label: "Water", tamilLabel: "தண்ணீர்", spokenWord: "water", tamilWord: "தண்ணீர்", illustration: .water, category: .water),
        SentenceToken(id: "core_food", label: "Food", tamilLabel: "உணவு", spokenWord: "food", tamilWord: "உணவு", illustration: .food, category: .food),
        SentenceToken(id: "core_restroom", label: "Restroom", tamilLabel: "கழிப்பறை", spokenWord: "the restroom", tamilWord: "கழிப்பறை", illustration: .restroom, category: .restroom),
        SentenceToken(id: "core_help", label: "Help", tamilLabel: "உதவி", spokenWord: "help", tamilWord: "உதவி", illustration: .help, category: .help),
        SentenceToken(id: "core_medicine", label: "Medicine", tamilLabel: "மருந்து", spokenWord: "medicine", tamilWord: "மருந்து", illustration: .medicine, category: .pain),
        SentenceToken(id: "core_sleep", label: "Sleep", tamilLabel: "தூக்கம்", spokenWord: "sleep", tamilWord: "தூக்கம்", illustration: .rest, category: .rest),
        SentenceToken(id: "core_cold", label: "Cold", tamilLabel: "குளிர்", spokenWord: "cold", tamilWord: "குளிர்", illustration: .warmth, category: .dailyNeeds),
        SentenceToken(id: "core_hot", label: "Hot", tamilLabel: "சூடு", spokenWord: "hot", tamilWord: "சூடு", illustration: .warmth, category: .dailyNeeds),
        SentenceToken(id: "core_thankyou", label: "Thank you", tamilLabel: "நன்றி", spokenWord: "thank you", tamilWord: "நன்றி", illustration: .heart, category: .emotions),
        SentenceToken(id: "core_sorry", label: "Sorry", tamilLabel: "மன்னிக்கவும்", spokenWord: "sorry", tamilWord: "மன்னிக்கவும்", illustration: .emotions, category: .emotions),
        SentenceToken(id: "core_feel", label: "I feel", tamilLabel: "நான் உணர்கிறேன்", spokenWord: "I feel", tamilWord: "எனக்கு உள்ளது", illustration: .emotions, category: .emotions),
        SentenceToken(id: "core_call", label: "Call family", tamilLabel: "குடும்பத்தை அழை", spokenWord: "to call my family", tamilWord: "குடும்பத்தை அழைக்க", illustration: .family, category: .help)
    ]

    // Quick starter sentence templates for one-tap building
    static let sentenceTemplates: [(title: String, tamilTitle: String, tokenIDs: [String])] = [
        ("I want water", "எனக்குத் தண்ணீர் வேண்டும்", ["core_i", "core_want", "core_water"]),
        ("I need help now", "இப்போது உதவி தேவை", ["core_i", "core_need", "core_help", "core_now"]),
        ("I want food please", "உணவு வேண்டும்", ["core_i", "core_want", "core_food", "core_please"]),
        ("I need medicine", "மருந்து தேவை", ["core_i", "core_need", "core_medicine"])
    ]
}
