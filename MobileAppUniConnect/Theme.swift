import SwiftUI

enum Theme {
    static let cornerRadius: CGFloat = 10
    static let cardPadding: CGFloat = 16
    static let fieldSpacing: CGFloat = 16
    static let sectionSpacing: CGFloat = 24

    static let accent = Color.accentColor

    static func groupedSurface() -> Color {
        Color(uiColor: .secondarySystemGroupedBackground)
    }

    static func cardBackground() -> Color {
        Color(uiColor: .systemBackground)
    }

    static func symbolTintBackground() -> Color {
        Color.accentColor.opacity(0.14)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Theme.accent)
            .foregroundStyle(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous))
            .opacity(configuration.isPressed ? 0.88 : 1)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Theme.groupedSurface())
            .foregroundStyle(Theme.accent)
            .clipShape(RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
                    .strokeBorder(Color(uiColor: .separator), lineWidth: 1)
            )
            .opacity(configuration.isPressed ? 0.88 : 1)
    }
}

struct FormFieldStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(12)
            .background(Theme.groupedSurface())
            .clipShape(RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
                    .strokeBorder(Color(uiColor: .separator), lineWidth: 1)
            )
    }
}

struct LabeledFormField<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
            content()
                .formFieldChrome()
        }
    }
}

extension View {
    func formFieldChrome() -> some View {
        modifier(FormFieldStyle())
    }

    func cardChrome() -> some View {
        self
            .padding(Theme.cardPadding)
            .background(Theme.cardBackground())
            .clipShape(RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
                    .strokeBorder(Color(uiColor: .separator), lineWidth: 0.8)
            )
    }
}
