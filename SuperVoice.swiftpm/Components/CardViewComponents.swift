import SwiftUI

// MARK: - Reusable Communication UI Components

// MARK: Language Switcher Pill (Quick EN / தமிழ் + Worldwide Globe Picker)
struct LanguageSwitcherPill: View {
    @EnvironmentObject private var store: AppStore
    @EnvironmentObject private var speech: SpeechService
    @Environment(\.colorScheme) private var colorScheme

    @State private var showLanguagePicker = false

    var body: some View {
        let current = store.settings.language
        let scale = store.settings.textScale

        HStack(spacing: 4) {
            ForEach(SVLanguage.allQuickCases) { language in
                let isSelected = current.code == language.code
                Button {
                    SVHaptics.soft()
                    withAnimation(.spring(response: 0.30, dampingFraction: 0.74)) {
                        store.updateLanguage(language)
                    }
                } label: {
                    Text(language.shortLabel)
                        .font(.system(size: scale.chromeScaled(12), weight: .bold, design: .rounded))
                        .foregroundStyle(isSelected ? Color.white : SVTheme.secondaryText(for: colorScheme))
                        .padding(.horizontal, 11)
                        .padding(.vertical, 8)
                        .frame(minWidth: 42, minHeight: 38)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(SVTheme.brandGradient)
                                    .shadow(color: SVTheme.brandIndigo.opacity(0.28), radius: 6, x: 0, y: 3)
                            }
                        }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Switch language to \(language.fullName)")
                .accessibilityAddTraits(isSelected ? [.isSelected] : [])
            }

            // Show active non-EN/TA language pill directly when selected
            if !current.hasBuiltInCardTranslations {
                Text(current.shortLabel)
                    .font(.system(size: scale.chromeScaled(12), weight: .bold, design: .rounded))
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 8)
                    .frame(minWidth: 40, minHeight: 38)
                    .background(
                        Capsule()
                            .fill(SVTheme.brandGradient)
                    )
                    .accessibilityLabel("Current language: \(current.fullName)")
            }

            // Worldwide Language Picker button
            Button {
                SVHaptics.soft()
                showLanguagePicker = true
            } label: {
                Image(systemName: "globe")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(SVTheme.brandIndigo)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(SVTheme.brandIndigo.opacity(colorScheme == .dark ? 0.22 : 0.10)))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Choose from all installed languages")
        }
        .padding(4)
        .background(
            Capsule()
                .fill(SVTheme.cardSurface(for: colorScheme))
                .overlay(
                    Capsule()
                        .stroke(
                            SVTheme.cardBorder(for: colorScheme, highContrast: store.settings.highContrastBorders),
                            lineWidth: store.settings.highContrastBorders ? 1.6 : 1
                        )
                )
                .shadow(color: SVTheme.softShadow(for: colorScheme), radius: 10, x: 0, y: 4)
        )
        .sheet(isPresented: $showLanguagePicker) {
            LanguagePickerSheet()
                .environmentObject(store)
                .environmentObject(speech)
        }
    }
}

// MARK: Reusable Unavailable Language / Voice Notice Card
struct VoiceUnavailableNoticeCard: View {
    @EnvironmentObject private var store: AppStore
    @EnvironmentObject private var speech: SpeechService
    @Environment(\.colorScheme) private var colorScheme

    let language: SVLanguage

    var body: some View {
        let scale = store.settings.textScale

        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(SVTheme.warningAmber)

            VStack(alignment: .leading, spacing: 4) {
                Text("\(language.englishName) Voice Not Installed")
                    .font(.system(size: scale.scaled(14), weight: .bold, design: .rounded))
                    .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                Text("To speak \(language.englishName) offline, open iPad/iPhone Settings → Accessibility → Spoken Content → Voices → \(language.englishName) and download a free voice.")
                    .font(.system(size: scale.scaled(12), weight: .medium, design: .rounded))
                    .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 4)

            Button {
                SVHaptics.soft()
                speech.refreshAvailableVoices()
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(SVTheme.warningAmber)
                    .frame(width: 32, height: 32)
                    .background(Circle().fill(SVTheme.warningAmber.opacity(0.18)))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Refresh installed voices")
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(SVTheme.warningAmber.opacity(colorScheme == .dark ? 0.16 : 0.12))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(SVTheme.warningAmber.opacity(0.35), lineWidth: 1)
                )
        )
    }
}

