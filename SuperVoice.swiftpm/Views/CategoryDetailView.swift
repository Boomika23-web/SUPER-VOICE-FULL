import SwiftUI

// MARK: - Category Detail Screen
// Displays all default & custom communication cards for a selected category,
// with search, speech playback, favourites toggle, add-to-sentence, and quick custom card creation.

struct CategoryDetailView: View {
    @EnvironmentObject private var store: AppStore
    @EnvironmentObject private var speech: SpeechService
    @Environment(\.colorScheme) private var colorScheme

    let categoryKind: SVCategoryKind
    let onJumpToBuilder: () -> Void

    @State private var searchText = ""
    @State private var showAddSheet = false
    @State private var editingCard: CommunicationCard?
    @State private var addedToastText: String?
    @State private var toastTask: Task<Void, Never>?

    private var category: CommunicationCategory {
        SVDefaultData.category(for: categoryKind)
    }

    private var filteredCards: [CommunicationCard] {
        let cards = store.cards(for: categoryKind)
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return cards }
        return cards.filter { card in
            card.title.lowercased().contains(query)
                || card.tamilTitle.lowercased().contains(query)
                || card.spokenSentence.lowercased().contains(query)
                || card.tamilSentence.lowercased().contains(query)
        }
    }

    var body: some View {
        let language = store.settings.language

        GeometryReader { geometry in
            let isWide = geometry.size.width >= 900
            let isMedium = geometry.size.width >= 580 && geometry.size.width < 900
            let colCount = isWide ? 3 : (isMedium ? 2 : 1)
            let columns = Array(repeating: GridItem(.flexible(), spacing: 16, alignment: .top), count: colCount)

            ZStack(alignment: .bottom) {
                SVAmbientBackground()

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        // Category Hero Header
                        HStack(spacing: 18) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 24, style: .continuous)
                                    .fill(Color.white.opacity(0.24))
                                    .frame(width: 82, height: 82)
                                SVIllustrationView(kind: category.illustration, size: 68)
                            }

                            VStack(alignment: .leading, spacing: 5) {
                                Text(category.displayTitle(for: language))
                                    .font(.system(size: 28 * store.settings.textScale.shortFactor, weight: .heavy, design: .rounded))
                                    .foregroundStyle(Color.white)

                                Text(category.displaySubtitle(for: language))
                                    .font(.system(size: 15, weight: .medium, design: .rounded))
                                    .foregroundStyle(Color.white.opacity(0.92))

                                Text("\(filteredCards.count) \(language == .tamil ? "அட்டைகள்" : "cards ready to speak")")
                                    .font(.system(size: 12, weight: .bold, design: .rounded))
                                    .foregroundStyle(Color.white)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(Capsule().fill(Color.white.opacity(0.22)))
                                    .padding(.top, 2)
                            }

                            Spacer()
                        }
                        .padding(22)
                        .background(
                            RoundedRectangle(cornerRadius: 26, style: .continuous)
                                .fill(LinearGradient(colors: [category.gradientStart, category.gradientEnd], startPoint: .topLeading, endPoint: .bottomTrailing))
                                .shadow(color: category.accentColor.opacity(0.30), radius: 16, x: 0, y: 8)
                        )

                        // Search bar
                        HStack(spacing: 10) {
                            Image(systemName: "magnifyingglass")
                                .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                            TextField(
                                language == .tamil ? "வாக்கியம் தேடுக..." : "Search phrases in English or Tamil...",
                                text: $searchText
                            )
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .textInputAutocapitalization(.never)
                            .disableAutocorrection(true)

                            if !searchText.isEmpty {
                                Button {
                                    searchText = ""
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Clear search")
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(SVTheme.cardSurface(for: colorScheme))
                                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(SVTheme.subtleBorder(for: colorScheme), lineWidth: 1))
                        )

                        // Optional Tamil voice hint notice
                        if language == .tamil && !speech.hasTamilVoice {
                            TamilVoiceNoticeCard()
                        }

                        // Cards grid or empty search state
                        if filteredCards.isEmpty {
                            VStack(spacing: 12) {
                                SVIllustrationView(kind: .sparkle, size: 70)
                                Text(language == .tamil ? "பொருத்தமான அட்டை இல்லை" : "No matching cards found")
                                    .font(.system(size: 18, weight: .bold, design: .rounded))
                                    .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                                Button {
                                    showAddSheet = true
                                } label: {
                                    Label(language == .tamil ? "புதிய அட்டை சேர்க்க" : "Create a Custom Card", systemImage: "plus.circle.fill")
                                        .font(.system(size: 14, weight: .bold, design: .rounded))
                                        .foregroundStyle(Color.white)
                                        .padding(.horizontal, 18)
                                        .padding(.vertical, 12)
                                        .background(Capsule().fill(SVTheme.brandGradient))
                                }
                                .buttonStyle(SVPressableCardStyle(scale: 0.95))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                        } else {
                            LazyVGrid(columns: columns, spacing: 16) {
                                ForEach(filteredCards) { card in
                                    CommunicationCardTileView(
                                        card: card,
                                        onEdit: card.isCustom ? { editingCard = card } : nil,
                                        onAddedToSentence: {
                                            showAddedToast(language == .tamil ? "வாக்கியத்தில் சேர்க்கப்பட்டது" : "Added to Sentence Builder")
                                        }
                                    )
                                }
                            }
                        }
                    }
                    .frame(maxWidth: 1180)
                    .padding(.horizontal, isWide ? 32 : 18)
                    .padding(.top, 12)
                    .padding(.bottom, (speech.isSpeaking || speech.hasLastSpoken) ? 182 : 112)
                    .frame(maxWidth: .infinity)
                }

                // Confirmation toast when a card is added to sentence builder
                if let addedToastText {
                    HStack(spacing: 10) {
                        Image(systemName: "text.badge.plus")
                            .foregroundStyle(SVTheme.brandIndigo)
                        Text(addedToastText)
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                        Button(language == .tamil ? "திற" : "Open") {
                            onJumpToBuilder()
                        }
                        .font(.system(size: 13, weight: .heavy, design: .rounded))
                        .foregroundStyle(SVTheme.brandIndigo)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        Capsule()
                            .fill(SVTheme.cardSurface(for: colorScheme))
                            .overlay(Capsule().stroke(SVTheme.brandIndigo.opacity(0.35), lineWidth: 1.2))
                            .shadow(color: Color.black.opacity(0.14), radius: 12, x: 0, y: 5)
                    )
                    .padding(.bottom, (speech.isSpeaking || speech.hasLastSpoken) ? 174 : 96)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .navigationTitle(category.displayTitle(for: language))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    SVHaptics.soft()
                    showAddSheet = true
                } label: {
                    Label(language == .tamil ? "சேர்" : "Add Card", systemImage: "plus.circle.fill")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                }
            }
        }
        .sheet(isPresented: $showAddSheet) {
            CustomCardEditorSheet(initialCategory: categoryKind, cardToEdit: nil)
                .environmentObject(store)
        }
        .sheet(item: $editingCard) { card in
            CustomCardEditorSheet(initialCategory: card.category, cardToEdit: card)
                .environmentObject(store)
        }
        .onDisappear {
            toastTask?.cancel()
        }
    }

    private func showAddedToast(_ message: String) {
        toastTask?.cancel()
        withAnimation(.spring(response: 0.30, dampingFraction: 0.78)) {
            addedToastText = message
        }
        toastTask = Task {
            try? await Task.sleep(nanoseconds: 2_600_000_000)
            guard !Task.isCancelled else { return }
            await MainActor.run {
                withAnimation(.easeOut(duration: 0.24)) {
                    addedToastText = nil
                }
            }
        }
    }
}

// MARK: Friendly Tamil Voice Availability Card
struct TamilVoiceNoticeCard: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "info.circle.fill")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(SVTheme.warningAmber)

            VStack(alignment: .leading, spacing: 4) {
                Text("Tamil Voice Not Installed Yet")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                Text("To hear natural Tamil speech offline, open iPad Settings → Accessibility → Spoken Content → Voices → Tamil and download a voice.")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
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
