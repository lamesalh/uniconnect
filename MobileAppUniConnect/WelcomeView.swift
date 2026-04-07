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

            Text("UniConnect")
                .font(.largeTitle.weight(.bold))
                .accessibilityAddTraits(.isHeader)

            Text("Clubs and societies in one place.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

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

#Preview {
    NavigationStack {
        WelcomeView()
    }
}