// MARK: Legacy Alias Kept for Compatibility
struct TamilVoiceNoticeCard: View {
    var body: some View {
        VoiceUnavailableNoticeCard(language: .tamil)
    }
}

// MARK: Category Card (Home Screen)
struct CategoryCardView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.colorScheme) private var colorScheme

    let category: CommunicationCategory
    let cardCount: Int
    let useHorizontalLayout: Bool

    var body: some View {
        let language = store.settings.language
        let scale = store.settings.textScale

        Group {
            if useHorizontalLayout {
                HStack(spacing: 16) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(category.softTint(for: colorScheme))
                            .frame(width: 84, height: 84)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .stroke(category.accentColor.opacity(colorScheme == .dark ? 0.30 : 0.14), lineWidth: 1)
                            )

                        CardArtworkView(
                            illustration: category.illustration,
                            imageAssetName: category.imageAssetName,
                            localPhotoFilename: nil,
                            size: 80,
                            cornerRadius: 18
                        )
                    }

                    VStack(alignment: .leading, spacing: 5) {
                        Text(category.displayTitle(for: language))
                            .font(.system(size: scale.scaled(20), weight: .bold, design: .rounded))
                            .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                            .lineLimit(2)
                            .minimumScaleFactor(0.75)

                        Text(category.displaySubtitle(for: language))
                            .font(.system(size: scale.scaled(13), weight: .medium, design: .rounded))
                            .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                            .lineLimit(1)

                        HStack(spacing: 8) {
                            countBadge(scale: scale)
                            Image(systemName: "arrow.right")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(category.accentColor)
                        }
                        .padding(.top, 2)
                    }

                    Spacer(minLength: 4)
                }
            } else {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .top) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(category.softTint(for: colorScheme))
                                .frame(width: 82, height: 82)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                                        .stroke(category.accentColor.opacity(colorScheme == .dark ? 0.30 : 0.14), lineWidth: 1)
                                )

                            CardArtworkView(
                                illustration: category.illustration,
                                imageAssetName: category.imageAssetName,
                                localPhotoFilename: nil,
                                size: 78,
                                cornerRadius: 18
                            )
                        }

                        Spacer(minLength: 6)

                        countBadge(scale: scale)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(category.displayTitle(for: language))
                            .font(.system(size: scale.scaled(19), weight: .bold, design: .rounded))
                            .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                            .lineLimit(2)
                            .minimumScaleFactor(0.75)

                        Text(category.displaySubtitle(for: language))
                            .font(.system(size: scale.scaled(13), weight: .medium, design: .rounded))
                            .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                            .lineLimit(1)
                    }

                    HStack {
                        Capsule()
                            .fill(LinearGradient(colors: [category.gradientStart, category.gradientEnd], startPoint: .leading, endPoint: .trailing))
                            .frame(width: 30, height: 5)

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(category.accentColor)
                            .frame(width: 26, height: 26)
                            .background(Circle().fill(category.softTint(for: colorScheme)))
                    }
                }
            }
        }
        .padding(useHorizontalLayout ? 16 : 18)
        .frame(maxWidth: .infinity, minHeight: useHorizontalLayout ? 124 : 204, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: SVTheme.Radius.card, style: .continuous)
                .fill(SVTheme.cardSurface(for: colorScheme))
                .overlay(
                    RoundedRectangle(cornerRadius: SVTheme.Radius.card, style: .continuous)
                        .stroke(
                            SVTheme.cardBorder(for: colorScheme, highContrast: store.settings.highContrastBorders),
                            lineWidth: store.settings.highContrastBorders ? 2 : 1.2
                        )
                )
                .shadow(color: SVTheme.softShadow(for: colorScheme), radius: 14, x: 0, y: 7)
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(category.displayTitle(for: language)), \(category.displaySubtitle(for: language)), \(cardCount) phrases")
        .accessibilityHint(category.accessibilityHintText)
        .accessibilityAddTraits(.isButton)
    }

    private func countBadge(scale: SVTextScale) -> some View {
        Text("\(cardCount)")
            .font(.system(size: scale.chromeScaled(12), weight: .bold, design: .rounded))
            .foregroundStyle(category.accentColor)
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(Capsule().fill(category.softTint(for: colorScheme)))
    }
}

