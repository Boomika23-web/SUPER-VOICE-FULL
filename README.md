# SUPER VOICE

**An Offline-First Picture-Based Communication (AAC) App for Apple Swift Playgrounds**

SUPER VOICE helps people with speech difficulties communicate everyday needs clearly, respectfully, and independently using communication cards, realistic offline photos, worldwide Apple system voices, sentence building, and custom **Type & Speak** text-to-speech (`AVSpeechSynthesizer`).

---

## Key Features

- **Worldwide Language Support (`AVSpeechSynthesisVoice`)** — Dynamically discovers every language and voice installed on the user's iPad or iPhone (no longer restricted to English and Tamil). Built-in communication card phrases are translated in **English** and **Tamil**, while other installed languages use their native system voice for **Type & Speak** and custom cards. Displays an honest notice and installation steps whenever a language or voice is not yet downloaded on the device.
- **Multiple Voice Options & Per-Voice Preview** — Browse all installed voices for the selected language, filter by **All / Female / Male** (when gender metadata is provided by Apple), view voice quality (`Standard`, `Enhanced`, `Premium`), adjust **Speech Speed** (`Slow`, `Clear`, `Normal`, `Fast`) and **Voice Pitch** (`Low`, `Normal`, `High` slider via `pitchMultiplier`), tap **Preview** next to any voice before selecting it, and save preferences per language offline.
- **Type & Speak (Custom Unicode Text)** — Dedicated tab with a large text input box, **Speak**, **Stop**, and **Replay** buttons, full Unicode support (Tamil, Hindi, Arabic, Chinese, Japanese, Korean, Latin, etc.), inline language/voice switcher, and saved offline recent typed phrases.
- **8 Communication Categories & 48 Exact-Match Phrases** — *Water*, *Food*, *Restroom*, *Help*, *Pain*, *Emotions*, *Rest*, and *Daily Needs* (6 cards per category). Every built-in card speaks **exactly** the phrase displayed on it (including natural, respectful phrasing such as *"Please feed me"*).
- **Local Realistic Photo Assets (`Assets.xcassets`)** — Bundled offline JPEG photos (`512×512`) inside `SuperVoice.swiftpm/Assets.xcassets/` for core cards across *Water*, *Food*, *Restroom*, and *Help*, with seamless offline vector artwork fallback for any card that does not yet have a photo asset. Adding more `<card_id>.imageset` folders requires zero code changes.
- **Visual Sentence Builder** — Combine core words, phrases, favourites, and custom cards, reorder left/right, remove tokens, apply quick starter templates, and speak/replay/clear.
- **Custom Communication Cards & Photos** — Create, edit, and delete custom cards with optional Tamil text, 14 built-in vector illustrations, or local photos imported via `PhotosUI` (`PhotosPicker`).
- **App-Wide Text Size Settings** — Four clear, saved text sizes (**Small**, **Medium**, **Large**, **Extra Large**) applied consistently across cards, headings, buttons, labels, and navigation chrome, with a live preview in Settings.
- **Accessibility & Offline Privacy** — Touch-friendly controls, VoiceOver labels/hints, visible speaking feedback with active voice name, High Contrast Card Borders toggle, Reduce Motion support, and 100% local on-device storage (`UserDefaults` + `Documents/SuperVoiceCardPhotos/`). No paid APIs, no internet required for core features.

---

## Project Structure

```text
SUPER-VOICE-FULL/
├── README.md
├── .gitignore
└── SuperVoice.swiftpm/
    ├── Package.swift                           # Swift Playgrounds App package manifest (iOS 16+)
    ├── MyApp.swift                             # @main app entry point
    ├── ContentView.swift                       # Root shell, 5-tab floating dock, speaking banner & emergency modal
    ├── Assets.xcassets/                        # Bundled offline realistic JPEG card images (13 imagesets, ~477 KB)
    ├── Theme/
    │   └── SVTheme.swift                       # Adaptive palette, gradients, accessibility borders, haptics
    ├── Models/
    │   ├── SVModels.swift                      # Worldwide SVLanguage, SVTextScale (4 sizes), cards, settings
    │   └── SVDefaultData.swift                 # 8 categories, 48 exact-match phrases, 24 core builder words
    ├── Services/
    │   ├── SpeechService.swift                 # Worldwide AVSpeechSynthesizer engine (voices, gender, preview, pitch)
    │   └── AppStore.swift                      # Offline persistence, typed history & local photo storage
    ├── Components/
    │   ├── CategoryIllustrationView.swift      # Brand logo, CardArtworkView (local photo/asset/vector) & 14 vectors
    │   ├── SpeakingBannerView.swift            # Live animated speech bar (voice name, Replay / Stop / Dismiss)
    │   └── CardViewComponents.swift            # Language pill, VoiceUnavailableNoticeCard, cards & Emergency sheet
    └── Views/
        ├── HomeView.swift                      # Main dashboard with quick actions (Builder, Type & Speak, Custom)
        ├── CategoryDetailView.swift            # Communication cards browser & search
        ├── SentenceBuilderView.swift           # Visual sentence builder
        ├── TypeAndSpeakView.swift              # Custom Unicode text-to-speech screen
        ├── LanguagePickerSheet.swift           # Searchable worldwide language & installed-voice status picker
        ├── CustomCardsView.swift               # Custom cards CRUD, PhotosPicker & favourites studio
        └── SettingsView.swift                  # Worldwide language, voice preview list, speed/pitch, text size & reset
```

---

## Realistic Photo Assets Status

Currently **13 realistic offline photos** are generated and bundled in `SuperVoice.swiftpm/Assets.xcassets/`:
- **Water:** `water_2` (thirsty), `water_3` (cold water with ice), `water_4` (warm water), `water_5` (pouring drinking water — also used for `water_1` and the Water category icon)
- **Food:** `food_2` (meal plate), `food_4` (please feed me), `food_5` (food is too hot)
- **Restroom:** `restroom_1` (accessible restroom door), `restroom_2` (help me to the restroom), `restroom_3` (wash my hands)
- **Help:** `help_1` (asking for assistance), `help_2` (come here quickly), `help_3` (call my family)

The remaining 34 unique card IDs fall back gracefully to clean offline vector illustrations so there are no blank or broken cards. To replace any remaining card with a real photograph, drop a square JPEG into `Assets.xcassets/<card_id>.imageset/` with a matching `Contents.json` — `CardArtworkView` will automatically display it offline.

---

## How to Open on iPad in Apple Swift Playgrounds

1. Copy or extract `SUPER-VOICE-FULL` onto your iPad (Files / iCloud Drive / OneDrive / GitHub ZIP).
2. Tap **`SuperVoice.swiftpm`** to open directly in **Apple Swift Playgrounds 4.3+** (iPadOS 16.0+).
3. Tap **Play** to run **SUPER VOICE**.

To install additional free Apple voices offline:
**iPad Settings → Accessibility → Spoken Content → Voices → [Language]** → download a voice → return to **SUPER VOICE → Settings → Refresh Voices**.

---

## Verification Note

This project was upgraded and statically audited on **Windows**, where Apple's `swiftc` / Xcode compiler is unavailable. Static checks verified 0 duplicate types, 0 stale references, balanced braces/parentheses/brackets across all 18 Swift files, valid `Assets.xcassets` manifests, exact-match phrases on all 48 built-in cards, proper `.environmentObject` sheet injections, and iOS 16+ API usage. **Live compilation and runtime testing on iPadOS / Xcode have NOT been performed yet** — please build and test in Apple Swift Playgrounds or Xcode before release.
