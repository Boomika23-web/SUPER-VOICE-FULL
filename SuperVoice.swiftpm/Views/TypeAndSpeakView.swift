import SwiftUI

// MARK: - Type & Speak Screen (Custom Unicode Text-to-Speech)
// Allows users to type any sentence in any supported language (Unicode-safe),
// and speak, stop, replay, or save/reuse recent typed phrases offline.

struct TypeAndSpeakView: View {
    @EnvironmentObject private var store: AppStore
    @EnvironmentObject private var speech: SpeechService
    @Environment(\.colorScheme) private var colorScheme

    let onOpenEmergency: () -> Void
    let onOpenSettings: () -> Void

    @State private var inputText: String = ""
    @State private var showLanguagePicker = false
    @FocusState private var isEditorFocused: Bool

    var body: some View {
        let language = store.settings.language
        let scale = store.settings.textScale
        let hasVoice = speech.hasVoice(for: language)
        let activeVoice = speech.selectedVoice(for: language)
        let cleaned = inputText.trimmingCharacters(in: .whitespacesAndNewlines)

        GeometryReader { geometry in
            let isWide = geometry.size.width >= 860
            let hPadding: CGFloat = isWide ? 32 : 18

            ZStack {
                SVAmbientBackground()

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        // Header
                        HStack(alignment: .center, spacing: 12) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(language.isTamil ? "தட்டச்சு & பேசு" : "Type & Speak")
                                    .font(.system(size: scale.scaled(27), weight: .heavy, design: .rounded))
                                    .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                                Text(language.isTamil
                                     ? "எந்த மொழியிலும் வாக்கியம் தட்டச்சு செய்து கேளுங்கள்"
                                     : "Type any sentence in any installed language and speak it aloud")
                                    .font(.system(size: scale.scaled(13), weight: .medium, design: .rounded))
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
                                    .frame(width: 46, height: 46)
                                    .background(Circle().fill(SVTheme.emergencyGradient))
                            }
                            .buttonStyle(SVPressableCardStyle(scale: 0.92))
                            .accessibilityLabel("Open emergency help phrases")
                        }

                        // Active Language & Voice Selector Bar
                        HStack(spacing: 12) {
                            Button {
                                SVHaptics.soft()
                                showLanguagePicker = true
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "globe")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundStyle(SVTheme.brandIndigo)
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text(language.fullName)
                                            .font(.system(size: scale.scaled(14), weight: .bold, design: .rounded))
                                            .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                                            .lineLimit(1)
                                        Text(hasVoice
                                             ? (activeVoice.map { speech.displayName(for: $0) } ?? "System voice")
                                             : (language.isTamil ? "குரல் நிறுவப்படவில்லை" : "Voice not installed"))
                                            .font(.system(size: scale.chromeScaled(11), weight: .medium, design: .rounded))
                                            .foregroundStyle(hasVoice ? SVTheme.secondaryText(for: colorScheme) : SVTheme.warningAmber)
                                            .lineLimit(1)
                                    }
                                    Spacer(minLength: 4)
                                    Image(systemName: "chevron.down")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 11)
                                .background(
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .fill(SVTheme.cardSurface(for: colorScheme))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                                .stroke(SVTheme.cardBorder(for: colorScheme, highContrast: store.settings.highContrastBorders), lineWidth: 1.2)
                                        )
                                )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Change language or view voice. Currently \(language.fullName)")

                            Button {
                                SVHaptics.soft()
                                onOpenSettings()
                            } label: {
                                Image(systemName: "slider.horizontal.3")
                                    .font(.system(size: 17, weight: .bold))
                                    .foregroundStyle(SVTheme.brandIndigo)
                                    .frame(width: 48, height: 48)
                                    .background(
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .fill(SVTheme.brandIndigo.opacity(colorScheme == .dark ? 0.24 : 0.12))
                                    )
                            }
                            .buttonStyle(SVPressableCardStyle(scale: 0.92))
                            .accessibilityLabel("Open voice speed, pitch, and voice options")
                        }

                        // Unavailable Voice Warning Notice
                        if !hasVoice {
                            VoiceUnavailableNoticeCard(language: language)
                        }

                        // Large Unicode Text Input Box
                        VStack(alignment: .leading, spacing: 12) {
                            ZStack(alignment: .topLeading) {
                                if inputText.isEmpty {
                                    Text(placeholderText(for: language))
                                        .font(.system(size: scale.scaled(20), weight: .medium, design: .rounded))
                                        .foregroundStyle(SVTheme.secondaryText(for: colorScheme).opacity(0.62))
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 16)
                                        .allowsHitTesting(false)
                                }

                                TextEditor(text: $inputText)
                                    .focused($isEditorFocused)
                                    .font(.system(size: scale.scaled(20), weight: .medium, design: .rounded))
                                    .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                                    .scrollContentBackground(.hidden)
                                    .padding(.horizontal, 11)
                                    .padding(.vertical, 10)
                                    .frame(minHeight: 190)
                                    .accessibilityLabel("Custom sentence input box")
                                    .accessibilityHint("Type any text in Unicode to speak aloud")
                            }
                            .background(
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .fill(SVTheme.elevatedSurface(for: colorScheme))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                                            .stroke(
                                                isEditorFocused ? SVTheme.brandIndigo : SVTheme.cardBorder(for: colorScheme, highContrast: store.settings.highContrastBorders),
                                                lineWidth: isEditorFocused ? 2.2 : (store.settings.highContrastBorders ? 1.8 : 1.1)
                                            )
                                    )
                            )

                            // Character count + Clear button row
                            HStack {
                                Text("\(inputText.count) \(language.isTamil ? "எழுத்துக்கள்" : "characters") · Unicode")
                                    .font(.system(size: scale.chromeScaled(12), weight: .medium, design: .rounded))
                                    .foregroundStyle(SVTheme.secondaryText(for: colorScheme))

                                Spacer()

                                if !inputText.isEmpty {
                                    Button {
                                        SVHaptics.soft()
                                        inputText = ""
                                    } label: {
                                        Label(language.isTamil ? "அழி" : "Clear Text", systemImage: "xmark.circle.fill")
                                            .font(.system(size: scale.chromeScaled(13), weight: .bold, design: .rounded))
                                            .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel("Clear typed text")
                                }

                                if isEditorFocused {
                                    Button(language.isTamil ? "முடிந்தது" : "Hide Keyboard") {
                                        isEditorFocused = false
                                    }
                                    .font(.system(size: scale.chromeScaled(13), weight: .bold, design: .rounded))
                                    .foregroundStyle(SVTheme.brandIndigo)
                                    .padding(.leading, 10)
                                }
                            }

                            // Primary Action Buttons: Speak, Stop, Replay
                            HStack(spacing: 10) {
                                Button {
                                    SVHaptics.tap()
                                    isEditorFocused = false
                                    speech.speak(text: cleaned, language: language, cardID: "type_and_speak")
                                    if hasVoice {
                                        store.recordTypedPhrase(cleaned)
                                    }
                                } label: {
                                    HStack(spacing: 8) {
                                        Image(systemName: (speech.isSpeaking && speech.activeCardID == "type_and_speak") ? "waveform" : "speaker.wave.3.fill")
                                            .font(.system(size: 18, weight: .bold))
                                        Text(language.isTamil ? "பேசு" : "Speak")
                                            .font(.system(size: scale.scaled(17), weight: .bold, design: .rounded))
                                    }
                                    .foregroundStyle(Color.white)
                                    .padding(.vertical, 15)
                                    .frame(maxWidth: .infinity, minHeight: 54)
                                    .background(
                                        Capsule()
                                            .fill(cleaned.isEmpty ? AnyShapeStyle(Color.gray.opacity(0.45)) : AnyShapeStyle(SVTheme.brandGradient))
                                            .shadow(color: cleaned.isEmpty ? Color.clear : SVTheme.brandIndigo.opacity(0.30), radius: 10, x: 0, y: 5)
                                    )
                                }
                                .disabled(cleaned.isEmpty)
                                .buttonStyle(SVPressableCardStyle(scale: 0.96))
                                .accessibilityLabel("Speak entered text")

                                Button {
                                    SVHaptics.soft()
                                    speech.stop()
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: "stop.fill")
                                            .font(.system(size: 16, weight: .bold))
                                        Text(language.isTamil ? "நிறுத்து" : "Stop")
                                            .font(.system(size: scale.scaled(15), weight: .bold, design: .rounded))
                                    }
                                    .foregroundStyle(speech.isSpeaking ? Color.white : SVTheme.emergencyStart)
                                    .padding(.horizontal, 18)
                                    .padding(.vertical, 15)
                                    .frame(minHeight: 54)
                                    .background(
                                        Capsule()
                                            .fill(speech.isSpeaking ? SVTheme.emergencyStart : SVTheme.emergencyStart.opacity(0.14))
                                    )
                                }
                                .disabled(!speech.isSpeaking)
                                .opacity(speech.isSpeaking ? 1.0 : 0.55)
                                .buttonStyle(SVPressableCardStyle(scale: 0.95))
                                .accessibilityLabel("Stop speaking")

                                Button {
                                    SVHaptics.soft()
                                    isEditorFocused = false
                                    if !cleaned.isEmpty {
                                        speech.speak(text: cleaned, language: language, cardID: "type_and_speak")
                                        if hasVoice {
                                            store.recordTypedPhrase(cleaned)
                                        }
                                    } else {
                                        speech.replay()
                                    }
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: "arrow.counterclockwise")
                                            .font(.system(size: 16, weight: .bold))
                                        Text(language.isTamil ? "மீண்டும்" : "Replay")
                                            .font(.system(size: scale.scaled(15), weight: .bold, design: .rounded))
                                    }
                                    .foregroundStyle(SVTheme.brandIndigo)
                                    .padding(.horizontal, 18)
                                    .padding(.vertical, 15)
                                    .frame(minHeight: 54)
                                    .background(
                                        Capsule()
                                            .fill(SVTheme.brandIndigo.opacity(colorScheme == .dark ? 0.24 : 0.12))
                                    )
                                }
                                .disabled(cleaned.isEmpty && !speech.hasLastSpoken)
                                .opacity((cleaned.isEmpty && !speech.hasLastSpoken) ? 0.5 : 1.0)
                                .buttonStyle(SVPressableCardStyle(scale: 0.95))
                                .accessibilityLabel("Replay text")
                            }
                        }
                        .padding(18)
                        .background(
                            RoundedRectangle(cornerRadius: 26, style: .continuous)
                                .fill(SVTheme.cardSurface(for: colorScheme))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                                        .stroke(SVTheme.cardBorder(for: colorScheme, highContrast: store.settings.highContrastBorders), lineWidth: store.settings.highContrastBorders ? 2 : 1.2)
                                )
                                .shadow(color: SVTheme.softShadow(for: colorScheme), radius: 16, x: 0, y: 7)
                        )

                        // Quick Recent Typed Phrases
                        if !store.typedHistory.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Label(
                                        language.isTamil ? "சமீபத்தில் தட்டச்சு செய்தவை" : "Recent Typed Phrases",
                                        systemImage: "clock.arrow.circlepath"
                                    )
                                    .font(.system(size: scale.scaled(17), weight: .bold, design: .rounded))
                                    .foregroundStyle(SVTheme.primaryText(for: colorScheme))

                                    Spacer()

                                    Button(language.isTamil ? "அனைத்தும் அழி" : "Clear All") {
                                        SVHaptics.soft()
                                        store.clearTypedHistory()
                                    }
                                    .font(.system(size: scale.chromeScaled(12), weight: .bold, design: .rounded))
                                    .foregroundStyle(SVTheme.emergencyStart)
                                }

                                VStack(spacing: 10) {
                                    ForEach(store.typedHistory, id: \.self) { phrase in
                                        HStack(spacing: 12) {
                                            Button {
                                                SVHaptics.tap()
                                                inputText = phrase
                                                speech.speak(text: phrase, language: language, cardID: "type_and_speak")
                                            } label: {
                                                HStack(spacing: 12) {
                                                    Image(systemName: "speaker.wave.2.fill")
                                                        .font(.system(size: 15, weight: .bold))
                                                        .foregroundStyle(SVTheme.brandIndigo)
                                                        .frame(width: 36, height: 36)
                                                        .background(Circle().fill(SVTheme.brandIndigo.opacity(0.12)))

                                                    Text(phrase)
                                                        .font(.system(size: scale.scaled(15), weight: .semibold, design: .rounded))
                                                        .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                                                        .multilineTextAlignment(.leading)
                                                        .lineLimit(2)

                                                    Spacer(minLength: 4)
                                                }
                                                .contentShape(Rectangle())
                                            }
                                            .buttonStyle(.plain)
                                            .accessibilityLabel("Speak recent phrase: \(phrase)")

                                            Button {
                                                SVHaptics.soft()
                                                store.removeTypedPhrase(phrase)
                                            } label: {
                                                Image(systemName: "trash")
                                                    .font(.system(size: 13, weight: .bold))
                                                    .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                                                    .frame(width: 36, height: 36)
                                            }
                                            .buttonStyle(.plain)
                                            .accessibilityLabel("Delete recent phrase")
                                        }
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 10)
                                        .background(
                                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                                .fill(SVTheme.cardSurface(for: colorScheme))
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                                        .stroke(SVTheme.cardBorder(for: colorScheme, highContrast: store.settings.highContrastBorders), lineWidth: 1)
                                                )
                                        )
                                    }
                                }
                            }
                        }
                    }
                    .frame(maxWidth: 900)
                    .padding(.horizontal, hPadding)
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
    }

    private func placeholderText(for language: SVLanguage) -> String {
        switch language.code {
        case "ta": return "இங்கே தட்டச்சு செய்யுங்கள்..."
        case "hi": return "यहाँ टाइप करें..."
        case "es": return "Escribe aquí cualquier frase..."
        case "fr": return "Tapez une phrase ici..."
        case "ar": return "اكتب أي جملة هنا..."
        case "ja": return "ここに入力してください..."
        case "zh": return "在此输入任何句子..."
        default: return "Type anything you want to say..."
        }
    }
}