// MARK: Instant-Tap Phrase Chip (Quick Phrases / Favourites / Recents)
struct QuickPhraseCardView: View {
    @EnvironmentObject private var store: AppStore
    @EnvironmentObject private var speech: SpeechService
    @Environment(\.colorScheme) private var colorScheme

    let card: CommunicationCard

    var body: some View {
        let category = SVDefaultData.category(for: card.category)
        let language = store.settings.language
        let scale = store.settings.textScale
        let isSpeakingThis = speech.isSpeaking && speech.activeCardID == card.id

        Button {
            SVHaptics.tap()
            speech.speakCard(card, language: language)
            store.recordSpokenCard(card)
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(category.softTint(for: colorScheme))
                        .frame(width: 52, height: 52)

                    CardArtworkView(
                        illustration: card.illustration,
                        imageAssetName: card.imageAssetName,
                        localPhotoFilename: card.localPhotoFilename,
                        size: 52,
                        cornerRadius: 14
                    )
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(card.displayTitle(for: language))
                        .font(.system(size: scale.scaled(15), weight: .bold, design: .rounded))
                        .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                        .lineLimit(1)

                    HStack(spacing: 4) {
                        Image(systemName: isSpeakingThis ? "waveform" : "speaker.wave.2.fill")
                            .font(.system(size: 10, weight: .bold))
                        Text(isSpeakingThis
                             ? (language.isTamil ? "பேசுகிறது..." : "Speaking...")
                             : (language.isTamil ? "பேசத் தொடவும்" : "Tap to speak"))
                            .font(.system(size: scale.chromeScaled(11), weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(isSpeakingThis ? SVTheme.brandTeal : category.accentColor)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: SVTheme.Radius.compactCard, style: .continuous)
                    .fill(SVTheme.cardSurface(for: colorScheme))
                    .overlay(
                        RoundedRectangle(cornerRadius: SVTheme.Radius.compactCard, style: .continuous)
                            .stroke(
                                isSpeakingThis ? SVTheme.brandTeal : SVTheme.cardBorder(for: colorScheme, highContrast: store.settings.highContrastBorders),
                                lineWidth: isSpeakingThis ? 2.2 : (store.settings.highContrastBorders ? 1.8 : 1)
                            )
                    )
                    .shadow(color: SVTheme.softShadow(for: colorScheme), radius: 10, x: 0, y: 5)
            )
        }
        .buttonStyle(SVPressableCardStyle(scale: 0.96))
        .accessibilityLabel("\(card.displayTitle(for: language)). Quick phrase.")
        .accessibilityHint("Speaks \(card.displaySentence(for: language))")
    }
}

// MARK: Full Interactive Communication Card Tile
struct CommunicationCardTileView: View {
    @EnvironmentObject private var store: AppStore
    @EnvironmentObject private var speech: SpeechService
    @Environment(\.colorScheme) private var colorScheme

    let card: CommunicationCard
    var onEdit: (() -> Void)? = nil
    var onAddedToSentence: (() -> Void)? = nil

    var body: some View {
        let category = SVDefaultData.category(for: card.category)
        let language = store.settings.language
        let scale = store.settings.textScale
        let isFavourite = store.isFavourite(card.id)
        let isSpeakingThis = speech.isSpeaking && speech.activeCardID == card.id

        VStack(alignment: .leading, spacing: 14) {
            // Main tap-to-speak body
            Button {
                SVHaptics.tap()
                speech.speakCard(card, language: language)
                store.recordSpokenCard(card)
            } label: {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .top) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(category.softTint(for: colorScheme))
                                .frame(width: 96, height: 96)

                            CardArtworkView(
                                illustration: card.illustration,
                                imageAssetName: card.imageAssetName,
                                localPhotoFilename: card.localPhotoFilename,
                                size: 96,
                                cornerRadius: 20
                            )
                        }

                        Spacer(minLength: 6)

                        if card.isCustom {
                            Text(language.isTamil ? "சுயம்" : "Custom")
                                .font(.system(size: scale.chromeScaled(10), weight: .bold, design: .rounded))
                                .foregroundStyle(SVTheme.brandIndigo)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(SVTheme.brandIndigo.opacity(0.14)))
                        }
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(card.displayTitle(for: language))
                            .font(.system(size: scale.scaled(19), weight: .bold, design: .rounded))
                            .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                            .multilineTextAlignment(.leading)

