import SwiftUI
import AVFoundation

// MARK: - Settings & Accessibility Screen
// Configure English/Tamil language, adjustable speech speed, system voices,
// text size, high-contrast borders, offline data reset, and voice availability guidance.

struct SettingsView: View {
    @EnvironmentObject private var store: AppStore
    @EnvironmentObject private var speech: SpeechService
    @Environment(\.colorScheme) private var colorScheme

    @State private var showResetAlert = false
    @State private var showClearHistoryAlert = false

    var body: some View {
        let language = store.settings.language

        GeometryReader { geometry in
            let isWide = geometry.size.width >= 820

            ZStack {
                SVAmbientBackground()

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        // Header
                        HStack(spacing: 14) {
                            SuperVoiceLogoView(size: 50)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(language == .tamil ? "அமைப்புகள்" : "Settings & Accessibility")
                                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                                    .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                                Text(language == .tamil
                                     ? "குரல் வேகம், மொழி மற்றும் அணுகல்தன்மை"
                                     : "Customize voice speed, language, and readability")
                                    .font(.system(size: 13, weight: .medium, design: .rounded))
                                    .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                            }
                            Spacer()
                        }

                        // Language Card
                        settingsCard(title: language == .tamil ? "மொழி" : "Language", icon: "globe") {
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(language == .tamil ? "பயன்பாட்டு மொழி" : "App & Speech Language")
                                        .font(.system(size: 16, weight: .bold, design: .rounded))
                                        .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                                    Text(language == .tamil ? "ஆங்கிலம் மற்றும் தமிழ் இடையே மாறவும்" : "Switch cleanly between English and Tamil")
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                                }
                                Spacer()
                                LanguageSwitcherPill()
                            }

                            if !speech.hasTamilVoice {
                                TamilVoiceNoticeCard()
                                    .padding(.top, 4)
                            }
                        }

