# SUPER VOICE

**An Intelligent, Offline-First Picture-Based Communication (AAC) App for Apple Swift Playgrounds**

SUPER VOICE helps people with speech difficulties communicate everyday needs quickly, clearly, and independently using custom vector illustrations, bilingual English & Tamil text, sentence building, and native Apple text-to-speech (`AVSpeechSynthesizer`).

---

## Key Features

- **Premium Responsive Home Screen** — Clean iPad & iPhone layout with custom vector branding, Light & Dark Mode, quick-access phrases, saved favourites, recently spoken history, and a prominent Emergency Help button.
- **8 Illustrated Communication Categories** — *Water*, *Food*, *Restroom*, *Help*, *Pain*, *Emotions*, *Rest*, and *Daily Needs* — each with custom multi-layered SwiftUI vector artwork (no emojis, razor-sharp at any Retina scale).
- **48 Built-in Bilingual Phrases** — Practical everyday communication cards in **English** and **Tamil Unicode** (6 per category) with search, favourites, and one-tap speech.
- **Native Text-to-Speech (`AVSpeechSynthesizer`)** — Speak, replay, stop, live animated speech indicator, adjustable speed (`Slow`, `Clear`, `Normal`, `Fast`), pitch control, and voice picker.
- **English & Tamil Voice Support** — Automatic voice detection with graceful fallback and clear instructions if a Tamil voice is not yet downloaded on the iPad.
- **Visual Sentence Builder** — Combine core words, phrases, favourites, and custom cards (e.g. `I + Want + Water`), reorder tokens left/right, remove tokens, apply quick starters, and speak/replay/clear.
- **Custom Communication Cards & Photos** — Create, edit, and delete custom cards with optional Tamil text, 14 built-in vector illustrations, or local photos imported via `PhotosUI` (`PhotosPicker`).
- **Offline Local Storage** — Custom cards, favourites, recent history, settings, and imported photos persist locally using `UserDefaults` (JSON) and `Documents/SuperVoiceCardPhotos/`. Zero internet required, zero accounts, zero paid APIs.
- **Accessibility** — Large touch targets, VoiceOver labels/hints, adjustable text size (`Standard`, `Large`, `Extra Large`), High Contrast Card Borders toggle, Reduce Motion support, and non-color-only visual cues.

---

## Project Structure

```text
SUPER-VOICE-FULL/
├── README.md
├── .gitignore
└── SuperVoice.swiftpm/
    ├── Package.swift                           # Swift Playgrounds App package manifest
    ├── MyApp.swift                             # @main app entry point
    ├── ContentView.swift                       # Root shell, floating dock, speaking banner & emergency modal
    ├── Theme/
    │   └── SVTheme.swift                       # Adaptive palette, gradients, accessibility borders, haptics
    ├── Models/
    │   ├── SVModels.swift                      # Data models (Language, Category, Card, Token, Settings)
    │   └── SVDefaultData.swift                 # 8 categories, 48 bilingual phrases, 24 core sentence words
    ├── Services/
    │   ├── SpeechService.swift                 # AVSpeechSynthesizer engine (EN/TA, speed, pitch, replay/stop)
    │   └── AppStore.swift                      # Offline persistence & local photo storage
    ├── Components/
    │   ├── CategoryIllustrationView.swift      # Brand logo + 14 custom SwiftUI vector illustrations
    │   ├── SpeakingBannerView.swift            # Live animated speech bar (Replay / Stop / Dismiss)
    │   └── CardViewComponents.swift            # Reusable cards, quick phrases, language pill & Emergency sheet
    └── Views/
        ├── HomeView.swift                      # Main home dashboard
        ├── CategoryDetailView.swift            # Communication cards browser & search
        ├── SentenceBuilderView.swift           # Visual sentence builder
        ├── CustomCardsView.swift               # Custom cards CRUD, PhotosPicker & favourites studio
        └── SettingsView.swift                  # Language, speech speed, voices, accessibility & reset
```

---

## How to Open on iPad in Apple Swift Playgrounds

### Requirements
- iPad running **iPadOS 16.0 or later**
- **Apple Swift Playgrounds 4.3 or later** (free from the App Store)

### Option A — Transfer via Files / iCloud Drive / OneDrive / ZIP
1. Compress the `SUPER-VOICE-FULL` folder into a `.zip` file (or copy the `SuperVoice.swiftpm` folder directly to iCloud Drive / OneDrive).
2. On your iPad, open the **Files** app and extract the ZIP if compressed.
3. Locate `SuperVoice.swiftpm` inside `SUPER-VOICE-FULL`.
4. Tap **`SuperVoice.swiftpm`** — it opens directly in **Apple Swift Playgrounds** as a complete App project.
5. Tap the **Play** button (bottom-right) to run **SUPER VOICE**.

### Option B — Transfer via GitHub
1. Upload `SUPER-VOICE-FULL` to your GitHub repository.
2. On your iPad, open the repository in Safari, tap **Code → Download ZIP**.
3. Open the downloaded ZIP in the **Files** app and unzip it.
4. Tap `SuperVoice.swiftpm` inside `SUPER-VOICE-FULL` to open in Swift Playgrounds.

> **Note:** On Windows, Swift Playgrounds files are plain folders ending in `.swiftpm`. On iPadOS/macOS, the system automatically treats `SuperVoice.swiftpm` as a single Swift Playgrounds App package bundle.

---

## Enabling Natural Tamil Speech on iPad

SUPER VOICE uses Apple's native on-device `AVSpeechSynthesizer` (no paid APIs or internet needed at runtime). Voice availability depends on which voices are installed on your iPad:

1. Open iPad **Settings**
2. Go to **Accessibility → Spoken Content → Voices**
3. Select **Tamil**
4. Download a Tamil voice (Enhanced/Premium if available)
5. Return to **SUPER VOICE → Settings → Refresh Voices** (circular arrow icon)

If no Tamil voice is downloaded yet, SUPER VOICE displays a helpful notice and safely falls back without crashing.

---

## Important Note About Verification

This project was authored and statically audited on Windows, where Apple's `swiftc`/Xcode compiler is unavailable. **Compilation has not been executed on iOS/iPadOS yet** — please open `SuperVoice.swiftpm` in Apple Swift Playgrounds on your iPad and run it to verify the live build and test speech, PhotosPicker, and layout.

---

## Technical Stack

- **Language:** Swift 5.8+ (Swift 6 strict-concurrency friendly `@MainActor` services & `nonisolated` delegates)
- **UI Framework:** SwiftUI (iOS 16+)
- **Speech:** `AVFoundation` (`AVSpeechSynthesizer`, `AVAudioSession`)
- **Photos:** `PhotosUI` (`PhotosPicker` — optional local photo selection with graceful fallback)
- **Storage:** `UserDefaults` (JSON) + App `Documents` directory
- **Dependencies:** None (100% Apple built-in frameworks)
