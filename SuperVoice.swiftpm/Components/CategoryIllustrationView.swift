import SwiftUI
import Foundation
#if canImport(UIKit)
import UIKit
#endif

// MARK: - SUPER VOICE Custom Vector Illustrations (14 Unique Offline Artworks)
// Pure SwiftUI resolution-independent vector graphics. Zero emojis, zero network assets.

// MARK: Reusable Vector Shapes

private struct SVSpeechBubbleShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        let bodyRect = CGRect(x: w * 0.04, y: h * 0.06, width: w * 0.92, height: h * 0.72)
        let corner = min(w, h) * 0.26

        var path = Path()
        path.addRoundedRect(in: bodyRect, cornerSize: CGSize(width: corner, height: corner))

        var tail = Path()
        tail.move(to: CGPoint(x: w * 0.26, y: h * 0.73))
        tail.addQuadCurve(
            to: CGPoint(x: w * 0.20, y: h * 0.94),
            control: CGPoint(x: w * 0.20, y: h * 0.86)
        )
        tail.addQuadCurve(
            to: CGPoint(x: w * 0.45, y: h * 0.75),
            control: CGPoint(x: w * 0.34, y: h * 0.91)
        )
        tail.closeSubpath()

        path.addPath(tail)
        return path
    }
}

private struct SVWaterDropShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.05))
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.95),
            control1: CGPoint(x: w * 0.86, y: h * 0.42),
            control2: CGPoint(x: w * 0.98, y: h * 0.93)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.05),
            control1: CGPoint(x: w * 0.02, y: h * 0.93),
            control2: CGPoint(x: w * 0.14, y: h * 0.42)
        )
        path.closeSubpath()
        return path
    }
}

private struct SVDropWaveShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.12, y: h * 0.56))
        path.addCurve(
            to: CGPoint(x: w * 0.88, y: h * 0.50),
            control1: CGPoint(x: w * 0.34, y: h * 0.34),
            control2: CGPoint(x: w * 0.62, y: h * 0.74)
        )
        path.addLine(to: CGPoint(x: w * 0.92, y: h * 0.96))
        path.addLine(to: CGPoint(x: w * 0.08, y: h * 0.96))
        path.closeSubpath()
        return path
    }
}

private struct SVBowlShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.08, y: h * 0.42))
        path.addLine(to: CGPoint(x: w * 0.92, y: h * 0.42))
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.88),
            control1: CGPoint(x: w * 0.93, y: h * 0.74),
            control2: CGPoint(x: w * 0.74, y: h * 0.88)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.08, y: h * 0.42),
            control1: CGPoint(x: w * 0.26, y: h * 0.88),
            control2: CGPoint(x: w * 0.07, y: h * 0.74)
        )
        path.closeSubpath()
        return path
    }
}

private struct SVSteamCurlShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.96))
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.06),
            control1: CGPoint(x: w * 0.05, y: h * 0.64),
            control2: CGPoint(x: w * 0.95, y: h * 0.36)
        )
        return path
    }
}

private struct SVHeartShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.90))
        path.addCurve(
            to: CGPoint(x: w * 0.06, y: h * 0.34),
            control1: CGPoint(x: w * 0.26, y: h * 0.72),
            control2: CGPoint(x: w * 0.06, y: h * 0.54)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.28),
            control1: CGPoint(x: w * 0.06, y: h * 0.10),
            control2: CGPoint(x: w * 0.36, y: h * 0.04)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.94, y: h * 0.34),
            control1: CGPoint(x: w * 0.64, y: h * 0.04),
            control2: CGPoint(x: w * 0.94, y: h * 0.10)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.90),
            control1: CGPoint(x: w * 0.94, y: h * 0.54),
            control2: CGPoint(x: w * 0.74, y: h * 0.72)
        )
        path.closeSubpath()
        return path
    }
}

private struct SVPulseLineShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.08, y: h * 0.54))
        path.addLine(to: CGPoint(x: w * 0.30, y: h * 0.54))
        path.addLine(to: CGPoint(x: w * 0.40, y: h * 0.26))
        path.addLine(to: CGPoint(x: w * 0.53, y: h * 0.78))
        path.addLine(to: CGPoint(x: w * 0.64, y: h * 0.42))
        path.addLine(to: CGPoint(x: w * 0.72, y: h * 0.54))
        path.addLine(to: CGPoint(x: w * 0.92, y: h * 0.54))
        return path
    }
}

private struct SVCrescentMoonShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.64, y: h * 0.08))
        path.addCurve(
            to: CGPoint(x: w * 0.80, y: h * 0.78),
            control1: CGPoint(x: w * 0.02, y: h * 0.14),
            control2: CGPoint(x: w * 0.06, y: h * 0.98)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.64, y: h * 0.08),
            control1: CGPoint(x: w * 0.36, y: h * 0.70),
            control2: CGPoint(x: w * 0.34, y: h * 0.22)
        )
        path.closeSubpath()
        return path
    }
}

