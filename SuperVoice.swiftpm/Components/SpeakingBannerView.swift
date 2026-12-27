import SwiftUI

// MARK: - Persistent Live Speech Control Banner
// Shows animated sound bars, the spoken sentence, active voice name, Replay, Stop, and Close controls.

struct SpeakingBannerView: View {
    @EnvironmentObject private var store: AppStore
    @EnvironmentObject private var speech: SpeechService
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var wavePulse = false

    var body: some View {
        let language = store.settings.language
        let scale = store.settings.textScale

        HStack(spacing: 12) {
            // Animated acoustic bars or calm speaker icon
            ZStack {
                Circle()
                    .fill(speech.isSpeaking
                          ? SVTheme.brandGradient
                          : LinearGradient(colors: [SVTheme.brandIndigo.opacity(0.18), SVTheme.brandTeal.opacity(0.18)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 42, height: 42)

                if speech.isSpeaking {
                    HStack(spacing: 3) {
                        waveBar(minH: 8, maxH: 18, phase: wavePulse)
                        waveBar(minH: 12, maxH: 22, phase: !wavePulse)
                        waveBar(minH: 7, maxH: 16, phase: wavePulse)
                    }
                } else if speech.statusNotice != nil && !speech.lastUsedVoiceName.isEmpty && speech.lastUsedVoiceName == "Unavailable" {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(SVTheme.warningAmber)
                } else {
                    Image(systemName: "speaker.wave.2.fill")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(SVTheme.brandIndigo)
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(statusHeader(language: language))
                        .font(.system(size: scale.chromeScaled(11), weight: .bold, design: .rounded))
                        .foregroundStyle(speech.isSpeaking ? SVTheme.brandTeal : (speech.lastUsedVoiceName == "Unavailable" ? SVTheme.warningAmber : SVTheme.secondaryText(for: colorScheme)))
                        .textCase(.uppercase)
                        .lineLimit(1)

                    if !speech.lastUsedVoiceName.isEmpty && speech.lastUsedVoiceName != "Unavailable" {
                        Text("· \(speech.lastUsedVoiceName)")
                            .font(.system(size: scale.chromeScaled(10), weight: .semibold, design: .rounded))
                            .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                            .lineLimit(1)
                    }
                }

                if let notice = speech.statusNotice, !notice.isEmpty, speech.lastUsedVoiceName == "Unavailable" {
                    Text(notice)
                        .font(.system(size: scale.chromeScaled(12), weight: .semibold, design: .rounded))
                        .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                        .lineLimit(2)
                } else {
                    Text(speech.lastSpokenText)
                        .font(.system(size: scale.chromeScaled(14), weight: .bold, design: .rounded))
                        .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 4)

            // Replay button
            Button {
                SVHaptics.soft()
                speech.replay()
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(SVTheme.brandIndigo)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(SVTheme.brandIndigo.opacity(colorScheme == .dark ? 0.24 : 0.12)))
            }
            .buttonStyle(SVPressableCardStyle(scale: 0.92))
            .accessibilityLabel("Replay last spoken phrase")

            // Stop or Dismiss button
            if speech.isSpeaking {
                Button {
                    SVHaptics.soft()
                    speech.stop()
                } label: {
                    Image(systemName: "stop.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color.white)
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(SVTheme.emergencyStart))
                }
                .buttonStyle(SVPressableCardStyle(scale: 0.92))
                .accessibilityLabel("Stop speaking")
            } else {
                Button {
                    SVHaptics.soft()
                    speech.clearBanner()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(SVTheme.subtleBorder(for: colorScheme)))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Dismiss speech bar")
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: 720)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(SVTheme.cardSurface(for: colorScheme))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(
                            speech.isSpeaking ? SVTheme.brandTeal.opacity(0.65) : SVTheme.cardBorder(for: colorScheme, highContrast: store.settings.highContrastBorders),
                            lineWidth: speech.isSpeaking ? 2 : 1.2
                        )
                )
                .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.44 : 0.14), radius: 18, x: 0, y: 8)
        )
        .onAppear {
            if !reduceMotion {
                withAnimation(.easeInOut(duration: 0.45).repeatForever(autoreverses: true)) {
                    wavePulse = true
                }
            }
        }
    }

    private func statusHeader(language: SVLanguage) -> String {
        if speech.isSpeaking {
            return language.isTamil ? "பேசுகிறது..." : "Speaking..."
        }
        if speech.lastUsedVoiceName == "Unavailable" {
            return language.isTamil ? "குரல் இல்லை" : "Voice Unavailable"
        }
        return language.isTamil ? "கடைசியாகப் பேசியது" : "Last spoken"
    }

    private func waveBar(minH: CGFloat, maxH: CGFloat, phase: Bool) -> some View {
        Capsule()
            .fill(Color.white)
            .frame(width: 3.5, height: (reduceMotion || !phase) ? minH : maxH)
    }
}