                        if let subtitle = card.secondarySubtitle(for: language) {
                            Text(subtitle)
                                .font(.system(size: scale.scaled(13), weight: .medium, design: .rounded))
                                .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(card.displayTitle(for: language))")
            .accessibilityHint("Tap to speak \(card.displaySentence(for: language))")

            Spacer(minLength: 0)

            // Action strip: Speak + Add to Sentence + Favourite (+ Edit for custom)
            HStack(spacing: 8) {
                Button {
                    SVHaptics.tap()
                    speech.speakCard(card, language: language)
                    store.recordSpokenCard(card)
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: isSpeakingThis ? "waveform" : "speaker.wave.2.fill")
                            .font(.system(size: 12, weight: .bold))
                        Text(isSpeakingThis
                             ? (language.isTamil ? "பேசுகிறது" : "Playing")
                             : (language.isTamil ? "பேசு" : "Speak"))
                            .font(.system(size: scale.chromeScaled(12), weight: .bold, design: .rounded))
                    }
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 13)
                    .padding(.vertical, 9)
                    .frame(minHeight: 40)
                    .background(
                        Capsule()
                            .fill(isSpeakingThis
                                  ? AnyShapeStyle(SVTheme.brandGradient)
                                  : AnyShapeStyle(LinearGradient(colors: [category.gradientStart, category.gradientEnd], startPoint: .leading, endPoint: .trailing)))
                    )
                }
                .buttonStyle(SVPressableCardStyle(scale: 0.94))
                .accessibilityLabel("Speak \(card.displayTitle(for: language))")

                Button {
                    SVHaptics.soft()
                    store.addCardToSentence(card)
                    onAddedToSentence?()
                } label: {
                    Image(systemName: "text.badge.plus")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(SVTheme.brandIndigo)
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(SVTheme.brandIndigo.opacity(colorScheme == .dark ? 0.22 : 0.10)))
                }
                .buttonStyle(SVPressableCardStyle(scale: 0.92))
                .accessibilityLabel("Add \(card.displayTitle(for: language)) to sentence builder")

                Spacer(minLength: 0)

                if let onEdit {
                    Button {
                        SVHaptics.soft()
                        onEdit()
                    } label: {
                        Image(systemName: "pencil")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                            .frame(width: 40, height: 40)
                            .background(Circle().fill(SVTheme.subtleBorder(for: colorScheme)))
                    }
                    .buttonStyle(SVPressableCardStyle(scale: 0.92))
                    .accessibilityLabel("Edit custom card \(card.displayTitle(for: language))")
                }

                Button {
                    SVHaptics.soft()
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.65)) {
                        store.toggleFavourite(card.id)
                    }
                } label: {
                    Image(systemName: isFavourite ? "star.fill" : "star")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(isFavourite ? Color(red: 0.96, green: 0.66, blue: 0.12) : SVTheme.secondaryText(for: colorScheme))
                        .frame(width: 40, height: 40)
                        .background(
                            Circle().fill(isFavourite
                                          ? Color(red: 1.0, green: 0.92, blue: 0.68).opacity(colorScheme == .dark ? 0.28 : 0.65)
                                          : SVTheme.subtleBorder(for: colorScheme))
                        )
                }
                .buttonStyle(SVPressableCardStyle(scale: 0.90))
                .accessibilityLabel(isFavourite ? "Remove from favourites" : "Save to favourites")
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 234, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: SVTheme.Radius.card, style: .continuous)
                .fill(SVTheme.cardSurface(for: colorScheme))
                .overlay(
                    RoundedRectangle(cornerRadius: SVTheme.Radius.card, style: .continuous)
                        .stroke(
                            isSpeakingThis ? SVTheme.brandTeal : SVTheme.cardBorder(for: colorScheme, highContrast: store.settings.highContrastBorders),
                            lineWidth: isSpeakingThis ? 2.5 : (store.settings.highContrastBorders ? 2 : 1.2)
                        )
                )
                .shadow(color: SVTheme.softShadow(for: colorScheme), radius: 14, x: 0, y: 7)
        )
    }
}

// MARK: Emergency Help Sheet (Accessible From Anywhere)
struct EmergencyHelpSheet: View {
    @EnvironmentObject private var store: AppStore
    @EnvironmentObject private var speech: SpeechService
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let language = store.settings.language
        let scale = store.settings.textScale