private struct SVFourPointStarShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        let cx = w * 0.5
        let cy = h * 0.5
        let outer = min(w, h) * 0.5
        let inner = min(w, h) * 0.17

        var path = Path()
        for index in 0..<8 {
            let angle = (Double(index) * .pi / 4.0) - (.pi / 2.0)
            let radius = index.isMultiple(of: 2) ? outer : inner
            let point = CGPoint(
                x: cx + CGFloat(cos(angle)) * radius,
                y: cy + CGFloat(sin(angle)) * radius
            )
            if index == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}

private struct SVCloudShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.18, y: h * 0.86))
        path.addCurve(
            to: CGPoint(x: w * 0.30, y: h * 0.44),
            control1: CGPoint(x: w * 0.04, y: h * 0.86),
            control2: CGPoint(x: w * 0.08, y: h * 0.46)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.70, y: h * 0.40),
            control1: CGPoint(x: w * 0.36, y: h * 0.10),
            control2: CGPoint(x: w * 0.66, y: h * 0.10)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.84, y: h * 0.86),
            control1: CGPoint(x: w * 0.92, y: h * 0.42),
            control2: CGPoint(x: w * 0.98, y: h * 0.86)
        )
        path.closeSubpath()
        return path
    }
}

private struct SVSmileShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.18, y: h * 0.32))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.82, y: h * 0.32),
            control: CGPoint(x: w * 0.50, y: h * 0.94)
        )
        return path
    }
}

private struct SVHappyEyeArc: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.10, y: h * 0.76))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.90, y: h * 0.76),
            control: CGPoint(x: w * 0.50, y: h * 0.06)
        )
        return path
    }
}

private struct SVFaucetSpoutShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.94, y: h * 0.42))
        path.addLine(to: CGPoint(x: w * 0.56, y: h * 0.42))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.36, y: h * 0.66),
            control: CGPoint(x: w * 0.36, y: h * 0.42)
        )
        return path
    }
}

private struct SVBeaconArcShape: Shape {
    var isRightSide: Bool

    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        let center = CGPoint(x: isRightSide ? 0 : w, y: h * 0.5)
        let radius = min(w, h) * 0.78
        var path = Path()
        path.addArc(
            center: center,
            radius: radius,
            startAngle: .degrees(isRightSide ? -46 : 134),
            endAngle: .degrees(isRightSide ? 46 : 226),
            clockwise: false
        )
        return path
    }
}

// MARK: - Brand Logo
struct SuperVoiceLogoView: View {
    var size: CGFloat = 52

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.24, green: 0.33, blue: 0.88),
                            Color(red: 0.16, green: 0.52, blue: 0.82),
                            Color(red: 0.08, green: 0.68, blue: 0.72)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: SVTheme.brandIndigo.opacity(0.32), radius: size * 0.18, x: 0, y: size * 0.09)

            RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.50), Color.white.opacity(0.08)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: max(1, size * 0.03)
                )

            ZStack {
                SVSpeechBubbleShape()
                    .fill(Color.white)
                    .frame(width: size * 0.66, height: size * 0.60)
                    .shadow(color: Color.black.opacity(0.14), radius: size * 0.06, x: 0, y: size * 0.04)

                HStack(spacing: size * 0.065) {
                    Capsule()
                        .fill(SVTheme.brandIndigo)
                        .frame(width: size * 0.068, height: size * 0.16)
                    Capsule()
                        .fill(SVTheme.brandGradient)
                        .frame(width: size * 0.068, height: size * 0.26)
                    Capsule()
                        .fill(SVTheme.brandTeal)
                        .frame(width: size * 0.068, height: size * 0.14)
                }
                .offset(y: -size * 0.075)
            }
            .offset(x: -size * 0.02, y: size * 0.03)

            SVFourPointStarShape()
                .fill(Color(red: 1.0, green: 0.90, blue: 0.45))
                .frame(width: size * 0.22, height: size * 0.22)
                .offset(x: size * 0.28, y: -size * 0.26)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

// MARK: - Smart Card Artwork (Local User Photo → Bundled Realistic Photo → Vector Fallback)
struct CardArtworkView: View {
    @EnvironmentObject private var store: AppStore

    let illustration: SVIllustrationKind
    var imageAssetName: String? = nil
    let localPhotoFilename: String?
    var size: CGFloat = 64
    var cornerRadius: CGFloat = 16

    var body: some View {
        if let filename = localPhotoFilename,
           let data = store.loadLocalPhotoData(named: filename),
           let photoView = makeImage(from: data) {
            photoView
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(Color.white.opacity(0.45), lineWidth: 1)
                )
                .accessibilityHidden(true)
        } else if let assetName = imageAssetName,
                  let bundledImage = makeBundledImage(named: assetName) {
            bundledImage
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(Color.white.opacity(0.35), lineWidth: 1)
                )
                .accessibilityHidden(true)
        } else {
            SVIllustrationView(kind: illustration, size: size)
        }
    }

    private func makeImage(from data: Data) -> Image? {
        #if canImport(UIKit)
        guard let uiImage = UIImage(data: data) else { return nil }
        return Image(uiImage: uiImage)
        #else
        return nil
        #endif
    }

    private func makeBundledImage(named name: String) -> Image? {
        #if canImport(UIKit)
        guard let uiImage = UIImage(named: name) else { return nil }
        return Image(uiImage: uiImage)
        #else
        return nil
        #endif
    }
}

