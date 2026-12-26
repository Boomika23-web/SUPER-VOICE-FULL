import SwiftUI

// MARK: - SUPER VOICE Home Screen
// Branded AAC hub with hero banner, emergency help button, quick phrases,
// saved favourites strip, recently spoken phrases, and all 8 illustrated categories.

struct HomeView: View {
    @EnvironmentObject private var store: AppStore
    @EnvironmentObject private var speech: SpeechService
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let onOpenEmergency: () -> Void
    let onJumpToBuilder: () -> Void
    let onJumpToCustom: () -> Void

    @State private var pulseEmergency = false
    @State private var hasAppeared = false

    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                let width = geometry.size.width
                let isWide = width >= 860
                let isMedium = width >= 620 && width < 860
                let horizontalPadding: CGFloat = isWide ? 34 : (isMedium ? 24 : 18)

                ZStack(alignment: .bottom) {
                    SVAmbientBackground()

                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(alignment: .leading, spacing: isWide ? 28 : 22) {
                            headerSection(isCompact: width < 520)

                            heroSection(isWideHero: width >= 700)

                            quickPhrasesSection

                            if !store.favouriteCards.isEmpty {
                                favouritesStripSection
                            }

                            categoriesSection(isWide: isWide, isMedium: isMedium)

                            if !store.recentCards.isEmpty {
                                recentStripSection
                            }
                        }
                        .frame(maxWidth: 1180)
                        .padding(.horizontal, horizontalPadding)
                        .padding(.top, isWide ? 18 : 10)
                        .padding(.bottom, (speech.isSpeaking || speech.hasLastSpoken) ? 182 : 112)
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: SVCategoryKind.self) { categoryKind in
                CategoryDetailView(
                    categoryKind: categoryKind,
                    onJumpToBuilder: onJumpToBuilder
                )
            }
            .onAppear {
                if !reduceMotion {
                    withAnimation(.easeOut(duration: 0.45)) { hasAppeared = true }
                    withAnimation(.easeInOut(duration: 1.9).repeatForever(autoreverses: true)) {
                        pulseEmergency = true
                    }
                } else {
                    hasAppeared = true
                }
            }
        }
    }

    // MARK: Header
    private func headerSection(isCompact: Bool) -> some View {
        let language = store.settings.language

        return HStack(alignment: .center, spacing: 14) {
            SuperVoiceLogoView(size: isCompact ? 46 : 54)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 8) {
                    Text("SUPER VOICE")
                        .font(.system(size: isCompact ? 20 : 25, weight: .heavy, design: .rounded))
                        .tracking(0.4)
                        .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)

                    if !isCompact {
                        offlineBadge(language: language)
                    }
                }

                Text(language == .tamil ? "பட அடிப்படையிலான குரல்" : "Picture-Based Communication")
                    .font(.system(size: isCompact ? 12 : 14, weight: .medium, design: .rounded))
                    .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            LanguageSwitcherPill()
        }
        .opacity(hasAppeared ? 1 : 0)
        .offset(y: hasAppeared ? 0 : -8)
    }

    private func offlineBadge(language: SVLanguage) -> some View {
        HStack(spacing: 5) {
            Circle()
                .fill(SVTheme.successGreen)
                .frame(width: 7, height: 7)
            Text(language == .tamil ? "ஆஃப்லைன்" : "Offline")
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(SVTheme.cardSurface(for: colorScheme))
                .overlay(Capsule().stroke(SVTheme.subtleBorder(for: colorScheme), lineWidth: 1))
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Works offline")
    }

    // MARK: Hero Banner
    private func heroSection(isWideHero: Bool) -> some View {
        let language = store.settings.language
        let gradient = colorScheme == .dark ? SVTheme.heroGradientDark : SVTheme.heroGradientLight

        return Group {
            if isWideHero {
                HStack(alignment: .center, spacing: 26) {
                    heroText(language: language)
                    Spacer(minLength: 10)
                    emergencyButton(expanded: false, language: language)
                }
            } else {
                VStack(alignment: .leading, spacing: 20) {
                    heroText(language: language)
                    emergencyButton(expanded: true, language: language)
                }
            }
        }
        .padding(isWideHero ? 28 : 22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            ZStack {
                RoundedRectangle(cornerRadius: SVTheme.Radius.hero, style: .continuous)
                    .fill(gradient)

                GeometryReader { heroGeo in
                    Circle()
                        .fill(Color.white.opacity(0.09))
                        .frame(width: 240, height: 240)
                        .offset(x: heroGeo.size.width - 140, y: -90)

                    Circle()
                        .fill(Color.white.opacity(0.06))
                        .frame(width: 170, height: 170)
                        .offset(x: -50, y: heroGeo.size.height - 90)
                }
                .clipShape(RoundedRectangle(cornerRadius: SVTheme.Radius.hero, style: .continuous))
                .accessibilityHidden(true)
            }
            .shadow(color: SVTheme.brandIndigo.opacity(colorScheme == .dark ? 0.36 : 0.24), radius: 22, x: 0, y: 12)
        }
        .overlay(
            RoundedRectangle(cornerRadius: SVTheme.Radius.hero, style: .continuous)
                .stroke(Color.white.opacity(0.18), lineWidth: 1)
        )
        .opacity(hasAppeared ? 1 : 0)
        .offset(y: hasAppeared ? 0 : 10)
    }

    private func heroText(language: SVLanguage) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "waveform")
                    .font(.system(size: 13, weight: .bold))
                Text(language == .tamil ? "உங்கள் குரல் துணை" : "YOUR VOICE, READY ANYTIME")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .tracking(0.8)
            }
            .foregroundStyle(Color.white.opacity(0.92))
            .padding(.horizontal, 11)
            .padding(.vertical, 5)
            .background(Capsule().fill(Color.white.opacity(0.16)))

            Text(language == .tamil
                 ? "இன்று நீங்கள் என்ன\nசொல்ல விரும்புகிறீர்கள்?"
                 : "What would you like\nto say right now?")
                .font(.system(size: 27 * store.settings.textScale.shortFactor, weight: .bold, design: .rounded))
                .foregroundStyle(Color.white)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)

            Text(language == .tamil
                 ? "படத்தைத் தொட்டால் உங்கள் செய்தி உடனே குரலாகப் பேசப்படும்."
                 : "Tap any picture below to speak your needs clearly — no typing needed.")
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.90))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: 480, alignment: .leading)

            HStack(spacing: 8) {
                Button {
                    SVHaptics.soft()
                    onJumpToBuilder()
                } label: {
                    heroActionChip(icon: "text.bubble.fill", text: language == .tamil ? "வாக்கியம் உருவாக்கு" : "Build Sentence")
                }
                .buttonStyle(SVPressableCardStyle(scale: 0.94))

                Button {
                    SVHaptics.soft()
                    onJumpToCustom()
                } label: {
                    heroActionChip(icon: "plus.circle.fill", text: language == .tamil ? "சுய அட்டை" : "Add Custom Card")
                }
                .buttonStyle(SVPressableCardStyle(scale: 0.94))
            }
            .padding(.top, 2)
        }
    }

    private func heroActionChip(icon: String, text: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .bold))
            Text(text)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .lineLimit(1)
        }
        .foregroundStyle(Color.white)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Capsule().fill(Color.white.opacity(0.20)))
    }

    private func emergencyButton(expanded: Bool, language: SVLanguage) -> some View {
        Button {
            SVHaptics.urgent()
            onOpenEmergency()
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    if !reduceMotion {
                        Circle()
                            .stroke(Color.white.opacity(0.45), lineWidth: 2)
                            .frame(width: 50, height: 50)
                            .scaleEffect(pulseEmergency ? 1.24 : 0.94)
                            .opacity(pulseEmergency ? 0.0 : 0.85)
                    }

                    Circle()
                        .fill(Color.white.opacity(0.22))
                        .frame(width: 48, height: 48)

                    Image(systemName: SVTheme.emergencyIconName())
                        .font(.system(size: 21, weight: .bold))
                        .foregroundStyle(Color.white)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(language == .tamil ? "உடனடி உதவி" : "Need Help Now")
                        .font(.system(size: 18, weight: .heavy, design: .rounded))
                        .foregroundStyle(Color.white)
                    Text(language == .tamil ? "அவசர உதவிக்குத் தொடவும்" : "Tap for urgent help phrases")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.92))
                }

                if expanded { Spacer() }

                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(Color.white.opacity(0.92))
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .frame(maxWidth: expanded ? .infinity : nil)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(SVTheme.emergencyGradient)
                    .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Color.white.opacity(0.35), lineWidth: 1.5))
                    .shadow(color: SVTheme.emergencyStart.opacity(0.42), radius: 14, x: 0, y: 7)
            )
        }
        .buttonStyle(SVPressableCardStyle(scale: 0.95))
        .accessibilityLabel(language == .tamil ? "உடனடி உதவி" : "Emergency: Need Help Now")
        .accessibilityHint("Opens urgent help phrases that speak aloud immediately")
    }

    // MARK: Quick Phrases
    private var quickPhrasesSection: some View {
        let language = store.settings.language

        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text(language == .tamil ? "விரைவு வாக்கியங்கள்" : "Quick Phrases")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(SVTheme.primaryText(for: colorScheme))

                Spacer()

                HStack(spacing: 4) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 11, weight: .bold))
                    Text(language == .tamil ? "உடனே பேசு" : "Tap to speak")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                }
                .foregroundStyle(SVTheme.brandIndigo)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(store.quickPhrases) { card in
                        QuickPhraseCardView(card: card)
                    }
                }
                .padding(.vertical, 4)
                .padding(.horizontal, 2)
            }
        }
    }

    // MARK: Saved Favourites Strip
    private var favouritesStripSection: some View {
        let language = store.settings.language

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(
                    language == .tamil ? "விருப்பமானவை" : "Saved Favourites",
                    systemImage: "star.fill"
                )
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(SVTheme.primaryText(for: colorScheme))

                Spacer()

                Button(language == .tamil ? "அனைத்தும்" : "See all") {
                    SVHaptics.soft()
                    onJumpToCustom()
                }
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(SVTheme.brandIndigo)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(store.favouriteCards) { card in
                        QuickPhraseCardView(card: card)
                    }
                }
                .padding(.vertical, 4)
                .padding(.horizontal, 2)
            }
        }
    }

    // MARK: 8 Communication Categories
    private func categoriesSection(isWide: Bool, isMedium: Bool) -> some View {
        let language = store.settings.language
        let columns = Array(
            repeating: GridItem(.flexible(), spacing: isWide ? 18 : 14, alignment: .top),
            count: isWide ? 4 : 2
        )

        return VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(language == .tamil ? "தகவல் பிரிவுகள்" : "Communication Categories")
                        .font(.system(size: 21, weight: .bold, design: .rounded))
                        .foregroundStyle(SVTheme.primaryText(for: colorScheme))

                    Text(language == .tamil
                         ? "பட அட்டைகளைப் பார்க்க ஒரு பிரிவைத் திறக்கவும்"
                         : "Open any category to browse and speak phrases")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                }

                Spacer()

                Text("\(store.categories.count) \(language == .tamil ? "பிரிவுகள்" : "topics")")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(SVTheme.brandIndigo)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(SVTheme.brandIndigo.opacity(colorScheme == .dark ? 0.22 : 0.10)))
            }

            LazyVGrid(columns: columns, spacing: isWide ? 18 : 14) {
                ForEach(store.categories) { category in
                    NavigationLink(value: category.id) {
                        CategoryCardView(
                            category: category,
                            cardCount: store.cards(for: category.id).count,
                            useHorizontalLayout: isMedium
                        )
                    }
                    .buttonStyle(SVPressableCardStyle(scale: 0.96))
                }
            }
        }
    }

    // MARK: Recently Spoken Strip
    private var recentStripSection: some View {
        let language = store.settings.language

        return VStack(alignment: .leading, spacing: 12) {
            Label(
                language == .tamil ? "சமீபத்தில் பேசியவை" : "Recently Spoken",
                systemImage: "clock.arrow.circlepath"
            )
            .font(.system(size: 18, weight: .bold, design: .rounded))
            .foregroundStyle(SVTheme.primaryText(for: colorScheme))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(store.recentCards) { card in
                        QuickPhraseCardView(card: card)
                    }
                }
                .padding(.vertical, 4)
                .padding(.horizontal, 2)
            }
        }
    }
}
