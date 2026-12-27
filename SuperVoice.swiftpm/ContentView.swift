import SwiftUI

// MARK: - Root Application Shell
// Connects all 5 main areas: Home, Sentence Builder, Type & Speak, My Cards, and Settings.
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
                        onJumpToBuilder: { switchTab(.builder) },
                        onJumpToTypeSpeak: { switchTab(.typeSpeak) },
                        onJumpToCustom: { switchTab(.custom) }
                    )

                case .builder:
                    SentenceBuilderView(
                        onOpenEmergency: { showEmergencySheet = true }
                    )

                case .typeSpeak:
                    TypeAndSpeakView(
                        onOpenEmergency: { showEmergencySheet = true },
                        onOpenSettings: { switchTab(.settings) }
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
        .onChange(of: store.settings) { newSettings in
            speech.syncFromSettings(newSettings)
        }
        .onAppear {
            speech.syncFromSettings(store.settings)
        }
    }

    private func switchTab(_ tab: SVTab) {
        withAnimation(.spring(response: 0.30, dampingFraction: 0.78)) {
            selectedTab = tab
        }
    }

    // MARK: - Frosted Bottom Navigation Dock (5 Touch-Friendly Tabs)
    private var floatingDock: some View {
        let scale = store.settings.textScale

        return GeometryReader { geo in
            let showAllLabels = geo.size.width >= 680

            HStack {
                Spacer(minLength: 0)

                HStack(spacing: showAllLabels ? 6 : 4) {
                    ForEach(SVTab.allCases) { tab in
                        let isSelected = selectedTab == tab
                        Button {
                            SVHaptics.soft()
                            switchTab(tab)
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: tab.iconName)
                                    .font(.system(size: 16, weight: .bold))

                                if isSelected || showAllLabels {
                                    Text(tab.title(for: store.settings.language))
                                        .font(.system(size: scale.chromeScaled(12), weight: .bold, design: .rounded))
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
                            .padding(.horizontal, isSelected ? 15 : (showAllLabels ? 12 : 11))
                            .padding(.vertical, 12)
                            .frame(minWidth: 44, minHeight: 46)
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
                .padding(6)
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
            .padding(.horizontal, 10)
        }
        .frame(height: 66)
        .padding(.bottom, 10)
    }
}

enum SVTab: String, CaseIterable, Identifiable {
    case home
    case builder
    case typeSpeak
    case custom
    case settings

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .home: return "square.grid.2x2.fill"
        case .builder: return "text.bubble.fill"
        case .typeSpeak: return "keyboard.fill"
        case .custom: return "plus.square.on.square.fill"
        case .settings: return "slider.horizontal.3"
        }
    }

    func title(for language: SVLanguage) -> String {
        switch self {
        case .home:
            return language.isTamil ? "முகப்பு" : "Home"
        case .builder:
            return language.isTamil ? "வாக்கியம்" : "Sentence"
        case .typeSpeak:
            return language.isTamil ? "தட்டச்சு" : "Type & Speak"
        case .custom:
            return language.isTamil ? "சுய அட்டை" : "My Cards"
        case .settings:
            return language.isTamil ? "அமைப்பு" : "Settings"
        }
    }

    func accessibilityLabel(for language: SVLanguage) -> String {
        title(for: language) + (language.isTamil ? " தாவல்" : " tab")
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environmentObject(AppStore())
            .environmentObject(SpeechService())
    }
}