// MARK: - Vector Illustration Switcher
struct SVIllustrationView: View {
    let kind: SVIllustrationKind
    var size: CGFloat = 78

    var body: some View {
        ZStack {
            switch kind {
            case .water: WaterIllustration(size: size)
            case .food: FoodIllustration(size: size)
            case .restroom: RestroomIllustration(size: size)
            case .help: HelpIllustration(size: size)
            case .pain: PainIllustration(size: size)
            case .emotions: EmotionsIllustration(size: size)
            case .rest: RestIllustration(size: size)
            case .dailyNeeds: DailyNeedsIllustration(size: size)
            case .medicine: MedicineIllustration(size: size)
            case .warmth: WarmthIllustration(size: size)
            case .family: FamilyIllustration(size: size)
            case .speech: SpeechIllustration(size: size)
            case .sparkle: SparkleIllustration(size: size)
            case .heart: HeartIllustration(size: size)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

// MARK: 1. Water
private struct WaterIllustration: View {
    let size: CGFloat
    var body: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [Color.white.opacity(0.45), Color.clear], center: .center, startRadius: size * 0.08, endRadius: size * 0.50))

            Ellipse()
                .stroke(Color(red: 0.14, green: 0.66, blue: 0.96).opacity(0.42), lineWidth: max(1.5, size * 0.032))
                .frame(width: size * 0.78, height: size * 0.16)
                .offset(y: size * 0.34)

            Ellipse()
                .stroke(Color(red: 0.14, green: 0.66, blue: 0.96).opacity(0.24), lineWidth: max(1.2, size * 0.022))
                .frame(width: size * 0.92, height: size * 0.22)
                .offset(y: size * 0.35)

            ZStack {
                SVWaterDropShape()
                    .fill(LinearGradient(colors: [Color(red: 0.38, green: 0.86, blue: 1.0), Color(red: 0.08, green: 0.58, blue: 0.94), Color(red: 0.04, green: 0.40, blue: 0.82)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .shadow(color: Color(red: 0.05, green: 0.44, blue: 0.84).opacity(0.32), radius: size * 0.08, x: 0, y: size * 0.05)

                SVDropWaveShape()
                    .fill(Color.white.opacity(0.20))
                    .clipShape(SVWaterDropShape())

                Ellipse()
                    .fill(Color.white.opacity(0.68))
                    .frame(width: size * 0.11, height: size * 0.22)
                    .rotationEffect(.degrees(18))
                    .offset(x: -size * 0.13, y: size * 0.06)

                Circle()
                    .fill(Color.white.opacity(0.82))
                    .frame(width: size * 0.065, height: size * 0.065)
                    .offset(x: -size * 0.09, y: -size * 0.08)
            }
            .frame(width: size * 0.58, height: size * 0.72)
            .offset(y: -size * 0.04)

            SVWaterDropShape()
                .fill(LinearGradient(colors: [Color(red: 0.52, green: 0.90, blue: 1.0), Color(red: 0.12, green: 0.64, blue: 0.96)], startPoint: .top, endPoint: .bottom))
                .frame(width: size * 0.16, height: size * 0.20)
                .offset(x: size * 0.28, y: -size * 0.22)
        }
    }
}

// MARK: 2. Food
private struct FoodIllustration: View {
    let size: CGFloat
    var body: some View {
        ZStack {
            HStack(spacing: size * 0.11) {
                SVSteamCurlShape()
                    .stroke(Color(red: 0.96, green: 0.56, blue: 0.24).opacity(0.70), style: StrokeStyle(lineWidth: max(2, size * 0.042), lineCap: .round))
                    .frame(width: size * 0.10, height: size * 0.21)
                SVSteamCurlShape()
                    .stroke(Color(red: 0.96, green: 0.56, blue: 0.24).opacity(0.85), style: StrokeStyle(lineWidth: max(2, size * 0.042), lineCap: .round))
                    .frame(width: size * 0.10, height: size * 0.25)
                    .offset(y: -size * 0.03)
                SVSteamCurlShape()
                    .stroke(Color(red: 0.96, green: 0.56, blue: 0.24).opacity(0.65), style: StrokeStyle(lineWidth: max(2, size * 0.042), lineCap: .round))
                    .frame(width: size * 0.10, height: size * 0.19)
            }
            .offset(y: -size * 0.31)

            Capsule()
                .fill(LinearGradient(colors: [Color(red: 0.86, green: 0.62, blue: 0.36), Color(red: 0.68, green: 0.43, blue: 0.20)], startPoint: .top, endPoint: .bottom))
                .frame(width: size * 0.095, height: size * 0.40)
                .rotationEffect(.degrees(30))
                .offset(x: size * 0.22, y: -size * 0.08)

            Ellipse()
                .fill(LinearGradient(colors: [Color(red: 1.0, green: 0.97, blue: 0.88), Color(red: 0.98, green: 0.86, blue: 0.64)], startPoint: .top, endPoint: .bottom))
                .frame(width: size * 0.66, height: size * 0.28)
                .offset(y: -size * 0.05)

            Circle().fill(Color(red: 0.24, green: 0.68, blue: 0.36)).frame(width: size * 0.09, height: size * 0.09).offset(x: -size * 0.12, y: -size * 0.10)
            Circle().fill(Color(red: 0.94, green: 0.34, blue: 0.22)).frame(width: size * 0.08, height: size * 0.08).offset(x: size * 0.08, y: -size * 0.10)
            Circle().fill(Color(red: 0.98, green: 0.72, blue: 0.16)).frame(width: size * 0.075, height: size * 0.075).offset(x: -size * 0.01, y: -size * 0.14)

            SVBowlShape()
                .fill(LinearGradient(colors: [Color(red: 1.0, green: 0.60, blue: 0.22), Color(red: 0.92, green: 0.37, blue: 0.12), Color(red: 0.78, green: 0.26, blue: 0.08)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .shadow(color: Color(red: 0.84, green: 0.32, blue: 0.08).opacity(0.32), radius: size * 0.08, x: 0, y: size * 0.06)
                .frame(width: size * 0.88, height: size * 0.88)
                .offset(y: size * 0.05)

            Capsule()
                .fill(LinearGradient(colors: [Color(red: 1.0, green: 0.80, blue: 0.48), Color(red: 0.98, green: 0.56, blue: 0.22)], startPoint: .leading, endPoint: .trailing))
                .frame(width: size * 0.78, height: size * 0.095)
                .offset(y: -size * 0.02)

            Capsule()
                .fill(Color.white.opacity(0.34))
                .frame(width: size * 0.28, height: size * 0.045)
                .offset(x: -size * 0.14, y: size * 0.16)

            RoundedRectangle(cornerRadius: size * 0.04, style: .continuous)
                .fill(Color(red: 0.72, green: 0.24, blue: 0.08))
                .frame(width: size * 0.34, height: size * 0.065)
                .offset(y: size * 0.40)
        }
    }
}

// MARK: 3. Restroom
private struct RestroomIllustration: View {
    let size: CGFloat
    var body: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: [Color(red: 0.78, green: 0.97, blue: 0.94), Color(red: 0.56, green: 0.91, blue: 0.86)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: size * 0.84, height: size * 0.84)

            SVFaucetSpoutShape()
                .stroke(LinearGradient(colors: [Color(red: 0.16, green: 0.62, blue: 0.60), Color(red: 0.04, green: 0.44, blue: 0.46)], startPoint: .top, endPoint: .bottom), style: StrokeStyle(lineWidth: max(4, size * 0.13), lineCap: .round, lineJoin: .round))
                .frame(width: size * 0.86, height: size * 0.66)
                .offset(x: size * 0.04, y: -size * 0.16)

            Capsule()
                .fill(Color(red: 0.05, green: 0.50, blue: 0.50))
                .frame(width: size * 0.26, height: size * 0.07)
                .offset(x: size * 0.20, y: -size * 0.28)

            SVWaterDropShape()
                .fill(LinearGradient(colors: [Color(red: 0.24, green: 0.84, blue: 0.96), Color(red: 0.05, green: 0.58, blue: 0.84)], startPoint: .top, endPoint: .bottom))
                .frame(width: size * 0.20, height: size * 0.26)
                .offset(x: -size * 0.08, y: size * 0.14)

            bubbleView(diameter: size * 0.28).offset(x: size * 0.19, y: size * 0.14)
            bubbleView(diameter: size * 0.19).offset(x: size * 0.04, y: size * 0.29)
            bubbleView(diameter: size * 0.15).offset(x: -size * 0.28, y: -size * 0.04)
        }
    }

    private func bubbleView(diameter: CGFloat) -> some View {
        ZStack {
            Circle().fill(RadialGradient(colors: [Color.white.opacity(0.95), Color(red: 0.36, green: 0.88, blue: 0.84).opacity(0.55)], center: .topLeading, startRadius: diameter * 0.05, endRadius: diameter * 0.72))
            Circle().stroke(Color.white.opacity(0.9), lineWidth: max(1, diameter * 0.08))
            Circle().fill(Color.white).frame(width: diameter * 0.26, height: diameter * 0.26).offset(x: -diameter * 0.18, y: -diameter * 0.18)
        }
        .frame(width: diameter, height: diameter)
        .shadow(color: Color(red: 0.04, green: 0.50, blue: 0.48).opacity(0.18), radius: diameter * 0.15, x: 0, y: diameter * 0.06)
    }
}

// MARK: 4. Help
private struct HelpIllustration: View {
    let size: CGFloat
    var body: some View {
        ZStack {
            SVBeaconArcShape(isRightSide: false)
                .stroke(Color(red: 0.94, green: 0.30, blue: 0.32).opacity(0.55), style: StrokeStyle(lineWidth: max(1.8, size * 0.042), lineCap: .round))
                .frame(width: size * 0.20, height: size * 0.52)
                .offset(x: -size * 0.40)

            SVBeaconArcShape(isRightSide: true)
                .stroke(Color(red: 0.94, green: 0.30, blue: 0.32).opacity(0.55), style: StrokeStyle(lineWidth: max(1.8, size * 0.042), lineCap: .round))
                .frame(width: size * 0.20, height: size * 0.52)
                .offset(x: size * 0.40)

            ZStack {
                Circle()
                    .strokeBorder(Color.white, lineWidth: size * 0.18)
                    .background(
                        Circle()
                            .strokeBorder(Color(red: 0.86, green: 0.18, blue: 0.28).opacity(0.14), lineWidth: size * 0.19)
                    )
                    .shadow(color: Color(red: 0.82, green: 0.16, blue: 0.28).opacity(0.28), radius: size * 0.08, x: 0, y: size * 0.05)

                ZStack {
                    bandSlice(angle: 0)
                    bandSlice(angle: 90)
                    bandSlice(angle: 180)
                    bandSlice(angle: 270)
                }
                .frame(width: size * 0.72, height: size * 0.72)
                .mask(Circle().strokeBorder(Color.black, lineWidth: size * 0.18))

                Circle()
                    .strokeBorder(Color(red: 0.84, green: 0.18, blue: 0.28).opacity(0.20), lineWidth: max(1, size * 0.02))
                    .frame(width: size * 0.36, height: size * 0.36)

                SVHeartShape()
                    .fill(LinearGradient(colors: [Color(red: 0.98, green: 0.38, blue: 0.36), Color(red: 0.84, green: 0.16, blue: 0.28)], startPoint: .top, endPoint: .bottom))
                    .frame(width: size * 0.22, height: size * 0.22)
            }
            .frame(width: size * 0.72, height: size * 0.72)
        }
    }

    private func bandSlice(angle: Double) -> some View {
        Rectangle()
            .fill(LinearGradient(colors: [Color(red: 0.98, green: 0.38, blue: 0.36), Color(red: 0.82, green: 0.16, blue: 0.28)], startPoint: .top, endPoint: .bottom))
            .frame(width: size * 0.14, height: size * 0.42)
            .offset(y: -size * 0.26)
            .rotationEffect(.degrees(angle + 45))
    }
}

// MARK: 5. Pain
private struct PainIllustration: View {
    let size: CGFloat
    var body: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [Color(red: 0.94, green: 0.36, blue: 0.60).opacity(0.28), Color.clear], center: .center, startRadius: size * 0.10, endRadius: size * 0.50))

            SVHeartShape()
                .fill(LinearGradient(colors: [Color(red: 0.96, green: 0.40, blue: 0.62), Color(red: 0.80, green: 0.18, blue: 0.46), Color(red: 0.64, green: 0.12, blue: 0.38)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: size * 0.82, height: size * 0.78)
                .shadow(color: Color(red: 0.76, green: 0.16, blue: 0.44).opacity(0.32), radius: size * 0.08, x: 0, y: size * 0.05)

            Ellipse()
                .fill(Color.white.opacity(0.35))
                .frame(width: size * 0.16, height: size * 0.09)
                .rotationEffect(.degrees(-32))
                .offset(x: -size * 0.17, y: -size * 0.16)

            SVPulseLineShape()
                .stroke(Color.white, style: StrokeStyle(lineWidth: max(2.2, size * 0.058), lineCap: .round, lineJoin: .round))
                .frame(width: size * 0.68, height: size * 0.36)
                .offset(y: -size * 0.01)

            ZStack {
                Circle().fill(Color.white).shadow(color: Color.black.opacity(0.14), radius: size * 0.05, x: 0, y: size * 0.03)
                RoundedRectangle(cornerRadius: size * 0.025).fill(Color(red: 0.84, green: 0.18, blue: 0.46)).frame(width: size * 0.14, height: size * 0.048)
                RoundedRectangle(cornerRadius: size * 0.025).fill(Color(red: 0.84, green: 0.18, blue: 0.46)).frame(width: size * 0.048, height: size * 0.14)
            }
            .frame(width: size * 0.28, height: size * 0.28)
            .offset(x: size * 0.27, y: -size * 0.24)
        }
    }
}

// MARK: 6. Emotions
private struct EmotionsIllustration: View {
    let size: CGFloat
    var body: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: [Color(red: 1.0, green: 0.86, blue: 0.36), Color(red: 0.99, green: 0.68, blue: 0.20)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: size * 0.76, height: size * 0.76)
                .shadow(color: Color(red: 0.56, green: 0.30, blue: 0.86).opacity(0.24), radius: size * 0.08, x: 0, y: size * 0.05)

            Ellipse()
                .fill(Color.white.opacity(0.42))
                .frame(width: size * 0.28, height: size * 0.12)
                .rotationEffect(.degrees(-22))
                .offset(x: -size * 0.14, y: -size * 0.22)

            HStack(spacing: size * 0.18) {
                SVHappyEyeArc().stroke(Color(red: 0.32, green: 0.18, blue: 0.46), style: StrokeStyle(lineWidth: max(2.2, size * 0.056), lineCap: .round)).frame(width: size * 0.14, height: size * 0.10)
                SVHappyEyeArc().stroke(Color(red: 0.32, green: 0.18, blue: 0.46), style: StrokeStyle(lineWidth: max(2.2, size * 0.056), lineCap: .round)).frame(width: size * 0.14, height: size * 0.10)
            }
            .offset(y: -size * 0.08)

            HStack(spacing: size * 0.32) {
                Ellipse().fill(Color(red: 0.98, green: 0.42, blue: 0.46).opacity(0.48)).frame(width: size * 0.14, height: size * 0.085)
                Ellipse().fill(Color(red: 0.98, green: 0.42, blue: 0.46).opacity(0.48)).frame(width: size * 0.14, height: size * 0.085)
            }
            .offset(y: size * 0.04)

            SVSmileShape()
                .stroke(Color(red: 0.32, green: 0.18, blue: 0.46), style: StrokeStyle(lineWidth: max(2.2, size * 0.058), lineCap: .round))
                .frame(width: size * 0.40, height: size * 0.24)
                .offset(y: size * 0.10)

            SVHeartShape()
                .fill(LinearGradient(colors: [Color(red: 0.72, green: 0.44, blue: 0.98), Color(red: 0.50, green: 0.24, blue: 0.84)], startPoint: .top, endPoint: .bottom))
                .frame(width: size * 0.24, height: size * 0.24)
                .rotationEffect(.degrees(12))
                .offset(x: size * 0.30, y: -size * 0.26)

            SVFourPointStarShape()
                .fill(Color(red: 0.62, green: 0.40, blue: 0.96))
                .frame(width: size * 0.17, height: size * 0.17)
                .offset(x: -size * 0.33, y: -size * 0.24)
        }
    }
}

