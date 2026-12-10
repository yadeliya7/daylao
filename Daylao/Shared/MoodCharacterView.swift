import SwiftUI

/// Pure SwiftUI lineless Apple-style soft pastel mood character illustrations.
/// Shared between the main Daylao app and DaylaoWidget for crisp Retina rendering at any size.
struct MoodCharacterView: View {
    let moodCode: String
    var size: CGFloat = 38

    var body: some View {
        ZStack {
            switch moodCode {
            case "happy":
                happyCloud
            case "sad":
                sadTeardrop
            case "tired":
                tiredBlob
            case "excited", "hopeful":
                excitedStar
            case "angry":
                angryCloud
            case "calm", "peaceful":
                calmOrb
            case "inLove", "romantic":
                inLoveHeart
            case "surprised", "nostalgic":
                surprisedOrb
            default:
                calmOrb
            }
        }
        .frame(width: size, height: size)
    }

    private let ink = Color(red: 0.27, green: 0.22, blue: 0.20)
    private let blush = Color(red: 0.96, green: 0.56, blue: 0.58).opacity(0.45)

    // 1. Mutlu — Soft Warm Cream Fluffy Cloud + Sparkles
    private var happyCloud: some View {
        ZStack {
            // Soft cloud puffs (lineless pastel gradient)
            CloudSilhouette()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 1.0, green: 0.97, blue: 0.88), Color(red: 0.98, green: 0.89, blue: 0.72)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: Color(red: 0.95, green: 0.78, blue: 0.48).opacity(0.35), radius: size * 0.08, y: size * 0.04)

            // Tiny golden sparkles
            Image(systemName: "sparkle")
                .font(.system(size: size * 0.16, weight: .bold))
                .foregroundStyle(Color(red: 0.96, green: 0.72, blue: 0.24))
                .offset(x: -size * 0.34, y: -size * 0.30)
            Image(systemName: "sparkle")
                .font(.system(size: size * 0.13, weight: .bold))
                .foregroundStyle(Color(red: 0.96, green: 0.72, blue: 0.24))
                .offset(x: size * 0.35, y: -size * 0.26)

            // Rosy cheeks
            HStack(spacing: size * 0.26) {
                Circle().fill(blush).frame(width: size * 0.13, height: size * 0.10)
                Circle().fill(blush).frame(width: size * 0.13, height: size * 0.10)
            }
            .offset(y: size * 0.10)

