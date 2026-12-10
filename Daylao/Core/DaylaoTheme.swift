import SwiftUI

enum DaylaoPalette: String, CaseIterable, Identifiable {
    case terracotta
    case sage
    case indigo
    case espresso

    var id: String { rawValue }

    var accent: Color {
        switch self {
        case .terracotta: return Color(red: 0.82, green: 0.38, blue: 0.24)
        case .sage: return Color(red: 0.19, green: 0.48, blue: 0.40)
        case .indigo: return Color(red: 0.31, green: 0.37, blue: 0.78)
        case .espresso: return Color(red: 0.48, green: 0.34, blue: 0.25)
        }
    }

    var softSurface: Color {
        accent.opacity(0.12)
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

// MARK: - Editorial Card Modifier

struct DaylaoCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(18)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

extension View {
    func daylaoCard() -> some View {
        modifier(DaylaoCardModifier())
    }
}