// MARK: 7. Rest
private struct RestIllustration: View {
    let size: CGFloat
    var body: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: [Color(red: 0.28, green: 0.32, blue: 0.78), Color(red: 0.18, green: 0.20, blue: 0.56)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: size * 0.82, height: size * 0.82)
                .shadow(color: Color(red: 0.20, green: 0.22, blue: 0.62).opacity(0.32), radius: size * 0.09, x: 0, y: size * 0.06)

            SVCrescentMoonShape()
                .fill(LinearGradient(colors: [Color(red: 1.0, green: 0.94, blue: 0.64), Color(red: 0.98, green: 0.78, blue: 0.32)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: size * 0.56, height: size * 0.56)
                .offset(x: -size * 0.04, y: -size * 0.06)

            SVFourPointStarShape().fill(Color(red: 1.0, green: 0.96, blue: 0.78)).frame(width: size * 0.16, height: size * 0.16).offset(x: size * 0.22, y: -size * 0.18)
            SVFourPointStarShape().fill(Color.white.opacity(0.9)).frame(width: size * 0.10, height: size * 0.10).offset(x: size * 0.12, y: -size * 0.02)

            SVCloudShape()
                .fill(LinearGradient(colors: [Color.white, Color(red: 0.86, green: 0.90, blue: 1.0)], startPoint: .top, endPoint: .bottom))
                .frame(width: size * 0.72, height: size * 0.38)
                .offset(x: size * 0.06, y: size * 0.22)
                .shadow(color: Color.black.opacity(0.14), radius: size * 0.05, x: 0, y: size * 0.03)
        }
    }
}

