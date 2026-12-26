import SwiftUI

// MARK: - Root Application Shell
// Connects all 4 main areas: Home, Sentence Builder, Custom & Favourites, and Settings.
// Keeps the Speaking Banner and Emergency Help sheet accessible everywhere.

struct ContentView: View {
    @EnvironmentObject private var store: AppStore
    @EnvironmentObject private var speech: SpeechService
    @Environment(\.colorScheme) private var colorScheme

    @State private var selectedTab: SVTab = .home
    @State private var showEmergencySheet = false

    var body: some View {
        ZStack(alignment: .bottom) {
            SVTheme.canvasBackground(for: colorScheme)
                .ignoresSafeArea()

            // Active workspace tab
            Group {
                switch selectedTab {
                case .home:
                    HomeView(
                        onOpenEmergency: { showEmergencySheet = true },
                        onJumpToBuilder: {
                            withAnimation(.spring(response: 0.30, dampingFraction: 0.78)) {
                                selectedTab = .builder
                            }
                        },
                        onJumpToCustom: {
                            withAnimation(.spring(response: 0.30, dampingFraction: 0.78)) {
                                selectedTab = .custom
                            }
                        }
                    )

                case .builder:
                    SentenceBuilderView(
                        onOpenEmergency: { showEmergencySheet = true }
                    )

                case .custom:
                    CustomCardsView()

                case .settings:
                    SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Persistent floating Speaking Control Banner + Navigation Dock
            VStack(spacing: 10) {
                if speech.isSpeaking || speech.hasLastSpoken {
                    SpeakingBannerView()
                        .padding(.horizontal, 16)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                floatingDock
            }
            .animation(.spring(response: 0.34, dampingFraction: 0.80), value: speech.isSpeaking)
            .animation(.spring(response: 0.34, dampingFraction: 0.80), value: speech.hasLastSpoken)
        }
        .sheet(isPresented: $showEmergencySheet) {
            EmergencyHelpSheet()
                .environmentObject(store)
                .environmentObject(speech)
        }
        .onChange(of: store.settings.language) { newLanguage in
            speech.preferredLanguage = newLanguage
        }
        .onChange(of: store.settings.speechRate) { newRate in
            speech.speechRate = newRate
        }
        .onChange(of: store.settings.selectedEnglishVoiceID) { newID in
            speech.selectedEnglishVoiceID = newID
        }
        .onChange(of: store.settings.selectedTamilVoiceID) { newID in
            speech.selectedTamilVoiceID = newID
        }
        .onAppear {
            speech.syncFromSettings(store.settings)
        }
    }

    // MARK: - Frosted Bottom Navigation Dock
    private var floatingDock: some View {
        GeometryReader { geo in
            let showAllLabels = geo.size.width >= 560

            HStack {
                Spacer(minLength: 0)

                HStack(spacing: 6) {
                    ForEach(SVTab.allCases) { tab in
                        let isSelected = selectedTab == tab
                        Button {
                            SVHaptics.soft()
                            withAnimation(.spring(response: 0.30, dampingFraction: 0.74)) {
                                selectedTab = tab
                            }
                        } label: {
                            HStack(spacing: 7) {
                                Image(systemName: tab.iconName)
                                    .font(.system(size: 16, weight: .bold))

                                if isSelected || showAllLabels {
                                    Text(tab.title(for: store.settings.language))
                                        .font(.system(size: 13 * store.settings.textScale.shortFactor, weight: .bold, design: .rounded))
                                        .lineLimit(1)
                                }

                                if tab == .builder && !store.sentenceTokens.isEmpty && !isSelected {
                                    Text("\(store.sentenceTokens.count)")
                                        .font(.system(size: 10, weight: .heavy, design: .rounded))
                                        .foregroundStyle(Color.white)
                                        .padding(.horizontal, 5)
                                        .padding(.vertical, 2)
                                        .background(Capsule().fill(SVTheme.brandIndigo))
                                }
                            }
                            .foregroundStyle(isSelected ? Color.white : SVTheme.secondaryText(for: colorScheme))
                            .padding(.horizontal, isSelected ? 18 : 14)
                            .padding(.vertical, 12)
                            .frame(minHeight: 46)
                            .background {
                                if isSelected {
                                    Capsule()
                                        .fill(SVTheme.brandGradient)
                                        .shadow(color: SVTheme.brandIndigo.opacity(0.30), radius: 8, x: 0, y: 4)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(tab.accessibilityLabel(for: store.settings.language))
                        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
                    }
                }
                .padding(7)
                .background(
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .overlay(
                            Capsule()
                                .stroke(
                                    SVTheme.cardBorder(for: colorScheme, highContrast: store.settings.highContrastBorders),
                                    lineWidth: store.settings.highContrastBorders ? 1.8 : 1
                                )
                        )
                        .shadow(
                            color: Color.black.opacity(colorScheme == .dark ? 0.44 : 0.13),
                            radius: 20,
                            x: 0,
                            y: 9
                        )
                )

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
        }
        .frame(height: 66)
        .padding(.bottom, 10)
    }
}

enum SVTab: String, CaseIterable, Identifiable {
    case home
    case builder
    case custom
    case settings

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .home: return "square.grid.2x2.fill"
        case .builder: return "text.bubble.fill"
        case .custom: return "plus.square.on.square.fill"
        case .settings: return "slider.horizontal.3"
        }
    }

    func title(for language: SVLanguage) -> String {
        switch self {
        case .home:
            return language == .tamil ? "முகப்பு" : "Home"
        case .builder:
            return language == .tamil ? "வாக்கியம்" : "Sentence"
        case .custom:
            return language == .tamil ? "சுய அட்டை" : "My Cards"
        case .settings:
            return language == .tamil ? "அமைப்பு" : "Settings"
        }
    }

    func accessibilityLabel(for language: SVLanguage) -> String {
        title(for: language) + (language == .tamil ? " தாவல்" : " tab")
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environmentObject(AppStore())
            .environmentObject(SpeechService())
    }
}