        NavigationStack {
            ZStack {
                SVTheme.canvasBackground(for: colorScheme)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 18) {
                        // Primary one-tap loud alert button — spoken phrase matches visible label exactly
                        Button {
                            SVHaptics.urgent()
                            let urgentText = language.isTamil
                                ? "எனக்கு உடனே உதவி தேவை"
                                : "I need help right now"
                            speech.speak(
                                text: urgentText,
                                language: language.hasBuiltInCardTranslations ? language : .english,
                                cardID: "emergency_primary"
                            )
                        } label: {
                            VStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(Color.white.opacity(0.22))
                                        .frame(width: 74, height: 74)
                                    Image(systemName: SVTheme.emergencyIconName())
                                        .font(.system(size: 34, weight: .bold))
                                        .foregroundStyle(Color.white)
                                }

                                Text(language.isTamil ? "எனக்கு உடனே உதவி தேவை" : "I need help right now")
                                    .font(.system(size: scale.scaled(24), weight: .heavy, design: .rounded))
                                    .foregroundStyle(Color.white)
                                    .multilineTextAlignment(.center)

                                Text(language.isTamil ? "உரக்கப் பேசத் தொடவும்" : "Tap to speak this alert aloud immediately")
                                    .font(.system(size: scale.scaled(14), weight: .semibold, design: .rounded))
                                    .foregroundStyle(Color.white.opacity(0.92))
                            }
                            .padding(.vertical, 28)
                            .padding(.horizontal, 20)
                            .frame(maxWidth: .infinity)
                            .background(
                                RoundedRectangle(cornerRadius: 28, style: .continuous)
                                    .fill(SVTheme.emergencyGradient)
                                    .shadow(color: SVTheme.emergencyStart.opacity(0.42), radius: 18, x: 0, y: 8)
                            )
                        }
                        .buttonStyle(SVPressableCardStyle(scale: 0.96))

                        // Additional urgent cards
                        VStack(alignment: .leading, spacing: 12) {
                            Text(language.isTamil ? "மற்ற அவசர செய்திகள்" : "More Urgent Phrases")
                                .font(.system(size: scale.scaled(17), weight: .bold, design: .rounded))
                                .foregroundStyle(SVTheme.primaryText(for: colorScheme))

                            ForEach(store.emergencyCards) { card in
                                Button {
                                    SVHaptics.urgent()
                                    speech.speakCard(card, language: language)
                                    store.recordSpokenCard(card)
                                } label: {
                                    HStack(spacing: 14) {
                                        CardArtworkView(
                                            illustration: card.illustration,
                                            imageAssetName: card.imageAssetName,
                                            localPhotoFilename: card.localPhotoFilename,
                                            size: 56,
                                            cornerRadius: 14
                                        )

                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(card.displayTitle(for: language))
                                                .font(.system(size: scale.scaled(17), weight: .bold, design: .rounded))
                                                .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                                            if let sub = card.secondarySubtitle(for: language) {
                                                Text(sub)
                                                    .font(.system(size: scale.scaled(13), weight: .medium, design: .rounded))
                                                    .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                                                    .lineLimit(2)
                                            }
                                        }

                                        Spacer()

                                        Image(systemName: "speaker.wave.3.fill")
                                            .font(.system(size: 18, weight: .bold))
                                            .foregroundStyle(SVTheme.emergencyStart)
                                    }
                                    .padding(14)
                                    .background(
                                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                                            .fill(SVTheme.cardSurface(for: colorScheme))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                                    .stroke(SVTheme.emergencyStart.opacity(0.24), lineWidth: 1.4)
                                            )
                                    )
                                }
                                .buttonStyle(SVPressableCardStyle(scale: 0.97))
                            }
                        }

                        if speech.isSpeaking {
                            Button {
                                speech.stop()
                            } label: {
                                Label(language.isTamil ? "பேச்சை நிறுத்து" : "Stop Speaking", systemImage: "stop.fill")
                                    .font(.system(size: scale.scaled(16), weight: .bold, design: .rounded))
                                    .foregroundStyle(Color.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(Capsule().fill(Color.secondary))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle(language.isTamil ? "அவசர உதவி" : "Emergency Help")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(language.isTamil ? "மூடு" : "Done") {
                        dismiss()
                    }
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                }
            }
        }
    }
}
