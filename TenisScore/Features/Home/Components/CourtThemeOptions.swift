//
//  CourtThemeOptions.swift
//  TenisScore
//
//  Created by Pedro Monge Silveira on 18/12/26.
//

import SwiftUI


/// Court theme selection menu. Self-sufficient: it reads from the `ThemeStore`
struct CourtThemeOptions: View {
    @Environment(ThemeStore.self) private var themeStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ForEach(BackgroundTheme.allCases, id: \.self) { theme in
            Button {
                select(theme)
            } label: {
                row(for: theme)
            }
        }
    }

    @ViewBuilder
    private func row(for theme: BackgroundTheme) -> some View {
        HStack{
        if theme == themeStore.theme {
            Label(theme.userName, systemImage: "checkmark")
        } else {
                Text(theme.userName)
            }
            Circle()
                .fill(Color(theme.colorName))
                .frame(width: 18, height: 18)
        }
    }

    private func select(_ theme: BackgroundTheme) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) {
            themeStore.theme = theme
            themeStore.update(theme)
        }
    }
}

#Preview() {
List {
    CourtThemeOptions()
    }
    .environment(ThemeStore())
}