// MARK: 8. Daily Needs
private struct DailyNeedsIllustration: View {
    let size: CGFloat
    var body: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: [Color(red: 1.0, green: 0.88, blue: 0.38), Color(red: 0.98, green: 0.66, blue: 0.18)], startPoint: .top, endPoint: .bottom))
                .frame(width: size * 0.40, height: size * 0.40)
                .offset(x: size * 0.20, y: -size * 0.20)

            Capsule()
                .fill(LinearGradient(colors: [Color(red: 0.28, green: 0.78, blue: 0.48), Color(red: 0.11, green: 0.54, blue: 0.34)], startPoint: .leading, endPoint: .trailing))
                .frame(width: size * 0.86, height: size * 0.12)
                .offset(y: size * 0.36)

            RoundedRectangle(cornerRadius: size * 0.09, style: .continuous)
                .fill(LinearGradient(colors: [Color.white, Color(red: 0.90, green: 0.97, blue: 0.93)], startPoint: .top, endPoint: .bottom))
                .overlay(RoundedRectangle(cornerRadius: size * 0.09, style: .continuous).stroke(Color(red: 0.14, green: 0.58, blue: 0.36).opacity(0.28), lineWidth: max(1.2, size * 0.025)))
                .frame(width: size * 0.56, height: size * 0.44)
                .offset(x: -size * 0.04, y: size * 0.14)

            RoundedRectangle(cornerRadius: size * 0.07, style: .continuous)
                .fill(LinearGradient(colors: [Color(red: 0.24, green: 0.72, blue: 0.44), Color(red: 0.12, green: 0.50, blue: 0.30)], startPoint: .top, endPoint: .bottom))
                .frame(width: size * 0.18, height: size * 0.24)
                .offset(x: -size * 0.04, y: size * 0.24)

            Path { path in
                let w = size
                let h = size
                path.move(to: CGPoint(x: w * 0.09, y: h * 0.52))
                path.addLine(to: CGPoint(x: w * 0.46, y: h * 0.20))
                path.addLine(to: CGPoint(x: w * 0.83, y: h * 0.52))
            }
            .stroke(LinearGradient(colors: [Color(red: 0.18, green: 0.68, blue: 0.42), Color(red: 0.09, green: 0.48, blue: 0.28)], startPoint: .leading, endPoint: .trailing), style: StrokeStyle(lineWidth: max(3.5, size * 0.095), lineCap: .round, lineJoin: .round))
            .frame(width: size, height: size)

            SVFourPointStarShape()
                .fill(Color(red: 0.22, green: 0.74, blue: 0.46))
                .frame(width: size * 0.14, height: size * 0.14)
                .offset(x: -size * 0.34, y: -size * 0.22)
        }
    }
}

