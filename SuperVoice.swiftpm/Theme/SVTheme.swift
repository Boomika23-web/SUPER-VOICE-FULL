import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

// MARK: - SUPER VOICE Design System
// Adaptive Light/Dark palette, gradients, accessibility borders, and @MainActor haptics.

enum SVTheme {
    // MARK: Brand Palette
    static let brandIndigo = Color(red: 0.23, green: 0.35, blue: 0.86)
    static let brandViolet = Color(red: 0.42, green: 0.30, blue: 0.88)
    static let brandTeal = Color(red: 0.08, green: 0.62, blue: 0.72)

    static let emergencyStart = Color(red: 0.84, green: 0.16, blue: 0.28)
    static let emergencyEnd = Color(red: 0.94, green: 0.33, blue: 0.24)

    static let successGreen = Color(red: 0.12, green: 0.66, blue: 0.40)
    static let warningAmber = Color(red: 0.92, green: 0.56, blue: 0.10)

    static let brandGradient = LinearGradient(
        colors: [brandIndigo, brandTeal],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let heroGradientLight = LinearGradient(
        colors: [
            Color(red: 0.21, green: 0.32, blue: 0.82),
            Color(red: 0.14, green: 0.49, blue: 0.76),
            Color(red: 0.09, green: 0.62, blue: 0.70)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let heroGradientDark = LinearGradient(
        colors: [
            Color(red: 0.16, green: 0.22, blue: 0.56),
            Color(red: 0.10, green: 0.34, blue: 0.56),
            Color(red: 0.06, green: 0.41, blue: 0.50)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let emergencyGradient = LinearGradient(
        colors: [emergencyStart, emergencyEnd],
        startPoint: .leading,
        endPoint: .trailing
    )

    // MARK: Adaptive Surfaces
    static func canvasBackground(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.055, green: 0.075, blue: 0.125)
            : Color(red: 0.955, green: 0.968, blue: 0.988)
    }

    static func cardSurface(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.105, green: 0.135, blue: 0.210)
            : Color.white
    }

    static func elevatedSurface(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.145, green: 0.180, blue: 0.268)
            : Color(red: 0.975, green: 0.984, blue: 0.998)
    }

    static func primaryText(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.96, green: 0.975, blue: 1.0)
            : Color(red: 0.09, green: 0.12, blue: 0.22)
    }

    static func secondaryText(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.72, green: 0.77, blue: 0.88)
            : Color(red: 0.33, green: 0.39, blue: 0.52)
    }

    static func subtleBorder(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color.white.opacity(0.11)
            : Color(red: 0.09, green: 0.15, blue: 0.30).opacity(0.08)
    }

    static func cardBorder(for scheme: ColorScheme, highContrast: Bool) -> Color {
        if highContrast {
            return scheme == .dark
                ? Color.white.opacity(0.55)
                : Color(red: 0.12, green: 0.18, blue: 0.34).opacity(0.45)
        }
        return subtleBorder(for: scheme)
    }

    static func softShadow(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color.black.opacity(0.36)
            : Color(red: 0.12, green: 0.20, blue: 0.40).opacity(0.08)
    }

    // MARK: Layout Tokens
    enum Radius {
        static let card: CGFloat = 24
        static let compactCard: CGFloat = 20
        static let hero: CGFloat = 28
        static let pill: CGFloat = 999
    }

    enum Spacing {
        static let xs: CGFloat = 6
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 22
        static let xl: CGFloat = 28
    }

    static func emergencyIconName() -> String {
        if #available(iOS 16.0, *) {
            return "bell.and.waves.left.and.right.fill"
        } else {
            return "bell.badge.fill"
        }
    }
}

// MARK: - Ambient Offline Background
struct SVAmbientBackground: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            SVTheme.canvasBackground(for: colorScheme)
                .ignoresSafeArea()

            Circle()
                .fill(SVTheme.brandIndigo.opacity(colorScheme == .dark ? 0.18 : 0.085))
                .frame(width: 440, height: 440)
                .blur(radius: 75)
                .offset(x: -220, y: -280)
                .allowsHitTesting(false)

            Circle()
                .fill(SVTheme.brandTeal.opacity(colorScheme == .dark ? 0.16 : 0.09))
                .frame(width: 400, height: 400)
                .blur(radius: 80)
                .offset(x: 240, y: -220)
                .allowsHitTesting(false)

            Circle()
                .fill(SVTheme.brandViolet.opacity(colorScheme == .dark ? 0.12 : 0.055))
                .frame(width: 460, height: 460)
                .blur(radius: 90)
                .offset(x: 80, y: 380)
                .allowsHitTesting(false)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Tactile Press Button Style
struct SVPressableCardStyle: ButtonStyle {
    var scale: CGFloat = 0.96

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1.0)
            .brightness(configuration.isPressed ? -0.025 : 0.0)
            .animation(
                .spring(response: 0.24, dampingFraction: 0.68),
                value: configuration.isPressed
            )
    }
}

// MARK: - Safe @MainActor Haptic Helper
@MainActor
enum SVHaptics {
    static func tap() {
        #if canImport(UIKit)
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.prepare()
        generator.impactOccurred()
        #endif
    }

    static func urgent() {
        #if canImport(UIKit)
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.warning)
        #endif
    }

    static func soft() {
        #if canImport(UIKit)
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()
        #endif
    }

    static func success() {
        #if canImport(UIKit)
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
        #endif
    }
}
