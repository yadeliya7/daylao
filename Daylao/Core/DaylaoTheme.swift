import SwiftUI

enum DaylaoPalette: String, CaseIterable, Identifiable {
    case terracotta
    case sage
    case indigo
    case espresso

    var id: String { rawValue }

    var accent: Color {
        switch self {
        case .terracotta: return Color(red: 0.85, green: 0.39, blue: 0.24)
        case .sage: return Color(red: 0.18, green: 0.56, blue: 0.45)
        case .indigo: return Color(red: 0.34, green: 0.40, blue: 0.86)
        case .espresso: return Color(red: 0.55, green: 0.38, blue: 0.27)
        }
    }

    var secondaryAura: Color {
        switch self {
        case .terracotta: return Color(red: 0.96, green: 0.72, blue: 0.56)
        case .sage: return Color(red: 0.56, green: 0.85, blue: 0.76)
        case .indigo: return Color(red: 0.62, green: 0.66, blue: 0.96)
        case .espresso: return Color(red: 0.84, green: 0.70, blue: 0.58)
        }
    }

    var softSurface: Color {
        accent.opacity(0.14)
    }

    func displayName(isTr: Bool) -> String {
        switch self {
        case .terracotta: return "Terracotta"
        case .sage: return isTr ? "Adaçayı" : "Sage"
        case .indigo: return isTr ? "Gece Mavisi" : "Midnight Indigo"
        case .espresso: return "Espresso"
        }
    }
}

enum DaylaoAppearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    func title(isTr: Bool) -> String {
        switch self {
        case .system: return isTr ? "Sistem" : "System"
        case .light: return isTr ? "Açık" : "Light"
        case .dark: return isTr ? "Koyu" : "Dark"
        }
    }
}

// MARK: - Ambient Liquid Backdrop (Refracts Behind Glass Surfaces)

struct DaylaoAmbientBackground: View {
    @Environment(\.colorScheme) private var scheme
    let palette: DaylaoPalette

    var body: some View {
        ZStack {
            (scheme == .dark ? Color(red: 0.06, green: 0.06, blue: 0.08) : Color(red: 0.97, green: 0.96, blue: 0.94))
                .ignoresSafeArea()

            // Soft upper-left organic aura
            Circle()
                .fill(palette.accent.opacity(scheme == .dark ? 0.24 : 0.16))
                .frame(width: 340, height: 340)
                .blur(radius: 90)
                .offset(x: -110, y: -260)

            // Soft mid-right luminous aura
            Circle()
                .fill(palette.secondaryAura.opacity(scheme == .dark ? 0.18 : 0.24))
                .frame(width: 300, height: 300)
                .blur(radius: 85)
                .offset(x: 130, y: 80)

            // Subtle bottom-left depth glow
            Circle()
                .fill(palette.accent.opacity(scheme == .dark ? 0.14 : 0.10))
                .frame(width: 260, height: 260)
                .blur(radius: 80)
                .offset(x: -90, y: 310)
        }
        .ignoresSafeArea()
    }
}

// MARK: - Liquid Glass Surface Modifiers (iOS 26 Native + iOS 17/18 Specular Fallback)

struct DaylaoLiquidCardModifier: ViewModifier {
    @Environment(\.colorScheme) private var scheme
    var cornerRadius: CGFloat = 26
    var padding: CGFloat = 18

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let borderGradient = LinearGradient(
            colors: [
                Color.white.opacity(scheme == .dark ? 0.26 : 0.85),
                Color.white.opacity(scheme == .dark ? 0.06 : 0.25),
                Color.white.opacity(scheme == .dark ? 0.14 : 0.55)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            content
                .padding(padding)
                .glassEffect(.regular, in: shape)
        } else {
            fallbackGlass(content: content, shape: shape, border: borderGradient)
        }
        #else
        fallbackGlass(content: content, shape: shape, border: borderGradient)
        #endif
    }

    private func fallbackGlass(content: Content, shape: RoundedRectangle, border: LinearGradient) -> some View {
        content
            .padding(padding)
            .background(.ultraThinMaterial, in: shape)
            .overlay(shape.stroke(border, lineWidth: 1))
            .shadow(
                color: Color.black.opacity(scheme == .dark ? 0.28 : 0.06),
                radius: 18,
                x: 0,
                y: 8
            )
    }
}

struct DaylaoLiquidCapsuleModifier: ViewModifier {
    @Environment(\.colorScheme) private var scheme
    var tint: Color? = nil

    func body(content: Content) -> some View {
        let border = LinearGradient(
            colors: [
                Color.white.opacity(scheme == .dark ? 0.28 : 0.9),
                Color.white.opacity(scheme == .dark ? 0.08 : 0.25)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            if let tint {
                content.glassEffect(.regular.tint(tint.opacity(0.28)), in: .capsule)
            } else {
                content.glassEffect(.regular, in: .capsule)
            }
        } else {
            fallbackCapsule(content: content, border: border)
        }
        #else
        fallbackCapsule(content: content, border: border)
        #endif
    }

    private func fallbackCapsule(content: Content, border: LinearGradient) -> some View {
        content
            .background {
                ZStack {
                    Capsule().fill(.ultraThinMaterial)
                    if let tint {
                        Capsule().fill(tint.opacity(scheme == .dark ? 0.24 : 0.16))
                    }
                }
            }
            .overlay(Capsule().stroke(border, lineWidth: 1))
            .shadow(color: Color.black.opacity(scheme == .dark ? 0.24 : 0.07), radius: 12, x: 0, y: 6)
    }
}

extension View {
    func daylaoCard(cornerRadius: CGFloat = 26, padding: CGFloat = 18) -> some View {
        modifier(DaylaoLiquidCardModifier(cornerRadius: cornerRadius, padding: padding))
    }

    func daylaoLiquidCapsule(tint: Color? = nil) -> some View {
        modifier(DaylaoLiquidCapsuleModifier(tint: tint))
    }
}