// MARK: 9. Medicine — Two-tone rounded capsule with healing sparkle
private struct MedicineIllustration: View {
    let size: CGFloat
    var body: some View {
        ZStack {
            Circle()
                .fill(Color(red: 0.96, green: 0.90, blue: 0.96))
                .frame(width: size * 0.82, height: size * 0.82)

            ZStack {
                HStack(spacing: 0) {
                    Color(red: 0.90, green: 0.26, blue: 0.44)
                    Color.white
                }
                .frame(width: size * 0.74, height: size * 0.32)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Color(red: 0.78, green: 0.20, blue: 0.38).opacity(0.25), lineWidth: max(1, size * 0.02)))

                Capsule()
                    .fill(Color.white.opacity(0.45))
                    .frame(width: size * 0.50, height: size * 0.065)
                    .offset(y: -size * 0.075)
            }
            .rotationEffect(.degrees(-38))
            .shadow(color: Color(red: 0.76, green: 0.18, blue: 0.40).opacity(0.28), radius: size * 0.07, x: 0, y: size * 0.04)

            SVFourPointStarShape()
                .fill(Color(red: 0.16, green: 0.72, blue: 0.56))
                .frame(width: size * 0.20, height: size * 0.20)
                .offset(x: size * 0.26, y: -size * 0.26)
        }
    }
}