                        // Speech Controls Card
                        settingsCard(title: language == .tamil ? "குரல் அமைப்புகள்" : "Text-to-Speech (AVSpeechSynthesizer)", icon: "speaker.wave.3.fill") {
                            // Speed slider + presets
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text(language == .tamil ? "பேச்சு வேகம்" : "Speech Speed")
                                        .font(.system(size: 16, weight: .bold, design: .rounded))
                                        .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                                    Spacer()
                                    Text(speedDescription(rate: store.settings.speechRate, language: language))
                                        .font(.system(size: 13, weight: .bold, design: .rounded))
                                        .foregroundStyle(SVTheme.brandIndigo)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 4)
                                        .background(Capsule().fill(SVTheme.brandIndigo.opacity(0.14)))
                                }

                                Slider(
                                    value: Binding(
                                        get: { store.settings.speechRate },
                                        set: { newValue in
                                            store.settings.speechRate = newValue
                                            store.saveSettings()
                                        }
                                    ),
                                    in: 0.30...0.64,
                                    step: 0.02
                                )
                                .tint(SVTheme.brandIndigo)

                                HStack(spacing: 8) {
                                    speedPresetButton(title: language == .tamil ? "மெதுவாக" : "Slow", rate: 0.34)
                                    speedPresetButton(title: language == .tamil ? "தெளிவு" : "Clear", rate: 0.42)
                                    speedPresetButton(title: language == .tamil ? "சாதாரணம்" : "Normal", rate: 0.48)
                                    speedPresetButton(title: language == .tamil ? "வேகம்" : "Fast", rate: 0.58)
                                }
                            }

                            Divider().padding(.vertical, 4)

                            // Voice pitch
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(language == .tamil ? "குரல் தொனி" : "Voice Pitch")
                                        .font(.system(size: 15, weight: .bold, design: .rounded))
                                        .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                                    Spacer()
                                    Text(String(format: "%.2fx", store.settings.speechPitch))
                                        .font(.system(size: 13, weight: .bold, design: .rounded))
                                        .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                                }

                                Slider(
                                    value: Binding(
                                        get: { store.settings.speechPitch },
                                        set: { newValue in
                                            store.settings.speechPitch = newValue
                                            speech.speechPitch = newValue
                                            store.saveSettings()
                                        }
                                    ),
                                    in: 0.80...1.25,
                                    step: 0.05
                                )
                                .tint(SVTheme.brandTeal)
                            }

                            Divider().padding(.vertical, 4)

                            // Voice pickers
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text(language == .tamil ? "ஆங்கிலக் குரல்" : "English Voice")
                                        .font(.system(size: 14, weight: .bold, design: .rounded))
                                        .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                                    Spacer()
                                    Picker("English Voice", selection: Binding(
                                        get: { store.settings.selectedEnglishVoiceID },
                                        set: {
                                            store.settings.selectedEnglishVoiceID = $0
                                            store.saveSettings()
                                        }
                                    )) {
                                        Text("Automatic").tag("")
                                        ForEach(speech.availableEnglishVoices, id: \.identifier) { voice in
                                            Text(speech.displayName(for: voice)).tag(voice.identifier)
                                        }
                                    }
                                    .pickerStyle(.menu)
                                }

                                HStack {
                                    Text(language == .tamil ? "தமிழ் குரல்" : "Tamil Voice")
                                        .font(.system(size: 14, weight: .bold, design: .rounded))
                                        .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                                    Spacer()
                                    if speech.availableTamilVoices.isEmpty {
                                        Text("Not installed")
                                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                                            .foregroundStyle(SVTheme.warningAmber)
                                    } else {
                                        Picker("Tamil Voice", selection: Binding(
                                            get: { store.settings.selectedTamilVoiceID },
                                            set: {
                                                store.settings.selectedTamilVoiceID = $0
                                                store.saveSettings()
                                            }
                                        )) {
                                            Text("Automatic").tag("")
                                            ForEach(speech.availableTamilVoices, id: \.identifier) { voice in
                                                Text(speech.displayName(for: voice)).tag(voice.identifier)
                                            }
                                        }
                                        .pickerStyle(.menu)
                                    }
                                }
                            }

                            // Test Voice + Stop + Refresh Voices buttons
                            HStack(spacing: 10) {
                                Button {
                                    SVHaptics.tap()
                                    let sample = language == .tamil
                                        ? "வணக்கம்! நான் சூப்பர் வாய்ஸ். உங்கள் செய்தியைத் தெளிவாகப் பேசுவேன்."
                                        : "Hello! I am Super Voice. I am ready to speak for you clearly."
                                    speech.speak(text: sample, language: language, cardID: "settings_test")
                                } label: {
                                    Label(language == .tamil ? "குரலைச் சோதிக்கவும்" : "Test Voice", systemImage: "play.fill")
                                        .font(.system(size: 14, weight: .bold, design: .rounded))
                                        .foregroundStyle(Color.white)
                                        .padding(.horizontal, 18)
                                        .padding(.vertical, 12)
                                        .frame(maxWidth: .infinity)
                                        .background(Capsule().fill(SVTheme.brandGradient))
                                }
                                .buttonStyle(SVPressableCardStyle(scale: 0.95))

                                Button {
                                    SVHaptics.soft()
                                    speech.stop()
                                } label: {
                                    Label(language == .tamil ? "நிறுத்து" : "Stop", systemImage: "stop.fill")
                                        .font(.system(size: 14, weight: .bold, design: .rounded))
                                        .foregroundStyle(SVTheme.emergencyStart)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 12)
                                        .background(Capsule().fill(SVTheme.emergencyStart.opacity(0.14)))
                                }
                                .buttonStyle(SVPressableCardStyle(scale: 0.95))

                                Button {
                                    SVHaptics.soft()
                                    speech.refreshAvailableVoices()
                                } label: {
                                    Image(systemName: "arrow.clockwise")
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundStyle(SVTheme.brandIndigo)
                                        .frame(width: 44, height: 44)
                                        .background(Circle().fill(SVTheme.brandIndigo.opacity(0.12)))
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Refresh installed system voices")
                            }
                            .padding(.top, 4)
                        }

                        // Accessibility Card
                        settingsCard(title: language == .tamil ? "அணுகல்தன்மை" : "Accessibility", icon: "figure.roll") {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(language == .tamil ? "எழுத்து அளவு" : "Card Text Size")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundStyle(SVTheme.primaryText(for: colorScheme))

                                HStack(spacing: 8) {
                                    ForEach(SVTextScale.allCases) { scaleOption in
                                        let isActive = store.settings.textScale == scaleOption
                                        Button {
                                            SVHaptics.soft()
                                            store.settings.textScale = scaleOption
                                            store.saveSettings()
                                        } label: {
                                            Text(scaleOption.title(for: language))
                                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                                .foregroundStyle(isActive ? Color.white : SVTheme.secondaryText(for: colorScheme))
                                                .padding(.vertical, 10)
                                                .frame(maxWidth: .infinity)
                                                .background(
                                                    Capsule()
                                                        .fill(isActive ? AnyShapeStyle(SVTheme.brandGradient) : AnyShapeStyle(SVTheme.subtleBorder(for: colorScheme)))
                                                )
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }

                            Toggle(isOn: Binding(
                                get: { store.settings.highContrastBorders },
                                set: {
                                    store.settings.highContrastBorders = $0
                                    store.saveSettings()
                                }
                            )) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(language == .tamil ? "அதிக மாறுபாடு விளிம்புகள்" : "High Contrast Card Borders")
                                        .font(.system(size: 15, weight: .bold, design: .rounded))
                                    Text(language == .tamil ? "அட்டைகளை இன்னும் தெளிவாகப் பிரிக்கவும்" : "Stronger outlines for clearer visual separation")
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                                }
                            }
                            .tint(SVTheme.brandIndigo)
                        }

                        // Offline Storage & Data Management
                        settingsCard(title: language == .tamil ? "ஆஃப்லைன் சேமிப்பகம்" : "Offline Data & Privacy", icon: "lock.shield.fill") {
                            VStack(alignment: .leading, spacing: 6) {
                                infoRow(label: language == .tamil ? "இணையம் தேவை" : "Internet Required", value: language == .tamil ? "இல்லை (100% ஆஃப்லைன்)" : "None (100% Offline)")
                                infoRow(label: language == .tamil ? "மொத்த அட்டைகள்" : "Built-in Phrases", value: "\(SVDefaultData.defaultCards.count)")
                                infoRow(label: language == .tamil ? "சுய அட்டைகள்" : "Custom Cards Saved", value: "\(store.customCards.count)")
                                infoRow(label: language == .tamil ? "விருப்ப அட்டைகள்" : "Favourites Saved", value: "\(store.favouriteCards.count)")
                                infoRow(label: language == .tamil ? "தமிழ் குரல்கள்" : "Installed Tamil Voices", value: "\(speech.availableTamilVoices.count)")
                            }

                            HStack(spacing: 10) {
                                Button {
                                    showClearHistoryAlert = true
                                } label: {
                                    Text(language == .tamil ? "விருப்பம் & வரலாற்றை அழி" : "Clear Favourites & Recents")
                                        .font(.system(size: 13, weight: .bold, design: .rounded))
                                        .foregroundStyle(SVTheme.warningAmber)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 11)
                                        .frame(maxWidth: .infinity)
                                        .background(Capsule().fill(SVTheme.warningAmber.opacity(0.14)))
                                }
                                .buttonStyle(.plain)

                                Button {
                                    showResetAlert = true
                                } label: {
                                    Text(language == .tamil ? "அமைப்பை மீட்டமை" : "Reset Settings")
                                        .font(.system(size: 13, weight: .bold, design: .rounded))
                                        .foregroundStyle(SVTheme.emergencyStart)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 11)
                                        .frame(maxWidth: .infinity)
                                        .background(Capsule().fill(SVTheme.emergencyStart.opacity(0.14)))
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.top, 4)
                        }

                        // About Footer
                        VStack(spacing: 4) {
                            Text("SUPER VOICE · Swift Student Challenge 2027")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                            Text("Native SwiftUI · AVFoundation · PhotosUI · 100% On-Device")
                                .font(.system(size: 11, weight: .medium, design: .rounded))
                                .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 4)
                    }
                    .frame(maxWidth: 860)
                    .padding(.horizontal, isWide ? 32 : 18)
                    .padding(.top, 14)
                    .padding(.bottom, (speech.isSpeaking || speech.hasLastSpoken) ? 182 : 112)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .alert("Reset Settings?", isPresented: $showResetAlert) {
            Button("Reset", role: .destructive) {
                store.resetAllUserSettings()
                speech.syncFromSettings(store.settings)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Language, voice speed, pitch, and text size will return to defaults. Your custom cards stay safe.")
        }
        .alert("Clear Favourites & Recent History?", isPresented: $showClearHistoryAlert) {
            Button("Clear", role: .destructive) {
                store.clearFavouritesAndRecents()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This removes starred favourites and recent phrase history. Your custom cards stay safe.")
        }
    }

    private func settingsCard<Content: View>(title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(SVTheme.brandIndigo)
                Text(title)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                    .textCase(.uppercase)
            }
            content()
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: SVTheme.Radius.card, style: .continuous)
                .fill(SVTheme.cardSurface(for: colorScheme))
                .overlay(
                    RoundedRectangle(cornerRadius: SVTheme.Radius.card, style: .continuous)
                        .stroke(SVTheme.cardBorder(for: colorScheme, highContrast: store.settings.highContrastBorders), lineWidth: store.settings.highContrastBorders ? 1.8 : 1.1)
                )
                .shadow(color: SVTheme.softShadow(for: colorScheme), radius: 12, x: 0, y: 5)
        )
    }

    private func speedPresetButton(title: String, rate: Double) -> some View {
        let isNear = abs(store.settings.speechRate - rate) < 0.025
        return Button {
            SVHaptics.soft()
            store.settings.speechRate = rate
            store.saveSettings()
        } label: {
            Text(title)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(isNear ? Color.white : SVTheme.secondaryText(for: colorScheme))
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(
                    Capsule()
                        .fill(isNear ? AnyShapeStyle(SVTheme.brandGradient) : AnyShapeStyle(SVTheme.subtleBorder(for: colorScheme)))
                )
        }
        .buttonStyle(.plain)
    }

    private func speedDescription(rate: Double, language: SVLanguage) -> String {
        if rate <= 0.37 {
            return language == .tamil ? "மெதுவாக" : "Slow"
        } else if rate <= 0.45 {
            return language == .tamil ? "தெளிவாக" : "Clear"
        } else if rate <= 0.53 {
            return language == .tamil ? "சாதாரணம்" : "Normal"
        } else {
            return language == .tamil ? "வேகமாக" : "Fast"
        }
    }

    private func infoRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(SVTheme.primaryText(for: colorScheme))
        }
    }
}