            // Happy eyes & smile
            VStack(spacing: size * 0.05) {
                HStack(spacing: size * 0.16) {
                    SmileArc(flip: true).stroke(ink, style: StrokeStyle(lineWidth: size * 0.055, lineCap: .round))
                        .frame(width: size * 0.13, height: size * 0.07)
                    SmileArc(flip: true).stroke(ink, style: StrokeStyle(lineWidth: size * 0.055, lineCap: .round))
                        .frame(width: size * 0.13, height: size * 0.07)
                }
                SmileArc(flip: false).stroke(ink, style: StrokeStyle(lineWidth: size * 0.055, lineCap: .round))
                    .frame(width: size * 0.16, height: size * 0.09)
            }
            .offset(y: size * 0.06)
        }
    }

    // 2. Üzgün — Soft Sky-Blue Teardrop
    private var sadTeardrop: some View {
        ZStack {
            TeardropSilhouette()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.74, green: 0.89, blue: 1.0), Color(red: 0.48, green: 0.71, blue: 0.94)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: Color(red: 0.45, green: 0.68, blue: 0.92).opacity(0.32), radius: size * 0.08, y: size * 0.04)

            // Highlight
            Capsule()
                .fill(Color.white.opacity(0.55))
                .frame(width: size * 0.09, height: size * 0.20)
                .rotationEffect(.degrees(18))
                .offset(x: -size * 0.15, y: -size * 0.12)

            // Gentle sad face
            VStack(spacing: size * 0.06) {
                HStack(spacing: size * 0.16) {
                    Circle().fill(ink).frame(width: size * 0.085, height: size * 0.085)
                    Circle().fill(ink).frame(width: size * 0.085, height: size * 0.085)
                }
                SmileArc(flip: true)
                    .stroke(ink, style: StrokeStyle(lineWidth: size * 0.05, lineCap: .round))
                    .frame(width: size * 0.14, height: size * 0.07)
            }
            .offset(y: size * 0.14)

            // Tiny glistening tear
            Circle()
                .fill(Color.white.opacity(0.9))
                .frame(width: size * 0.08, height: size * 0.10)
                .offset(x: size * 0.14, y: size * 0.19)
        }
    }

    // 3. Yorgun — Soft Lavender Sleepy Blob + Nightcap
    private var tiredBlob: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.84, green: 0.78, blue: 0.98), Color(red: 0.67, green: 0.59, blue: 0.88)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: size * 0.78, height: size * 0.74)
                .offset(y: size * 0.06)
                .shadow(color: Color(red: 0.65, green: 0.56, blue: 0.86).opacity(0.30), radius: size * 0.08, y: size * 0.04)

            // Tiny pastel nightcap band
            Capsule()
                .fill(Color(red: 0.94, green: 0.91, blue: 1.0))
                .frame(width: size * 0.58, height: size * 0.14)
                .rotationEffect(.degrees(-12))
                .offset(x: -size * 0.05, y: -size * 0.26)

            // Tiny Zzz
            Text("z")
                .font(.system(size: size * 0.22, weight: .bold, design: .rounded))
                .foregroundStyle(Color(red: 0.52, green: 0.44, blue: 0.78))
                .offset(x: size * 0.34, y: -size * 0.30)

            // Droopy sleepy eyes & yawn
            VStack(spacing: size * 0.06) {
                HStack(spacing: size * 0.16) {
                    Capsule().fill(ink).frame(width: size * 0.13, height: size * 0.045)
                    Capsule().fill(ink).frame(width: size * 0.13, height: size * 0.045)
                }
                Circle()
                    .fill(ink.opacity(0.85))
                    .frame(width: size * 0.11, height: size * 0.12)
            }
            .offset(y: size * 0.10)
        }
    }

    // 4. Heyecanlı — Soft Golden Pastel Star
    private var excitedStar: some View {
        ZStack {
            RoundedStarSilhouette()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 1.0, green: 0.90, blue: 0.48), Color(red: 0.98, green: 0.72, blue: 0.24)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: Color(red: 0.96, green: 0.72, blue: 0.22).opacity(0.35), radius: size * 0.08, y: size * 0.04)

            // Confetti dots
            Circle().fill(Color(red: 0.95, green: 0.45, blue: 0.56)).frame(width: size * 0.09, height: size * 0.09)
                .offset(x: -size * 0.36, y: -size * 0.28)
            Circle().fill(Color(red: 0.36, green: 0.74, blue: 0.94)).frame(width: size * 0.08, height: size * 0.08)
                .offset(x: size * 0.36, y: -size * 0.26)

            // Joyful face
            VStack(spacing: size * 0.05) {
                HStack(spacing: size * 0.14) {
                    Circle().fill(ink).frame(width: size * 0.09, height: size * 0.09)
                        .overlay(Circle().fill(.white).frame(width: size * 0.035, height: size * 0.035).offset(x: -size * 0.015, y: -size * 0.015))
                    Circle().fill(ink).frame(width: size * 0.09, height: size * 0.09)
                        .overlay(Circle().fill(.white).frame(width: size * 0.035, height: size * 0.035).offset(x: -size * 0.015, y: -size * 0.015))
                }
                SmileArc(flip: false)
                    .stroke(ink, style: StrokeStyle(lineWidth: size * 0.055, lineCap: .round))
                    .frame(width: size * 0.16, height: size * 0.09)
            }
            .offset(y: size * 0.04)
        }
    }

    // 5. Sinirli — Soft Coral-Terracotta Puffy Cloud
    private var angryCloud: some View {
        ZStack {
            CloudSilhouette()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.98, green: 0.58, blue: 0.49), Color(red: 0.87, green: 0.37, blue: 0.32)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: Color(red: 0.88, green: 0.38, blue: 0.32).opacity(0.32), radius: size * 0.08, y: size * 0.04)

            // Cute furrowed brows & pout
            VStack(spacing: size * 0.04) {
                HStack(spacing: size * 0.12) {
                    Capsule().fill(ink).frame(width: size * 0.14, height: size * 0.045).rotationEffect(.degrees(22))
                    Capsule().fill(ink).frame(width: size * 0.14, height: size * 0.045).rotationEffect(.degrees(-22))
                }
                HStack(spacing: size * 0.16) {
                    Circle().fill(ink).frame(width: size * 0.08, height: size * 0.08)
                    Circle().fill(ink).frame(width: size * 0.08, height: size * 0.08)
                }
                SmileArc(flip: true)
                    .stroke(ink, style: StrokeStyle(lineWidth: size * 0.05, lineCap: .round))
                    .frame(width: size * 0.13, height: size * 0.06)
            }
            .offset(y: size * 0.06)
        }
    }

    // 6. Sakin — Soft Mint-Sage Peaceful Orb
    private var calmOrb: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.74, green: 0.93, blue: 0.84), Color(red: 0.46, green: 0.78, blue: 0.65)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size * 0.82, height: size * 0.82)
                .shadow(color: Color(red: 0.38, green: 0.72, blue: 0.58).opacity(0.30), radius: size * 0.08, y: size * 0.04)

            // Rosy cheeks
            HStack(spacing: size * 0.28) {
                Circle().fill(blush).frame(width: size * 0.12, height: size * 0.09)
                Circle().fill(blush).frame(width: size * 0.12, height: size * 0.09)
            }
            .offset(y: size * 0.08)

            // Peaceful closed eyes & serene smile
            VStack(spacing: size * 0.06) {
                HStack(spacing: size * 0.16) {
                    SmileArc(flip: false).stroke(ink, style: StrokeStyle(lineWidth: size * 0.05, lineCap: .round))
                        .frame(width: size * 0.13, height: size * 0.06)
                    SmileArc(flip: false).stroke(ink, style: StrokeStyle(lineWidth: size * 0.05, lineCap: .round))
                        .frame(width: size * 0.13, height: size * 0.06)
                }
                SmileArc(flip: false).stroke(ink, style: StrokeStyle(lineWidth: size * 0.045, lineCap: .round))
                    .frame(width: size * 0.12, height: size * 0.06)
            }
            .offset(y: size * 0.04)
        }
    }

    // 7. Aşık — Soft Blush-Pink Heart Character
    private var inLoveHeart: some View {
        ZStack {
            Image(systemName: "heart.fill")
                .font(.system(size: size * 0.82))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(red: 1.0, green: 0.73, blue: 0.81), Color(red: 0.94, green: 0.48, blue: 0.62)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: Color(red: 0.94, green: 0.48, blue: 0.62).opacity(0.32), radius: size * 0.08, y: size * 0.04)

            // Heart eyes & smile
            VStack(spacing: size * 0.04) {
                HStack(spacing: size * 0.12) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: size * 0.14))
                        .foregroundStyle(Color(red: 0.82, green: 0.20, blue: 0.36))
                    Image(systemName: "heart.fill")
                        .font(.system(size: size * 0.14))
                        .foregroundStyle(Color(red: 0.82, green: 0.20, blue: 0.36))
                }
                SmileArc(flip: false)
                    .stroke(ink, style: StrokeStyle(lineWidth: size * 0.05, lineCap: .round))
                    .frame(width: size * 0.13, height: size * 0.07)
            }
            .offset(y: -size * 0.02)
        }
    }

    // 8. Şaşkın — Soft Warm-Peach Surprised Orb
    private var surprisedOrb: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 1.0, green: 0.86, blue: 0.76), Color(red: 0.96, green: 0.69, blue: 0.56)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size * 0.82, height: size * 0.82)
                .shadow(color: Color(red: 0.94, green: 0.66, blue: 0.52).opacity(0.30), radius: size * 0.08, y: size * 0.04)

            // Wide eyes & cute 'o' mouth
            VStack(spacing: size * 0.06) {
                HStack(spacing: size * 0.18) {
                    Circle().fill(ink).frame(width: size * 0.095, height: size * 0.095)
                        .overlay(Circle().fill(.white).frame(width: size * 0.035, height: size * 0.035).offset(x: -size * 0.015, y: -size * 0.015))
                    Circle().fill(ink).frame(width: size * 0.095, height: size * 0.095)
                        .overlay(Circle().fill(.white).frame(width: size * 0.035, height: size * 0.035).offset(x: -size * 0.015, y: -size * 0.015))
                }
                Circle()
                    .stroke(ink, lineWidth: size * 0.05)
                    .frame(width: size * 0.11, height: size * 0.13)
            }
            .offset(y: size * 0.03)
        }
    }
}

