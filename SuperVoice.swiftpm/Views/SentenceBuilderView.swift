import SwiftUI

// MARK: - Visual Sentence Builder Screen
// Tap picture tiles to assemble sentences (e.g. I + WANT + WATER), reorder/remove easily,
// speak, replay, stop, clear, or apply one-tap starter templates.

struct SentenceBuilderView: View {
    @EnvironmentObject private var store: AppStore
    @EnvironmentObject private var speech: SpeechService
    @Environment(\.colorScheme) private var colorScheme

    let onOpenEmergency: () -> Void

    enum PickerSource: String, CaseIterable, Identifiable {
        case core
        case phrases
        case favourites
        case custom

        var id: String { rawValue }

        func label(for language: SVLanguage) -> String {
            switch self {
            case .core: return language.isTamil ? "அடிப்படை" : "Core Words"
            case .phrases: return language.isTamil ? "வாக்கியம்" : "Phrases"
            case .favourites: return language.isTamil ? "விருப்பம்" : "Favourites"
            case .custom: return language.isTamil ? "சுயம்" : "My Cards"
            }
        }
    }

    @State private var selectedSource: PickerSource = .core
    @State private var phraseFilterCategory: SVCategoryKind = .water

    var body: some View {
        let language = store.settings.language

        GeometryReader { geometry in
            let isWide = geometry.size.width >= 860
            let hPadding: CGFloat = isWide ? 32 : 18
            let tileColumns = Array(
                repeating: GridItem(.flexible(), spacing: 12, alignment: .top),
                count: isWide ? 6 : (geometry.size.width >= 600 ? 4 : 3)
            )

            ZStack {
                SVAmbientBackground()

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        // Screen Header
                        HStack(alignment: .center) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(language.isTamil ? "வாக்கிய உருவாக்கி" : "Sentence Builder")
                                    .font(.system(size: store.settings.textScale.scaled(27), weight: .heavy, design: .rounded))
                                    .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                                Text(language.isTamil
                                     ? "படங்களைத் தொட்டு உங்கள் வாக்கியத்தை உருவாக்குங்கள்"
                                     : "Tap pictures below to build and speak a sentence")
                                    .font(.system(size: store.settings.textScale.scaled(13), weight: .medium, design: .rounded))
                                    .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                            }

                            Spacer()

                            Button {
                                SVHaptics.urgent()
                                onOpenEmergency()
                            } label: {
                                Image(systemName: SVTheme.emergencyIconName())
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundStyle(Color.white)
                                    .frame(width: 44, height: 44)
                                    .background(Circle().fill(SVTheme.emergencyGradient))
                            }
                            .buttonStyle(SVPressableCardStyle(scale: 0.92))
                            .accessibilityLabel("Open emergency help phrases")
                        }

                        // Sentence Strip Display + Speak / Replay / Stop / Clear
                        sentenceStripCard(language: language)

                        // One-tap starter templates
                        VStack(alignment: .leading, spacing: 10) {
                            Text(language.isTamil ? "விரைவு மாதிரிகள்" : "Quick Starters")
                                .font(.system(size: store.settings.textScale.scaled(14), weight: .bold, design: .rounded))
                                .foregroundStyle(SVTheme.secondaryText(for: colorScheme))

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(Array(SVDefaultData.sentenceTemplates.enumerated()), id: \.offset) { _, template in
                                        Button {
                                            SVHaptics.soft()
                                            withAnimation(.spring(response: 0.30, dampingFraction: 0.78)) {
                                                store.applySentenceTemplate(tokenIDs: template.tokenIDs)
                                            }
                                        } label: {
                                            HStack(spacing: 6) {
                                                Image(systemName: "sparkles")
                                                    .font(.system(size: 11, weight: .bold))
                                                Text(language.isTamil ? template.tamilTitle : template.title)
                                                    .font(.system(size: store.settings.textScale.chromeScaled(13), weight: .bold, design: .rounded))
                                            }
                                            .foregroundStyle(SVTheme.brandIndigo)
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 9)
                                            .background(
                                                Capsule()
                                                    .fill(SVTheme.brandIndigo.opacity(colorScheme == .dark ? 0.22 : 0.10))
                                            )
                                        }
                                        .buttonStyle(SVPressableCardStyle(scale: 0.95))
                                    }
                                }
                            }
                        }

                        // Source Picker
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(PickerSource.allCases) { source in
                                    let isActive = selectedSource == source
                                    Button {
                                        SVHaptics.soft()
                                        withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
                                            selectedSource = source
                                        }
                                    } label: {
                                        Text(source.label(for: language))
                                            .font(.system(size: store.settings.textScale.chromeScaled(13), weight: .bold, design: .rounded))
                                            .foregroundStyle(isActive ? Color.white : SVTheme.secondaryText(for: colorScheme))
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 10)
                                            .background(
                                                Capsule()
                                                    .fill(isActive ? AnyShapeStyle(SVTheme.brandGradient) : AnyShapeStyle(SVTheme.cardSurface(for: colorScheme)))
                                            )
                                            .overlay(
                                                Capsule()
                                                    .stroke(isActive ? Color.clear : SVTheme.subtleBorder(for: colorScheme), lineWidth: 1)
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        // Content grid based on selected source
                        switch selectedSource {
                        case .core:
                            LazyVGrid(columns: tileColumns, spacing: 12) {
                                ForEach(SVDefaultData.coreBuilderTokens) { token in
                                    tokenPickerTile(token, language: language)
                                }
                            }

                        case .phrases:
                            VStack(alignment: .leading, spacing: 14) {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(store.categories) { cat in
                                            let isSelected = phraseFilterCategory == cat.id
                                            Button {
                                                SVHaptics.soft()
                                                phraseFilterCategory = cat.id
                                            } label: {
                                                HStack(spacing: 6) {
                                                    CardArtworkView(
                                                        illustration: cat.illustration,
                                                        imageAssetName: cat.imageAssetName,
                                                        localPhotoFilename: nil,
                                                        size: 24,
                                                        cornerRadius: 6
                                                    )
                                                    Text(cat.displayTitle(for: language))
                                                        .font(.system(size: store.settings.textScale.chromeScaled(12), weight: .bold, design: .rounded))
                                                }
                                                .foregroundStyle(isSelected ? Color.white : SVTheme.primaryText(for: colorScheme))
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 8)
                                                .background(
                                                    Capsule()
                                                        .fill(isSelected ? cat.accentColor : cat.softTint(for: colorScheme))
                                                )
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                }

                                LazyVGrid(
                                    columns: Array(repeating: GridItem(.flexible(), spacing: 12, alignment: .top), count: isWide ? 3 : 2),
                                    spacing: 12
                                ) {
                                    ForEach(store.cards(for: phraseFilterCategory)) { card in
                                        cardPickerTile(card, language: language)
                                    }
                                }
                            }

                        case .favourites:
                            if store.favouriteCards.isEmpty {
                                emptyPickerNotice(
                                    title: language.isTamil ? "விருப்ப அட்டைகள் இல்லை" : "No Favourites Saved Yet",
                                    subtitle: language.isTamil ? "எந்த அட்டையிலும் நட்சத்திரத்தைத் தொட்டுச் சேர்க்கவும்." : "Tap the star icon on any communication card to keep it here."
                                )
                            } else {
                                LazyVGrid(
                                    columns: Array(repeating: GridItem(.flexible(), spacing: 12, alignment: .top), count: isWide ? 3 : 2),
                                    spacing: 12
                                ) {
                                    ForEach(store.favouriteCards) { card in
                                        cardPickerTile(card, language: language)
                                    }
                                }
                            }

                        case .custom:
                            if store.customCards.isEmpty {
                                emptyPickerNotice(
                                    title: language.isTamil ? "சுய அட்டைகள் இல்லை" : "No Custom Cards Yet",
                                    subtitle: language.isTamil ? "My Cards தாவலில் உங்கள் சொந்த அட்டையை உருவாக்கவும்." : "Create your own cards in the My Cards tab to use them here."
                                )
                            } else {
                                LazyVGrid(
                                    columns: Array(repeating: GridItem(.flexible(), spacing: 12, alignment: .top), count: isWide ? 3 : 2),
                                    spacing: 12
                                ) {
                                    ForEach(store.customCards) { card in
                                        cardPickerTile(card, language: language)
                                    }
                                }
                            }
                        }
                    }
                    .frame(maxWidth: 1180)
                    .padding(.horizontal, hPadding)
                    .padding(.top, 14)
                    .padding(.bottom, (speech.isSpeaking || speech.hasLastSpoken) ? 182 : 112)
                    .frame(maxWidth: .infinity)
                }
            }
        }
    }

    // MARK: Sentence Strip Card
    private func sentenceStripCard(language: SVLanguage) -> some View {
        let assembled = store.assembledSentence(for: language)

        return VStack(alignment: .leading, spacing: 16) {
            if store.sentenceTokens.isEmpty {
                HStack(spacing: 14) {
                    SVIllustrationView(kind: .speech, size: 52)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(language.isTamil ? "உங்கள் வாக்கியம் இங்கே தோன்றும்" : "Your sentence appears here")
                            .font(.system(size: store.settings.textScale.scaled(18), weight: .bold, design: .rounded))
                            .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                        Text(language.isTamil ? "உதாரணம்: நான் + வேண்டும் + தண்ணீர்" : "Example: I + Want + Water")
                            .font(.system(size: store.settings.textScale.scaled(13), weight: .medium, design: .rounded))
                            .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                    }
                    Spacer()
                }
                .padding(.vertical, 8)
            } else {
                // Live sentence text preview
                Text(assembled)
                    .font(.system(size: store.settings.textScale.scaled(22), weight: .bold, design: .rounded))
                    .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)

                // Removable & reorderable picture token strip
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(Array(store.sentenceTokens.enumerated()), id: \.element.id) { index, token in
                            VStack(spacing: 6) {
                                CardArtworkView(
                                    illustration: token.illustration,
                                    imageAssetName: token.imageAssetName,
                                    localPhotoFilename: token.localPhotoFilename,
                                    size: 50,
                                    cornerRadius: 12
                                )

                                Text(token.displayLabel(for: language))
                                    .font(.system(size: store.settings.textScale.scaled(13), weight: .bold, design: .rounded))
                                    .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                                    .lineLimit(1)

                                HStack(spacing: 6) {
                                    Button {
                                        SVHaptics.soft()
                                        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                            store.moveTokenLeft(id: token.id)
                                        }
                                    } label: {
                                        Image(systemName: "arrow.left")
                                            .font(.system(size: 10, weight: .bold))
                                            .frame(width: 24, height: 24)
                                            .background(Circle().fill(SVTheme.subtleBorder(for: colorScheme)))
                                    }
                                    .disabled(index == 0)
                                    .opacity(index == 0 ? 0.35 : 1.0)
                                    .buttonStyle(.plain)
                                    .accessibilityLabel("Move \(token.displayLabel(for: language)) left")

                                    Button {
                                        SVHaptics.soft()
                                        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                            store.removeToken(id: token.id)
                                        }
                                    } label: {
                                        Image(systemName: "xmark")
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundStyle(SVTheme.emergencyStart)
                                            .frame(width: 24, height: 24)
                                            .background(Circle().fill(SVTheme.emergencyStart.opacity(0.14)))
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel("Remove \(token.displayLabel(for: language))")

                                    Button {
                                        SVHaptics.soft()
                                        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                            store.moveTokenRight(id: token.id)
                                        }
                                    } label: {
                                        Image(systemName: "arrow.right")
                                            .font(.system(size: 10, weight: .bold))
                                            .frame(width: 24, height: 24)
                                            .background(Circle().fill(SVTheme.subtleBorder(for: colorScheme)))
                                    }
                                    .disabled(index == store.sentenceTokens.count - 1)
                                    .opacity(index == store.sentenceTokens.count - 1 ? 0.35 : 1.0)
                                    .buttonStyle(.plain)
                                    .accessibilityLabel("Move \(token.displayLabel(for: language)) right")
                                }
                            }
                            .padding(10)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(SVDefaultData.category(for: token.category).softTint(for: colorScheme))
                            )
                        }
                    }
                    .padding(.vertical, 2)
                }
            }

            // Control Buttons: Speak, Replay, Stop, Clear
            HStack(spacing: 10) {
                Button {
                    SVHaptics.tap()
                    speech.speak(
                        text: assembled,
                        language: language.hasBuiltInCardTranslations ? language : .english,
                        cardID: "sentence_builder"
                    )
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: "speaker.wave.3.fill")
                            .font(.system(size: 15, weight: .bold))
                        Text(language.isTamil ? "பேசு" : "Speak Sentence")
                            .font(.system(size: store.settings.textScale.scaled(15), weight: .bold, design: .rounded))
                    }
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 13)
                    .frame(maxWidth: .infinity)
                    .background(
                        Capsule()
                            .fill(assembled.isEmpty ? AnyShapeStyle(Color.gray.opacity(0.45)) : AnyShapeStyle(SVTheme.brandGradient))
                    )
                }
                .disabled(assembled.isEmpty)
                .buttonStyle(SVPressableCardStyle(scale: 0.96))

                Button {
                    SVHaptics.soft()
                    if speech.isSpeaking {
                        speech.stop()
                    } else if !assembled.isEmpty {
                        speech.speak(
                            text: assembled,
                            language: language.hasBuiltInCardTranslations ? language : .english,
                            cardID: "sentence_builder"
                        )
                    } else {
                        speech.replay()
                    }
                } label: {
                    Image(systemName: speech.isSpeaking ? "stop.fill" : "arrow.counterclockwise")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(speech.isSpeaking ? Color.white : SVTheme.brandIndigo)
                        .frame(width: 48, height: 48)
                        .background(
                            Circle()
                                .fill(speech.isSpeaking ? SVTheme.emergencyStart : SVTheme.brandIndigo.opacity(colorScheme == .dark ? 0.24 : 0.12))
                        )
                }
                .disabled(!speech.isSpeaking && assembled.isEmpty && !speech.hasLastSpoken)
                .buttonStyle(SVPressableCardStyle(scale: 0.92))
                .accessibilityLabel(speech.isSpeaking ? "Stop speaking" : "Replay sentence")

                Button {
                    SVHaptics.soft()
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) {
                        store.clearSentence()
                    }
                } label: {
                    Image(systemName: "trash.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(SVTheme.emergencyStart)
                        .frame(width: 48, height: 48)
                        .background(Circle().fill(SVTheme.emergencyStart.opacity(0.14)))
                }
                .disabled(store.sentenceTokens.isEmpty)
                .opacity(store.sentenceTokens.isEmpty ? 0.45 : 1.0)
                .buttonStyle(SVPressableCardStyle(scale: 0.92))
                .accessibilityLabel("Clear sentence")
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(SVTheme.cardSurface(for: colorScheme))
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .stroke(
                            SVTheme.cardBorder(for: colorScheme, highContrast: store.settings.highContrastBorders),
                            lineWidth: store.settings.highContrastBorders ? 2 : 1.2
                        )
                )
                .shadow(color: SVTheme.softShadow(for: colorScheme), radius: 16, x: 0, y: 7)
        )
    }

    private func tokenPickerTile(_ token: SentenceToken, language: SVLanguage) -> some View {
        let cat = SVDefaultData.category(for: token.category)
        return Button {
            SVHaptics.soft()
            withAnimation(.spring(response: 0.26, dampingFraction: 0.78)) {
                store.addToken(token)
            }
        } label: {
            VStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(cat.softTint(for: colorScheme))
                        .frame(width: 58, height: 58)
                    CardArtworkView(
                        illustration: token.illustration,
                        imageAssetName: token.imageAssetName,
                        localPhotoFilename: token.localPhotoFilename,
                        size: 56,
                        cornerRadius: 14
                    )
                }
                Text(token.displayLabel(for: language))
                    .font(.system(size: store.settings.textScale.scaled(14), weight: .bold, design: .rounded))
                    .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(SVTheme.cardSurface(for: colorScheme))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(SVTheme.cardBorder(for: colorScheme, highContrast: store.settings.highContrastBorders), lineWidth: store.settings.highContrastBorders ? 1.6 : 1)
                    )
                    .shadow(color: SVTheme.softShadow(for: colorScheme), radius: 8, x: 0, y: 4)
            )
        }
        .buttonStyle(SVPressableCardStyle(scale: 0.94))
        .accessibilityLabel("Add word \(token.displayLabel(for: language))")
    }

    private func cardPickerTile(_ card: CommunicationCard, language: SVLanguage) -> some View {
        let cat = SVDefaultData.category(for: card.category)
        return Button {
            SVHaptics.soft()
            withAnimation(.spring(response: 0.26, dampingFraction: 0.78)) {
                store.addCardToSentence(card)
            }
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(cat.softTint(for: colorScheme))
                        .frame(width: 52, height: 52)
                    CardArtworkView(
                        illustration: card.illustration,
                        imageAssetName: card.imageAssetName,
                        localPhotoFilename: card.localPhotoFilename,
                        size: 52,
                        cornerRadius: 14
                    )
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(card.displayTitle(for: language))
                        .font(.system(size: store.settings.textScale.scaled(14), weight: .bold, design: .rounded))
                        .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    Label(language.isTamil ? "சேர்" : "Add", systemImage: "plus.circle.fill")
                        .font(.system(size: store.settings.textScale.chromeScaled(11), weight: .bold, design: .rounded))
                        .foregroundStyle(cat.accentColor)
                }

                Spacer(minLength: 0)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(SVTheme.cardSurface(for: colorScheme))
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(SVTheme.subtleBorder(for: colorScheme), lineWidth: 1))
                    .shadow(color: SVTheme.softShadow(for: colorScheme), radius: 8, x: 0, y: 4)
            )
        }
        .buttonStyle(SVPressableCardStyle(scale: 0.96))
    }

    private func emptyPickerNotice(title: String, subtitle: String) -> some View {
        VStack(spacing: 10) {
            SVIllustrationView(kind: .sparkle, size: 60)
            Text(title)
                .font(.system(size: store.settings.textScale.scaled(17), weight: .bold, design: .rounded))
                .foregroundStyle(SVTheme.primaryText(for: colorScheme))
            Text(subtitle)
                .font(.system(size: store.settings.textScale.scaled(13), weight: .medium, design: .rounded))
                .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .padding(.horizontal, 18)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(SVTheme.cardSurface(for: colorScheme))
        )
    }
}
