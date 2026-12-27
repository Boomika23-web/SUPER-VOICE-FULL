import SwiftUI

// MARK: - Worldwide Language Picker Sheet
// Lists every language with installed Apple system voices, plus reference world languages
// clearly marked when no voice is installed yet. Never falsely claims unsupported languages work.

struct LanguagePickerSheet: View {
    @EnvironmentObject private var store: AppStore
    @EnvironmentObject private var speech: SpeechService
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    @State private var searchText = ""

    private var filteredInstalled: [SVLanguageOption] {
        filterOptions(speech.languageOptions.filter(\.isInstalled))
    }

    private var filteredUnavailable: [SVLanguageOption] {
        filterOptions(speech.languageOptions.filter { !$0.isInstalled })
    }

    private func filterOptions(_ list: [SVLanguageOption]) -> [SVLanguageOption] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return list }
        return list.filter { option in
            option.language.englishName.lowercased().contains(q)
                || option.language.nativeName.lowercased().contains(q)
                || option.language.code.lowercased().contains(q)
        }
    }

    var body: some View {
        let current = store.settings.language
        let scale = store.settings.textScale

        NavigationStack {
            List {
                // Honest Summary Section
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundStyle(SVTheme.successGreen)
                            Text("\(speech.installedLanguageCount) languages · \(speech.installedVoiceCount) voices installed on this device")
                                .font(.system(size: scale.scaled(14), weight: .bold, design: .rounded))
                                .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                        }

                        Text("Built-in communication cards are translated in English and Tamil. Selecting any other installed language uses its native Apple voice for Type & Speak and custom cards.")
                            .font(.system(size: scale.scaled(12), weight: .medium, design: .rounded))
                            .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.vertical, 4)
                }

                // Installed Languages
                if !filteredInstalled.isEmpty {
                    Section {
                        ForEach(filteredInstalled) { option in
                            languageRow(option, isSelected: option.language.code == current.code, scale: scale)
                        }
                    } header: {
                        Text("Installed on This Device (\(filteredInstalled.count))")
                    }
                }

                // Unavailable Reference Languages
                if !filteredUnavailable.isEmpty {
                    Section {
                        ForEach(filteredUnavailable) { option in
                            languageRow(option, isSelected: option.language.code == current.code, scale: scale)
                        }
                    } header: {
                        Text("Not Yet Installed (\(filteredUnavailable.count))")
                    } footer: {
                        Text("To add more languages offline, open iPad/iPhone Settings → Accessibility → Spoken Content → Voices, download a language, then tap Refresh.")
                    }
                }

                if filteredInstalled.isEmpty && filteredUnavailable.isEmpty {
                    Section {
                        Text("No languages match \"\(searchText)\".")
                            .font(.system(size: scale.scaled(14), weight: .medium, design: .rounded))
                            .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search language name or code")
            .navigationTitle("Select Language")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        SVHaptics.soft()
                        speech.refreshAvailableVoices()
                    } label: {
                        Label("Refresh", systemImage: "arrow.clockwise")
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                }
            }
        }
    }

    private func languageRow(_ option: SVLanguageOption, isSelected: Bool, scale: SVTextScale) -> some View {
        Button {
            SVHaptics.soft()
            store.updateLanguage(option.language)
            speech.preferredLanguage = option.language
            dismiss()
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(option.language.fullName)
                            .font(.system(size: scale.scaled(15), weight: .bold, design: .rounded))
                            .foregroundStyle(option.isInstalled ? SVTheme.primaryText(for: colorScheme) : SVTheme.secondaryText(for: colorScheme))

                        if option.language.hasBuiltInCardTranslations {
                            Text("Cards")
                                .font(.system(size: scale.chromeScaled(10), weight: .bold, design: .rounded))
                                .foregroundStyle(SVTheme.brandIndigo)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(SVTheme.brandIndigo.opacity(0.14)))
                        }
                    }

                    HStack(spacing: 8) {
                        if option.isInstalled {
                            Text("\(option.voiceCount) voice\(option.voiceCount == 1 ? "" : "s")")
                                .foregroundStyle(SVTheme.successGreen)
                            if option.hasFemaleVoice && option.hasMaleVoice {
                                Text("· Female & Male")
                                    .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                            } else if option.hasFemaleVoice {
                                Text("· Female")
                                    .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                            } else if option.hasMaleVoice {
                                Text("· Male")
                                    .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                            }
                            if option.enhancedCount > 0 {
                                Text("· Enhanced")
                                    .foregroundStyle(SVTheme.brandIndigo)
                            }
                        } else {
                            Label("Voice not installed", systemImage: "exclamationmark.triangle.fill")
                                .foregroundStyle(SVTheme.warningAmber)
                        }
                    }
                    .font(.system(size: scale.chromeScaled(11), weight: .semibold, design: .rounded))
                }

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(SVTheme.brandIndigo)
                }
            }
            .padding(.vertical, 4)
        }
        .accessibilityLabel("\(option.language.fullName), \(option.isInstalled ? "\(option.voiceCount) voices installed" : "voice not installed")")
    }
}