// MARK: 10. Warmth / Temperature — Thermometer with sun & frost dot
private struct WarmthIllustration: View {
    let size: CGFloat
    var body: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: [Color(red: 1.0, green: 0.94, blue: 0.84), Color(red: 0.88, green: 0.95, blue: 1.0)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: size * 0.84, height: size * 0.84)

            ZStack {
                Capsule()
                    .fill(Color.white)
                    .frame(width: size * 0.22, height: size * 0.62)
                    .overlay(Capsule().stroke(Color(red: 0.35, green: 0.42, blue: 0.56).opacity(0.25), lineWidth: max(1, size * 0.02)))
                    .offset(y: -size * 0.06)

                Circle()
                    .fill(Color.white)
                    .frame(width: size * 0.36, height: size * 0.36)
                    .overlay(Circle().stroke(Color(red: 0.35, green: 0.42, blue: 0.56).opacity(0.20), lineWidth: max(1, size * 0.02)))
                    .offset(y: size * 0.20)

                Capsule()
                    .fill(LinearGradient(colors: [Color(red: 0.98, green: 0.44, blue: 0.22), Color(red: 0.88, green: 0.18, blue: 0.28)], startPoint: .top, endPoint: .bottom))
                    .frame(width: size * 0.10, height: size * 0.42)
                    .offset(y: size * 0.02)

                Circle()
                    .fill(LinearGradient(colors: [Color(red: 0.98, green: 0.40, blue: 0.24), Color(red: 0.84, green: 0.16, blue: 0.28)], startPoint: .top, endPoint: .bottom))
                    .frame(width: size * 0.24, height: size * 0.24)
                    .offset(y: size * 0.20)
            }
            .shadow(color: Color.black.opacity(0.10), radius: size * 0.06, x: 0, y: size * 0.03)

            Circle()
                .fill(Color(red: 1.0, green: 0.72, blue: 0.22))
                .frame(width: size * 0.18, height: size * 0.18)
                .offset(x: size * 0.26, y: -size * 0.20)

            Circle()
                .fill(Color(red: 0.24, green: 0.72, blue: 0.98))
                .frame(width: size * 0.14, height: size * 0.14)
                .offset(x: -size * 0.26, y: -size * 0.14)
        }
    }
}