// MARK: - Minimal Organic Vector Shapes

private struct SmileArc: Shape {
    let flip: Bool
    func path(in rect: CGRect) -> Path {
        var p = Path()
        if flip {
            p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
            p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY), control: CGPoint(x: rect.midX, y: rect.minY))
        } else {
            p.move(to: CGPoint(x: rect.minX, y: rect.minY))
            p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY), control: CGPoint(x: rect.midX, y: rect.maxY))
        }
        return p
    }
}

private struct CloudSilhouette: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.addEllipse(in: CGRect(x: w * 0.22, y: h * 0.14, width: w * 0.56, height: h * 0.56))
        p.addEllipse(in: CGRect(x: w * 0.08, y: h * 0.34, width: w * 0.44, height: h * 0.44))
        p.addEllipse(in: CGRect(x: w * 0.48, y: h * 0.34, width: w * 0.44, height: h * 0.44))
        p.addRoundedRect(in: CGRect(x: w * 0.16, y: h * 0.48, width: w * 0.68, height: h * 0.34), cornerSize: CGSize(width: w * 0.16, height: h * 0.16))
        return p
    }
}

private struct TeardropSilhouette: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.5, y: h * 0.08))
        p.addCurve(
            to: CGPoint(x: w * 0.86, y: h * 0.62),
            control1: CGPoint(x: w * 0.66, y: h * 0.26),
            control2: CGPoint(x: w * 0.86, y: h * 0.44)
        )
        p.addArc(
            center: CGPoint(x: w * 0.5, y: h * 0.62),
            radius: w * 0.36,
            startAngle: .degrees(0),
            endAngle: .degrees(180),
            clockwise: false
        )
        p.addCurve(
            to: CGPoint(x: w * 0.5, y: h * 0.08),
            control1: CGPoint(x: w * 0.14, y: h * 0.44),
            control2: CGPoint(x: w * 0.34, y: h * 0.26)
        )
        return p
    }
}

private struct RoundedStarSilhouette: Shape {
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outerR = min(rect.width, rect.height) * 0.46
        let innerR = outerR * 0.58
        var points: [CGPoint] = []
        for i in 0..<10 {
            let angle = (Double(i) * 36.0 - 90.0) * .pi / 180.0
            let r = (i % 2 == 0) ? outerR : innerR
            points.append(CGPoint(x: center.x + CGFloat(cos(angle)) * r, y: center.y + CGFloat(sin(angle)) * r))
        }
        var p = Path()
        let count = points.count
        let startMid = CGPoint(x: (points[count - 1].x + points[0].x) / 2, y: (points[count - 1].y + points[0].y) / 2)
        p.move(to: startMid)
        for i in 0..<count {
            let next = points[(i + 1) % count]
            let mid = CGPoint(x: (points[i].x + next.x) / 2, y: (points[i].y + next.y) / 2)
            p.addQuadCurve(to: mid, control: points[i])
        }
        p.closeSubpath()
        return p
    }
}
