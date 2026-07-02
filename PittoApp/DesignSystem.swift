import SwiftUI

enum PittoTheme {
    static let peach = Color(red: 1.0, green: 0.35, blue: 0.48)
    static let coral = Color(red: 1.0, green: 0.49, blue: 0.42)
    static let mint = Color(red: 0.59, green: 0.83, blue: 0.70)
    static let butter = Color(red: 1.0, green: 0.90, blue: 0.62)
    static let ink = Color(red: 0.20, green: 0.14, blue: 0.17)
    static let softBackground = Color(red: 1.0, green: 0.96, blue: 0.94)
    static let cardBackground = Color(uiColor: .secondarySystemGroupedBackground)

    static let frameOptions = [
        WidgetFrame(name: "peach", title: "もも", color: peach, plusOnly: false),
        WidgetFrame(name: "mint", title: "ミント", color: mint, plusOnly: false),
        WidgetFrame(name: "butter", title: "バター", color: butter, plusOnly: true),
        WidgetFrame(name: "night", title: "夜ふかし", color: Color(red: 0.20, green: 0.22, blue: 0.36), plusOnly: true),
        WidgetFrame(name: "sakura", title: "さくら", color: Color(red: 1.0, green: 0.70, blue: 0.80), plusOnly: true),
        WidgetFrame(name: "cream", title: "クリーム", color: Color(red: 0.98, green: 0.88, blue: 0.73), plusOnly: true)
    ]
}

struct WidgetFrame: Identifiable, Hashable {
    var id: String { name }
    var name: String
    var title: String
    var color: Color
    var plusOnly: Bool
}

struct PittoPrimaryButton: View {
    var title: String
    var systemImage: String
    var isDisabled = false
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
        }
        .buttonStyle(.borderedProminent)
        .tint(PittoTheme.peach)
        .disabled(isDisabled)
        .accessibilityIdentifier("primary.\(title)")
    }
}

struct PittoCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(16)
            .background(PittoTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

struct SectionHeader: View {
    var title: String
    var subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.title2.weight(.bold))
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

extension View {
    func pittoScreenBackground() -> some View {
        background(
            LinearGradient(
                colors: [PittoTheme.softBackground, Color(uiColor: .systemBackground)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
    }
}

