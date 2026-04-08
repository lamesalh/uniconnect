//
//  WelcomeView.swift
//  MobileAppUniConnect
//
//  Created by lames on 06/04/2026.
//

import SwiftUI

struct WelcomeView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.sectionSpacing) {
            Spacer(minLength: 32)

            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 10) {
                    Image(systemName: "person.3.sequence.fill")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                        .padding(10)
                        .background(Theme.symbolTintBackground())
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    Text("UniConnect")
                        .font(.largeTitle.weight(.bold))
                        .accessibilityAddTraits(.isHeader)
                }

                Text("Clubs and societies in one place.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 14) {
                    FeaturePill(symbol: "calendar.badge.plus", title: "Events")
                    FeaturePill(symbol: "person.2.badge.plus", title: "Societies")
                    FeaturePill(symbol: "bell.badge", title: "Updates")
                }
            }
            .cardChrome()

            Spacer()

            VStack(spacing: 12) {
                NavigationLink {
                    SignInView()
                } label: {
                    Text("Sign in")
                }
                .buttonStyle(PrimaryButtonStyle())

                NavigationLink {
                    CreateAccountView()
                } label: {
                    Text("Create account")
                }
                .buttonStyle(SecondaryButtonStyle())
            }
        }
        .padding(Theme.cardPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(uiColor: .systemGroupedBackground))
    }
}

private struct FeaturePill: View {
    let symbol: String
    let title: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: symbol)
                .font(.caption.weight(.semibold))
            Text(title)
                .font(.caption.weight(.medium))
        }
        .foregroundStyle(.secondary)
    }
}

#Preview {
    NavigationStack {
        WelcomeView()
    }
}
