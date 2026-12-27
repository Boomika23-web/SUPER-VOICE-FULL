import SwiftUI
import AVFoundation

// MARK: - Settings & Accessibility Screen
// Worldwide language picker, multiple voices (gender/quality) with per-voice Preview button,
// speech speed & pitch controls, 4-level app-wide text size (Small / Medium / Large / Extra Large),
// high-contrast borders, offline data stats & reset.

struct SettingsView: View {
    @EnvironmentObject private var store: AppStore
    @EnvironmentObject private var speech: SpeechService
    @Environment(\.colorScheme) private var colorScheme

    @State private var showLanguagePicker = false
    @State private var showResetAlert = false
    @State private var showClearHistoryAlert = false

    var body: some View {
        let language = store.settings.language
        let scale = store.settings.textScale
        let allVoicesForLang = speech.voices(for: language.code, genderFilter: .all)
        let filteredVoices = speech.voices(for: language.code, genderFilter: store.settings.voiceGenderFilter)
        let selectedVoiceID = store.settings.selectedVoiceID(for: language.code)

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
                                Text(language.isTamil ? "அமைப்புகள்" : "Settings & Accessibility")
                                    .font(.system(size: scale.scaled(26), weight: .heavy, design: .rounded))
                                    .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                                Text(language.isTamil
                                     ? "குரல், மொழி, வேகம் மற்றும் எழுத்து அளவு"
                                     : "Choose language, voice, speed, pitch, and text size")
                                    .font(.system(size: scale.scaled(13), weight: .medium, design: .rounded))
                                    .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                            }
                            Spacer()
                        }

                        // Worldwide Language Card
                        settingsCard(title: language.isTamil ? "உலக மொழி ஆதரவு" : "Worldwide Languages", icon: "globe", scale: scale) {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(language.fullName)
                                        .font(.system(size: scale.scaled(17), weight: .bold, design: .rounded))
                                        .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                                    Text("\(speech.installedLanguageCount) languages · \(speech.installedVoiceCount) system voices installed")
                                        .font(.system(size: scale.scaled(12), weight: .medium, design: .rounded))
                                        .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                                }
                                Spacer()
                                Button {
                                    SVHaptics.soft()
                                    showLanguagePicker = true
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: "globe")
                                        Text(language.isTamil ? "மாற்று" : "Choose")
                                    }
                                    .font(.system(size: scale.chromeScaled(13), weight: .bold, design: .rounded))
                                    .foregroundStyle(Color.white)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 10)
                                    .background(Capsule().fill(SVTheme.brandGradient))
                                }
                                .buttonStyle(SVPressableCardStyle(scale: 0.95))
                                .accessibilityLabel("Open worldwide language picker")
                            }

                            if !language.hasBuiltInCardTranslations {
                                HStack(alignment: .top, spacing: 10) {
                                    Image(systemName: "info.circle.fill")
                                        .foregroundStyle(SVTheme.brandIndigo)
                                    Text("Built-in card text is available in English and Tamil. \(language.englishName) voice is used for Type & Speak and your custom cards.")
                                        .font(.system(size: scale.scaled(12), weight: .medium, design: .rounded))
                                        .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                .padding(12)
                                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(SVTheme.brandIndigo.opacity(0.09)))
                            }

                            if !speech.hasVoice(for: language) {
                                VoiceUnavailableNoticeCard(language: language)
                            }
                        }

                        // Speech Speed & Pitch Card
                        settingsCard(title: language.isTamil ? "பேச்சு வேகம் & தொனி" : "Speech Speed & Pitch", icon: "waveform", scale: scale) {
                            // Speed slider + presets
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text(language.isTamil ? "பேச்சு வேகம்" : "Speech Speed")
                                        .font(.system(size: scale.scaled(16), weight: .bold, design: .rounded))
                                        .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                                    Spacer()
                                    Text(speedDescription(rate: store.settings.speechRate, language: language))
                                        .font(.system(size: scale.chromeScaled(13), weight: .bold, design: .rounded))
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
                                            speech.speechRate = newValue
                                            store.saveSettings()
                                        }
                                    ),
                                    in: 0.30...0.64,
                                    step: 0.02
                                )
                                .tint(SVTheme.brandIndigo)
                                .accessibilityLabel("Speech speed slider")

                                HStack(spacing: 8) {
                                    speedPresetButton(title: language.isTamil ? "மெதுவாக" : "Slow", rate: 0.34, scale: scale)
                                    speedPresetButton(title: language.isTamil ? "தெளிவு" : "Clear", rate: 0.42, scale: scale)
                                    speedPresetButton(title: language.isTamil ? "சாதாரணம்" : "Normal", rate: 0.48, scale: scale)
                                    speedPresetButton(title: language.isTamil ? "வேகம்" : "Fast", rate: 0.58, scale: scale)
                                }
                            }

                            Divider().padding(.vertical, 4)

                            // Voice pitch slider + presets
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text(language.isTamil ? "குரல் தொனி" : "Voice Pitch")
                                        .font(.system(size: scale.scaled(16), weight: .bold, design: .rounded))
                                        .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                                    Spacer()
                                    Text(String(format: "%.2fx", store.settings.speechPitch))
                                        .font(.system(size: scale.chromeScaled(13), weight: .bold, design: .rounded))
                                        .foregroundStyle(SVTheme.brandTeal)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 4)
                                        .background(Capsule().fill(SVTheme.brandTeal.opacity(0.14)))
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
                                    in: 0.65...1.45,
                                    step: 0.05
                                )
                                .tint(SVTheme.brandTeal)
                                .accessibilityLabel("Voice pitch slider")

                                HStack(spacing: 8) {
                                    pitchPresetButton(title: language.isTamil ? "தாழ்வு" : "Low", pitch: 0.80, scale: scale)
                                    pitchPresetButton(title: language.isTamil ? "சாதாரணம்" : "Normal", pitch: 1.00, scale: scale)
                                    pitchPresetButton(title: language.isTamil ? "உயர்வு" : "High", pitch: 1.25, scale: scale)
                                }

                                Text("Pitch adjustment is applied via AVSpeechUtterance.pitchMultiplier (exact effect varies by Apple system voice).")
                                    .font(.system(size: scale.chromeScaled(11), weight: .medium, design: .rounded))
                                    .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                            }

                            // Test Voice + Stop + Refresh buttons
                            HStack(spacing: 10) {
                                Button {
                                    SVHaptics.tap()
                                    if let activeVoice = speech.selectedVoice(for: language) {
                                        speech.previewVoice(activeVoice, rate: store.settings.speechRate, pitch: store.settings.speechPitch)
                                    } else {
                                        let sample = language.isTamil
                                            ? "வணக்கம்! நான் சூப்பர் வாய்ஸ்."
                                            : "Hello! I am Super Voice. I am ready to speak for you clearly."
                                        speech.speak(text: sample, language: language, cardID: "settings_test")
                                    }
                                } label: {
                                    Label(language.isTamil ? "குரலைச் சோதிக்கவும்" : "Test Current Voice", systemImage: "play.fill")
                                        .font(.system(size: scale.chromeScaled(14), weight: .bold, design: .rounded))
                                        .foregroundStyle(Color.white)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 12)
                                        .frame(maxWidth: .infinity, minHeight: 46)
                                        .background(Capsule().fill(SVTheme.brandGradient))
                                }
                                .buttonStyle(SVPressableCardStyle(scale: 0.95))

                                Button {
                                    SVHaptics.soft()
                                    speech.stop()
                                } label: {
                                    Label(language.isTamil ? "நிறுத்து" : "Stop", systemImage: "stop.fill")
                                        .font(.system(size: scale.chromeScaled(14), weight: .bold, design: .rounded))
                                        .foregroundStyle(SVTheme.emergencyStart)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 12)
                                        .frame(minHeight: 46)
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
                                        .frame(width: 46, height: 46)
                                        .background(Circle().fill(SVTheme.brandIndigo.opacity(0.12)))
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Refresh installed system voices")
                            }
                            .padding(.top, 4)
                        }

                        // Multiple Voice Options Card (Gender + Quality + Preview per Voice!)
                        settingsCard(title: "\(language.englishName) Voices (\(allVoicesForLang.count))", icon: "person.wave.2.fill", scale: scale) {
                            if allVoicesForLang.isEmpty {
                                Text("No voices are currently installed for \(language.englishName) on this device.")
                                    .font(.system(size: scale.scaled(14), weight: .medium, design: .rounded))
                                    .foregroundStyle(SVTheme.warningAmber)
                            } else {
                                // Gender filter pills when gender metadata is available
                                if speech.hasGenderChoice(for: language.code) {
                                    HStack(spacing: 8) {
                                        ForEach(SVVoiceGenderFilter.allCases) { filter in
                                            let isActive = store.settings.voiceGenderFilter == filter
                                            Button {
                                                SVHaptics.soft()
                                                store.settings.voiceGenderFilter = filter
                                                store.saveSettings()
                                            } label: {
                                                Text(filter.title(for: language))
                                                    .font(.system(size: scale.chromeScaled(12), weight: .bold, design: .rounded))
                                                    .foregroundStyle(isActive ? Color.white : SVTheme.secondaryText(for: colorScheme))
                                                    .padding(.vertical, 8)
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

                                // Automatic Best Voice row
                                voiceRow(
                                    title: language.isTamil ? "தானியங்கி (சிறந்த குரல்)" : "Automatic (Best Installed)",
                                    subtitle: "Uses highest quality installed \(language.englishName) voice",
                                    isSelected: selectedVoiceID.isEmpty,
                                    onSelect: {
                                        SVHaptics.soft()
                                        store.updateSelectedVoice("", for: language.code)
                                    },
                                    onPreview: {
                                        SVHaptics.tap()
                                        if let best = speech.voices(for: language.code).first {
                                            speech.previewVoice(best, rate: store.settings.speechRate, pitch: store.settings.speechPitch)
                                        }
                                    },
                                    scale: scale
                                )

                                // Individual Voice Rows with Preview Buttons
                                if filteredVoices.isEmpty {
                                    Text("No voices match the selected gender filter for \(language.englishName). Switch to All to see available voices.")
                                        .font(.system(size: scale.scaled(12), weight: .medium, design: .rounded))
                                        .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                                        .padding(.vertical, 6)
                                } else {
                                    ForEach(filteredVoices, id: \.identifier) { voice in
                                        let isChosen = selectedVoiceID == voice.identifier
                                        let subtitle = "\(voice.language) · \(speech.genderLabel(for: voice)) · \(speech.qualityLabel(for: voice))"
                                        voiceRow(
                                            title: voice.name,
                                            subtitle: subtitle,
                                            isSelected: isChosen,
                                            onSelect: {
                                                SVHaptics.soft()
                                                store.updateSelectedVoice(voice.identifier, for: language.code)
                                            },
                                            onPreview: {
                                                SVHaptics.tap()
                                                speech.previewVoice(voice, rate: store.settings.speechRate, pitch: store.settings.speechPitch)
                                            },
                                            scale: scale
                                        )
                                    }
                                }
                            }
                        }

                        // Accessibility & Text Size Card (Small, Medium, Large, Extra Large)
                        settingsCard(title: language.isTamil ? "அணுகல்தன்மை & எழுத்து அளவு" : "Accessibility & Text Size", icon: "textformat.size", scale: scale) {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text(language.isTamil ? "எழுத்து அளவு" : "App Text Size")
                                        .font(.system(size: scale.scaled(16), weight: .bold, design: .rounded))
                                        .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                                    Spacer()
                                    Text(scale.title(for: language))
                                        .font(.system(size: scale.chromeScaled(12), weight: .bold, design: .rounded))
                                        .foregroundStyle(SVTheme.brandIndigo)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 4)
                                        .background(Capsule().fill(SVTheme.brandIndigo.opacity(0.14)))
                                }

                                // 4 Clear Options: Small, Medium, Large, Extra Large
                                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                                    ForEach(SVTextScale.allCases) { scaleOption in
                                        let isActive = store.settings.textScale == scaleOption
                                        Button {
                                            SVHaptics.soft()
                                            withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
                                                store.settings.textScale = scaleOption
                                                store.saveSettings()
                                            }
                                        } label: {
                                            Text(scaleOption.title(for: language))
                                                .font(.system(size: scaleOption.scaled(14), weight: .bold, design: .rounded))
                                                .foregroundStyle(isActive ? Color.white : SVTheme.primaryText(for: colorScheme))
                                                .padding(.vertical, 12)
                                                .frame(maxWidth: .infinity, minHeight: 46)
                                                .background(
                                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                        .fill(isActive ? AnyShapeStyle(SVTheme.brandGradient) : AnyShapeStyle(SVTheme.subtleBorder(for: colorScheme)))
                                                )
                                        }
                                        .buttonStyle(.plain)
                                        .accessibilityLabel("Text size \(scaleOption.title(for: language))")
                                        .accessibilityAddTraits(isActive ? [.isSelected] : [])
                                    }
                                }

                                // Live sample preview so user sees the size change immediately
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(language.isTamil ? "மாதிரி உரை" : "Preview")
                                        .font(.system(size: scale.chromeScaled(11), weight: .bold, design: .rounded))
                                        .foregroundStyle(SVTheme.brandIndigo)
                                        .textCase(.uppercase)
                                    Text(language.isTamil ? "எனக்குத் தண்ணீர் வேண்டும்" : "I need water")
                                        .font(.system(size: scale.scaled(19), weight: .bold, design: .rounded))
                                        .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                                }
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(SVTheme.elevatedSurface(for: colorScheme))
                                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(SVTheme.subtleBorder(for: colorScheme), lineWidth: 1))
                                )
                            }

                            Toggle(isOn: Binding(
                                get: { store.settings.highContrastBorders },
                                set: {
                                    store.settings.highContrastBorders = $0
                                    store.saveSettings()
                                }
                            )) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(language.isTamil ? "அதிக மாறுபாடு விளிம்புகள்" : "High Contrast Card Borders")
                                        .font(.system(size: scale.scaled(15), weight: .bold, design: .rounded))
                                    Text(language.isTamil ? "அட்டைகளை இன்னும் தெளிவாகப் பிரிக்கவும்" : "Stronger outlines for clearer visual separation")
                                        .font(.system(size: scale.scaled(12), weight: .medium, design: .rounded))
                                        .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                                }
                            }
                            .tint(SVTheme.brandIndigo)
                        }

                        // Offline Storage & Data Management
                        settingsCard(title: language.isTamil ? "ஆஃப்லைன் சேமிப்பகம்" : "Offline Data & Privacy", icon: "lock.shield.fill", scale: scale) {
                            VStack(alignment: .leading, spacing: 6) {
                                infoRow(label: language.isTamil ? "இணையம் தேவை" : "Internet Required", value: language.isTamil ? "இல்லை (100% ஆஃப்லைன்)" : "None (100% Offline)", scale: scale)
                                infoRow(label: language.isTamil ? "மொத்த அட்டைகள்" : "Built-in Phrases", value: "\(SVDefaultData.defaultCards.count)", scale: scale)
                                infoRow(label: language.isTamil ? "சுய அட்டைகள்" : "Custom Cards Saved", value: "\(store.customCards.count)", scale: scale)
                                infoRow(label: language.isTamil ? "விருப்ப அட்டைகள்" : "Favourites Saved", value: "\(store.favouriteCards.count)", scale: scale)
                                infoRow(label: language.isTamil ? "நிறுவிய மொழிகள்" : "Installed System Languages", value: "\(speech.installedLanguageCount)", scale: scale)
                                infoRow(label: language.isTamil ? "நிறுவிய குரல்கள்" : "Installed System Voices", value: "\(speech.installedVoiceCount)", scale: scale)
                            }

                            HStack(spacing: 10) {
                                Button {
                                    showClearHistoryAlert = true
                                } label: {
                                    Text(language.isTamil ? "விருப்பம் & வரலாற்றை அழி" : "Clear Favourites & Recents")
                                        .font(.system(size: scale.chromeScaled(13), weight: .bold, design: .rounded))
                                        .foregroundStyle(SVTheme.warningAmber)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 12)
                                        .frame(maxWidth: .infinity)
                                        .background(Capsule().fill(SVTheme.warningAmber.opacity(0.14)))
                                }
                                .buttonStyle(.plain)

                                Button {
                                    showResetAlert = true
                                } label: {
                                    Text(language.isTamil ? "அமைப்பை மீட்டமை" : "Reset Settings")
                                        .font(.system(size: scale.chromeScaled(13), weight: .bold, design: .rounded))
                                        .foregroundStyle(SVTheme.emergencyStart)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 12)
                                        .frame(maxWidth: .infinity)
                                        .background(Capsule().fill(SVTheme.emergencyStart.opacity(0.14)))
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.top, 4)
                        }

                        // About Footer
                        VStack(spacing: 4) {
                            Text("SUPER VOICE · Picture-Based AAC")
                                .font(.system(size: scale.chromeScaled(13), weight: .bold, design: .rounded))
                                .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                            Text("Native SwiftUI · AVFoundation · PhotosUI · 100% On-Device")
                                .font(.system(size: scale.chromeScaled(11), weight: .medium, design: .rounded))
                                .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 4)
                    }
                    .frame(maxWidth: 860)
                    .padding(.horizontal, isWide ? 32 : 18)
                    .padding(.top, 14)
                    .padding(.bottom, (speech.isSpeaking || speech.hasLastSpoken) ? 186 : 116)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .sheet(isPresented: $showLanguagePicker) {
            LanguagePickerSheet()
                .environmentObject(store)
                .environmentObject(speech)
        }
        .alert("Reset Settings?", isPresented: $showResetAlert) {
            Button("Reset", role: .destructive) {
                store.resetAllUserSettings()
                speech.syncFromSettings(store.settings)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Language, voice preferences, speed, pitch, and text size will return to defaults. Your custom cards stay safe.")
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

    private func voiceRow(
        title: String,
        subtitle: String,
        isSelected: Bool,
        onSelect: @escaping () -> Void,
        onPreview: @escaping () -> Void,
        scale: SVTextScale
    ) -> some View {
        HStack(spacing: 12) {
            Button(action: onSelect) {
                HStack(spacing: 10) {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(isSelected ? SVTheme.brandIndigo : SVTheme.secondaryText(for: colorScheme).opacity(0.6))

                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(.system(size: scale.scaled(14), weight: .bold, design: .rounded))
                            .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                        Text(subtitle)
                            .font(.system(size: scale.chromeScaled(11), weight: .medium, design: .rounded))
                            .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                            .lineLimit(1)
                    }

                    Spacer(minLength: 4)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(title), \(subtitle)")
            .accessibilityAddTraits(isSelected ? [.isSelected] : [])

            Button(action: onPreview) {
                HStack(spacing: 4) {
                    Image(systemName: "play.fill")
                        .font(.system(size: 11, weight: .bold))
                    Text("Preview")
                        .font(.system(size: scale.chromeScaled(11), weight: .bold, design: .rounded))
                }
                .foregroundStyle(SVTheme.brandIndigo)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .frame(minHeight: 36)
                .background(Capsule().fill(SVTheme.brandIndigo.opacity(colorScheme == .dark ? 0.24 : 0.12)))
            }
            .buttonStyle(SVPressableCardStyle(scale: 0.93))
            .accessibilityLabel("Preview voice \(title)")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isSelected ? SVTheme.brandIndigo.opacity(colorScheme == .dark ? 0.16 : 0.08) : SVTheme.elevatedSurface(for: colorScheme))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(isSelected ? SVTheme.brandIndigo.opacity(0.45) : SVTheme.subtleBorder(for: colorScheme), lineWidth: 1)
                )
        )
    }

    private func settingsCard<Content: View>(title: String, icon: String, scale: SVTextScale, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(SVTheme.brandIndigo)
                Text(title)
                    .font(.system(size: scale.chromeScaled(13), weight: .bold, design: .rounded))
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

    private func speedPresetButton(title: String, rate: Double, scale: SVTextScale) -> some View {
        let isNear = abs(store.settings.speechRate - rate) < 0.025
        return Button {
            SVHaptics.soft()
            store.settings.speechRate = rate
            speech.speechRate = rate
            store.saveSettings()
        } label: {
            Text(title)
                .font(.system(size: scale.chromeScaled(12), weight: .bold, design: .rounded))
                .foregroundStyle(isNear ? Color.white : SVTheme.secondaryText(for: colorScheme))
                .padding(.vertical, 9)
                .frame(maxWidth: .infinity)
                .background(
                    Capsule()
                        .fill(isNear ? AnyShapeStyle(SVTheme.brandGradient) : AnyShapeStyle(SVTheme.subtleBorder(for: colorScheme)))
                )
        }
        .buttonStyle(.plain)
    }

    private func pitchPresetButton(title: String, pitch: Double, scale: SVTextScale) -> some View {
        let isNear = abs(store.settings.speechPitch - pitch) < 0.04
        return Button {
            SVHaptics.soft()
            store.settings.speechPitch = pitch
            speech.speechPitch = pitch
            store.saveSettings()
        } label: {
            Text(title)
                .font(.system(size: scale.chromeScaled(12), weight: .bold, design: .rounded))
                .foregroundStyle(isNear ? Color.white : SVTheme.secondaryText(for: colorScheme))
                .padding(.vertical, 9)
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
            return language.isTamil ? "மெதுவாக" : "Slow"
        } else if rate <= 0.45 {
            return language.isTamil ? "தெளிவாக" : "Clear"
        } else if rate <= 0.53 {
            return language.isTamil ? "சாதாரணம்" : "Normal"
        } else {
            return language.isTamil ? "வேகமாக" : "Fast"
        }
    }

    private func infoRow(label: String, value: String, scale: SVTextScale) -> some View {
        HStack {
            Text(label)
                .font(.system(size: scale.scaled(14), weight: .medium, design: .rounded))
                .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
            Spacer()
            Text(value)
                .font(.system(size: scale.scaled(14), weight: .bold, design: .rounded))
                .foregroundStyle(SVTheme.primaryText(for: colorScheme))
        }
    }
}