// MARK: 11. Family / People — Two caring stylized figures with heart
private struct FamilyIllustration: View {
    let size: CGFloat
    var body: some View {
        ZStack {
            Circle()
                .fill(Color(red: 0.90, green: 0.93, blue: 1.0))
                .frame(width: size * 0.84, height: size * 0.84)

            // Secondary person
            VStack(spacing: size * 0.03) {
                Circle()
                    .fill(LinearGradient(colors: [Color(red: 0.28, green: 0.74, blue: 0.78), Color(red: 0.08, green: 0.56, blue: 0.68)], startPoint: .top, endPoint: .bottom))
                    .frame(width: size * 0.22, height: size * 0.22)
                Capsule()
                    .fill(LinearGradient(colors: [Color(red: 0.28, green: 0.74, blue: 0.78), Color(red: 0.08, green: 0.56, blue: 0.68)], startPoint: .top, endPoint: .bottom))
                    .frame(width: size * 0.30, height: size * 0.26)
            }
            .offset(x: size * 0.17, y: size * 0.10)

            // Primary person
            VStack(spacing: size * 0.035) {
                Circle()
                    .fill(LinearGradient(colors: [Color(red: 0.42, green: 0.48, blue: 0.95), Color(red: 0.22, green: 0.30, blue: 0.82)], startPoint: .top, endPoint: .bottom))
                    .frame(width: size * 0.26, height: size * 0.26)
                Capsule()
                    .fill(LinearGradient(colors: [Color(red: 0.42, green: 0.48, blue: 0.95), Color(red: 0.22, green: 0.30, blue: 0.82)], startPoint: .top, endPoint: .bottom))
                    .frame(width: size * 0.38, height: size * 0.30)
            }
            .offset(x: -size * 0.12, y: size * 0.08)

            SVHeartShape()
                .fill(LinearGradient(colors: [Color(red: 0.98, green: 0.40, blue: 0.54), Color(red: 0.86, green: 0.18, blue: 0.36)], startPoint: .top, endPoint: .bottom))
                .frame(width: size * 0.22, height: size * 0.22)
                .offset(x: size * 0.04, y: -size * 0.24)
        }
    }
}

// MARK: 12. Speech — Crisp bubble with sound wave bars
private struct SpeechIllustration: View {
    let size: CGFloat
    var body: some View {
        ZStack {
            SVSpeechBubbleShape()
                .fill(LinearGradient(colors: [Color(red: 0.28, green: 0.40, blue: 0.94), Color(red: 0.08, green: 0.64, blue: 0.74)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: size * 0.84, height: size * 0.76)
                .shadow(color: SVTheme.brandIndigo.opacity(0.28), radius: size * 0.08, x: 0, y: size * 0.04)

            HStack(spacing: size * 0.075) {
                Capsule().fill(Color.white).frame(width: size * 0.075, height: size * 0.16)
                Capsule().fill(Color.white).frame(width: size * 0.075, height: size * 0.30)
                Capsule().fill(Color.white).frame(width: size * 0.075, height: size * 0.20)
            }
            .offset(y: -size * 0.09)
        }
    }
}

// MARK: 13. Sparkle — Radiant golden stars
private struct SparkleIllustration: View {
    let size: CGFloat
    var body: some View {
        ZStack {
            Circle()
                .fill(Color(red: 1.0, green: 0.95, blue: 0.82))
                .frame(width: size * 0.80, height: size * 0.80)

            SVFourPointStarShape()
                .fill(LinearGradient(colors: [Color(red: 1.0, green: 0.84, blue: 0.26), Color(red: 0.96, green: 0.56, blue: 0.14)], startPoint: .top, endPoint: .bottom))
                .frame(width: size * 0.60, height: size * 0.60)
                .shadow(color: Color(red: 0.96, green: 0.64, blue: 0.14).opacity(0.32), radius: size * 0.06)

            SVFourPointStarShape()
                .fill(Color(red: 0.44, green: 0.40, blue: 0.94))
                .frame(width: size * 0.22, height: size * 0.22)
                .offset(x: size * 0.26, y: -size * 0.26)

            SVFourPointStarShape()
                .fill(Color(red: 0.14, green: 0.72, blue: 0.78))
                .frame(width: size * 0.16, height: size * 0.16)
                .offset(x: -size * 0.28, y: size * 0.22)
        }
    }
}

// MARK: 14. Heart — Warm layered grateful heart
private struct HeartIllustration: View {
    let size: CGFloat
    var body: some View {
        ZStack {
            Circle()
                .fill(Color(red: 1.0, green: 0.91, blue: 0.93))
                .frame(width: size * 0.82, height: size * 0.82)

            SVHeartShape()
                .fill(LinearGradient(colors: [Color(red: 1.0, green: 0.42, blue: 0.56), Color(red: 0.86, green: 0.16, blue: 0.34)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: size * 0.66, height: size * 0.64)
                .shadow(color: Color(red: 0.86, green: 0.16, blue: 0.34).opacity(0.30), radius: size * 0.07, x: 0, y: size * 0.04)

            Ellipse()
                .fill(Color.white.opacity(0.45))
                .frame(width: size * 0.14, height: size * 0.08)
                .rotationEffect(.degrees(-32))
                .offset(x: -size * 0.13, y: -size * 0.11)
        }
    }
}
